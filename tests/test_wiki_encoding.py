"""Valid multilingual UTF8 survives; codepage damage and escaped damage refuse."""
from pathlib import Path
import importlib.util
import json
import unittest

spec = importlib.util.spec_from_file_location('ne_wiki_check', Path(__file__).resolve().parents[1] / 'tools/wiki_check.py')
wiki = importlib.util.module_from_spec(spec)
spec.loader.exec_module(wiki)


class EncodingTests(unittest.TestCase):
    def test_valid_names_and_punctuation(self):
        wiki.clean_text('Jürgen, François and Alrik — 110–130. Rumor → trial. “Keep it.”', 'valid')

    def test_real_single_and_double_codepage_damage(self):
        for value in ['\u00e2\u20ac\u201c', '\u00e2\u20ac\u201d', '\u00c3\u00a2\u00e2\u20ac\u00a0\u00e2\u20ac\u2122', '\u00c3\u00bc', '\ufffd', '\ud800']:
            with self.subTest(value=repr(value)), self.assertRaisesRegex(ValueError, 'Damaged text encoding in fixture'):
                wiki.clean_text(value, 'fixture')

    def test_ascii_json_escape_does_not_hide_damage(self):
        encoded = json.dumps({'acquisition': '\u00e2\u20ac\u201c'}, ensure_ascii=True)
        with self.assertRaises(ValueError):
            wiki.clean_text(json.loads(encoded)['acquisition'], 'escaped JSON')


if __name__ == '__main__':
    unittest.main()
