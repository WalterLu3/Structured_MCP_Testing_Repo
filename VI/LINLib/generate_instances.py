"""Export continuous LINLib LPs as standalone MCP models with poly.txt writers.

With --qtype, a quadratic term with chosen conditioning is added, so each LP becomes
a QP: F(x) = c + qscale*Q*x with Q = G D G' (see generate_mcp_for_lp.gms). With --qcp,
continuous QCPs (quadratic constraints) are exported too, as the KKT system of the VI
over their convex set; poly.txt then lists only the linear rows.
"""

import argparse
from collections import Counter
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
# Default output folders by kind: LPs and QPs are affine VIs over polyhedral sets (AVI/);
# QCPs are VIs over nonpolyhedral sets (VI/).
OUTPUT = {"LP": ROOT / "AVI", "QCP": ROOT / "VI"}
SKIP_REASONS = {
    "SKIP_DISCRETE": "contains non-continuous variables",
    "SKIP_QUADRATIC_OBJECTIVE": "contains a quadratic objective",
    "SKIP_QUADRATIC_CONSTRAINTS": "contains quadratic constraints",
    "SKIP_CONES": "contains cone constraints",
}


def mcp_solve_position(source):
    """Find the unique JAMS MCP solve, excluding full-line and onText comments."""
    positions = []
    in_comment = False
    solve = re.compile(r"^[ \t]*solve[ \t]+\w+[ \t]+using[ \t]+mcp[ \t]*;", re.I)
    for line in re.finditer(r"(?m)^[^\r\n]+", source):
        text = line.group().strip()
        if text.lower().startswith("$ontext"):
            in_comment = True
        elif text.lower().startswith("$offtext"):
            in_comment = False
        elif not in_comment and not text.startswith("*") and solve.match(line.group()):
            positions.append(line.start())
    if len(positions) != 1:
        raise ValueError(f"Expected one generated MCP solve statement; found {len(positions)}")
    return positions[0]


def unused_symbol(source, name):
    candidate = name
    suffix = 0
    while re.search(rf"\b{re.escape(candidate)}\b", source, re.I):
        suffix += 1
        candidate = f"{name}{suffix}"
    return candidate


NONLINEAR = re.compile(r"\b[xu][0-9]+\s*\*\s*[xu][0-9]+\b|\bsqr\s*\(|\bpower\s*\(|\*\*", re.I)


def nonlinear_rows(source, rows):
    """Those of the given scalar rows whose definitions are not linear."""
    wanted = {row.lower() for row in rows}
    found = set()
    for match in re.finditer(r"(?m)^[ \t]*([A-Za-z][A-Za-z0-9_]*)[ \t]*\.\.([^;]*);", source):
        if match.group(1).lower() in wanted and NONLINEAR.search(match.group(2)):
            found.add(match.group(1).lower())
    return found


def exported_poly_text(source, linear_only=False):
    """JAMS pairs introduced constraint multipliers u<number> with poly rows.
    With linear_only, rows with nonlinear (quadratic) definitions are left out."""
    position = mcp_solve_position(source)
    model_name = re.match(r"\s*solve\s+(\w+)", source[position:], re.I).group(1)
    model = re.search(rf"\bmodel\s+{re.escape(model_name)}\s*/(.*?)/\s*;", source, re.I | re.S)
    if model is None:
        raise ValueError("Cannot find the generated MCP's model definition")
    entries = [entry.strip() for entry in model.group(1).split(",")]
    pairs = [re.fullmatch(r"([A-Za-z][A-Za-z0-9_]*)\s*\.\s*([xu][0-9]+)", entry, re.I) for entry in entries]
    if not pairs or any(pair is None for pair in pairs):
        bad = [entry for entry, pair in zip(entries, pairs) if pair is None]
        raise ValueError(f"Cannot identify JAMS complementarity pairs: {bad[:2]}")
    rows = [pair[1] for pair in pairs if pair[2].lower().startswith("u")]
    if linear_only:
        skip = nonlinear_rows(source, rows)
        rows = [row for row in rows if row.lower() not in skip]
    return "".join(f"{row}\n" for row in rows)


