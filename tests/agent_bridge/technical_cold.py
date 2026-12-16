"""Independent exact-package cold continuation of the technical audit."""
import time,statistics
from pathlib import Path
from bb_agent_bridge.files import read,write,sha,copy_verified

def run(client,session):
    config=read(session/'session.json');actual=client.call('director.environment');write(session/'work-environment.json',actual)
    assert not actual['Video']['Fullscreen'] and not actual['Video']['Borderless'] and all(v==0 for v in actual['Audio'].values())
    if config.get('integration_require_display_ack'):
        print('REVIEW cold technical work environment',flush=True);deadline=time.monotonic()+900
        while not (session/'work-environment-ack.json').exists():
            if time.monotonic()>deadline:raise TimeoutError('Manual placement pending')
            time.sleep(.3)
        assert read(session/'work-environment-ack.json')['verified']
    source=Path(config['integration_expected']);assert sha(source)==config['integration_expected_sha256'];copy_verified(source,session/'expected-technical-cold.json')
    client.call('campaign.load',{'Suffix':'TechnicalResolved'});client.wait_ready(240,after_epoch=0)
    actual=client.call('technical.snapshot');assert actual==read(source)
    cases=[{'case':'independent_native_all_chain_rewards_people_archives_and_company_cold_load','passed':True,'facts':actual}]
    probe=Path(config['integration_performance']);assert sha(probe)==config['integration_performance_sha256']
    frozen=session/'technical-performance.nut';copy_verified(probe,frozen);template=frozen.read_text(encoding='utf-8')
    measurements=[]
    for mode in ('provider','ineligible'):
        for size in (50,500,5000):
            samples=[];rows=[]
            code=template.replace('__SIZE__',str(size)).replace('__MODE__',mode)
            for _ in range(3):
                start=time.perf_counter();row=client.call('dev.eval',{'Code':code});elapsed=time.perf_counter()-start
                assert row['GatewayScore']==(6 if mode=='provider' else 0),row
                assert row['Measurement']['Evaluated']==size*3 and 0<row['Measurement']['ProviderQueries']<=row['Roster']*3,row
                assert row['PersistentFlagsUnchanged'] and elapsed<2.0,row
                samples.append(elapsed);rows.append(row)
            measurements.append({'mode':mode,'size':size,'hostUpperBoundSeconds':samples,'medianHostUpperBoundSeconds':statistics.median(samples),'native':rows})
    assert client.call('technical.snapshot')==actual
    cases.append({'case':'native_provider_and_ineligible_scale_bounds_without_persistent_growth','passed':True,'facts':measurements})
    return {'schema':1,'all_passed':True,'cases':cases,'performanceScope':'Repeated whole-action host upper bounds including IPC, real public counters, controlled cloned definitions. No frame-time claim; temporary cooldown changes restored; all campaign flags unchanged.'}
