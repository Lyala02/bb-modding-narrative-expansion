"""Catalogue diversity and controlled pacing model; not native playtest evidence."""
from pathlib import Path
from collections import Counter
import argparse
import json
import random
import sys
import compile_content as compiler
import story_director_content as director
import vignette_review
import director_simulation

ROOT=Path(__file__).resolve().parents[1]


def simulate(config, size, draws, seed, vanilla_score, availability=None):
    """Half-day opportunities; fixed populated buckets, separate internal draw stream."""
    random_global=random.Random(seed);random_internal=random.Random(seed+1)
    names=list(director.BUCKETS);counts=Counter();last={};last_ne=-1000
    story_days=[-1000.0]*size;selected=Counter();families=[]
    for tick in range(draws):
        day=tick*.5
        eligible={name:data['score'] for name,data in config['buckets'].items()
                  if (availability is None or availability.get(name,True)) and day-last_ne>=config['global_cooldown_days'] and day-last.get(name,-1000)>=data['cooldown_days']}
        available=None
        if 'vignette' in eligible:
            available=[i for i,shown in enumerate(story_days) if day-shown>=28]
            if not available:del eligible['vignette']
        pick=random_global.randrange(vanilla_score+sum(eligible.values()))
        winner='vanilla'
        if pick>=vanilla_score:
            pick-=vanilla_score
            for name in names:
                if name not in eligible:continue
                if pick<eligible[name]:winner=name;break
                pick-=eligible[name]
        counts[winner]+=1
        if winner!='vanilla':last_ne=day;last[winner]=day
        if winner=='vignette':
            story=random_internal.choice(available);story_days[story]=day;selected[story]+=1
            families.append(story%8)
    return {'librarySize':size,'counts':dict(sorted(counts.items())),
            'vanillaShare':counts['vanilla']/draws,'vignetteShare':counts['vignette']/draws,
            'uniqueVignettesSeen':len(selected),'unselectedVignettes':size-len(selected),
            'adjacentSyntheticFamilyRepeats':sum(a==b for a,b in zip(families,families[1:]))}


def report(args):
    if not 100 <= args.draws <= 100000 or not 1 <= args.vanilla_score <= 100000:
        raise ValueError('Use 100..100000 draws and vanilla score 1..100000')
    code,catalogue=director.compile_catalog(ROOT,vars(compiler),compiler.resource_index(ROOT,args.game_data)|compiler.local_event_images(ROOT))
    director.synchronize(ROOT,code,True,compiler.fail)
    config=compiler.read_json(ROOT/'content/story_director.json')
    vignettes=[compiler.read_json(path) for path in sorted((ROOT/'content/vignettes').glob('*.json'))]
    distributions={key:dict(sorted(Counter(row[key] for row in vignettes).items())) for key in ('family','rarity')}
    distributions['tags']=dict(sorted(Counter(tag for row in vignettes for tag in row['tags']).items()))
    distributions['effects']=dict(sorted(Counter(effect['id'] for row in vignettes for choice in row['choices'] for effect in choice['effects']).items()))
    simulations=[simulate(config,size,args.draws,args.seed,args.vanilla_score) for size in (50,500,5000)]
    invariant=all(row['counts']==simulations[0]['counts'] for row in simulations)
    contexts=[]
    for roster in (2,8,20):
        for dcd in (False,True):
            availability={'major':dcd or roster>=6,'continuation':dcd,'adventure':dcd,'character':dcd,'vignette':True}
            cases=[simulate(config,size,min(args.draws,2000),args.seed,args.vanilla_score,availability) for size in (50,500,5000)]
            contexts.append({'rosterAssumption':roster,'dcdPresentAssumption':dcd,'availabilityAssumption':availability,
                             'contentVolumeInvariant':all(r['counts']==cases[0]['counts'] for r in cases),'runs':cases})
    output={'schema':2,'provesNativeGameplay':False,'catalogue':catalogue,'diversity':distributions,
            'editorial':vignette_review.review(vignettes,compiler.read_json(ROOT/'content/vignette_components.json')['components']),
            'chainWindows':director_simulation.chain_windows(config),
            'baselineChainWindows':director_simulation.chain_windows(config,profile='baseline_six'),
            'starvation':director_simulation.starvation((50,500,5000)),
            'contextStress':{'limitations':'Synthetic availability bounds, not predictions of individual DCD/native qualifications. Public-provider and roster predicates are tested separately in production Squirrel fixtures.','runs':contexts},
            'simulation':{'model':'controlled half-day opportunities; all five buckets populated; actual configured quiet periods; 28-day synthetic vignette cooldown; separate global/internal RNG streams',
                          'limitations':'Not an engine event-rate prediction. No origin, DCD eligibility, authored once-only depletion, actual vanilla mix, chain timing, natural prose quality or native frame-time claim.',
                          'draws':args.draws,'seed':args.seed,'vanillaScoreAssumption':args.vanilla_score,
                          'contentVolumeInvariant':invariant,'runs':simulations}}
    if not invariant or not all(r['contentVolumeInvariant'] for r in contexts):raise ValueError('Content volume unexpectedly inflated the controlled gateway model')
    target=args.output.resolve()
    if not target.is_relative_to((ROOT/'artifacts').resolve()):raise ValueError('Report must stay inside the owning artifacts directory')
    target.parent.mkdir(parents=True,exist_ok=True)
    target.write_bytes((json.dumps(output,indent=2)+'\n').encode())
    print('PASS director catalogue/pacing report: 50/500/5000 invariant; synthetic model only')
    print(target)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--game-data',type=Path,required=True)
    parser.add_argument('--output',type=Path,default=ROOT/'artifacts/director-report.json')
    parser.add_argument('--draws',type=int,default=10000)
    parser.add_argument('--seed',type=int,default=100)
    parser.add_argument('--vanilla-score',type=int,default=200)
    try:report(parser.parse_args())
    except (ValueError,OSError) as error:parser.exit(1,str(error)+'\n')


if __name__=='__main__':main()
