"""Checks for the '*!' metadata block: reading, registration, listing, and agreement with problems.json."""

from contextlib import redirect_stderr, redirect_stdout
from io import StringIO
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import extractProblem as extraction


TYPES = ["MCP", "VI", "AVI", "LCP", "EMP", "MPSGE"]
BLOCK = (
    "*! title: Convex QP with N/4 linear constraints\n"
    "*! source: CUTE problem CVXQP2, from PrincetonLib (GAMS World)\n"
    "*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160\n"
    "*! math-type: AVI\n"
    "*! tags: scalable, multiple-solutions (run 1, 3-5)\n"
)
FIELDS = {
    "title": "Convex QP with N/4 linear constraints",
    "source": "CUTE problem CVXQP2, from PrincetonLib (GAMS World)",
    "reference": "Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160",
    "math-type": "AVI",
    "tags": ["scalable", "multiple-solutions (run 1, 3-5)"],
}
MODEL = "$if not set dimension $set dimension 2\nset i /1*%dimension%/;\n"


class MetadataFixture(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory(prefix="metadata-")
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        for category in TYPES:
            (self.root / category).mkdir()
        self.registry = self.root / "problems.json"
        self.save([])

    def save(self, records):
        self.registry.write_text(json.dumps({"types": TYPES, "problems": records}))

    def model(self, category, name, text):
        path = self.root / category / f"{name}.gms"
        path.write_text(text)
        return path

    def cli(self, *argv):
        output, error = StringIO(), StringIO()
        with patch.object(extraction, "BASE_DIR", self.root), redirect_stdout(output), redirect_stderr(error):
            code = extraction.main(list(argv))
        return code, output.getvalue(), error.getvalue()


class ReadMetadataTests(MetadataFixture):
    def test_reads_every_field_and_splits_tags_outside_parentheses(self):
        path = self.model("EMP", "cvxqp2", BLOCK + MODEL)
        self.assertEqual(extraction.read_metadata(path, TYPES), FIELDS)

    def test_block_ends_at_the_first_other_line_and_may_be_absent(self):
        path = self.model("MCP", "late", "*! title: First\n$title x\n*! source: not part of the block\n")
        self.assertEqual(extraction.read_metadata(path, TYPES), {"title": "First"})
        path.write_text(MODEL)
        self.assertEqual(extraction.read_metadata(path, TYPES), {})

    def test_byte_order_mark_and_crlf_line_ends(self):
        path = self.root / "MCP" / "bom.gms"
        path.write_bytes("\ufeff*! title: With BOM\r\n*! tags: scalable\r\n".encode("utf-8") + MODEL.encode())
        self.assertEqual(extraction.read_metadata(path, TYPES), {"title": "With BOM", "tags": ["scalable"]})

    def test_malformed_blocks_are_rejected(self):
        for block, message in (
            ("*! titel: typo\n", "expected '\\*! field: value'"),
            ("*! title without colon\n", "expected '\\*! field: value'"),
            ("*! title: a\n*! title: b\n", "'title' given twice"),
            ("*! source:\n", "'source' needs a value"),
            ("*! tags: scalable, fast\n", "unknown tag\\(s\\): fast"),
            ("*! tags: scalable, scalable\n", "duplicate tags"),
            ("*! tags: scalable,\n", "empty tag"),
            ("*! tags: multiple-solutions (run 1\n", "unbalanced parentheses"),
            ("*! math-type: EMP\n", "registered type other than EMP or MPSGE"),
            ("*! math-type: QVI\n", "registered type other than"),
        ):
            with self.subTest(block=block):
                path = self.model("MCP", "bad", block + MODEL)
                with self.assertRaisesRegex(ValueError, message):
                    extraction.read_metadata(path, TYPES)

    def test_registry_rejects_invalid_metadata_in_records(self):
        base = {"name": "m", "type": "MCP", "file": "MCP/m.gms"}
        for extra in ({"title": ""}, {"source": 3}, {"math-type": "MPSGE"}, {"math-type": "NOPE"},
                      {"tags": "scalable"}, {"tags": ["scalable", "fast"]}, {"tags": ["nonconvex", "nonconvex"]}):
            with self.subTest(extra=extra):
                self.save([{**base, **extra}])
                with self.assertRaisesRegex(ValueError, "Problem record 1"):
                    extraction.load_registry(self.root)


class RegistrationTests(MetadataFixture):
    def test_add_problem_stores_the_block_beside_the_options(self):
        incoming = self.root / "incoming"
        incoming.mkdir()
        source = incoming / "cvxqp2.gms"
        source.write_text(BLOCK + MODEL)
        record = extraction.add_problem("EMP", source, self.root)
        self.assertEqual(record, {"name": "cvxqp2", "type": "EMP", "file": "EMP/cvxqp2.gms",
                                  "options": ["dimension"], **FIELDS})
        self.assertEqual(extraction.load_problem_records(self.root), [record])

    def test_add_problem_with_a_bad_block_changes_nothing(self):
        incoming = self.root / "incoming"
        incoming.mkdir()
        source = incoming / "bad.gms"
        source.write_text("*! tags: fast\n" + MODEL)
        before = self.registry.read_bytes()
        with self.assertRaisesRegex(ValueError, "unknown tag"):
            extraction.add_problem("MCP", source, self.root)
        self.assertEqual(self.registry.read_bytes(), before)
        self.assertFalse((self.root / "MCP" / "bad.gms").exists())

    def test_update_problem_adds_changes_and_removes_fields(self):
        path = self.model("MCP", "m", MODEL)
        self.save([{"name": "m", "type": "MCP", "file": "MCP/m.gms", "options": ["dimension"], "note": "kept"}])
        path.write_text("*! title: Small MCP\n*! tags: scalable\n" + MODEL)
        code, output, error = self.cli("updateProblem", "--type", "MCP", "--select", "m")
        self.assertEqual((code, error), (0, ""))
        self.assertIn("Updated metadata for MCP/m: title: Small MCP; tags: scalable", output)
        record = extraction.load_problem_records(self.root)[0]
        self.assertEqual((record["title"], record["tags"], record["note"]), ("Small MCP", ["scalable"], "kept"))

        path.write_text("*! source: MCPLIB, m\n" + MODEL)
        self.assertEqual(self.cli("updateProblem", "--type", "MCP", "--select", "m")[0], 0)
        record = extraction.load_problem_records(self.root)[0]
        self.assertEqual(extraction.record_metadata(record), {"source": "MCPLIB, m"})

        path.write_text(MODEL)
        code, output, _ = self.cli("updateProblem", "--type", "MCP", "--select", "m")
        self.assertIn("Updated metadata for MCP/m: (none)", output)
        self.assertEqual(extraction.record_metadata(extraction.load_problem_records(self.root)[0]), {})

    def test_update_problem_with_a_bad_block_leaves_the_registry_unchanged(self):
        self.model("MCP", "m", "*! title: a\n*! title: b\n" + MODEL)
        self.save([{"name": "m", "type": "MCP", "file": "MCP/m.gms", "options": ["dimension"]}])
        before = self.registry.read_bytes()
        code, _, error = self.cli("updateProblem", "--type", "MCP", "--select", "m")
        self.assertEqual(code, 1)
        self.assertIn("given twice", error)
        self.assertEqual(self.registry.read_bytes(), before)


class ListTests(MetadataFixture):
    def setUp(self):
        super().setUp()
        records = []
        for category, name, block in (
            ("LCP", "lcp1", "*! tags: fixed-vars\n"),
            ("AVI", "avi1", "*! tags: poly.txt, multiple-solutions (run 2)\n"),
            ("AVI", "avi2", "*! math-type: LCP\n"),
            ("EMP", "hs035", "*! math-type: LCP\n*! tags: multiple-solutions (run 1)\n"),
            ("EMP", "noted", ""),
            ("MPSGE", "gemmge", "*! math-type: NCP\n*! tags: scale-indeterminate (run 3-5)\n"),
        ):
            path = self.model(category, name, block + "* model\n")
            records.append({"name": name, "type": category, "file": f"{category}/{name}.gms",
                            "options": [], **extraction.read_metadata(path, TYPES + ["NCP"])})
        self.registry.write_text(json.dumps({"types": TYPES + ["NCP"], "problems": records}))

    def names(self, *argv):
        code, output, error = self.cli("list", *argv)
        self.assertEqual((code, error), (0, ""))
        return output.split()

    def test_type_alone_lists_the_folder_as_before(self):
        self.assertEqual(self.names("--type", "AVI"), ["avi1", "avi2"])

    def test_math_type_finds_models_in_every_folder(self):
        self.assertEqual(self.names("--math-type", "LCP"), ["avi2", "hs035", "lcp1"])
        self.assertEqual(self.names("--math-type", "AVI"), ["avi1"])
        self.assertEqual(self.names("--math-type", "NCP"), ["gemmge"])
        self.assertEqual(self.names("--type", "EMP", "--math-type", "LCP"), ["hs035"])

    def test_tags_match_the_word_before_any_qualifier_and_combine(self):
        self.assertEqual(self.names("--tag", "multiple-solutions"), ["avi1", "hs035"])
        self.assertEqual(self.names("--tag", "multiple-solutions", "--tag", "poly.txt"), ["avi1"])
        self.assertEqual(self.names("--math-type", "LCP", "--tag", "multiple-solutions"), ["hs035"])
        self.assertEqual(self.names("--tag", "scale-indeterminate"), ["gemmge"])

    def test_no_filter_lists_every_model(self):
        self.assertEqual(self.names(), ["avi1", "avi2", "gemmge", "hs035", "lcp1", "noted"])

    def test_unknown_values_are_errors(self):
        for argv, message in ((["--math-type", "QVI"], "Unknown type 'QVI'"),
                              (["--type", "QVI"], "Unknown type 'QVI'"),
                              (["--tag", "fast"], "Unknown tag\\(s\\): fast")):
            with self.subTest(argv=argv):
                code, output, error = self.cli("list", *argv)
                self.assertEqual((code, output), (1, ""))
                self.assertRegex(error, message)

    def test_output_can_be_passed_to_extract_list(self):
        listing = self.root / "lcp.txt"
        listing.write_text("\n".join(self.names("--math-type", "LCP")) + "\n")
        code, output, error = self.cli("extractList", "--file", str(listing))
        self.assertEqual((code, error), (0, ""))
        self.assertIn("3 extracted", output)


class RepositoryTests(unittest.TestCase):
    """problems.json must agree with the blocks in the model files of this checkout."""

    def test_records_agree_with_model_files(self):
        data = extraction.load_registry(ROOT)
        stale = []
        for record in data["problems"]:
            source = ROOT / record["file"]
            if not source.is_file():
                continue  # Large generated models may be absent (git-ignored).
            if extraction.read_metadata(source, data["types"]) != extraction.record_metadata(record):
                stale.append(f"{record['type']}/{record['name']}")
        self.assertEqual(stale, [], "metadata in problems.json differs from the file; run "
                         "'python3 extractProblem.py updateProblem --type TYPE --select NAME' for each")

    def test_readme_documents_every_field_and_tag(self):
        readme = (ROOT / "README.md").read_text(encoding="utf-8")
        section = readme.split("### Model metadata", 1)[1].split("\n## ", 1)[0]
        for word in extraction.METADATA_FIELDS + extraction.METADATA_TAGS:
            with self.subTest(word=word):
                self.assertIn(f"`{word}`", section)


if __name__ == "__main__":
    unittest.main()
