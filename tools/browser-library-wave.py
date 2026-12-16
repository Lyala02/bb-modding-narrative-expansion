"""Render the actual three rival scenes and revised Survey Book at four native UI scales."""
import argparse, hashlib, json, os, re, subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]

def source():
    return {p.relative_to(ROOT).as_posix():hashlib.sha256(p.read_bytes()).hexdigest()
        for name in ('mod','content','tools','tests','assets-source') for p in sorted((ROOT/name).rglob('*'))
        if p.is_file() and '__pycache__' not in p.parts}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for key in ('sq','node','reference','playwright-module','browser','output'):
        parser.add_argument('--'+key,type=Path,required=True)
    a=parser.parse_args();out=a.output.resolve()
    if not out.is_relative_to((ROOT/'artifacts/browser-tests').resolve()) or out.exists():parser.error('Use a fresh owning artifacts/browser-tests directory')
    out.mkdir(parents=True);before=source();env=dict(os.environ,PYTHONDONTWRITEBYTECODE='1')
    for key in ('TEMP','TMP','TMPDIR','APPDATA','LOCALAPPDATA','XDG_CACHE_HOME'):
        folder=out/key.lower();folder.mkdir();env[key]=str(folder)
    definitions=[ROOT/'mod/narrative_expansion_stage1/content/events/91_04_survey_book.nut',*sorted((ROOT/'mod/narrative_expansion_stage1/content/events').glob('92_*.nut'))]
    result=subprocess.run([str(a.sq),str(ROOT/'tests/browser-event-catalogue.nut'),str(ROOT),*map(str,definitions)],capture_output=True,text=True,encoding='utf-8',env=env,timeout=60)
    (out/'catalogue.log').write_text(result.stdout+result.stderr,encoding='utf-8')
    if result.returncode or re.search(r'AN ERROR|COMPILE ERROR|\bFAIL\b',result.stdout+result.stderr):raise ValueError('Catalogue export failed')
    rows=json.loads(result.stdout);expected={'event.ne_rival_'+k for k in ('spacing','account','bandage')}|{'event.ne_pilot_survey_book'}
    events=[r for r in rows if r['id'] in expected]
    assert len(events)==4 and {r['id'] for r in events}==expected
    for row in events:
        assert not re.search(r'%(?:witness|living_company|destroyed_company|player_company)%',row['prompt'])
    (out/'events.json').write_text(json.dumps(events,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    config={'root':str(ROOT),'narrativeRoot':str(ROOT),'expectedEventCount':4,'oldCraftOnly':True,'output':str(out),
        'reference':str(a.reference.resolve()),'playwrightModule':str(a.playwright_module.resolve()),'browser':str(a.browser.resolve())}
    (out/'config.json').write_text(json.dumps(config,indent=2)+'\n',encoding='utf-8')
    result=subprocess.run([str(a.node),str(ROOT/'tests/browser/old-craft.cjs'),str(out/'config.json')],capture_output=True,text=True,encoding='utf-8',env=env,timeout=600)
    (out/'execution.log').write_text(result.stdout+result.stderr,encoding='utf-8')
    report=json.loads((out/'browser-report.json').read_text(encoding='utf-8'));passed=result.returncode==0 and report['status']=='passed' and before==source()
    receipt={'passed':passed,'native_gameplay_accepted':False,'human_taste_accepted':False,'source_unchanged':before==source(),'sources':before,
        'scope':'Four source-authored scenes, production company-publication and interrupted-bandage copy, four native event UI scales. Actual world eligibility/cost/publication require separate mechanics/native evidence.',
        'cases':len(report['cases']),'checks':sum(c.get('checks',0) for c in report['cases'])}
    (out/'workflow-report.json').write_text(json.dumps(receipt,indent=2)+'\n',encoding='utf-8')
    print(json.dumps({k:v for k,v in receipt.items() if k!='sources'},indent=2))
    return 0 if passed else 1
if __name__=='__main__':raise SystemExit(main())
