"""New reward placement and the bounded first library wave; no game operations."""
from pathlib import Path
import copy, importlib.util, json, sys, unittest
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import compile_content as C
import compile_rewards as R

class Library0115(unittest.TestCase):
    def test_exact_slate_and_actor_requirements(self):
        keys=('borrowed_cup','shoe_nails','parcel_seal','market_witness','quiet_roof','oven_door','practice_audience','board_piece','stall_ambition','withdrawal_orders')
        rows={key:C.read_json(ROOT/'content/vignettes'/(key+'.json')) for key in keys}
        self.assertEqual(len(list((ROOT/'content/vignettes').glob('*.json'))),100)
        for key,row in rows.items():
            self.assertEqual((row['cooldown_days'],row['maximum_occurrences']),(28,1))
            self.assertEqual(row['template'],key)
        for key in ('shoe_nails','market_witness','quiet_roof','oven_door','practice_audience','stall_ambition'):
            self.assertEqual((rows[key]['requirements']['terrain'],rows[key]['requirements']['location']),('any','settlement'))
        self.assertEqual(rows['stall_ambition']['participants'][0]['minimum_service'],14)
        speaker=rows['withdrawal_orders']['participants'][0]
        self.assertEqual(speaker['recent_fact'],{'id':'company_retreats','within_days':7})
        self.assertEqual(rows['withdrawal_orders']['requirements']['time'],'night')
        events={path.name for path in (ROOT/'content/events').glob('*.json')}
        additions={
            '013_01_sapper_recruit.json','013_02_sapper_measure.json','013_03_sapper_finale.json',
            '013_04_bailiff_hire.json','013_05_bailiff_accuse.json','013_06_bailiff_finale.json',
            '013_07_veteran_hire.json','013_08_veteran_rear.json','013_09_veteran_finale.json',
            '013_10_company_intro.json','013_11_company_change.json','013_12_company_end.json'}
        self.assertEqual({name for name in events if name.startswith('013_')},additions)
        relics={'96_last_due.json','97_blacksmiths_hammer.json','98_coffin_knife.json'}
        self.assertTrue(relics <= events)
        self.assertEqual(len(events-additions-relics),88)
        self.assertEqual(len(events),103)

    def test_rival_adapters_costs_and_schedule_are_finite(self):
        rows=[C.read_json(path) for path in sorted((ROOT/'content/events').glob('92_*.json'))]
        self.assertEqual(len(rows),3)
        for row in rows:
            self.assertEqual(row['state_prefix'],'NE0115.Rival.'+row['schedule']['key'])
            self.assertEqual((row['schedule']['minimum_day'],row['schedule']['cooldown_days'],row['schedule']['maximum_occurrences']),(5,30,1))
            self.assertEqual(row['setting'],{'terrain':'road','time':'night','minimum_roster':2})
            self.assertEqual([row[k] for k in ('when','on_enter','on_preflight','on_choice','on_result')],['RivalWhen','RivalPrepare','RivalPreflight','RivalChoice','RivalResult'])
            for choice in row['choices']:
                self.assertFalse(choice.get('effects'));self.assertFalse(choice.get('records'))

    def test_existing_gateway_budgets(self):
        director=C.read_json(ROOT/'content/story_director.json')
        self.assertEqual(director['global_cooldown_days'],3)
        self.assertEqual(director['buckets'],{'major':{'score':14,'cooldown_days':8},'continuation':{'score':4,'cooldown_days':2},'adventure':{'score':8,'cooldown_days':6},'character':{'score':8,'cooldown_days':4},'vignette':{'score':6,'cooldown_days':5}})
        rivals=[row for row in director['stories'] if row['family']=='observed_rival']
        self.assertEqual([(row['id'],row['bucket'],row['rarity']) for row in rivals],[
            ('event.ne_rival_spacing','character','rare'),
            ('event.ne_rival_account','character','rare'),
            ('event.ne_rival_bandage','character','rare')])
        generated=(ROOT/'mod/narrative_expansion_stage1/content/story_director.nut').read_text(encoding='utf-8')
        self.assertTrue('"event.ne_rival_spacing"' in generated)

    def test_reward_tiers_and_native_classes(self):
        rewards=C.read_json(ROOT/'content/rewards.json')['rewards']
        self.assertEqual({r['key']:r['perk_tier'] for r in rewards},{'red_anatomy':1,'close_measure':4,'last_lantern':1,'banked_breath':2})
        outputs=R.compile_project()
        for path,text in outputs.items():self.assertEqual(text,(ROOT/path).read_text(encoding='utf-8'))
        self.assertEqual(outputs['mod/narrative_expansion_stage1/content/rewards.nut'].count('["PerkTier"] = '),4)

    def test_reward_tier_bounds(self):
        original=R.C.read_json
        for value in (-1,7,True,False,1.0,'1',None):
            data=C.read_json(ROOT/'content/rewards.json');data['rewards'][0]['perk_tier']=value
            R.C.read_json=lambda path: copy.deepcopy(data) if path.name=='rewards.json' else original(path)
            try:
                with self.assertRaises(ValueError):R.compile_project()
            finally:R.C.read_json=original

    def test_absent_and_old_dcd_policy(self):
        preload=(ROOT/'mod/scripts/!mods_preload/mod_narrative_expansion_stage1.nut').read_text(encoding='utf-8')
        self.assertIn('conflictWith("mod_dynamic_character_dossier < 0.10.4")',preload)
        self.assertNotIn('require("mod_dynamic_character_dossier',preload)

if __name__=='__main__':unittest.main()
