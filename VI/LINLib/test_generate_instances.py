"""Checks for packaging the exact polyhedral rows with a JAMS model."""

from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

from argparse import Namespace

from generate_instances import (embed_poly_writer, exported_poly_text, metadata_block, nonlinear_rows,
                                 qp_header, qp_options, qp_suffix)

RUN_GAMS_TESTS = "--gams-tests" in sys.argv
if RUN_GAMS_TESTS:
    sys.argv.remove("--gams-tests")


SOURCE = """Variables x1, u2, u3, u4;
Equations e1, e2, e3, e4;
e1.. x1 - u2 =N= 0;
e2.. x1 =G= 1;
e3.. x1 =E= 2;
e4.. x1 =L= 3;
Model m /e1.x1, e2.u2, e3.u3, e4.u4/;
Solve m using MCP;
"""


class PolyWriterTests(unittest.TestCase):
    def test_derives_rows_from_exported_multiplier_pairings(self):
        source = SOURCE.replace("e3.u3, ", "").replace("e3.. x1 =E= 2;\n", "")
        self.assertEqual(exported_poly_text(source), "e2\ne4\n")

    def test_accepts_jams_zero_equations_for_auxiliary_primal_variables(self):
        source = SOURCE.replace("e4.u4/", "e4.u4, zero_x5.x5/")
        self.assertEqual(exported_poly_text(source), "e2\ne3\ne4\n")

    def test_preserves_model_and_places_writer_before_solve(self):
        output, count = embed_poly_writer(SOURCE, "e2\ne3\ne4\n")
        position = SOURCE.index("Solve m")
        self.assertEqual(count, 3)
        self.assertTrue(output.startswith(SOURCE[:position]))
        self.assertTrue(output.endswith(SOURCE[position:]))
        self.assertLess(output.index("putclose"), output.index("Solve m"))
        self.assertIn("= 2 to 4,", output)

    def test_gapped_rows_do_not_include_intervening_equations(self):
        output, count = embed_poly_writer(SOURCE, "e2\ne4\n")
        block = output[output.index("* Regenerate"):output.index("Solve m")]
        self.assertEqual(count, 2)
        self.assertIn("put 'e2' /;", block)
        self.assertIn("put 'e4' /;", block)
        self.assertNotIn("'e3'", block)

    def test_empty_poly_list_still_creates_file(self):
        output, count = embed_poly_writer(SOURCE, "")
        self.assertEqual(count, 0)
        self.assertIn("$onEcho > poly.txt\n$offEcho", output)

    def test_rejects_mismatched_duplicate_or_unsafe_rows(self):
        for rows in ["e5\n", "e2\ne2\n", "e2'; abort;\n"]:
            with self.subTest(rows=rows), self.assertRaises(ValueError):
                embed_poly_writer(SOURCE, rows)

    def test_ignores_commented_solves(self):
        comments = "* Solve fake using MCP;\n$onText\nSolve fake using MCP;\n$offText\n"
        output, _ = embed_poly_writer(comments + SOURCE, "e2\n")
        self.assertTrue(output.startswith(comments))
        self.assertLess(output.index("putclose"), output.rindex("Solve m"))

    def test_requires_one_mcp_solve(self):
        for source in [SOURCE.replace("Solve m using MCP;", ""), SOURCE + "Solve m using MCP;\n"]:
            with self.subTest(source=source), self.assertRaises(ValueError):
                embed_poly_writer(source, "e2\n")

    def test_does_not_redeclare_existing_symbols(self):
        source = "Scalar linlibPolyRow; File linlibPolyFile /'other.txt'/;\n" + SOURCE
        output, _ = embed_poly_writer(source, "e2\ne3\n")
        self.assertIn("File linlibPolyFile1 / 'poly.txt' /;", output)
        self.assertIn("Scalar linlibPolyRow1;", output)


def qp_args(**changes):
    values = dict(qtype="householder", qcond=4.0, qscale=1.0, qseed=1, qneg=0.0, qzero=0.0)
    values.update(changes)
    return Namespace(**values)


