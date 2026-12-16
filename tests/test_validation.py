"""Fault contracts for compiler evidence."""
import importlib.util
from pathlib import Path
import shutil
from types import SimpleNamespace
import unittest
from unittest.mock import patch
import uuid

ROOT = Path(__file__).resolve().parents[1]

def load(name, file):
    spec = importlib.util.spec_from_file_location(name, ROOT / "tools" / file)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module

validator = load("ne_validation", "validate.py")

class ValidationContracts(unittest.TestCase):
    def setUp(self):
        self.scratch = ROOT / "artifacts/t" / ("v-" + uuid.uuid4().hex[:12])
        self.scratch.mkdir(parents=True)

    def tearDown(self):
        if not self.scratch.resolve().is_relative_to((ROOT / "artifacts/t").resolve()):
            raise ValueError("Unsafe fixture cleanup")
        shutil.rmtree(self.scratch)

    def test_zero_exit_requires_nonempty_compiled_output(self):
        for mode in ("missing", "empty", "error", "nonzero", "valid"):
            with self.subTest(mode=mode):
                target = self.scratch / (mode + ".cnut")
                def compile(command, **kwargs):
                    if mode != "missing": target.write_bytes(b"compiled" if mode != "empty" else b"")
                    return SimpleNamespace(returncode=1 if mode == "nonzero" else 0,
                                           stdout="COMPILE ERROR" if mode == "error" else "", stderr="")
                with patch.object(validator.subprocess, "run", side_effect=compile):
                    if mode == "valid": validator.compile_source(Path("sq.exe"), Path("test.nut"), target)
                    else:
                        with self.assertRaises(RuntimeError): validator.compile_source(Path("sq.exe"), Path("test.nut"), target)

    def test_source_archive_never_queries_parent_git_and_fences_test_inputs(self):
        project = self.scratch / "source archive"
        test = project / "tests" / "regression.nut"
        report = project / "artifacts" / "report.json"
        for path in (test, report):
            path.parent.mkdir(parents=True)
            path.write_bytes(b"first")
        with patch.object(validator.subprocess, "run", side_effect=AssertionError("parent Git queried")):
            before, digest = validator.source_state(project)
            self.assertEqual(set(before), {"tests/regression.nut"})
            self.assertIsNone(validator.git_value(project, "rev-parse", "HEAD"))
            report.write_bytes(b"report changed")
            self.assertEqual(validator.source_state(project), (before, digest))
            test.write_bytes(b"source changed")
            self.assertNotEqual(validator.source_state(project)[1], digest)

    def test_old_compiler_output_cannot_rescue_missing_new_output(self):
        target = self.scratch / "old.cnut"; target.write_bytes(b"previous pass")
        with patch.object(validator.subprocess, "run", return_value=SimpleNamespace(returncode=0, stdout="", stderr="")):
            with self.assertRaises(RuntimeError): validator.compile_source(Path("sq.exe"), Path("test.nut"), target)
        self.assertFalse(target.exists())

if __name__ == "__main__": unittest.main()
