"""Inventory production surfaces and their regression entry points, without claiming coverage."""
from pathlib import Path
from collections import Counter
import argparse,hashlib,json,re

ROOT=Path(__file__).resolve().parents[1]
GROUPS={
    'director':['010-director-harness.nut','011-director-harness.nut','011-authoring-harness.py','012-resource-capacity-harness.nut','014-director-scheduler-harness.nut'],
    'old_craft':['090-old-craft-harness.nut','090-loader-harness.nut','090-content-harness.py'],
    'mirror':['080-mirror-harness.nut','080-event-harness.nut','092-reflection-native-harness.nut','094-reflected-pet-corpse-harness.nut'],
    'ninth':['075-ninth-ledger-harness.nut','075-ninth-native-xp-harness.nut','075-ninth-powers-harness.nut','075-ninth-ritual-harness.nut'],
    'echo':['070-echo-harness.nut','070-disarm-harness.nut','080-echo-anchor-harness.nut','070-echo-markers-harness.nut'],
    'company':['081-company-support-harness.nut','081-scene-routing-harness.nut','081-company-edge-harness.nut'],
    'scenes':['076-scene-routing-harness.nut','076-scene-ledger-harness.nut','080-rumors-harness.nut'],
    'stories':['070-story-ledger-harness.nut','070-story-selection-harness.nut','070-story-resolution-harness.nut'],
    'backgrounds_training':['060-native-origin-harness.nut','060-native-cost-harness.nut','060-training-scenes-harness.nut','060-recruitment-scenes-harness.nut','095-vanilla-apprentice-harness.nut'],
    'shared_runtime':['architecture-harness.nut','scene-safety-harness.nut','dossier-integration.nut','deed-reactions-harness.nut','081-load-order-harness.nut','093-native-money-harness.nut','014-currency-harness.nut','0112-cross-mod-pilots.nut'],
    'generated_content':['content-load.nut','010-director-content-harness.py','076-compiler-harness.py','080-content-harness.py','081-content-harness.py','090-content-harness.py'],
}

def group(path):
    name=path.stem
    if '/content/' in path.as_posix():return 'generated_content'
    if any(k in name for k in ('director','story_context','vignette')):return 'director'
    if any(k in name for k in ('oldcraft','old_craft','foundation','pearlshell')):return 'old_craft'
    if any(k in name for k in ('mirror','reflect','third_','uncounted')):return 'mirror'
    if any(k in name for k in ('ninth','soul_memory','eight_keep_watch','lend_a_heartbeat','unquiet_sleep')):return 'ninth'
    if any(k in name for k in ('echo','ashen','remembered_cut','bladebound','oathscarred')):return 'echo'
    if 'company' in name and name not in ('company_ledger',):return 'company'
    if any(k in name for k in ('scene_effect','scene_record','scenes','scene_ledger')):return 'scenes'
    if name in ('stories','story_ledger'):return 'stories'
    if any(k in name for k in ('background','technique','ne_close_measure','ne_banked_breath','ne_last_lantern','ne_red_anatomy','ne_grave_quiet','ne_unburdened','ne_stage1_ruthless')):return 'backgrounds_training'
    return 'shared_runtime'

def inventory():
    scripts=[]
    for path in sorted((ROOT/'mod').rglob('*.nut')):
        source=path.read_text(encoding='utf-8');category=group(path.relative_to(ROOT))
        scripts.append({'path':path.relative_to(ROOT).as_posix(),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'group':category,
                        'hooks':sorted(set(re.findall(r'\.hook\("([^"]+)"',source))),
                        'testEntries':['tests/'+n for n in GROUPS[category]]})
    config=json.loads((ROOT/'content/story_director.json').read_text(encoding='utf-8'))
    metadata={r['id']:r for r in config['stories']};definitions=[]
    for folder in ('events','vignettes','encounters'):
        for path in sorted((ROOT/'content'/folder).glob('*.json')):
            data=json.loads(path.read_text(encoding='utf-8'));ident=data.get('id');meta=metadata.get(ident,{})
            definitions.append({'path':path.relative_to(ROOT).as_posix(),'id':ident,'kind':folder,'schema':data.get('schema_version'),
                                'testOnly':bool(data.get('test_only',False)),'bucket':meta.get('bucket','vignette' if folder=='vignettes' else None),
                                'chain':data.get('chain'),'choices':len(data.get('choices',[])),'screens':len(data.get('screens',{}))})
    for names in GROUPS.values():
        for name in names:
            if not (ROOT/'tests'/name).is_file():raise ValueError('Missing regression entry '+name)
    other=[]
    for path in sorted((ROOT/'mod').rglob('*')):
        if not path.is_file() or path.suffix=='.nut':continue
        ui=path.suffix in ('.js','.css','.html')
        other.append({'path':path.relative_to(ROOT).as_posix(),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),
                      'kind':'ui_integration' if ui else 'asset'})
    authoring=[{'path':p.relative_to(ROOT).as_posix(),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
               for p in sorted((ROOT/'content').rglob('*.json'))]
    assets=Counter(Path(row['path']).suffix for row in other)
    return {'schema':1,'inventoryOnly':True,'coverageMeaning':'Test entry points are navigation, not measured execution coverage or native acceptance. Bind actual suite/native results separately.',
            'scripts':scripts,'definitions':definitions,'scriptGroups':dict(sorted(Counter(s['group'] for s in scripts).items())),
            'assetCounts':dict(sorted(assets.items())),'resources':other,'authoringSources':authoring,'groups':GROUPS}

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--output',type=Path,required=True);args=parser.parse_args()
    out=args.output.resolve()
    if not out.is_relative_to((ROOT/'artifacts').resolve()):parser.error('Write inside owning artifacts/')
    report=inventory();out.parent.mkdir(parents=True,exist_ok=True)
    out.write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8',newline='\n')
    print(f"PASS production inventory: {len(report['scripts'])} scripts, {len(report['definitions'])} definitions, {len(report['groups'])} test groups; inventory only")

if __name__=='__main__':main()
