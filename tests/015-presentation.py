"""The reviewed scenes disclose costs, preserve mechanics and stay within their prose budgets."""
from pathlib import Path
import json
import hashlib
import unittest

ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / 'tests/fixtures/015-presentation-baseline.json'


def mechanics(value):
    if isinstance(value, dict):
        return {k: mechanics(v) for k, v in value.items() if k not in ('text', 'label')}
    if isinstance(value, list):
        return [mechanics(v) for v in value]
    return value


class Presentation(unittest.TestCase):
    def test_scenes_are_short_and_choices_disclose_prices(self):
        paths = sorted((ROOT / 'content/events').glob('013_*.json'))
        baseline = json.loads(BASE.read_text(encoding='utf-8'))
        self.assertEqual(len(paths), 12)
        self.assertEqual(set(baseline), {p.relative_to(ROOT).as_posix() for p in paths})
        for path in paths:
            current = json.loads(path.read_text(encoding='utf-8'))
            previous = baseline[path.relative_to(ROOT).as_posix()]
            normalized = json.dumps(mechanics(current), sort_keys=True, ensure_ascii=False, separators=(',', ':'))
            self.assertEqual(hashlib.sha256(normalized.encode()).hexdigest(), previous['mechanics_sha256'], path.name)
            self.assertLessEqual(len(current['text'].split()), previous['scene_words'], path.name)
            for choice in current['choices']:
                self.assertLessEqual(len(choice['label'].split()), 7, choice['id'])
                self.assertLessEqual(len(choice['text'].split()), previous['choice_words'][choice['id']], choice['id'])
                for effect in choice.get('effects', []):
                    if effect['type'] == 'Resource' and effect['amount'] < 0:
                        self.assertIn(str(-effect['amount']), choice['label'], choice['id'])


if __name__ == '__main__':
    unittest.main()
