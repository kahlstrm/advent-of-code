import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class WorkflowTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.repo = Path(temp.name) / "repo"
        shutil.copytree(
            ROOT,
            self.repo,
            symlinks=True,
            ignore=shutil.ignore_patterns(".git", ".env", "00", "target", "__pycache__"),
        )

    def just(self, *args, success=True):
        env = {k: v for k, v in os.environ.items() if k != "AOC_SESSION"}
        result = subprocess.run(
            ["just", *args],
            cwd=self.repo,
            env=env,
            text=True,
            capture_output=True,
        )
        self.assertEqual(result.returncode == 0, success, result.stderr)
        return result

    def test_runtime_inputs_and_overrides(self):
        # Missing input fails cleanly rather than falling back to embedded data.
        inp = self.repo / "23/inputs/day01.txt"
        inp.unlink(missing_ok=True)
        missing = self.just("run", "23", "1", success=False)
        self.assertIn("Missing puzzle input", missing.stderr)

        # Default input file works.
        inp.parent.mkdir(parents=True, exist_ok=True)
        inp.write_text("sevenine\n")
        self.assertEqual(self.just("run", "23", "1").stdout.splitlines()[-1], "79")

        # --example reads inputs/day01.example.txt.
        example = self.repo / "23/inputs/day01.example.txt"
        example.write_text("two1nine\n")
        self.assertEqual(
            self.just("run", "23", "1", "--example").stdout.splitlines()[-1], "29"
        )

        # Relative custom input path from repo root resolves cleanly.
        custom = self.repo / "custom.txt"
        custom.write_text("eightwothree\n")
        self.assertEqual(
            self.just("run", "23", "1", "custom.txt").stdout.splitlines()[-1], "83"
        )

        # Relative path is resolved from where `just` was invoked.
        sub = subprocess.run(
            ["just", "run", "23", "1", "../custom.txt"],
            cwd=self.repo / "shared",
            text=True,
            capture_output=True,
        )
        self.assertEqual(sub.returncode, 0, sub.stderr)
        self.assertEqual(sub.stdout.splitlines()[-1], "83")

        # Missing day fails cleanly.
        self.just("run", "23", "12", success=False)

    def test_scaffold_preserves_edits_and_runs(self):
        for year, source in [
            ("22", "12.py"),
            ("23", "day12.py"),
            ("24", "src/bin/day12.rs"),
        ]:
            with self.subTest(year=year):
                self.just("new", year, "12")
                src = self.repo / year / source
                edited = src.read_text() + "\n"
                src.write_text(edited)
                inp = self.repo / year / "inputs/day12.txt"
                inp.write_text("sample\n")
                ex = self.repo / year / "inputs/day12.example.txt"
                ex.write_text("example\n")

                # Re-running `just new` preserves existing source and input.
                self.just("new", year, "12")
                self.assertEqual(src.read_text(), edited)
                self.assertEqual(inp.read_text(), "sample\n")

                # Both default input and --example work at runtime.
                self.assertEqual(self.just("run", year, "12").stdout, "sample\n")
                self.assertEqual(
                    self.just("run", year, "12", "--example").stdout, "example\n"
                )

    def test_committed_examples_run(self):
        # Example inputs live in tracked files, not embedded in solutions.
        self.assertEqual(
            self.just("run", "23", "1", "--example").stdout.splitlines()[-1], "281"
        )
        self.assertEqual(
            self.just("run", "24", "1", "--example").stdout.splitlines()[-1], "31"
        )

    def test_legacy_2022_supports_example(self):
        (self.repo / "22/inputs/day01.example.txt").write_text("1\n2\n\n3")
        self.assertEqual(self.just("run", "22", "1", "--example").stdout, "6\n")

    def test_init_new_year(self):
        # Unknown languages fail fast without creating a half-configured year.
        unknown = self.just("init", "26", "go", success=False)
        self.assertIn("Unsupported language", unknown.stderr)
        self.assertFalse((self.repo / "26").exists())

        # Built-in python and rust shortcuts work end-to-end.
        self.just("init", "27", "python")
        self.just("init", "27", "python", success=False)
        self.just("new", "27", "1")
        (self.repo / "27/inputs/day01.txt").write_text("hi\n")
        self.assertEqual(self.just("run", "27", "1").stdout, "hi\n")

        self.just("init", "28", "rust")
        # A freshly initialized year must not break the year's test suite.
        self.just("test", "28")
        self.just("new", "28", "1")
        (self.repo / "28/inputs/day01.txt").write_text("hi\n")
        self.assertEqual(self.just("run", "28", "1").stdout, "hi\n")

    def test_check_lang_clears_and_verifies(self):
        stale = self.repo / "00/stale.txt"
        stale.parent.mkdir()
        stale.write_text("old\n")
        result = self.just("check-lang", "python")
        self.assertIn("OK: python passed", result.stdout)
        self.assertFalse(stale.exists())
        self.assertTrue((self.repo / "00/day1.py").is_file())
