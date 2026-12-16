"""Review the real MSU controls, then author a few populated current-build saves."""
import importlib.util
from pathlib import Path
from bb_agent_bridge.files import read,write,sha,copy_verified
from bb_agent_bridge.suite import require_passed


def run(client,session):
    source=Path(read(session/'scenario-source.json')['original']).parent
    frozen=session/'scenario-components';frozen.mkdir();hashes={};cases=[]
    for name in ('review','showcase'):
        target=frozen/(name+'.py');copy_verified(source/target.name,target);hashes[target.name]=sha(target)
    write(session/'scenario-components.json',hashes)
    for name in ('review','showcase'):
        spec=importlib.util.spec_from_file_location('final_review_'+name,frozen/(name+'.py'))
        module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
        report=require_passed(module.run(client,session));write(session/(name+'-stage.json'),report);cases.extend(report['cases'])
    return {'schema':1,'all_passed':True,'cases':cases,'fixtures':'Optional review companion, detached prose/art catalogue and explicit synthetic populated review saves. See the two retained stage receipts. Not earned progression or human art approval.'}
