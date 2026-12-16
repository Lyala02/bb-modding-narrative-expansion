"""Strict finite authoring faults and production acquisition adapters; no game."""
from pathlib import Path
import copy
import hashlib
import json
import os
import shutil
import subprocess
import sys
import unittest
import uuid
import re
import zipfile

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import artifact_content
import compile_content as api
SQ=os.environ.get('NE_SQ') or shutil.which('sq.exe')
PRESETS={'BanditRaider':'bandit_raider','BanditMarksman':'bandit_marksman','BanditLeader':'bandit_leader','SkeletonMedium':'skeleton_medium','SkeletonHeavy':'skeleton_heavy','Zombie':'zombie','ZombieKnight':'zombie_knight','GoblinSkirmisher':'goblin_fighter','GoblinAmbusher':'goblin_ambusher'}
RUN=ROOT/'artifacts/a12'/uuid.uuid4().hex[:8]

class ArtifactStories(unittest.TestCase):
    def setUp(self):
        (ROOT/'artifacts/acquisition-012').mkdir(parents=True,exist_ok=True)
        self.root=RUN/hashlib.sha256(self._testMethodName.encode()).hexdigest()[:8];(self.root/'content').mkdir(parents=True)
        self.data=api.read_json(ROOT/'content/artifact_stories.json')
        self.resources={'gfx/ui/events/ne_artifact_'+k+'.png' for k in artifact_content.KEYS}|artifact_content.NATIVE_RESOURCES
    def native_source(self,entry):
        raw=None
        for path in sorted(Path(os.environ['NE_ARTIFACT_GAME_DATA']).glob('data_*.dat')):
            with zipfile.ZipFile(path) as archive:
                if entry in archive.namelist():raw=archive.read(entry)
        self.assertIsNotNone(raw,entry)
        target=self.root/Path(entry).name;target.write_bytes(raw);tool=Path(SQ).resolve().parent
        p=subprocess.run([str(tool/'bbsq.exe'),'-d',str(target)],capture_output=True,text=True,timeout=10)
        self.assertEqual(p.returncode,0,p.stdout+p.stderr);self.assertFalse(p.stderr.strip())
        p=subprocess.run([str(tool/'nutcracker.exe'),str(target)],capture_output=True,text=True,timeout=10)
        self.assertEqual(p.returncode,0,p.stdout+p.stderr);self.assertFalse(p.stderr.strip())
        source=p.stdout;target.with_suffix('.nut').write_text(source,encoding='utf-8')
        receipt={'entry':entry,'native_sha256':hashlib.sha256(raw).hexdigest(),'decoded_sha256':hashlib.sha256(source.encode()).hexdigest()}
        target.with_suffix('.hash.json').write_text(json.dumps(receipt,indent=2),encoding='utf-8')
        return source
    def native_block(self,source,anchor):
        # Balanced decoded source blocks; strings/comments cannot manufacture a
        # brace boundary. Return exact bytes, not a paraphrased native stand-in.
        start=source.index(anchor);opening=source.index('{',start);depth=0;string=False;escaped=False;comment=False
        for i in range(opening,len(source)):
            char=source[i]
            if comment:
                if char=='\n':comment=False
                continue
            if not string and source[i:i+2]=='//':comment=True;continue
            if string:
                if escaped:escaped=False
                elif char=='\\':escaped=True
                elif char=='"':string=False
                continue
            if char=='"':string=True;continue
            if char=='{':depth+=1
            elif char=='}':
                depth-=1
                if depth==0:return source[start:i+1]
        self.fail('Unclosed native source block: '+anchor)
    def compile(self,data=None,resources=None):
        (self.root/'content/artifact_stories.json').write_text(json.dumps(self.data if data is None else data),encoding='utf-8')
        return artifact_content.compile_catalog(self.root,vars(api),self.resources if resources is None else resources)
    def bad(self,mutation):
        mutation(self.data)
        with self.assertRaises(api.ContentError):self.compile()
    def test_complete_rare_catalogue(self):
        code,meta,report=self.compile()
        self.assertEqual(len(meta),34);self.assertEqual(report['native_gateways_added'],0)
        self.assertEqual({r['artifact'] for r in meta},set(artifact_content.KEYS))
        self.assertTrue(all(r['requires_dcd'] and r['authority']==3 and r['bucket']!='vignette' for r in meta))
        self.assertTrue(all(r['rarity']=='very_rare' for r in meta if r['artifact_stage']=='rumor'))
        self.assertIn('ArtifactStoryContent <-',code)
    def test_unknown_fields_refused(self):self.bad(lambda d:d['stories'][0].update(effect='kill_everyone'))
    def test_full_set_required(self):self.bad(lambda d:d['stories'].pop())
    def test_duplicate_story_refused(self):self.bad(lambda d:d['stories'].__setitem__(1,copy.deepcopy(d['stories'][0])))
    def test_fixed_pool_gap(self):self.bad(lambda d:d.update(pool_gap_days=0))
    def test_boolean_minimum_not_integer(self):self.bad(lambda d:d['stories'][0].update(min_day=True))
    def test_arbitrary_enemy_script_refused(self):self.bad(lambda d:d['stories'][0].update(enemy_group='scripts/entity/tactical/kraken'))
    def test_unknown_terrain_refused(self):self.bad(lambda d:d['stories'][0].update(terrain='ocean'))
    def test_native_substitutions_refused(self):self.bad(lambda d:d['stories'][0]['text'].update(keep='Give %companyname% the armour.'))
    def test_arbitrary_markup_refused(self):self.bad(lambda d:d['stories'][0]['text'].update(keep='[img]foreign.png[/img]'))
    def test_code_and_unknown_placeholders_refused(self):self.bad(lambda d:d['stories'][0]['text'].update(keep='{unknown_actor} earns a relic.'))
    def test_substantial_story_required(self):self.bad(lambda d:d['stories'][0]['text'].update(reward='You won. Take it.'))
    def test_unbounded_prose_refused(self):self.bad(lambda d:d['stories'][0]['text'].update(keep='w'*6001))
    def test_oversize_choice_refused(self):self.bad(lambda d:d['stories'][0]['choices'].update(keep='w'*181))
    def test_unknown_choice_fields_refused(self):self.bad(lambda d:d['stories'][0]['choices'].update(force='Kill the ruler.'))
    def test_reward_amount_not_authorable(self):self.bad(lambda d:d['stories'][0]['alternate'].update(crowns=6000))
    def test_currency_cannot_leak_to_other_artifact(self):self.bad(lambda d:d['stories'][1].update(alternate=copy.deepcopy(d['stories'][0]['alternate'])))
    def test_missing_art_refused(self):
        with self.assertRaises(api.ContentError):self.compile(resources=set())
    def test_missing_enemy_refused(self):
        with self.assertRaises(api.ContentError):self.compile(resources=self.resources-{'scripts/entity/tactical/enemies/bandit_raider.cnut'})
    def test_missing_native_template_refused(self):
        with self.assertRaises(api.ContentError):self.compile(resources=self.resources-{'scripts/mapgen/templates/tactical/tactical_hills.cnut'})
    def test_missing_native_brush_container_refused(self):
        with self.assertRaises(api.ContentError):self.compile(resources=self.resources-{'brushes/world_entity_0.brush'})
    @unittest.skipUnless(os.environ.get('NE_ARTIFACT_GAME_DATA'),'NE_ARTIFACT_GAME_DATA supplies read-only installed archives')
    def test_every_native_enemy_template_and_brush_resolves(self):
        data=Path(os.environ['NE_ARTIFACT_GAME_DATA']);archives=sorted(data.glob('data_*.dat'));self.assertTrue(archives)
        index={}
        for path in archives:
            with zipfile.ZipFile(path) as archive:
                index.update({name:path for name in archive.namelist()})
        self.assertFalse(artifact_content.NATIVE_RESOURCES-index.keys())
        source=(ROOT/'mod/narrative_expansion_stage1/integration/artifact_stories.nut').read_text(encoding='utf-8')
        presets=set(re.findall(r'add\("([A-Za-z]+)"',source));self.assertEqual(presets,set(PRESETS))
        self.assertEqual(set(PRESETS.values()),set(artifact_content.NATIVE_ENEMIES))
        self.assertIn('clone ::Const.World.Spawn.Unit',source)
        self.assertIn('::Const.World.Spawn.Troops[troop]',source)
        self.assertIn('p.TerrainTemplate="tactical."+this.definition(key).terrain',source)
        location=(ROOT/'mod/scripts/entity/world/locations/ne_artifact_site_location.nut').read_text(encoding='utf-8')
        self.assertEqual(re.findall(r'setBrush\("([a-z0-9_]+)"\)',location),['world_ruins_01'])
        with zipfile.ZipFile(index['brushes/world_entity_0.brush']) as archive:
            raw=archive.read('brushes/world_entity_0.brush');self.assertIn(b'world_ruins_01',raw)
        receipts={}
        for entry in sorted(artifact_content.NATIVE_RESOURCES):
            with zipfile.ZipFile(index[entry]) as archive:receipts[entry]=hashlib.sha256(archive.read(entry)).hexdigest()
        (self.root/'native-resources.json').write_text(json.dumps(receipts,indent=2),encoding='utf-8')
    @unittest.skipUnless(SQ and os.environ.get('NE_ARTIFACT_GAME_DATA'),'Native tag roundtrip requires NE_SQ and read-only installed archives')
    def test_maximum_native_flag_roundtrip(self):
        entry='scripts/tools/tag_collection.cnut';data=Path(os.environ['NE_ARTIFACT_GAME_DATA']);raw=None
        for archive_path in sorted(data.glob('data_*.dat')):
            with zipfile.ZipFile(archive_path) as archive:
                if entry in archive.namelist():raw=archive.read(entry)
        self.assertIsNotNone(raw)
        target=self.root/'tag.cnut';target.write_bytes(raw);tool=Path(SQ).resolve().parent
        p=subprocess.run([str(tool/'bbsq.exe'),'-d',str(target)],capture_output=True,text=True,timeout=10)
        self.assertEqual(p.returncode,0,p.stdout+p.stderr);self.assertFalse(p.stderr.strip())
        p=subprocess.run([str(tool/'nutcracker.exe'),str(target)],capture_output=True,text=True,timeout=10)
        self.assertEqual(p.returncode,0,p.stdout+p.stderr);self.assertFalse(p.stderr.strip());self.assertTrue(p.stdout.strip())
        native=self.root/'tag.nut';native.write_text(p.stdout,encoding='utf-8')
        code,meta,report=self.compile();catalogue=self.root/'catalog.nut';catalogue.write_text(code,encoding='utf-8')
        p=subprocess.run([SQ,str(ROOT/'tests/012-artifact-storage-harness.nut'),ROOT.as_posix(),catalogue.as_posix(),native.as_posix()],capture_output=True,text=True,timeout=30)
        (self.root/'storage.log').write_text(p.stdout+p.stderr,encoding='utf-8')
        (self.root/'native-tag-hash.json').write_text(json.dumps({'native_entry_sha256':hashlib.sha256(raw).hexdigest(),'decoded_source_sha256':hashlib.sha256(native.read_bytes()).hexdigest(),'string_framing':'explicit typed-stream stand-in; not native save framing'}),encoding='utf-8')
        self.assertEqual(p.returncode,0,p.stdout+p.stderr);self.assertFalse(p.stderr.strip(),p.stdout+p.stderr)
        self.assertIn('ARTIFACT STORAGE PASS',p.stdout);self.assertIn('607 native flags',p.stdout)
    @unittest.skipUnless(SQ and os.environ.get('NE_ARTIFACT_GAME_DATA'),'Native spawn contract requires read-only installed archives and NE_SQ')
    def test_installed_native_combat_construction_and_autosave_order(self):
        troops=self.native_source('scripts/config/spawnlist_master.cnut')
        tactical=self.native_source('scripts/config/tactical.cnut')
        manager=self.native_source('scripts/entity/tactical/tactical_entity_manager.cnut')
        world=self.native_source('scripts/states/world_state.cnut')
        state=self.native_source('scripts/states/tactical_state.cnut')
        dispatch=self.native_block(world,'function startScriptedCombat(')
        self.assertLess(dispatch.index('this.autosave()'),dispatch.index('setStrategicProperties('))
        init=self.native_block(state,'function initMap(')
        self.assertIn('this.m.Factions.spawn(this.m.StrategicProperties)',init)
        spawn=self.native_block(manager,'function spawn(')
        self.assertLess(spawn.index('local all_players'),spawn.index('_properties.BeforeDeploymentCallback();'))
        self.assertLess(spawn.index('_properties.BeforeDeploymentCallback();'),spawn.index('this.placePlayersInFormation('))
        self.assertIn('_properties.Tile.Type',spawn)
        formation=self.native_block(manager,'function spawnEntitiesInFormation(')
        self.assertIn('e.ID',formation);self.assertIn('e.Row',formation)
        blocks=['local gt=getroottable();',self.native_block(troops,'gt.Const.World.Spawn.Unit <-')+';',
                'gt.Const.World.Spawn.Troops <- {};']
        for name,script in PRESETS.items():
            body=self.native_block(troops,name+' =')
            self.assertIn('"scripts/entity/tactical/enemies/'+script+'"',body)
            blocks.append('gt.Const.World.Spawn.Troops.'+name+' <- '+body.split('=',1)[1].strip()+';')
        blocks.extend([self.native_block(tactical,'gt.Const.Tactical.DeploymentType <-')+';',self.native_block(tactical,'gt.Const.Tactical.CombatInfo <-')+';'])
        methods=[spawn,formation,self.native_block(manager,'function setupEntity('),self.native_block(manager,'function onFactionCompare(')]
        blocks.append('::NativeArtifactManager <- {'+','.join(methods)+'};')
        fixture='\n'.join(blocks)
        entity_names=sorted(set(re.findall(r'this.Const.EntityType.([A-Za-z]+)',fixture))|{'Hyena'})
        string_names=sorted(set(re.findall(r'this.Const.Strings.([A-Za-z]+)',fixture)))
        setup='::Const.EntityType <- {'+','.join(name+'='+str(i+1) for i,name in enumerate(entity_names))+'};\n'
        setup+='::Const.Strings <- {'+','.join(name+'=[]' for name in string_names)+'};\n'
        setup+='::Const.Sound <- {AmbienceMinDelay=1};\n'
        native=self.root/'native-construction.nut';native.write_text(setup+fixture,encoding='utf-8')
        code,_,_=self.compile();catalog=self.root/'catalog.nut';catalog.write_text(code,encoding='utf-8')
        p=subprocess.run([SQ,str(ROOT/'tests/012-artifact-native-spawn-harness.nut'),ROOT.as_posix(),catalog.as_posix(),native.as_posix()],capture_output=True,text=True,cwd=ROOT,timeout=30)
        (self.root/'native-construction.log').write_text(p.stdout+p.stderr,encoding='utf-8')
        self.assertEqual(p.returncode,0,p.stdout+p.stderr);self.assertFalse(p.stderr.strip(),p.stdout+p.stderr)
        self.assertIn('ARTIFACT NATIVE CONSTRUCTION PASS',p.stdout)
    def test_duplicate_json_fields_refused(self):
        path=self.root/'content/artifact_stories.json';path.write_text('{"schema_version":1,"schema_version":1}',encoding='utf-8')
        with self.assertRaises(api.ContentError):artifact_content.compile_catalog(self.root,vars(api),self.resources)
    def test_synchronization_refuses_foreign_code(self):
        target=self.root/artifact_content.TARGET;target.parent.mkdir(parents=True);target.write_text('// foreign owner',encoding='utf-8')
        with self.assertRaises(api.ContentError):artifact_content.synchronize(self.root,'replacement',False,api.fail)
    @unittest.skipUnless(SQ,'NE_SQ supplies the compatible interpreter')
    def test_production_ledger_choices_and_faults(self):
        code,meta,report=self.compile();target=self.root/'catalog.nut';target.write_text(code,encoding='utf-8')
        command=[SQ,str(ROOT/'tests/012-artifact-stories-harness.nut'),ROOT.as_posix(),target.as_posix()]
        native=Path(os.environ.get('NE_ARTIFACT_REFERENCE',ROOT/'artifacts/reference/vanilla/scripts'))/'states/tactical_state.nut'
        if native.is_file():
            source=native.read_text(encoding='utf-8');quit=self.native_block(source,'function onQuitToMainMenu(')
            fixture=self.root/'native-quit.nut';fixture.write_text(quit.replace('function onQuitToMainMenu','::NativeArtifactQuitToMainMenu <- function',1)+';\n',encoding='utf-8')
            (self.root/'native-quit-hash.json').write_text(json.dumps({'native_source_sha256':hashlib.sha256(native.read_bytes()).hexdigest(),'fixture_sha256':hashlib.sha256(fixture.read_bytes()).hexdigest(),'scope':'Exact native onQuitToMainMenu with explicit loading-screen stand-in; not native-game acceptance.'}),encoding='utf-8')
            command.append(fixture.as_posix())
        p=subprocess.run(command,capture_output=True,text=True,cwd=ROOT,timeout=30)
        (self.root/'run.log').write_text(p.stdout+p.stderr,encoding='utf-8')
        self.assertEqual(p.returncode,0,p.stdout+p.stderr)
        self.assertFalse(p.stderr.strip(),p.stdout+p.stderr)
        self.assertIn('ARTIFACT STORIES PASS 520 checks',p.stdout)
    @unittest.skipUnless(SQ,'NE_SQ supplies the compatible interpreter')
    def test_production_narrative_and_warning_separation(self):
        code,_,_=self.compile();catalogue=self.root/'catalog.nut';catalogue.write_text(code,encoding='utf-8')
        p=subprocess.run([SQ,str(ROOT/'tests/artifact-presentation-harness.nut'),ROOT.as_posix(),catalogue.as_posix()],capture_output=True,text=True,cwd=ROOT,timeout=30)
        (self.root/'presentation.log').write_text(p.stdout+p.stderr,encoding='utf-8')
        self.assertEqual(p.returncode,0,p.stdout+p.stderr);self.assertFalse(p.stderr.strip(),p.stdout+p.stderr)
        self.assertIn('ARTIFACT STORIES PASS 520 checks',p.stdout)
        self.assertRegex(p.stdout,r'ARTIFACT PRESENTATION PASS [1-9][0-9]+ checks')
    @unittest.skipUnless(SQ,'NE_SQ supplies the compatible interpreter')
    def test_owned_native_scripts_compile(self):
        paths=[ROOT/'mod/narrative_expansion_stage1/integration/artifact_stories.nut',ROOT/'mod/scripts/events/ne_artifact_story_event.nut',ROOT/'mod/scripts/events/ne_artifact_site_enter_event.nut',ROOT/'mod/scripts/entity/world/locations/ne_artifact_site_location.nut']
        for i,p in enumerate(paths):
            result=subprocess.run([SQ,'-c','-o',str(self.root/f'{i}.cnut'),str(p)],capture_output=True,text=True,timeout=10)
            self.assertEqual(result.returncode,0,result.stdout+result.stderr)
            self.assertNotIn('error',(result.stdout+result.stderr).lower())

if __name__=='__main__':unittest.main(verbosity=2)

