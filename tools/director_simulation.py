"""Conditional timing model. Constants mirror tested pure director rules, not engine rates."""
import random
import statistics


# Freeze the scope of the pre-expansion regression. Adding a family must not
# silently change the load behind its established 85% conditional target.
BASELINE_CHAIN_FAMILIES = (
    'chain_ashen_oath', 'chain_last_tale', 'chain_later_oath',
    'chain_ninth_seat', 'chain_posted_account', 'chain_waystone',
)


def chain_windows(config, seeds=100, profile='expanded_capacity'):
    if profile not in ('baseline_six', 'expanded_capacity'):
        raise ValueError('Unknown continuation timing profile: ' + profile)
    chains = {}
    for row in config['stories']:
        if row['bucket'] == 'continuation':
            # One representative step per family, all enter waiting on synthetic day 10.
            chains.setdefault(row['family'], row)
    if profile == 'baseline_six':
        missing = set(BASELINE_CHAIN_FAMILIES) - chains.keys()
        if missing:
            raise ValueError('Missing baseline continuation families: ' + ', '.join(sorted(missing)))
        chains = {name: row for name, row in chains.items() if name in BASELINE_CHAIN_FAMILIES}
    runs = []
    for vanilla in (100, 300, 600):
        for blocked_days in (0, 20):
            latencies, missed, expired, inside = [], 0, 0, 0
            for seed in range(seeds):
                rng = random.Random(seed)
                waiting = dict(chains); last_ne=-1000; last_bucket={}; quiet_until=0
                for tick in range(720):
                    day=tick*.5
                    available=[]
                    for name, row in list(waiting.items()):
                        if 'expires_after_days' in row and day>10+row['expires_after_days']:
                            expired+=1;del waiting[name];continue
                        if day>=10+row['earliest_after_days']+blocked_days:
                            late=day-10-row['preferred_after_days']
                            tier=min(4, 1+int(late)//row['urgency_step_days']) if late>0 else 0
                            rarity={'common':100,'uncommon':40,'rare':10,'very_rare':2}[row['rarity']]
                            available.append((name,row,rarity*(1+tier)))
                    stage=max((min(5,1+int((day-10-r['earliest_after_days'])*4/max(1,r['preferred_after_days']-r['earliest_after_days']))) for _,r,_ in available),default=0)
                    weights={}
                    for bucket, data in config['buckets'].items():
                        gap=1 if bucket=='continuation' and stage>=3 else config['global_cooldown_days']
                        if day-last_ne<gap or day-last_bucket.get(bucket,-1000)<data['cooldown_days']:
                            continue
                        if not (bucket=='continuation' and stage>=3) and day<quiet_until:
                            continue
                        if bucket=='continuation' and not available:
                            continue
                        weights[bucket]=min(400,data['score']*(4*2**stage if bucket=='continuation' else 1))
                    pick=rng.randrange(vanilla+sum(weights.values()))
                    if pick<vanilla:
                        continue
                    pick-=vanilla;winner=None
                    for bucket,weight in weights.items():
                        if pick<weight:
                            winner=bucket;break
                        pick-=weight
                    last_ne=day;last_bucket[winner]=day
                    quiet_until=day+config['global_cooldown_days']+(2 if winner in ('major','continuation') else 0)
                    if winner=='continuation':
                        pick=rng.randrange(sum(weight for _,_,weight in available))
                        for name,row,weight in available:
                            if pick<weight:
                                inside+=day<=10+row['preferred_after_days']+blocked_days
                                latencies.append(day-(10+row['earliest_after_days']+blocked_days));del waiting[name];break
                            pick-=weight
                missed+=len(waiting)
            ordered=sorted(latencies)
            runs.append({'vanillaScore':vanilla,'blockedDaysAfterEarliest':blocked_days,'seeds':seeds,
                         'delivered':len(latencies),'undelivered':missed,'expired':expired,
                         'missedPreferredWindow':len(latencies)-inside,
                         'fractionWithinPreferredWindow':inside/(len(chains)*seeds),
                         'medianUnblockedWaitDays':statistics.median(latencies) if latencies else None,
                         'p95UnblockedWaitDays':ordered[min(len(ordered)-1,int(len(ordered)*.95))] if ordered else None,
                         'maximumUnblockedWaitDays':max(latencies) if latencies else None})
    return {'profile':profile,'families':list(chains),'familyCount':len(chains),
            'acceptance':'At least 85% within preferred windows and no undelivered/expired continuations.' if profile=='baseline_six' else 'All delivered without expiry in this bounded overload model; preferred-window misses and wait distributions are disclosed, not waived native deadlines.',
            'assumptions':'360 days; half-day opportunities; one representative continuation per selected semantic family starts waiting day 10; other buckets populated; native vanilla score held fixed; declared earliest/preferred/expiry; five urgency stages with 400 score cap; stage 3+ one-day global relief; bucket gaps retained.',
            'limitations':'Synthetic simultaneous backlog, not natural campaign eligibility or a delivery guarantee. Omits actor/terrain/provider gates, shared schema-2 scene spacing, family/template/participant penalties and once-only depletion of competing buckets. Some old family stages cannot coexist. Preferred dates are urgency targets; blocked cases age urgency while blocked and shift only the reported preferred deadline.',
            'notNativeTimingEvidence':True,'runs':runs}


def starvation(sizes, bucket_draws=100):
    result=[]
    for size in sizes:
        for rarity,weight in (('common',100),('uncommon',40),('rare',10),('very_rare',2)):
            probability=weight/(100*(size-1)+weight)
            result.append({'librarySize':size,'candidateRarity':rarity,'otherCandidates':'common, constantly eligible',
                           'conditionalBucketDraws':bucket_draws,'probabilityUnseen':(1-probability)**bucket_draws})
    return result
