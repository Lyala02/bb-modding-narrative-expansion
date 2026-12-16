"""Schema-2 faults and complete authored-choice inventory; no native gameplay claim."""
from pathlib import Path
import copy,importlib.util,json,unittest
ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('compiler',ROOT/'tools/compile_content.py');C=importlib.util.module_from_spec(spec);spec.loader.exec_module(C)

class Scenes(unittest.TestCase):
    def setUp(self):
        self.source=ROOT/'content/events/60_swim.json';self.base=C.expand_template(ROOT,C.read_json(self.source),self.source)
        resources=C.read_json(ROOT/'content/resources.json')
        # This is the compiler's resource fixture, not art/resource acceptance.
        self.resources={entry['script']+'.cnut' for group in ('traits','backgrounds','items','origins') for entry in resources[group].values()}
        self.refs=resources
        self.rows=[(p,C.expand_template(ROOT,C.read_json(p),p)) for p in sorted((ROOT/'content/events').glob('*.json')) if C.read_json(p).get('schema_version')==2 and p.name[0] in '67']
        for p,row in self.rows:
            self.resources.add(row['image']);self.resources.update(c['image'] for c in row['choices'] if 'image' in c)
    def compile(self,value):return C.event_code(ROOT,self.source,value,self.refs,self.resources)
    def reject(self,change):
        value=copy.deepcopy(self.base);change(value)
        with self.assertRaises((C.ContentError,ValueError)):self.compile(value)
    def test_catalogue(self):
        self.assertEqual(len(self.rows),20)
        self.assertEqual(sum(r['schedule']['family']=='company' for p,r in self.rows),10)
        self.assertEqual(sum(r['schedule']['family']=='adventuring' for p,r in self.rows),10)
        for path,row in self.rows:
            with self.subTest(path=path.name):
                generated=C.event_code(ROOT,path,row,self.refs,self.resources)
                self.assertIn('schema_version=2',generated)
                self.assertGreaterEqual(len(row['text'].split()),100)
                for choice in row['choices']:
                    if not choice.get('next'):self.assertGreaterEqual(len(choice['text'].split()),4)
    def test_unknown_fields(self):
        self.reject(lambda d:d.update(unknown=True))
        self.reject(lambda d:d['schedule'].update(unknown=True))
        self.reject(lambda d:d['setting'].update(unknown=True))
        self.reject(lambda d:d['actors'][0].update(unknown=True))
        self.reject(lambda d:d['choices'][0].update(unknown=True))
    def test_scene_template_defaults(self):
        raw=C.read_json(self.source);self.assertEqual(raw['template'],'road_company')
        self.assertNotIn('family',raw['schedule'])
        expanded=C.expand_template(ROOT,raw,self.source)
        self.assertEqual(expanded['schedule']['family'],'company')
        self.assertEqual(expanded['setting']['time'],'day')
    def test_schedule_bounds(self):
        for key,value in [('maximum_occurrences',4),('maximum_occurrences',True),('cooldown_days',0),('minimum_day',0),('family','freeform')]:
            self.reject(lambda d,k=key,v=value:d['schedule'].__setitem__(k,v))
    def test_actor_guards(self):
        self.reject(lambda d:d['actors'][0].update(profile='arbitrary'))
        self.reject(lambda d:d['actors'][0].update(profile='learner',perk='missing'))
        self.reject(lambda d:d['actors'][0].update(profile='learner',perk=[]))
        self.reject(lambda d:d['actors'][0].update(optional='yes'))
        self.reject(lambda d:d['actors'][0].update(without_trait='missing'))
    def test_choice_graph(self):
        self.reject(lambda d:d['choices'][0].update(id='A'))
        self.reject(lambda d:d['choices'][1].update(id=d['choices'][0]['id']))
        self.reject(lambda d:d['choices'][-1].update(**{'from':'Missing'}))
        self.reject(lambda d:d['choices'][0].update(**{'from':'Race'}))
        self.reject(lambda d:d['choices'][0].update(effects=[{'type':'Resource','resource':'crowns','amount':-30}]))
    def test_native_and_dcd_bounds(self):
        self.reject(lambda d:d.update(title='x'*81))
        self.reject(lambda d:d['choices'][1]['dcd'][0].update(memory='x'*257))
        self.reject(lambda d:d['choices'][1]['dcd'][0].update(reward='missing'))
        self.reject(lambda d:d['choices'][1]['dcd'][0].update(distinction='missing'))
        self.reject(lambda d:d['choices'][1]['dcd'][0].update(actor='missing'))
        self.reject(lambda d:d['choices'][1]['effects'][0].update(amount=-1001))
        self.reject(lambda d:d['choices'][1]['effects'][1].update(amount=.6))
        self.reject(lambda d:d['choices'][1]['effects'][1].update(reason='x'*161))
    def test_checks_and_terrain(self):
        self.reject(lambda d:d['contest'].update(weights={'Stamina':99}))
        self.reject(lambda d:d['contest'].update(actors=['first','first']))
        self.reject(lambda d:d['setting'].update(terrain='ocean_cliff'))
        self.reject(lambda d:d['setting'].update(time='arbitrary'))
        self.reject(lambda d:d['setting'].update(resources=[]))
    def test_repeatable_scenes_cannot_farm_stats(self):
        self.reject(lambda d:d['choices'][1].update(effects=[{'type':'Stat','actor':'first','stat':'Bravery','amount':2}]))
    def test_new_reward_is_data_driven(self):
        source=(ROOT/'tools/content_v2.py').read_text(encoding='utf-8')
        self.assertNotIn("('red_anatomy','close_measure'",source)
        self.assertIn("project/'content/rewards.json'",source)
    def test_milestones_are_single_tier_and_titled(self):
        rows=[row for row in C.read_json(ROOT/'content/story_distinctions.json')['distinctions'] if row['key']!='twice_tested'];self.assertEqual(len(rows),4)
        for row in rows:
            self.assertTrue(row['Title']);self.assertEqual(row['Tier'],'Notable');self.assertNotIn('progression',row)

if __name__=='__main__':unittest.main()
