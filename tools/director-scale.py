"""Compile/load 50, 500 and 5000 synthetic definitions. No native frame-time claim."""
from pathlib import Path
import argparse
import copy
import hashlib
import json
import shutil
import subprocess
import time
import compile_content as api
import story_director_content as compiler

ROOT = Path(__file__).resolve().parents[1]


def checked(command, marker=None, timeout=180):
    result = subprocess.run([str(v) for v in command], capture_output=True, text=True, timeout=timeout)
    output = result.stdout + result.stderr
    if result.returncode or any(s in output.lower() for s in ('an error', 'compile error')) or marker and marker not in output:
        raise ValueError('Scale probe failed: ' + output[-3000:])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--sq', type=Path, required=True)
    parser.add_argument('--game-data', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args(); root=args.output.resolve()
    if root.exists() or not root.is_relative_to((ROOT/'artifacts').resolve()):
        parser.error('Choose a fresh directory inside owning artifacts/')
    root.mkdir(parents=True)
    source_files = [p for d in ('tools', 'mod', 'content') for p in (ROOT/d).rglob('*') if p.is_file() and p.suffix in ('.py', '.nut', '.json')]
    hashes = {p.relative_to(ROOT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in source_files}
    resources = api.resource_index(ROOT, args.game_data) | api.local_event_images(ROOT)
    prototype = api.read_json(ROOT/'content/vignettes/quiet_work.json'); results=[]
    for size in (50, 500, 5000):
        dest=root/str(size);dest.mkdir();shutil.copytree(ROOT/'content', dest/'content')
        folder=dest/'content/vignettes'
        for path in folder.glob('*.json'): path.unlink()
        for i in range(size):
            row=copy.deepcopy(prototype);row['id']='event.ne_vignette_scale_'+str(i);row['title']='Synthetic scale '+str(i)
            row['choices'][0]['text']+=' Synthetic validation case '+str(i)+'.'
            (folder/(str(i)+'.json')).write_bytes((json.dumps(row)+'\n').encode())
        start=time.monotonic();code,_=compiler.compile_catalog(dest,vars(api),resources);compiler.synchronize(dest,code,False,api.fail)
        compiled=dest/'catalogue.cnut';checked([args.sq,'-c','-o',compiled,dest/compiler.TARGET])
        if not compiled.is_file() or not compiled.stat().st_size: raise ValueError('Missing compiled catalogue')
        smoke=dest/'load.nut'
        smoke.write_bytes(('::NarrativeExpansion <- {MH={function hook(path,callback){}}};\n'
            +'dofile('+json.dumps((dest/compiler.TARGET).as_posix())+');\n'
            +'dofile('+json.dumps((ROOT/'mod/narrative_expansion_stage1/integration/director.nut').as_posix())+');\n'
            +'if(::NarrativeExpansion.Director.Vignettes.len()!='+str(size)+')throw "index size";\n'
            +'print("PASS scale '+str(size)+'\\n");\n').encode())
        checked([args.sq,smoke],'PASS scale '+str(size))
        results.append({'vignettes':size,'jsonCompiled':True,'squirrelCompiled':True,'productionIndexLoaded':True,
                        'sourceBytes':len(code.encode()),'compileLoadSeconds':round(time.monotonic()-start,3)})
        print('PASS scale',size,flush=True)
    if hashes != {name:hashlib.sha256((ROOT/name).read_bytes()).hexdigest() for name in hashes}:
        raise ValueError('Source changed during scale probe')
    (root/'report.json').write_bytes((json.dumps({'nativeFrameTiming':False,'sourceHashes':hashes,'results':results},indent=2)+'\n').encode())


if __name__ == '__main__': main()
