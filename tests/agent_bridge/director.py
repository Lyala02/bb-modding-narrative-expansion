"""Batched native gateway/composition/temporary-effect and same-build save test."""
import time
from bb_agent_bridge.files import read, write


def environment(client, session):
    config=read(session/'session.json');actual=client.call('director.environment');write(session/'work-environment.json',actual)
    if config.get('integration_require_quiet_window',False):
        assert not actual['Video']['Fullscreen'] and not actual['Video']['Borderless'] and all(v==0 for v in actual['Audio'].values())
    if config.get('integration_require_display_ack',False):
        print('REVIEW director work environment',flush=True);end=time.monotonic()+900
        while not (session/'work-environment-ack.json').exists():
            if time.monotonic()>end:raise TimeoutError('Human monitor placement pending')
            time.sleep(.3)
        assert read(session/'work-environment-ack.json')['verified']


def run(client,session):
    cases=[]
    def record(name,facts):
        cases.append({'case':name,'passed':True,'facts':facts});write(session/'scenario-progress.json',{'cases':cases})
    def wait(predicate,timeout=240):
        end=time.monotonic()+timeout
        while time.monotonic()<end:
            try:s=client.status()
            except (TimeoutError,FileNotFoundError):
                time.sleep(.3);continue
            if s.get('SettingsVisible') and not s.get('SettingsAnimating'):client.call('settings.accept_defaults')
            if s.get('Stopped'):raise RuntimeError(client.call('jobs.status'))
            if predicate(s):return s
            time.sleep(.3)
        raise TimeoutError(str(client.status()))
    environment(client,session);wait(lambda s:s['Mode']=='menu')
    client.call('campaign.start',{'Ironman':False,'Origin':'scenario.southern_quickstart','Seed':'DIRECTOR011'})
    intro='event.southern_quickstart_scenario_intro'
    wait(lambda s:s['EventID']==intro and s['EventVisible'] and not s['EventAnimating']);client.call('event.choose',{'Event':intro,'Index':0})
    client.wait_ready(180);client.call('director.setup');wait(lambda s:s.get('Day',0)>=5 and s['Ready'])
    client.call('world.pause',{'Paused':True})
    pool=client.call('director.pool');assert len(pool['Gateways'])==5 and not pool['DirectStoryCompetitors'] and pool['PoolSizeBefore']==pool['PoolSizeAfter'] and not pool['TestMode'] and pool['GatewayFailure'] is None
    record('five_native_gateways_and_lazy_views',pool)
    capacity=client.call('director.capacity');assert capacity['FullRefused'] and capacity['FractionalRefused'] and capacity['ExactRoomAccepted'] and capacity['MoneyUnchanged']
    assert capacity['PaidExactlyOnce'] and capacity['GainDelivered']
    record('native_full_fractional_and_exact_resource_capacity_preflight',capacity)
    measurements=[]
    for size in [50,500,5000]:
        started=time.perf_counter();rows=client.call('director.benchmark',{'Size':size});elapsed=time.perf_counter()-started
        assert len(rows)==1 and rows[0]['LibrarySize']==size
        rows[0]['HostRoundTripSeconds']=elapsed
        rows[0]['TimingScope']='Whole native action including bridge polling/IPC; engine clock can remain constant inside a callback.'
        measurements.extend(rows)
    assert [r['LibrarySize'] for r in measurements]==[50,500,5000]
    assert len({r['GatewayScore'] for r in measurements})==1 and measurements[0]['GatewayScore']>0
    record('native_50_500_5000_score_and_selection_timings',measurements)
    prepared=client.call('director.prepare');assert prepared['Pending']['Status']=='prepared'
    client.call('campaign.save',{'Suffix':'DirectorPending'});time.sleep(3)
    epoch=client.status()['Epoch'];client.call('campaign.load',{'Suffix':'DirectorPending'});client.wait_ready(180,after_epoch=epoch)
    assert client.call('director.snapshot')==prepared;record('native_saved_instance_text_components_roles_and_choice_reload',prepared)
    client.call('world.pause',{'Paused':False});assert client.call('director.open')
    ident='event.ne_vignette_quiet_work';wait(lambda s:s['EventID']==ident and s['EventVisible'] and not s['EventAnimating'])
    prompt=client.call('event.inspect');assert len(prompt['Options'])==2
    if read(session/'session.json').get('integration_require_scene_ack',False):
        print('REVIEW director native scene',flush=True);end=time.monotonic()+900
        while not (session/'scene-ack.json').exists():
            if time.monotonic()>end:raise TimeoutError('Native scene inspection pending')
            time.sleep(.3)
        assert read(session/'scene-ack.json')['verified']
    client.call('event.choose',{'Event':ident,'Index':1});wait(lambda s:s['EventID']==ident and s['EventVisible'] and not s['EventAnimating'] and client.call('event.inspect')['Screen']=='rest')
    rested=client.call('director.snapshot');assert rested['Recovery']==prepared['Recovery']+1 and rested['Count']==1 and rested['Pending']['Status']=='completed'
    repeat=client.call('director.repeat');assert repeat['Before']==repeat['After'];record('native_fixed_rest_and_duplicate_answer',repeat)
    client.call('event.choose',{'Event':ident,'Index':0});client.wait_ready(180);client.call('world.pause',{'Paused':True})
    resolved=client.call('director.snapshot');assert resolved['Pending'] is None
    client.call('campaign.save',{'Suffix':'DirectorResolved'});time.sleep(3)
    epoch=client.status()['Epoch'];client.call('campaign.load',{'Suffix':'DirectorResolved'});client.wait_ready(180,after_epoch=epoch)
    assert client.call('director.snapshot')==resolved;write(session/'expected-director-cold.json',resolved)
    record('native_resolved_scene_effect_and_uid_reload',resolved)
    client.call('director.expire');wait(lambda s:s.get('Day',0)>=resolved['Day']+1 and s['Ready'])
    expired=client.call('director.snapshot')
    assert expired['Recovery']==prepared['Recovery'] and expired['Count']==1 and not expired['RestSkill']
    record('native_next_day_rest_expiry',expired)
    return {'schema':1,'all_passed':True,'cases':cases,'fixtures':'Dexterous trait, supplies, accelerated five-day calendar and isolated AI/events; hidden production prepare before native save; synthetic scale definitions. No natural pacing or news/special admission claim.'}
