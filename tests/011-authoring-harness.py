"""Editorial, pacing and authoring regressions independent of proprietary files."""
from pathlib import Path
import importlib.util
import json
import subprocess
import sys
import unittest
import uuid
import shutil
import os
import hashlib

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import vignette_review
import director_simulation
spec=importlib.util.spec_from_file_location('report',ROOT/'tools/director-report.py');report=importlib.util.module_from_spec(spec);spec.loader.exec_module(report)


class AuthoringTests(unittest.TestCase):
    def setUp(self):
        self.rows=[json.loads(p.read_text(encoding='utf-8')) for p in sorted((ROOT/'content/vignettes').glob('*.json'))]
        self.components=json.loads((ROOT/'content/vignette_components.json').read_text(encoding='utf-8'))['components']
        self.config=json.loads((ROOT/'content/story_director.json').read_text(encoding='utf-8'))

    def test_unconditional_samples_never_assert_guarded_history(self):
        row=next(r for r in self.rows if r['family']=='short_account')
        samples=vignette_review.samples(row,self.components)
        self.assertTrue(samples)
        self.assertTrue(all(not r['assumedGuards'] for r in samples))
        self.assertTrue(all('hundred battles' not in r['body'] for r in samples))

    def test_qualified_samples_preserve_component_contract(self):
        row=next(r for r in self.rows if r['family']=='short_account')
        samples=vignette_review.samples(row,self.components,True)
        hundred=[r for r in samples if 'hundred battles' in r['body']]
        self.assertTrue(hundred)
        self.assertTrue(all('veteran_ending:glove' not in r['components'] for r in hundred))
        self.assertTrue(all(r['assumedGuards'] for r in hundred))

    def test_editorial_signal_never_grants_approval(self):
        result=vignette_review.review(self.rows,self.components)
        self.assertFalse(result['signalsAreApproval'])
        self.assertEqual(sum(result['distributions']['review'].values()),len(self.rows))
        self.assertIn('mundane',result['distributions']['tone'])

    def test_maintenance_combinations_keep_their_equipment_context(self):
        row=next(r for r in self.rows if r['family']=='quiet_work')
        samples=vignette_review.samples(row,self.components,True)
        buckle=[r for r in samples if 'equipment_opening:buckle' in r['components']]
        edge=[r for r in samples if 'equipment_opening:edge' in r['components']]
        self.assertTrue(buckle);self.assertTrue(edge)
        self.assertTrue(all('blade' not in r['body'] and 'stone' not in r['body'] for r in buckle))
        self.assertTrue(any('equipment_reply:joke' in r['components'] for r in edge))

    def test_near_duplicate_signal(self):
        second=dict(self.rows[0],id='event.ne_vignette_duplicate')
        result=vignette_review.review([self.rows[0],second],self.components)
        self.assertEqual(result['nearDuplicates'][0]['fiveGramJaccard'],1)

    def test_volume_and_vanilla_share_invariant(self):
        # Fixed gateway budgets must not grow with library size, across weak
        # and strong vanilla competition and independent random streams.
        for seed in (0,17,29,100):
            for vanilla in (100,300,600):
                baseline=report.simulate(self.config,50,1000,seed,vanilla)
                for size in (500,5000):
                    result=report.simulate(self.config,size,1000,seed,vanilla)
                    self.assertEqual(result['counts'],baseline['counts'])
                    self.assertEqual(result['vanillaShare'],baseline['vanillaShare'])

    def test_expansion_keeps_existing_gateway_budgets(self):
        self.assertEqual(self.config['global_cooldown_days'],3)
        self.assertEqual(self.config['buckets'],{
            'major':{'score':14,'cooldown_days':8},
            'continuation':{'score':4,'cooldown_days':2},
            'adventure':{'score':8,'cooldown_days':6},
            'character':{'score':8,'cooldown_days':4},
            'vignette':{'score':6,'cooldown_days':5}})

    def test_context_availability_stays_independent_of_content_count(self):
        for availability in ({'major':False,'continuation':False,'adventure':False,'character':False}, {'major':True,'continuation':False}):
            a=report.simulate(self.config,50,1000,17,300,availability)
            b=report.simulate(self.config,5000,1000,17,300,availability)
            self.assertEqual(a['counts'],b['counts'])

    def test_chain_window_stress_target(self):
        baseline=director_simulation.chain_windows(self.config,profile='baseline_six')
        self.assertEqual(set(baseline['families']),set(director_simulation.BASELINE_CHAIN_FAMILIES))
        self.assertEqual(baseline['familyCount'],6)
        runs=baseline['runs']
        self.assertEqual(len(runs),6)
        self.assertTrue(all(r['fractionWithinPreferredWindow']>=.85 for r in runs))
        self.assertTrue(all(r['undelivered']==0 and r['expired']==0 for r in runs))
        expanded=director_simulation.chain_windows(self.config,profile='expanded_capacity')
        self.assertEqual(set(expanded['families']),set(baseline['families']) | {
            'personal_sapper','personal_bailiff','personal_veteran','company_lives'})
        self.assertEqual(expanded['familyCount'],10)
        self.assertTrue(expanded['notNativeTimingEvidence'])
        self.assertTrue(all(r['delivered']==1000 and r['undelivered']==0 and r['expired']==0 for r in expanded['runs']))
        self.assertTrue(all(r['missedPreferredWindow']==r['delivered']-round(r['fractionWithinPreferredWindow']*1000) for r in expanded['runs']))
        self.assertTrue(all(0<=r['medianUnblockedWaitDays']<=r['p95UnblockedWaitDays']<=r['maximumUnblockedWaitDays'] for r in expanded['runs']))

    def test_starvation_disclosed(self):
        runs=director_simulation.starvation((50,500,5000))
        self.assertGreater(runs[-1]['probabilityUnseen'],.99)
        self.assertGreater(runs[8]['probabilityUnseen'],runs[0]['probabilityUnseen'])

    def test_authoring_scaffold_is_unreviewed_and_never_overwrites(self):
        folder=ROOT/'artifacts/t'/('author-'+uuid.uuid4().hex);folder.mkdir(parents=True);out=folder/'draft.json'
        try:
            cmd=[sys.executable,'-B',str(ROOT/'tools/author-vignette.py'),'--template','quiet_work','--id','new_story','--output',str(out)]
            subprocess.run(cmd,check=True,capture_output=True)
            row=json.loads(out.read_text(encoding='utf-8'));self.assertEqual(row['review']['status'],'draft')
            raw=out.read_bytes();r=subprocess.run(cmd,capture_output=True)
            self.assertNotEqual(r.returncode,0);self.assertEqual(out.read_bytes(),raw)
        finally:
            assert folder.resolve().is_relative_to((ROOT/'artifacts/t').resolve());shutil.rmtree(folder)

    def test_authoring_utf8_brief_under_windows_locale(self):
        folder=ROOT/'artifacts/t'/('author-utf8-'+uuid.uuid4().hex)
        (folder/'tools').mkdir(parents=True);(folder/'content').mkdir()
        try:
            shutil.copyfile(ROOT/'tools/author-vignette.py',folder/'tools/author-vignette.py')
            brief='A traveller\u2019s \u201cquiet\u201d account of caf\u00e9 work.'
            template={'templates':{'sample':{'brief':brief,'roles':[],'sections':[]}}}
            (folder/'content/vignette_templates.json').write_text(json.dumps(template,ensure_ascii=False),encoding='utf-8')
            out=folder/'artifacts/draft.json'
            env=dict(os.environ,PYTHONUTF8='0')
            subprocess.run([sys.executable,'-B',str(folder/'tools/author-vignette.py'),'--template','sample',
                            '--id','utf8_story','--output',str(out)],env=env,check=True,capture_output=True)
            row=json.loads(out.read_text(encoding='utf-8'))
            self.assertEqual(row['review']['brief'],brief);self.assertEqual(row['review']['status'],'draft')
        finally:
            assert folder.resolve().is_relative_to((ROOT/'artifacts/t').resolve());shutil.rmtree(folder)


if __name__=='__main__':unittest.main()
