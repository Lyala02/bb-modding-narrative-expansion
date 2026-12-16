"""Bounded Songs and Silver schema contracts; no native gameplay claim."""
from pathlib import Path
import copy,sys,unittest
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import compile_content as C

class Content081(unittest.TestCase):
    def setUp(self):
        self.rows=[(p,C.read_json(p)) for p in sorted((ROOT/'content/events').glob('90_*.json'))]
        self.refs=C.read_json(ROOT/'content/resources.json')
        self.resources={e['script']+'.cnut' for g in ('traits','backgrounds','items','origins') for e in self.refs[g].values()}
        self.resources.update(r['image'] for _,r in self.rows)
        self.source,self.base=self.rows[0]
    def compile(self,data):return C.event_code(ROOT,self.source,data,self.refs,self.resources)
    def reject(self,base,mutate):
        value=copy.deepcopy(base);mutate(value)
        with self.assertRaises(C.ContentError):self.compile(value)
    def test_inventory_and_generated_sources(self):
        self.assertEqual(len(self.rows),20)
        for p,row in self.rows:
            self.source=p
            self.assertEqual(self.compile(row),(ROOT/'mod/narrative_expansion_stage1/content/events'/p.with_suffix('.nut').name).read_text(encoding='utf-8'))
    def test_callback_allowlist(self):
        for key in ('when','on_enter','on_prompt','on_preflight','on_choice'):
            self.reject(self.base,lambda d:d.update({key:'not_registered'}))
    def test_background_actor_and_service(self):
        base=self.rows[2][1]
        self.reject(base,lambda d:d['actors'][0].update(background='missing'))
        self.reject(base,lambda d:d['actors'][0].update(minimum_service=0))
        self.reject(base,lambda d:d['actors'][0].update(filter='not_registered'))
    def test_long_recurrence_requires_long_cooldown(self):
        base=self.rows[-1][1]
        self.assertIn('100',self.compile(base))
        self.reject(base,lambda d:d['schedule'].update(cooldown_days=99))
        self.reject(base,lambda d:d['schedule'].update(maximum_occurrences=100))
    def test_variants_and_optional_effect_types(self):
        base=self.rows[2][1]
        self.reject(base,lambda d:d.update(variants=['one']))
        self.reject(base,lambda d:d['setting'].update(performer='yes'))
        self.reject(base,lambda d:d['choices'][0].update(effects=[{'type':'Mood','actor':'cantor','amount':0.1,'reason':'A tune','optional':'yes'}]))
    def test_specialist_and_song_effect_bounds(self):
        self.reject(self.base,lambda d:d['choices'][0].update(effects=[{'type':'Specialist','actor':'cantor','profession':'wizard'}]))
        self.reject(self.rows[6][1],lambda d:d['choices'][0].update(effects=[{'type':'SongResolve','actor':'subject','amount':2}]))

if __name__=='__main__':unittest.main()