class QuadraticTermTests(unittest.TestCase):
    def test_suffix_names_type_condition_and_changed_options(self):
        self.assertEqual(qp_suffix(qp_args()), "qh4")
        self.assertEqual(qp_suffix(qp_args(qtype="diag", qcond=8.0)), "qd8")
        self.assertEqual(qp_suffix(qp_args(qcond=2.5, qseed=3, qneg=0.1)), "qh2p5s3n0p1")

    def test_lp_export_passes_no_quadratic_options(self):
        self.assertEqual(qp_options(qp_args(qtype="none")), [])
        self.assertIn("--qtype=householder", qp_options(qp_args()))

    def test_header_is_comments_naming_the_options(self):
        header = qp_header("agg", qp_args(qcond=6.0))
        self.assertTrue(all(line.startswith("* ") for line in header.splitlines() if line))
        self.assertIn("qtype=householder qcond=6", header)
        self.assertIn("--select agg --qtype householder --qcond 6", header)

    def test_metadata_block_for_each_kind_of_export(self):
        lp = metadata_block("agg", "LP", qp_args(qtype="none"))
        self.assertEqual(lp, "*! title: LP agg from LINLib, written as an affine VI\n"
                             "*! source: LINLib (GAMS World), agg\n*! tags: poly.txt\n")
        qp = metadata_block("agg", "LP", qp_args(qtype="diag", qcond=6.0))
        self.assertIn("*! title: QP from the LINLib LP agg, with a diagonal quadratic term of "
                      "condition number 10^6\n", qp)
        self.assertIn("*! reference: More and Toraldo", qp)
        self.assertIn("*! tags: poly.txt, nonconvex\n", metadata_block("agg", "LP", qp_args(qneg=0.1)))
        qcp = metadata_block("qsc", "QCP", qp_args(qtype="none"))
        self.assertTrue(qcp.startswith("*! title: QCP qsc from LINLib, written as a VI over its feasible set\n"))


QCP_SOURCE = """Variables x1, x2, u3, u4;
Equations e1, e2, e3, e4;
e1.. eps*x1 - u3 - 2*x1*u4 =N= -1;
e2.. eps*x2 - u3 - 2*x2*u4 =N= -1;
e3.. x1 + x2 =E= 1;
e4.. x1*x1 + x2*x2 + eps*x1 =L= 1;
Model m /e1.x1, e2.x2, e3.u3, e4.u4/;
Solve m using MCP;
"""


class QcpRowTests(unittest.TestCase):
    def test_quadratic_rows_are_not_polyhedral(self):
        self.assertEqual(nonlinear_rows(QCP_SOURCE, ["e3", "e4"]), {"e4"})
        self.assertEqual(exported_poly_text(QCP_SOURCE, linear_only=True), "e3\n")
        self.assertEqual(exported_poly_text(QCP_SOURCE), "e3\ne4\n")

    def test_lp_rows_are_unchanged_by_linear_only(self):
        self.assertEqual(exported_poly_text(SOURCE, linear_only=True), exported_poly_text(SOURCE))


