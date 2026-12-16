"""Build the optional native/MSU visual catalogue; never deploy or launch."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import zipfile

ROOT=Path(__file__).resolve().parents[1]


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def nut(value):
    if value is None:return 'null'
    if value is True:return 'true'
    if value is False:return 'false'
    if isinstance(value,str):return json.dumps(value,ensure_ascii=False)
    if isinstance(value,list):return '['+','.join(nut(v) for v in value)+']'
    if isinstance(value,dict):return '{'+','.join('['+nut(k)+']='+nut(v) for k,v in value.items())+'}'
    raise TypeError(type(value).__name__)


def preview(text):
    names={'brother':'Albrecht','subject':'Albrecht','learner':'Albrecht','teacher':'Konrad',
           'captain':'you','town':'Altesdorf','settlement':'Altesdorf','stranger':'a stranger'}
    # One pass: inserted text cannot recursively expand into more variables.
    return re.sub(r'%([A-Za-z_][A-Za-z0-9_]*)%',lambda m:m[0] if m[1] in ('SPEECH_ON','SPEECH_OFF')
                  else names.get(m[1],m[1].replace('_',' ')),text)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--sq',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    a=p.parse_args();out=a.output.resolve()
    if not out.is_relative_to(ROOT/'artifacts') or out.exists():raise ValueError('Choose a fresh owning artifacts directory')
    out.mkdir(parents=True)
    definitions=sorted((ROOT/'mod/narrative_expansion_stage1/content/events').glob('*.nut'))
    result=subprocess.run([str(a.sq),str(ROOT/'tests/browser-event-catalogue.nut'),str(ROOT),*map(str,definitions)],
                          capture_output=True,encoding='utf-8',timeout=60)
    if result.returncode or result.stderr or re.search(r'AN ERROR|COMPILE ERROR',result.stdout):
        raise ValueError('Owned catalogue export failed: '+result.stderr+result.stdout[-1000:])
    catalogue=json.loads(result.stdout);excluded=set()
    for file in definitions:
        text=file.read_text(encoding='utf-8')
        if re.search(r'TestOnly\s*=\s*true',text):excluded.add(re.search(r'\bID\s*=\s*"([^"]+)"',text)[1])
    rows=[]
    for row in catalogue:
        if row['id'] in excluded:continue
        pages=[{'Label':'Opening','Text':preview(row['prompt'])}]
        # Encounter states are already exported independently. Do not repeat
        # their identical prose once per navigation option.
        seen={pages[0]['Text']}
        for choice in row['choices']:
            for label,text in [(choice['label'],choice['text'])]+[(choice['label']+' / '+v['profile'],v['text']) for v in choice['variants']]:
                text=preview(text)
                if text in seen:continue
                seen.add(text);pages.append({'Label':label,'Text':text})
        label=row['title']
        if '.' in row['id'].removeprefix('event.'):
            state=row['id'].rsplit('.',1)[1]
            label=('Old Craft: ' if 'old_craft' in row['id'] else 'Third Witness: ')+state
        rows.append({'Label':str(len(rows)+1).zfill(3)+' '+label,'Title':row['title'],'Pages':pages})
    if not rows or len(rows)!=len(catalogue)-len(excluded):raise ValueError('Incomplete catalogue')
    payload={f.relative_to(ROOT/'tests/review_tools/mod').as_posix():f.read_bytes()
             for f in sorted((ROOT/'tests/review_tools/mod').rglob('*')) if f.is_file()}
    payload['release_review/catalogue.nut']=('::ReleaseReview.Catalogue <- '+nut(rows)+';\n').encode('utf-8')
    compiled=out/'compile';compiled.mkdir()
    for index,(name,raw) in enumerate(payload.items()):
        file=out/'source'/name;file.parent.mkdir(parents=True,exist_ok=True);file.write_bytes(raw)
        result=subprocess.run([str(a.sq),'-c','-o',str(compiled/f'{index}.cnut'),str(file)],capture_output=True,text=True,timeout=60)
        if result.returncode or result.stderr or re.search(r'AN ERROR|COMPILE ERROR',result.stdout):
            raise ValueError('Review source compile failed: '+result.stdout+result.stderr)
    target=out/'mod_release_review-0.1.0.zip'
    with zipfile.ZipFile(target,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as archive:
        for name,raw in sorted(payload.items()):
            info=zipfile.ZipInfo(name,(1980,1,1,0,0,0));info.create_system=0;info.external_attr=0x20;info.compress_type=zipfile.ZIP_DEFLATED
            archive.writestr(info,raw)
    with zipfile.ZipFile(target) as archive:
        if archive.testzip() or any(archive.read(n)!=v for n,v in payload.items()):raise ValueError('Review package mismatch')
    manifest={'schema':1,'version':'0.1.0','package':target.name,'sha256':digest(target.read_bytes()),
              'stories_and_encounter_states':len(rows),'pages':sum(len(r['Pages']) for r in rows),
              'excluded_development_events':sorted(excluded),'native_accepted':False,
              'source':{f.relative_to(ROOT).as_posix():digest(f.read_bytes()) for f in definitions},
              'payload':{n:digest(v) for n,v in payload.items()},
              'scope':'Detached authored visual previews, native renderer and existing opted-in MSU controls. No gameplay or human-art approval implied.'}
    (out/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
    print(json.dumps({k:manifest[k] for k in ['package','sha256','stories_and_encounter_states','pages']},indent=2))


if __name__=='__main__':main()