def embed_poly_writer(source, poly_text):
    """Preserve the JAMS source and insert a matching GAMS writer before solve."""
    rows = [line.strip() for line in poly_text.splitlines() if line.strip()]
    if any(not re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*", row) for row in rows):
        raise ValueError("Expected scalar LINLib/JAMS equation names")
    normalized = [row.lower() for row in rows]
    if len(normalized) != len(set(normalized)):
        raise ValueError("Duplicate polyhedral row names")
    definitions = set(re.findall(r"(?im)^[ \t]*([A-Za-z][A-Za-z0-9_]*)[ \t]*\.\.", source))
    missing = set(normalized) - {name.lower() for name in definitions}
    if missing:
        raise ValueError(f"Polyhedral rows missing from the MCP: {', '.join(sorted(missing)[:5])}")

    position = mcp_solve_position(source)
    if not rows:
        block = "* This instance has no polyhedral rows.\n$onEcho > poly.txt\n$offEcho\n\n"
        return source[:position] + block + source[position:], 0
    output = unused_symbol(source, "linlibPolyFile")
    counter = unused_symbol(source, "linlibPolyRow")
    block = [
        "* Regenerate this instance's polyhedral row information before solving.",
        f"File {output} / 'poly.txt' /;",
        f"{output}.pc = 2;",
    ]
    # Numbering can have gaps after JAMS preprocessing. Compress only truly
    # consecutive runs so no omitted row is accidentally included.
    runs = []
    for row in rows:
        previous = runs[-1][-1] if runs else ""
        if (re.fullmatch(r"e[0-9]+", previous, re.I)
                and row == f"{previous[0]}{int(previous[1:]) + 1}"):
            runs[-1].append(row)
        else:
            runs.append([row])
    if any(len(run) > 1 for run in runs):
        block.append(f"Scalar {counter};")
    block.append(f"put {output};")
    for run in runs:
        if len(run) > 1:
            block.extend([
                f"for ({counter} = {int(run[0][1:])} to {int(run[-1][1:])},",
                f"    put '{run[0][0]}' {counter}:0:0 /;",
                ");",
            ])
        else:
            block.append(f"put '{run[0]}' /;")
    block.extend([f"putclose {output};", "", ""])
    return source[:position] + "\n".join(block) + source[position:], len(rows)


def number_tag(value):
    """A number for a file name: 4 -> '4', 0.5 -> '0p5', -1 -> 'm1'."""
    text = f"{value:g}".replace("-", "m").replace(".", "p")
    if not re.fullmatch(r"[A-Za-z0-9]+", text):
        raise ValueError(f"Cannot use {value!r} in a model name")
    return text


def qp_suffix(args):
    """Name suffix of a QP export: qh4 (householder, qcond 4), qd4 (diagonal), plus
    any option that differs from its default."""
    suffix = f"q{args.qtype[0]}{number_tag(args.qcond)}"
    for flag, value, default in (("s", args.qseed, 1), ("c", args.qscale, 1),
                                 ("n", args.qneg, 0), ("z", args.qzero, 0)):
        if value != default:
            suffix += f"{flag}{number_tag(value)}"
    return suffix


def qp_options(args):
    if args.qtype == "none":
        return []
    return [f"--qtype={args.qtype}", f"--qcond={args.qcond:g}", f"--qscale={args.qscale:g}",
            f"--qseed={args.qseed}", f"--qneg={args.qneg:g}", f"--qzero={args.qzero:g}"]


def qp_header(stem, args):
    """Comment block documenting the quadratic term of a QP export."""
    shape = ("D" if args.qtype == "diag"
             else "G D G', G = (I - 2 p3 p3')(I - 2 p2 p2')(I - 2 p1 p1'), p_k random unit vectors")
    lines = [
        f"LINLib {stem} with a quadratic term: the KKT system of the QP",
        "  min c'x + 1/2 qscale x'Qx  subject to the LP's constraints,",
        "written as the VI F(x) = c + qscale*Q*x over the LP's feasible set.",
        f"Q = {shape};",
        "D = diag(d), d_j = 10^((j-1)/(n-1)*qcond), a fraction qneg negative, qzero zero",
        "(More and Toraldo, Numer. Math. 55 (1989) 377-400; Dai and Fletcher, Numer. Math.",
        "100 (2005) 21-47). Q is not formed: the free variables of the 6 extra rows are the",
        "scalars p_k'y of the reflections. poly.txt lists the LP's rows only.",
        f"qtype={args.qtype} qcond={args.qcond:g} qscale={args.qscale:g} qseed={args.qseed} "
        f"qneg={args.qneg:g} qzero={args.qzero:g}",
        "Generated by: python3 VI/LINLib/generate_instances.py --select "
        f"{stem} {' '.join(qp_options(args)).replace('=', ' ')}",
    ]
    if args.qtype == "diag":
        lines[6] = "100 (2005) 21-47). poly.txt lists the LP's rows."
        lines[7:8] = []
    return "".join(f"* {line}\n" for line in lines) + "\n"


def qcp_header(stem):
    """Comment block for a QCP export."""
    return (f"* LINLib {stem}: a QCP (linear objective, convex quadratic constraints), written as\n"
            "* the KKT system of the VI F(x) = c over its feasible set. poly.txt lists only the\n"
            "* linear rows; the quadratic rows are not polyhedral.\n"
            f"* Generated by: python3 VI/LINLib/generate_instances.py --select {stem} --qcp\n\n")


def metadata_block(stem, kind, args):
    """The '*!' metadata block of an export (README: "Model metadata")."""
    if args.qtype != "none":
        shape = {"householder": "Householder", "diag": "diagonal"}[args.qtype]
        lines = [
            f"title: QP from the LINLib LP {stem}, with a {shape} quadratic term of condition "
            f"number 10^{args.qcond:g}",
            f"source: LINLib (GAMS World), {stem}, with a generated quadratic term",
            "reference: More and Toraldo, Numerische Mathematik 55 (1989) 377-400",
            "tags: " + ("poly.txt, nonconvex" if args.qneg > 0 else "poly.txt"),
        ]
    elif kind == "QCP":
        lines = [f"title: QCP {stem} from LINLib, written as a VI over its feasible set",
                 f"source: LINLib (GAMS World), {stem}", "tags: poly.txt"]
    else:
        lines = [f"title: LP {stem} from LINLib, written as an affine VI",
                 f"source: LINLib (GAMS World), {stem}", "tags: poly.txt"]
    return "".join(f"*! {line}\n" for line in lines)


def write_model(target, content):
    """Publish a completed model only after conversion and validation succeed."""
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(
            mode="w", encoding="utf-8", dir=target.parent,
            prefix=f".{target.stem}-", suffix=".tmp", delete=False,
        ) as stream:
            temporary = Path(stream.name)
            stream.write(content)
        temporary.replace(target)
    finally:
        if temporary is not None and temporary.exists():
            temporary.unlink()


def verify_poly_writer(source, expected, work, gams):
    """Execute a temporary copy with its final solve disabled; check poly.txt."""
    position = mcp_solve_position(source)
    check = work / "verify_poly.gms"
    check.write_text(source[:position] + "* " + source[position:])
    poly = work / "poly.txt"
    if poly.exists():
        poly.unlink()
    with (work / "verify_driver.log").open("w") as driver:
        process = subprocess.run(
            [gams, str(check), "lo=2"], cwd=work,
            stdout=driver, stderr=subprocess.STDOUT,
        )
    if process.returncode:
        raise ValueError(f"Standalone poly writer check failed with GAMS status {process.returncode}")
    actual = poly.read_text().splitlines() if poly.exists() else []
    wanted = expected.splitlines()
    if not poly.exists() or actual != wanted:
        first = next((index for index, (left, right) in enumerate(zip(actual, wanted)) if left != right), min(len(actual), len(wanted)))
        raise ValueError(
            f"Poly writer mismatch at line {first + 1}: "
            f"expected {wanted[first:first + 1]}, got {actual[first:first + 1]} "
            f"({len(wanted)} expected rows, {len(actual)} actual rows)"
        )


def convert_instance(instance, args):
    name = instance.stem if args.qtype == "none" else f"{instance.stem}_{qp_suffix(args)}"
    targets = ({kind: args.output_dir / f"{name}.gms" for kind in OUTPUT} if args.output_dir
               else {kind: folder / f"{name}.gms" for kind, folder in OUTPUT.items()})
    target = next((path for path in targets.values() if path.exists()), targets["LP"])
    result = {"instance": instance.stem, "model": name, "status": "failed"}
    if target.exists() and not args.overwrite:
        return {**result, "status": "existing", "reason": "output already exists"}

    with tempfile.TemporaryDirectory(prefix=f"linlib-{instance.stem}-") as directory:
        work = Path(directory)
        command = [
            args.gams, str(HERE / "generate_mcp_for_lp.gms"),
            f"--iname={instance}", "--quad=0", "--batchStatus=conversion.status", "lo=2",
            *qp_options(args), *(["--qcp=1"] if args.qcp else []),
        ]
        with (work / "driver.log").open("w") as driver:
            process = subprocess.run(command, cwd=work, stdout=driver, stderr=subprocess.STDOUT)
        status_file = work / "conversion.status"
        status = status_file.read_text().strip() if status_file.exists() else ""
        model = work / "mcp_formulation.gms"
        exporter = "jams"
        if process.returncode == 0 and status == "LP" and not model.exists() and args.qtype == "none":
            exporter = "direct"
            with (work / "fallback_driver.log").open("w") as driver:
                process = subprocess.run(
                    command + [f"--directExport={HERE / 'export_lp_mcp.gms'}"],
                    cwd=work, stdout=driver, stderr=subprocess.STDOUT,
                )
        try:
            if process.returncode:
                raise ValueError(f"GAMS exited with status {process.returncode}")
            if status in SKIP_REASONS:
                return {**result, "status": "skipped", "reason": SKIP_REASONS[status]}
            if status not in ("LP", "QCP") or (status == "QCP" and not args.qcp):
                raise ValueError("Converter did not confirm a continuous LP")
            if not model.is_file():
                if args.qtype != "none" or status == "QCP":
                    raise ValueError("JAMS did not export the model (the direct exporter handles LPs only)")
                raise ValueError("Converter did not produce mcp_formulation.gms")
            original = model.read_text()
            if args.qtype != "none":
                original = qp_header(instance.stem, args) + original
            if status == "QCP":
                original = qcp_header(instance.stem) + original
            poly_text = exported_poly_text(original, linear_only=status == "QCP")
            source, row_count = embed_poly_writer(original, poly_text)
            if args.verify:
                verify_poly_writer(source, poly_text, work, args.gams)
            target = targets["QCP" if status == "QCP" else "LP"]
            write_model(target, metadata_block(instance.stem, status, args) + source)
            old_log = args.log_dir / f"{name}.log"
            if old_log.exists():
                old_log.unlink()
            return {
                **result, "status": "generated", "kind": status, "polyhedral_rows": row_count,
                "exporter": exporter, "verified_poly_writer": args.verify,
            }
        except (OSError, ValueError) as error:
            args.log_dir.mkdir(parents=True, exist_ok=True)
            log_path = args.log_dir / f"{name}.log"
            log = "\n".join(path.read_text(errors="replace") for path in sorted(work.glob("*.log")))
            log_path.write_text(log + f"\nExport error: {error}\n")
            return {
                **result, "reason": str(error), "log": str(log_path),
                "fatal": process.returncode == 7,
            }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--instances-dir", type=Path, default=HERE / "instances")
    parser.add_argument("--output-dir", type=Path, default=None,
                        help="Output folder (default: AVI/ for LPs and QPs, VI/ for QCPs)")
    parser.add_argument("--select", nargs="+", metavar="INSTANCE", help="Export only these instance names")
    parser.add_argument("--overwrite", action="store_true", help="Replace existing output models")
    parser.add_argument("--verify", action="store_true", help="Run each exported model with its solve disabled and check poly.txt")
    parser.add_argument("--gams", default="gams", help="GAMS executable")
    parser.add_argument("--report", type=Path, default=HERE / "generation_report.json")
    parser.add_argument("--log-dir", type=Path, default=HERE / "generation_logs")
    quadratic = parser.add_argument_group(
        "quadratic term", "Add 1/2 qscale x'Qx to each LP's objective; the export is named "
        "<instance>_<suffix>, e.g. agg_qh4 (householder, qcond 4)")
    quadratic.add_argument("--qtype", choices=("none", "diag", "householder"), default="none",
                           help="none (the LP, default), diag (Q = D) or householder (Q = G D G')")
    quadratic.add_argument("--qcond", type=float, default=4, help="log10 of the condition number of Q (default 4)")
    quadratic.add_argument("--qscale", type=float, default=1, help="multiplier of Q (default 1)")
    quadratic.add_argument("--qseed", type=int, default=1, help="random seed (default 1)")
    quadratic.add_argument("--qneg", type=float, default=0, help="fraction of negative eigenvalues (default 0)")
    quadratic.add_argument("--qzero", type=float, default=0, help="fraction of zero eigenvalues (default 0)")
    parser.add_argument("--qcp", action="store_true",
                        help="Also export continuous QCPs (quadratic constraints, linear objective)")
    args = parser.parse_args()
    if args.qcp and args.qtype != "none":
        parser.error("--qcp and --qtype cannot be combined")
    if not (0 <= args.qneg <= 1 and 0 <= args.qzero <= 1):
        parser.error("--qneg and --qzero must be fractions in [0, 1]")
    args.instances_dir = args.instances_dir.resolve()
    args.output_dir = args.output_dir.resolve() if args.output_dir else None
    args.log_dir = args.log_dir.resolve()
    args.report = args.report.resolve()
    args.gams = shutil.which(args.gams)
    if args.gams is None:
        parser.error("GAMS executable not found")
    if not args.instances_dir.is_dir():
        parser.error(f"Instance directory not found: {args.instances_dir}")
    instances = sorted(args.instances_dir.glob("*.gdx"))
    if args.select:
        selected = {Path(name).stem for name in args.select}
        missing = selected - {path.stem for path in instances}
        if missing:
            parser.error(f"Unknown instances: {', '.join(sorted(missing))}")
        instances = [path for path in instances if path.stem in selected]
    if not instances:
        parser.error("No GDX instances found")
    for folder in ([args.output_dir] if args.output_dir else OUTPUT.values()):
        folder.mkdir(parents=True, exist_ok=True)
    results = []
    for index, instance in enumerate(instances, 1):
        result = convert_instance(instance, args)
        results.append(result)
        detail = result.get("reason", f"{result.get('polyhedral_rows', 0)} polyhedral rows")
        print(f"[{index}/{len(instances)}] {result['status'].upper()} {result['model']}: {detail}", flush=True)
        if result.get("fatal"):
            print("Stopping after a GAMS license error.", flush=True)
            break
    args.report.parent.mkdir(parents=True, exist_ok=True)
    counts = dict(Counter(result["status"] for result in results))
    args.report.write_text(json.dumps({"counts": counts, "instances": results}, indent=2) + "\n")
    print(f"Summary: {counts}\nReport: {args.report}", flush=True)
    return int(bool(counts.get("failed")))


if __name__ == "__main__":
    raise SystemExit(main())
