"""NE 0.13 finite personal chains and native background/property seams.

Private reference paths must contain extracted licensed game scripts. These
checks do not certify an engine session, final artwork or natural scheduling.
"""
from pathlib import Path
import hashlib
import importlib.util
import json
import os
import shutil
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
PRIVATE = ROOT / "artifacts/personal-013"
SQ = os.environ.get("NE_SQ") or shutil.which("sq.exe")
REFERENCE = Path(os.environ.get("NE_PERSONAL_REFERENCE", ROOT / "artifacts/reference/vanilla"))
DCD = Path(os.environ.get("NE_DCD_PROJECT", ROOT.parent / "dcd-0.11.1-completion-2026-10-25"))


class PersonalLives(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not SQ:
            raise unittest.SkipTest("NE_SQ is required")
        if not (REFERENCE / "scripts/skills/backgrounds/miner_background.nut").is_file():
            raise unittest.SkipTest("Exact private native references required")
        PRIVATE.mkdir(parents=True, exist_ok=True)
        spec = importlib.util.spec_from_file_location("personal_content_compiler", ROOT / "tools/compile_content.py")
        cls.compiler = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cls.compiler)
        # The routing test isolates authoring from pixel acceptance. Native
        # scripts are real private references; images are declared resource IDs.
        resources = {p.relative_to(ROOT / "mod").as_posix() for p in (ROOT / "mod").rglob("*.nut")}
        refs = cls.compiler.read_json(ROOT / "content/resources.json")
        for category in ("backgrounds", "traits", "items", "origins"):
            resources.update(row["script"] + ".cnut" for row in refs[category].values())
        resources.update(json.loads(p.read_text(encoding="utf-8")).get("image", "") for p in (ROOT / "content/events").glob("*.json"))
        resources.update(json.loads(p.read_text(encoding="utf-8"))["image"] for p in (ROOT / "content/vignettes").glob("*.json"))
        refs = cls.compiler.catalog(ROOT, resources)
        cls.sources = sorted((ROOT / "content/events").glob("013_0[1-9]_*.json"))
        if len(cls.sources) != 9:
            raise AssertionError("Expected the nine frozen personal JSON scenes")
        cls.hashes = {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest() for p in cls.sources}
        cls.definitions = []
        for source in cls.sources:
            data = cls.compiler.read_json(source)
            output = PRIVATE / (source.stem + ".nut")
            output.write_text(cls.compiler.event_code(ROOT, source, data, refs, resources), encoding="utf-8")
            cls.definitions.append(output)
        sys.path.insert(0, str(ROOT / "tools"))
        director_spec = importlib.util.spec_from_file_location("personal_director_compiler", ROOT / "tools/story_director_content.py")
        director = importlib.util.module_from_spec(director_spec)
        director_spec.loader.exec_module(director)
        import artifact_content
        resources |= artifact_content.NATIVE_RESOURCES
        resources |= {"gfx/ui/events/ne_artifact_" + key + ".png" for key in artifact_content.KEYS}
        cls.director = PRIVATE / "director.nut"
        code, cls.director_report = director.compile_catalog(ROOT, vars(cls.compiler), resources)
        cls.director.write_text(code, encoding="utf-8")

    def run_sq(self, name, harness, *args):
        result = subprocess.run([SQ, str(ROOT / "tests" / harness), ROOT.as_posix(), REFERENCE.as_posix(), *map(str, args)],
                                capture_output=True, text=True, cwd=ROOT, timeout=60)
        output = result.stdout + result.stderr
        (PRIVATE / (name + ".txt")).write_text(output, encoding="utf-8")
        self.assertEqual(result.returncode, 0, output)
        self.assertNotIn("AN ERROR", output)
        self.assertIn("PASS", output)
        for source in self.sources:
            self.assertEqual(self.hashes[str(source.relative_to(ROOT))], hashlib.sha256(source.read_bytes()).hexdigest())
        return output

    def test_native_mechanics(self):
        self.run_sq("native-mechanics", "013-background-mechanics.nut")

    def test_native_dodge_publication(self):
        self.run_sq("native-dodge", "013-background-dodge.nut", DCD.as_posix())

    def test_native_origin_filters(self):
        self.run_sq("native-origins", "060-native-origin-harness.nut")

    def test_production_personal_routes_and_faults(self):
        output = self.run_sq("routing", "013-personal-routing.nut", DCD.as_posix(), *(p.as_posix() for p in self.definitions), self.director.as_posix())
        self.assertIn("54 complete routes", output)

    def test_director_contract(self):
        rows = self.compiler.read_json(ROOT / "content/story_director.json")["stories"]
        selected = [row for row in rows if row["id"].startswith("event.ne_013_")]
        self.assertEqual(len(selected), 12)
        self.assertEqual(sum(row["bucket"] == "continuation" for row in selected), 8)
        self.assertEqual(sum(row["bucket"] == "character" and row["rarity"] == "rare" for row in selected), 3)
        self.assertEqual(sum(row["bucket"] == "adventure" for row in selected), 1)
        for row in selected:
            self.assertNotIn("expires_after_days", row)
            if row["bucket"] == "continuation":
                self.assertEqual((row["earliest_after_days"], row["preferred_after_days"], row["urgency_step_days"]), (0, 14, 7))

    def test_owned_runtime_syntax(self):
        files = [ROOT / "mod/narrative_expansion_stage1/integration/personal_lives.nut",
                 ROOT / "mod/narrative_expansion_stage1/integration/scene_records.nut",
                 ROOT / "mod/narrative_expansion_stage1/custom/event_hooks.nut"]
        files += sorted((ROOT / "mod/scripts/skills/backgrounds").glob("ne_*_background.nut"))
        for index, path in enumerate(files):
            result = subprocess.run([SQ, "-c", "-o", str(PRIVATE / f"syntax-{index}.cnut"), str(path)], capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, str(path) + result.stdout + result.stderr)
            self.assertNotIn("error", (result.stdout + result.stderr).lower())


if __name__ == "__main__":
    unittest.main()
