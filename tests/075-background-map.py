"""Check installed native and actual NE background IDs against the explicit table."""
from pathlib import Path
from collections import Counter
import argparse,json,re
ROOT=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--reference',type=Path,default=ROOT/'artifacts/reference')
REFERENCE=parser.parse_args().reference/'ninth075'
source=(ROOT/'mod/narrative_expansion_stage1/core/ninth_ledger.nut').read_text()
entries=[(name,family) for family,body in re.findall(r'(war|hunt|labour|counsel)=\[([^\]]*)\]',source) for name in re.findall(r'"([^"]+)"',body)]
counts=Counter(name for name,family in entries)
duplicates=sorted(name for name,count in counts.items() if count!=1)
if duplicates:raise ValueError('Backgrounds must belong to exactly one explicit family: '+', '.join(duplicates))
mapping=dict(entries)
inventory=json.loads((REFERENCE/'inventory.json').read_text())
backgrounds={Path(row['path']).stem:row for row in inventory if '/backgrounds/' in row['path']}
def resolve(name,seen=()):
    if name=='character_background':return None
    if name in seen:raise ValueError('Native background inheritance cycle')
    row=backgrounds[name]
    if row['ids']:return row['ids'][0]
    text=(REFERENCE/row['path']).with_suffix('.nut').read_text()
    parent=re.search(r'inherit\("scripts/skills/backgrounds/([^"]+)"',text)
    if not parent:raise ValueError('Unknown native background parent: '+name)
    return resolve(parent[1],seen+(name,))
rows=[]
for name,row in backgrounds.items():
    identifier=resolve(name)
    if identifier is None:continue
    key=identifier.removeprefix('background.')
    if key not in mapping:raise ValueError('Unmapped actual native ID: '+identifier)
    rows.append({'path':row['path'].removesuffix('.cnut'),'sha256':row['sha256'],'id':identifier,'family':mapping[key]})
ne_ids={}
for path in sorted((ROOT/'mod/scripts/skills/backgrounds').glob('*.nut')):
    identifiers=re.findall(r'this\.m\.ID\s*=\s*"(background\.[^"]+)"',path.read_text(encoding='utf-8'))
    if len(identifiers)!=1:raise ValueError('Expected one actual NE background ID in '+path.name)
    identifier=identifiers[0]
    if identifier in ne_ids:raise ValueError('Duplicate actual NE background ID: '+identifier)
    ne_ids[identifier]=path.name
    if counts[identifier.removeprefix('background.')]!=1:raise ValueError('Unmapped actual NE ID: '+identifier)
for name,family in {'ne_siege_sapper':'labour','ne_disgraced_bailiff':'counsel','ne_broken_banner_veteran':'war'}.items():
    if 'background.'+name not in ne_ids or mapping.get(name)!=family:raise ValueError('Wrong personal-background soul family: '+name)
coverage=ROOT/'coverage/ninth-background-families-0.7.5.json'
expected={'version':'0.7.5','rule':'Explicit native IDs; shared native companion ID belongs to War. Inherited southern variants retain their actual parent ID.','rows':rows}
if coverage.exists():assert json.loads(coverage.read_text())==expected,'Background coverage drift'
else:raise ValueError('Missing reviewed background coverage')
print(f'PASS ninth075 backgrounds: {len(rows)} native scripts / {len(set(row["id"] for row in rows))} actual IDs, plus all {len(ne_ids)} actual NE backgrounds')