@unittest.skipUnless(RUN_GAMS_TESTS, "Enable GAMS integration checks with --gams-tests")
class GamsExportTests(unittest.TestCase):
    def test_direct_export_preserves_all_constraint_types_and_bounds(self):
        here = Path(__file__).resolve().parent
        gams = shutil.which("gams")
        self.assertIsNotNone(gams)
        with tempfile.TemporaryDirectory(prefix="linlib-regression-") as directory:
            work = Path(directory)

            def run(*arguments):
                result = subprocess.run(
                    [gams, *map(str, arguments), "lo=2"], cwd=work,
                    stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
                )
                logs = "\n".join(p.read_text(errors="replace") for p in work.glob("*.log"))
                self.assertEqual(result.returncode, 0, result.stdout + logs[-3000:])

            declarations = (here / "generate_mcp_for_lp.gms").read_text().split("$if not set iname", 1)[0]
            declarations = declarations.replace(
                "sets i        all rows in MPS order", "sets i all rows /g,l,e,r/"
            ).replace(
                "sets j        all columns in MPS order", "sets j all columns /a,b/"
            ).replace("jc (j)   continuous columns", "jc(j) continuous columns /a,b/")
            fixture = declarations + """
ig('g')=yes; il('l')=yes; ie('e')=yes; ir('r')=yes;
c('a')=1; c('b')=2;
b('g')=1; b('l')=4; b('e')=2;
ac('g','a')=1; ac('l','b')=1;
ac('e','a')=1; ac('e','b')=1;
ac('r','a')=1; ac('r','b')=-1;
r.lo('r')=-1; r.up('r')=1;
execute_unload 'tiny.gdx', i,j,s,ig,il,ie,ir,jc,jb,ji,jsc,jsi,js1,js2,
    cobj,c,b,ac,ab,ai,asc,asi,as1,as2,xc,xb,xi,xsc,xsi,xs1,xs2,r;
"""
            (work / "fixture.gms").write_text(fixture)
            run(work / "fixture.gms")
            run(
                here / "generate_mcp_for_lp.gms", f"--iname={work / 'tiny.gdx'}",
                "--quad=0", "--batchStatus=status.txt", f"--directExport={here / 'export_lp_mcp.gms'}",
            )
            original = (work / "mcp_formulation.gms").read_text()
            poly = exported_poly_text(original)
            source, count = embed_poly_writer(original, poly)
            self.assertEqual(count, 4)
            source += """
abort$(m.solvestat <> 1 or m.modelstat > 2) 'Regression model did not solve';
abort$(abs(x1.l-1.5)>1e-6 or abs(x2.l-0.5)>1e-6) 'Incorrect LP solution';
"""
            (work / "standalone.gms").write_text(source)
            run(work / "standalone.gms", "mcp=path")
            self.assertEqual((work / "poly.txt").read_text(), poly)

    def test_quadratic_term_keeps_the_lp_rows_and_solves(self):
        here = Path(__file__).resolve().parent
        gams = shutil.which("gams")
        self.assertIsNotNone(gams)
        rows = {}
        for qtype in ("none", "diag", "householder"):
            with tempfile.TemporaryDirectory(prefix=f"linlib-qp-{qtype}-") as directory:
                work = Path(directory)
                result = subprocess.run(
                    [gams, str(here / "generate_mcp_for_lp.gms"), f"--iname={here / 'instances' / 'afiro.gdx'}",
                     "--quad=0", "--batchStatus=status.txt", *qp_options(qp_args(qtype=qtype)), "lo=2"],
                    cwd=work, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
                )
                self.assertEqual(result.returncode, 0, result.stdout[-3000:])
                original = (work / "mcp_formulation.gms").read_text()
                rows[qtype] = exported_poly_text(original)
                source, _ = embed_poly_writer(original, rows[qtype])
                source += "abort$(m.solvestat <> 1 or m.modelstat > 2) 'QP model did not solve';\n"
                (work / "standalone.gms").write_text(source)
                result = subprocess.run([gams, "standalone.gms", "mcp=path", "lo=2"], cwd=work,
                                        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
                self.assertEqual(result.returncode, 0, result.stdout[-3000:])
        self.assertEqual(rows["diag"], rows["none"])
        self.assertEqual(rows["householder"], rows["none"])

    def test_qcp_export_lists_only_linear_rows_and_solves(self):
        here = Path(__file__).resolve().parent
        gams = shutil.which("gams")
        self.assertIsNotNone(gams)
        with tempfile.TemporaryDirectory(prefix="linlib-qcp-") as directory:
            work = Path(directory)
            for flag, expected in (([], "SKIP_QUADRATIC_CONSTRAINTS"), (["--qcp=1"], "QCP")):
                result = subprocess.run(
                    [gams, str(here / "generate_mcp_for_lp.gms"), f"--iname={here / 'instances' / 'cl3a13l1.gdx'}",
                     "--quad=0", "--batchStatus=status.txt", *flag, "lo=2"],
                    cwd=work, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
                )
                self.assertEqual(result.returncode, 0, result.stdout[-3000:])
                self.assertEqual((work / "status.txt").read_text().strip(), expected)
            original = (work / "mcp_formulation.gms").read_text()
            poly = exported_poly_text(original, linear_only=True)
            # cl3a13l1 has 44 linear equality rows and 9 quadratic rows
            self.assertEqual(len(poly.splitlines()), 44)
            self.assertEqual(len(exported_poly_text(original).splitlines()), 53)
            source, _ = embed_poly_writer(original, poly)
            source += "abort$(m.solvestat <> 1 or m.modelstat > 2) 'QCP model did not solve';\n"
            (work / "standalone.gms").write_text(source)
            result = subprocess.run([gams, "standalone.gms", "mcp=path", "lo=2"], cwd=work,
                                    stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
            self.assertEqual(result.returncode, 0, result.stdout[-3000:])


if __name__ == "__main__":
    unittest.main()
