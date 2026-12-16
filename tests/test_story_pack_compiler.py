"""Companion authoring refuses unsafe or ambiguous data before generation."""
from copy import deepcopy
import json
from pathlib import Path
import shutil
import subprocess
import sys
import unittest
import uuid
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from compile_story_pack import compile_pack
from compile_content import ContentError


class StoryPackCompiler(unittest.TestCase):
    def setUp(self):
        self.data = json.loads((ROOT / "modder/story-pack/pack.json").read_bytes())

    def standalone_root(self):
        scratch = ROOT / "artifacts/t" / f"story-pack-{uuid.uuid4().hex[:12]}"
        root = scratch / "Standalone pack"
        root.mkdir(parents=True)
        self.addCleanup(shutil.rmtree, scratch)
        self.write_manifest(root)
        return root

    def write_manifest(self, root):
        (root / "pack.json").write_text(json.dumps(self.data), encoding="utf-8")

    def cli(self, root, *args):
        return subprocess.run([sys.executable, "-B", ROOT / "tools/compile_story_pack.py",
                               "--pack-root", root, *args], capture_output=True, check=False,
                              encoding="utf-8")

    def test_sample_is_deterministic_and_matches_separate_preload(self):
        path, code = compile_pack(self.data)
        self.assertEqual((ROOT / "modder/story-pack" / path).read_bytes(), code.encode("utf-8"))
        self.assertEqual((path, code), compile_pack(deepcopy(self.data)))
        self.assertIn("registerVignettes(owner, pack)", code)

    def test_changing_choice_changes_revision(self):
        _, old = compile_pack(self.data)
        self.data["stories"][0]["choices"][0]["effect"] = "gain_tools_small"
        _, new = compile_pack(self.data)
        old_revision = old.partition('["revision"]="')[2][:64]
        new_revision = new.partition('["revision"]="')[2][:64]
        self.assertEqual(len(old_revision), 64)
        self.assertNotEqual(old_revision, new_revision)

    def test_draft_and_foreign_format_refused(self):
        for key, value in [("schema", True), ("owner", "mod_wrong.path"), ("owner", "mod_1starts_wrong"), ("schema", 2)]:
            data = {**self.data, key: value}
            with self.subTest(key=key, value=value), self.assertRaises(ContentError):
                compile_pack(data)
        self.data["review"]["status"] = "draft"
        with self.assertRaises(ContentError):
            compile_pack(self.data)

    def test_duplicate_story_and_effects_refused(self):
        scene = self.data["stories"][0]
        self.data["stories"].append(deepcopy(scene))
        with self.assertRaisesRegex(ContentError, "duplicate story ID"):
            compile_pack(self.data)
        self.data["stories"][1]["id"] = "other"
        with self.assertRaisesRegex(ContentError, "duplicate complete prose"):
            compile_pack(self.data)
        self.data["stories"].pop()
        scene["choices"][0]["effect"] = "arbitrary_callback"
        with self.assertRaises(ContentError):
            compile_pack(self.data)

    def test_unsafe_text_and_missing_free_exit_refused(self):
        scene = self.data["stories"][0]
        for body in ("[img]foreign.png[/img]", "Hello %randombrother%", "Hello {guest}", "{brother}" * 5):
            with self.subTest(body=body), self.assertRaises(ContentError):
                compile_pack({**self.data, "stories": [{**scene, "body": body}]})
        scene["choices"].pop()
        with self.assertRaisesRegex(ContentError, "no effect"):
            compile_pack(self.data)

    def test_owner_rename_refuses_stale_preload_before_any_changes(self):
        root = self.standalone_root()
        original, _ = compile_pack(self.data)
        self.assertEqual(self.cli(root).returncode, 0)
        original_file = root / original
        original_bytes = original_file.read_bytes()
        self.data["owner"] = "mod_another_road"
        self.write_manifest(root)
        renamed, _ = compile_pack(self.data)
        archive = root / "rename.zip"
        for args in ((), ("--check", "--archive", archive)):
            with self.subTest(args=args):
                result = self.cli(root, *args)
                self.assertEqual(result.returncode, 1)
                self.assertIn(f"{original.as_posix()}", result.stderr)
                self.assertIn("stale generated preload for another owner", result.stderr)
                self.assertEqual(original_file.read_bytes(), original_bytes)
                self.assertFalse((root / renamed).exists())
                self.assertFalse(archive.exists())

    def test_fresh_archive_contains_only_chosen_owner_and_cannot_overwrite(self):
        self.data["owner"] = "mod_another_road"
        root = self.standalone_root()
        path, code = compile_pack(self.data)
        archive = root / "install.zip"
        missing = self.cli(root, "--check", "--archive", archive)
        self.assertNotEqual(missing.returncode, 0)
        self.assertIn("run compile_story_pack.py", missing.stderr)
        self.assertFalse(archive.exists())
        self.assertEqual(self.cli(root).returncode, 0)
        manual = (root / path).with_name("mod_manually_maintained.nut")
        manual.write_text("// This manual preload should stay put.", encoding="utf-8")
        result = self.cli(root, "--check", "--archive", archive)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(manual.read_text(encoding="utf-8"), "// This manual preload should stay put.")
        with ZipFile(archive) as packaged:
            member = "scripts/!mods_preload/mod_another_road.nut"
            self.assertEqual(packaged.namelist(), [member])
            self.assertEqual(packaged.read(member), code.encode("utf-8"))
            self.assertIn(b'::Hooks.register("mod_another_road"', packaged.read(member))
            self.assertIsNone(packaged.testzip())
        original_zip = archive.read_bytes()
        self.assertNotEqual(self.cli(root, "--check", "--archive", archive).returncode, 0)
        self.assertEqual(archive.read_bytes(), original_zip)


if __name__ == "__main__":
    unittest.main()
