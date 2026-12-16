"""Fixed encounter text contract and rumor inventory; no gameplay claim."""
from pathlib import Path
import copy,importlib.util,sys,unittest
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import compile_content as C
import encounter_text as E

class Content080(unittest.TestCase):
    def setUp(self):
        self.data=C.read_json(ROOT/'content/encounters/third_witness.json')
        self.resources=set(self.data['art'].values())
    def compile(self,data):
        return E.compile_catalog(ROOT,self.resources,C.literal,C.fail,C.fields,C.text,lambda p:data)
    def test_catalogue(self):
        code=self.compile(self.data)
        self.assertEqual(code,(ROOT/E.TARGET).read_text(encoding='utf-8'))
        self.assertEqual(len(self.data['screens']),11)
        for screen in self.data['screens'].values():
            self.assertNotIn('*Native',screen['text'])
            self.assertNotIn('If the real location exists',screen['text'])
    def test_no_executable_schema(self):
        for field,value in [('callback','scripts/arbitrary'),('combat',{}),('effects',[])]:
            data=copy.deepcopy(self.data);data[field]=value
            with self.assertRaises(C.ContentError):self.compile(data)
    def test_fixed_native_buttons(self):
        for mutate in [lambda d:d['screens']['Confirm']['options'][0].update(id='Execute'),lambda d:d['screens'].pop('Defeat'),lambda d:d['screens']['Blocked'].update(script='anything')]:
            data=copy.deepcopy(self.data);mutate(data)
            with self.assertRaises(C.ContentError):self.compile(data)
    def test_art_contract(self):
        data=copy.deepcopy(self.data);data['art']['battle']='gfx/ui/events/ne_missing.png'
        with self.assertRaises(C.ContentError):self.compile(data)
        self.resources.remove(self.data['art']['victory'])
        with self.assertRaises(C.ContentError):self.compile(self.data)
    def test_rumors(self):
        paths=sorted((ROOT/'content/events').glob('8*.json'));self.assertEqual(len(paths),6)
        for path in paths:
            row=C.expand_template(ROOT,C.read_json(path),path)
            self.assertEqual(row['actors'],[]);self.assertEqual(row['weight'],1)
            self.assertEqual(row['setting']['minimum_roster'],3)
            self.assertEqual(row['schedule']['maximum_occurrences'],1)
            self.assertEqual(row['schedule']['cooldown_days'],365)
            self.assertGreaterEqual(len(row['text'].split()),90)
            self.assertTrue(any(not c.get('requires') for c in row['choices']))
            for choice in row['choices']:
                self.assertFalse(choice.get('dcd'))
                self.assertTrue(all(e['type']=='Resource' for e in choice.get('effects',[])))

if __name__=='__main__':unittest.main()
