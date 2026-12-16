"""Fault tests against the actual Old Craft compiler, not a second schema."""
from pathlib import Path
import copy,importlib.util,json,sys,unittest
ROOT=Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'))
import compile_content as c,old_craft_content as old

class Content(unittest.TestCase):
    def setUp(self):
        self.data=json.loads((ROOT/'content/encounters/old_craft.json').read_text())
        self.mapping=json.loads((ROOT/'content/old_craft_mutations.json').read_text())
        self.resources={row[key]+'.cnut' for row in self.mapping['mutations'] for key in ('item','script')}
    def compile(self):
        def read(path):return self.mapping if path.name=='old_craft_mutations.json' else self.data
        return old.compile_catalog(ROOT,self.resources,c.literal,c.fail,c.fields,c.text,read)
    def test_real_catalogue(self):
        out=self.compile();self.assertEqual(out,(ROOT/old.TARGET).read_text());self.assertEqual(len(self.data['beats']),16)
    def test_missing_exit(self):
        self.data['screens']['Apex']['options']=[{'id':'RestoreApex','label':'Restore'}]
        with self.assertRaises(c.ContentError):self.compile()
    def test_unknown_callable(self):
        self.data['screens']['Toll']['options'][0]['id']='arbitraryFunction'
        with self.assertRaises(c.ContentError):self.compile()
    def test_duplicate_mutation(self):
        self.mapping['mutations'][1]=copy.deepcopy(self.mapping['mutations'][0])
        with self.assertRaises(c.ContentError):self.compile()
    def test_missing_native_effect(self):
        self.resources.remove(self.mapping['mutations'][0]['script']+'.cnut')
        with self.assertRaises(c.ContentError):self.compile()
    def test_no_dynamic_fields(self):
        self.data['screens']['Toll']['expression']='World.Flags.erase()'
        with self.assertRaises(c.ContentError):self.compile()
    def test_unknown_beat(self):
        self.data['beats']['OC16']='NeverAuthored'
        with self.assertRaises(c.ContentError):self.compile()

if __name__=='__main__':unittest.main()
