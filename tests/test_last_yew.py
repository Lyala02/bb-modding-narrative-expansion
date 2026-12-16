"""Finite legendary bow authoring, exact native shot seams and earned recovery.

NE_SQ and NE_ARTIFACT_GAME_DATA provide the compatible interpreter and read-only
installed archives. Native extracts/results remain ignored. No game is launched.
"""
from pathlib import Path
import copy
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import unittest
import uuid
import zipfile

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import artifact_content
import compile_content as compiler
from test_artifact_mechanics import function

SQ=os.environ.get('NE_SQ') or shutil.which('sq.exe')
DATA=os.environ.get('NE_ARTIFACT_GAME_DATA')

class LastYew(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not SQ or not DATA:raise unittest.SkipTest('NE_SQ and NE_ARTIFACT_GAME_DATA are required for exact native bow checks')
        cls.out=ROOT/'artifacts/y16'/uuid.uuid4().hex[:8];cls.out.mkdir(parents=True)
        cls.data=compiler.read_json(ROOT/'content/artifact_stories.json')
        cls.resources=artifact_content.NATIVE_RESOURCES|{'gfx/ui/events/ne_artifact_'+k+'.png' for k in artifact_content.KEYS}
        code,cls.meta,cls.report=artifact_content.compile_catalog(ROOT,vars(compiler),cls.resources)
        cls.catalog=cls.out/'catalog.nut';cls.catalog.write_text(code,encoding='utf-8')
        cls.native={};hashes={}
        for name,entry in {
            'war':'scripts/items/weapons/war_bow.cnut',
            'quick':'scripts/skills/actives/quick_shot.cnut',
            'aimed':'scripts/skills/actives/aimed_shot.cnut',
        }.items():
            raw=None
            for archive in sorted(Path(DATA).glob('data_*.dat')):
                with zipfile.ZipFile(archive) as z:
                    if entry in z.namelist():raw=z.read(entry)
            if raw is None:raise AssertionError('Missing installed source '+entry)
            target=cls.out/(name+'.cnut');target.write_bytes(raw)
            for command in ([str(Path(SQ).parent/'bbsq.exe'),'-d',str(target)],
                            [str(Path(SQ).parent/'nutcracker.exe'),str(target)]):
                result=subprocess.run(command,capture_output=True,text=True,timeout=15)
                if result.returncode or result.stderr.strip():raise AssertionError(result.stdout+result.stderr)
            cls.native[name]=result.stdout;(cls.out/(name+'.nut')).write_text(result.stdout,encoding='utf-8')
            hashes[entry]={'compiled_sha256':hashlib.sha256(raw).hexdigest(),'decoded_sha256':hashlib.sha256(result.stdout.encode()).hexdigest()}
        (cls.out/'native-hashes.json').write_text(json.dumps(hashes,indent=2),encoding='utf-8')
        blocks=[]
        for label,name,method in [('WarBowCreate','war','create'),('WarBowEquip','war','onEquip'),('QuickUpdate','quick','onAfterUpdate'),('AimedUpdate','aimed','onAfterUpdate'),('QuickUse','quick','onUse'),('AimedUse','aimed','onUse')]:
            blocks.append(function(cls.native[name],method).replace('function '+method,'::YewNative'+label+' <- function',1)+';')
        for label,name in [('Quick','quick'),('Aimed','aimed')]:
            values={k:int(re.search(r'this\.m\.'+field+r'\s*=\s*(\d+);',cls.native[name]).group(1)) for k,field in [('AP','ActionPointCost'),('Fatigue','FatigueCost')]}
            blocks.append('::YewNative'+label+'Costs <- {AP='+str(values['AP'])+',Fatigue='+str(values['Fatigue'])+'};')
        cls.fixture=cls.out/'native-seams.nut';cls.fixture.write_text('\n'.join(blocks)+'\n',encoding='utf-8')

    def run_sq(self,name,*args):
        result=subprocess.run([SQ,str(ROOT/'tests'/name),ROOT.as_posix(),*[str(arg).replace('\\','/') for arg in args]],capture_output=True,text=True,timeout=40,cwd=ROOT)
        (self.out/(name+'.log')).write_text(result.stdout+result.stderr,encoding='utf-8')
        self.assertEqual(result.returncode,0,result.stdout+result.stderr)
        self.assertFalse(result.stderr.strip(),result.stdout+result.stderr)
        self.assertNotIn('AN ERROR',result.stdout)
        return result.stdout

    def test_exact_native_shot_ranges_costs_and_owned_skill(self):
        self.assertIn('LAST YEW MECHANICS PASS',self.run_sq('016-last-yew-harness.nut',self.fixture))
        derived=(ROOT/'mod/scripts/skills/actives/ne_last_yew_aimed_shot.nut').read_text(encoding='utf-8')
        self.assertNotIn('function onUse',derived)
        self.assertNotIn('ActionPointCost',derived)
        self.assertNotIn('FatigueCost',derived)

    def test_real_recovery_refusal_payment_and_earned_recollection(self):
        self.assertIn('LAST YEW STORIES PASS',self.run_sq('016-last-yew-stories.nut',self.catalog))

    def test_explicit_catalogue_and_authored_constraints(self):
        self.assertEqual((self.report['artifacts'],self.report['stories'],self.report['pool_gap_days'],self.report['maximum_active_sites']),(11,34,45,1))
        stages=[r for r in self.meta if r['artifact']=='last_yew']
        self.assertEqual({r['artifact_stage'] for r in stages},{'rumor','investigation','reward','followup'})
        self.assertTrue(all(r['requires_dcd'] and r['authority']==3 for r in stages))
        bow=next(r for r in self.data['stories'] if r['key']=='last_yew')
        self.assertEqual((bow['min_day'],bow['terrain'],bow['enemy_group'],bow['alternate']['crowns']),(60,'forest','deserters',1200))
        self.assertGreaterEqual(sum(len(v.split()) for v in bow['text'].values())+len(bow['followup']['text'].split()),1200)
        self.assertNotRegex(' '.join(bow['text'].values()),r'(?i)\b(?:action points?|ranged skill|range bonus|once per battle|damage multiplier)\b')
        for relative in ('mod/scripts/items/weapons/ne_last_yew.nut','mod/scripts/skills/actives/ne_last_yew_aimed_shot.nut','tests/016-last-yew-harness.nut','tests/016-last-yew-stories.nut'):
            result=subprocess.run([SQ,'-c','-o',str(self.out/(Path(relative).stem+'.cnut')),str(ROOT/relative)],capture_output=True,text=True,timeout=15)
            self.assertEqual(result.returncode,0,result.stdout+result.stderr)
            self.assertFalse(result.stderr.strip(),result.stdout+result.stderr)

    def test_new_authoring_cannot_expand_rewards_or_followups(self):
        mutations=[
            lambda data:data['stories'][-1]['alternate'].update(crowns=1201),
            lambda data:data['stories'][1].update(followup=copy.deepcopy(data['stories'][-1]['followup'])),
            lambda data:data['stories'][-1]['followup'].update(effect='gain_stats'),
            lambda data:data['stories'][-1].pop('followup'),
            lambda data:data['stories'][-1]['followup'].update(text='A bow. Remember it.'),
        ]
        for i,mutate in enumerate(mutations):
            with self.subTest(i=i):
                data=copy.deepcopy(self.data);mutate(data);project=self.out/('fault'+str(i));(project/'content').mkdir(parents=True)
                (project/'content/artifact_stories.json').write_text(json.dumps(data),encoding='utf-8')
                with self.assertRaises(compiler.ContentError):artifact_content.compile_catalog(project,vars(compiler),self.resources)

if __name__=='__main__':unittest.main(verbosity=2)
