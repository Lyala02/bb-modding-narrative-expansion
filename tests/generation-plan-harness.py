"""Generated-file refusal must leave the complete output set untouched."""
from pathlib import Path
import json
import sys
import uuid
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import compile_content as compiler
import artifact_content
import encounter_text
import old_craft_content
import story_director_content
from generated_output import OutputPlan

MODULES = (encounter_text, old_craft_content, story_director_content, artifact_content)


class GenerationPlanTests(unittest.TestCase):
    def setUp(self):
        scratch = ROOT / 'artifacts'
        scratch.mkdir(exist_ok=True)
        # Retain failures, and avoid Windows TemporaryDirectory ACL changes.
        self.project = (scratch / ('gp-' + uuid.uuid4().hex[:8])).resolve()
        self.project.mkdir()

    def snapshot(self):
        return {p.relative_to(self.project).as_posix(): p.read_bytes()
                for p in self.project.rglob('*') if p.is_file()}

    def seeded(self, foreign=None):
        event = self.project / compiler.TARGET / '01_test.nut'
        event.parent.mkdir(parents=True, exist_ok=True)
        event.write_bytes((compiler.HEADER + '// old\n').encode())
        stale = event.with_name('02_stale.nut')
        stale.write_bytes((compiler.HEADER + '// obsolete\n').encode())
        plan = OutputPlan(self.project, compiler.fail)
        plan.add_events(compiler.TARGET, {'01_test.nut': compiler.HEADER + '// new\n'}, compiler.HEADER)
        for module in MODULES:
            path = self.project / module.TARGET
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(b'// foreign\n' if module is foreign else (module.HEADER + '// old\n').encode())
            plan.add_file(module.TARGET, module.HEADER + '// new\n', module.HEADER)
        return plan

    def test_every_catalogue_refusal_preserves_earlier_outputs_and_stale_events(self):
        for module in MODULES:
            for check in (False, True):
                with self.subTest(module=module.__name__, check=check):
                    plan = self.seeded(module)
                    before = self.snapshot()
                    with self.assertRaisesRegex(compiler.ContentError, 'unmanaged'):
                        plan.synchronize(check)
                    self.assertEqual(self.snapshot(), before)

    def test_unmanaged_stale_event_blocks_all_replacements(self):
        plan = self.seeded()
        (self.project / compiler.TARGET / '03_manual.nut').write_bytes(b'// keep me\n')
        before = self.snapshot()
        with self.assertRaisesRegex(compiler.ContentError, 'unmanaged'):
            plan.synchronize()
        self.assertEqual(self.snapshot(), before)

    def test_check_is_read_only_for_changed_missing_and_stale_outputs(self):
        plan = self.seeded()
        (self.project / artifact_content.TARGET).unlink()
        before = self.snapshot()
        with self.assertRaisesRegex(compiler.ContentError, 'stale'):
            plan.synchronize(True)
        self.assertEqual(self.snapshot(), before)

    def test_existing_equivalent_windows_newlines_keep_standalone_behavior(self):
        plan = self.seeded()
        plan.synchronize()
        for path in self.project.rglob('*.nut'):
            path.write_bytes(path.read_bytes().replace(b'\n', b'\r\n'))
        before = self.snapshot()
        plan.synchronize(True)
        plan.synchronize()
        self.assertEqual(self.snapshot(), before)

    def test_late_temporary_collision_is_refused_before_replacements(self):
        plan = self.seeded()
        path = self.project / artifact_content.TARGET
        path.with_suffix('.nut.tmp').write_bytes(b'// interrupted output\n')
        before = self.snapshot()
        with self.assertRaisesRegex(compiler.ContentError, 'temporary'):
            plan.synchronize()
        self.assertEqual(self.snapshot(), before)

    def test_late_non_directory_parent_is_refused_before_replacements(self):
        plan = self.seeded()
        blocked = self.project / 'mod/narrative_expansion_stage1/content/blocked'
        blocked.write_bytes(b'// existing manual file\n')
        plan.add_file(blocked.relative_to(self.project) / 'later.nut', compiler.HEADER, compiler.HEADER)
        before = self.snapshot()
        with self.assertRaisesRegex(compiler.ContentError, 'not a directory'):
            plan.synchronize()
        self.assertEqual(self.snapshot(), before)

    def test_success_replaces_all_managed_outputs_and_removes_only_managed_stale_events(self):
        plan = self.seeded()
        manual = self.project / compiler.TARGET / 'notes.txt'
        manual.write_bytes(b'keep')
        plan.synchronize()
        plan.synchronize(True)
        self.assertFalse((self.project / compiler.TARGET / '02_stale.nut').exists())
        self.assertEqual(manual.read_bytes(), b'keep')
        self.assertFalse(list(self.project.rglob('*.tmp')))
        for module in MODULES:
            self.assertEqual((self.project / module.TARGET).read_bytes(), (module.HEADER + '// new\n').encode())

    def test_output_path_escape_and_duplicates_are_refused(self):
        plan = OutputPlan(self.project, compiler.fail)
        for name in ('../outside.nut', str(self.project / 'absolute.nut')):
            with self.assertRaises(compiler.ContentError):
                plan.add_file(name, compiler.HEADER, compiler.HEADER)
        plan.add_file('once.nut', compiler.HEADER, compiler.HEADER)
        with self.assertRaises(compiler.ContentError):
            plan.add_file('once.nut', compiler.HEADER, compiler.HEADER)
        with self.assertRaises(compiler.ContentError):
            plan.add_events(compiler.TARGET, {'../escape.nut': compiler.HEADER}, compiler.HEADER)

    def test_standalone_catalogue_helpers_preserve_unmanaged_files(self):
        for module in MODULES:
            path = self.project / module.TARGET
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(b'// manual\n')
            with self.assertRaises(compiler.ContentError):
                module.synchronize(self.project, module.HEADER + '// new\n', False, compiler.fail)
            self.assertEqual(path.read_bytes(), b'// manual\n')

    def test_input_snapshot_is_per_invocation_and_normalization_cannot_mutate_it(self):
        source = self.project / 'input.json'
        source.write_text(json.dumps({'actors': [{'id': 'original'}]}), encoding='utf-8')
        with patch.object(compiler, 'resource_index', return_value=set()):
            first = compiler.CompilationInputs(self.project, self.project)
            first.read(source)['actors'][0]['id'] = 'changed by consumer'
            source.write_text(json.dumps({'actors': [{'id': 'new invocation'}]}), encoding='utf-8')
            self.assertEqual(first.read(source)['actors'][0]['id'], 'original')
            second = compiler.CompilationInputs(self.project, self.project)
            self.assertEqual(second.read(source)['actors'][0]['id'], 'new invocation')

    def test_main_preflights_last_catalogue_before_any_write(self):
        self.seeded(artifact_content)
        before = self.snapshot()
        with patch('sys.argv', ['compile_content.py', '--project', str(self.project), '--game-data', str(self.project)]), \
             patch.object(compiler, 'resource_index', return_value=set()), \
             patch.object(compiler, 'compile_project', return_value={'01_test.nut': compiler.HEADER + '// new\n'}), \
             patch.object(encounter_text, 'compile_catalog', return_value=encounter_text.HEADER + '// new\n'), \
             patch.object(old_craft_content, 'compile_catalog', return_value=old_craft_content.HEADER + '// new\n'), \
             patch.object(story_director_content, 'compile_catalog', return_value=(story_director_content.HEADER + '// new\n', {'stories': 0, 'vignettes': 0})), \
             patch.object(artifact_content, 'compile_catalog', return_value=(artifact_content.HEADER + '// new\n', [], {'artifacts': 0, 'stories': 0})):
            self.assertEqual(compiler.main(), 1)
        self.assertEqual(self.snapshot(), before)


if __name__ == '__main__':
    unittest.main(verbosity=2)
