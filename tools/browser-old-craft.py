"""Native event UI with no DCD frontend; declared fixtures, no game operations."""
from pathlib import Path
import argparse,hashlib,json,os,re,subprocess
ROOT=Path(__file__).resolve().parents[1]

def source():
    return {p.relative_to(ROOT).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for folder in ('mod','content','tools','tests','assets-source') for p in sorted((ROOT/folder).rglob('*')) if p.is_file() and '__pycache__' not in p.parts}

def source_event_ids():
    old_craft=json.loads((ROOT/'content/encounters/old_craft.json').read_text(encoding='utf-8-sig'))
    if old_craft.get('schema_version')!=1 or not isinstance(old_craft.get('screens'),dict):
        raise ValueError('Expected schema-1 Old Craft screen definitions')
    old_ids={'event.ne_old_craft_enter.'+screen for screen in old_craft['screens']}
    if len(old_ids)!=34:raise ValueError('Expected the established 34 Old Craft screen IDs')
    vignette_ids=set()
    for path in sorted((ROOT/'content/vignettes').glob('*.json')):
        row=json.loads(path.read_text(encoding='utf-8-sig'));ident=row.get('id')
        if row.get('schema_version')!=1 or not isinstance(ident,str) or not ident.startswith('event.ne_vignette_'):
            raise ValueError('Expected schema-1 vignette ID in '+path.name)
        if ident in vignette_ids:raise ValueError('Duplicate source vignette ID: '+ident)
        vignette_ids.add(ident)
    proof_ids={'event.ne_vignette_'+name for name in ('quiet_work','road_interval','short_account','small_purchase')}
    if not proof_ids<=vignette_ids:raise ValueError('An original proof vignette is missing from the source catalogue')
    return old_ids,vignette_ids


def checked_catalogue(catalogue,expected_ids):
    events=[e for e in catalogue if e['id'].startswith(('event.ne_old_craft_enter.','event.ne_vignette_'))]
    actual_ids=[e['id'] for e in events]
    if len(actual_ids)!=len(set(actual_ids)):raise ValueError('Duplicate standalone chapter/vignette export ID')
    missing=expected_ids-set(actual_ids);extra=set(actual_ids)-expected_ids
    if missing or extra:
        raise ValueError('Standalone catalogue differs from JSON source IDs; missing='+','.join(sorted(missing))+'; extra='+','.join(sorted(extra)))
    return events


def main():
    a=argparse.ArgumentParser(description=__doc__)
    for key in ('sq','node','reference','playwright-module','browser','output'):a.add_argument('--'+key,type=Path,required=True)
    a.add_argument('--vignettes-only',action='store_true',help='all authored vignette UI fixtures; not the complete standalone browser gate')
    args=a.parse_args();out=args.output.resolve()
    if not out.is_relative_to((ROOT/'artifacts/browser-tests').resolve()) or out.exists():a.error('Use a fresh output below this NE checkout artifacts/browser-tests')
    out.mkdir(parents=True);before=source();old_ids,vignette_ids=source_event_ids();env=dict(os.environ,PYTHONDONTWRITEBYTECODE='1')
    for key in ('TEMP','TMP','TMPDIR','APPDATA','LOCALAPPDATA','XDG_CACHE_HOME'):
        folder=out/key.lower();folder.mkdir();env[key]=str(folder)
    definitions=sorted((ROOT/'mod/narrative_expansion_stage1/content/events').glob('*.nut'))
    command=[str(args.sq),str(ROOT/'tests/browser-event-catalogue.nut'),str(ROOT),*map(str,definitions),'--vignettes']
    r=subprocess.run(command,capture_output=True,text=True,encoding='utf-8',env=env,timeout=60)
    (out/'catalogue.log').write_text(r.stdout+r.stderr,encoding='utf-8')
    if r.returncode or re.search(r'AN ERROR|COMPILE ERROR|\bFAIL\b',r.stdout+r.stderr):raise ValueError('Catalogue export failed; inspect its log')
    catalogue=json.loads(r.stdout)
    events=checked_catalogue(catalogue,old_ids|vignette_ids)
    if args.vignettes_only:events=[e for e in events if e['id'].startswith('event.ne_vignette_')]
    expected_ids=vignette_ids if args.vignettes_only else old_ids|vignette_ids
    (out/'events.json').write_text(json.dumps(events,indent=2)+'\n',encoding='utf-8')
    config={'root':str(ROOT),'narrativeRoot':str(ROOT),'oldCraftOnly':True,'expectedEventCount':len(expected_ids),'output':str(out),'reference':str(args.reference.resolve()),'playwrightModule':str(args.playwright_module.resolve()),'browser':str(args.browser.resolve())}
    (out/'config.json').write_text(json.dumps(config,indent=2)+'\n',encoding='utf-8')
    r=subprocess.run([str(args.node),str(ROOT/'tests/browser/old-craft.cjs'),str(out/'config.json')],env=env,capture_output=True,text=True,encoding='utf-8',timeout=1800)
    (out/'execution.log').write_text(r.stdout+r.stderr,encoding='utf-8')
    report=json.loads((out/'browser-report.json').read_text())
    accepted=r.returncode==0 and report['status']=='passed' and before==source()
    (out/'workflow-report.json').write_text(json.dumps({'status':'passed' if accepted else 'failed','source_before':before,'source_unchanged':before==source(),'native_gameplay_accepted':False,'mode':'ne-native-event-ui-without-dcd-frontend','expected_event_ids':sorted(expected_ids),'fixture_scope':(f'{len(vignette_ids)} vignette UI fixtures' if args.vignettes_only else f'{len(old_ids)} Old Craft screens and {len(vignette_ids)} vignette UI fixtures')+'; runtime eligibility is a separate production-scheduler check'},indent=2)+'\n',encoding='utf-8')
    print(json.dumps({'status':'passed' if accepted else 'failed','cases':len(report['cases']),'checks':sum(c.get('checks',0) for c in report['cases']),'failures':[c for c in report['cases'] if c['status']!='passed'],'error':report.get('error')},indent=2))
    return 0 if accepted else 1

if __name__=='__main__':raise SystemExit(main())
