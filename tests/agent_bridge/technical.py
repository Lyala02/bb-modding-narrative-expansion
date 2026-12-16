"""Whole-mod technical closure: original vignette batch plus real chains/providers/scheduler."""
from pathlib import Path
import importlib.util,statistics,time
from bb_agent_bridge.files import read,write


def run(client,session):
    config=read(session/'session.json')
    source=Path(config['integration_director_scenario'])
    # Freeze the shared scenario too: copying only this entry file is insufficient.
    from bb_agent_bridge.files import sha,copy_verified
    assert sha(source)==config['integration_director_scenario_sha256']
    frozen=session/'director-scenario.py';copy_verified(source,frozen)
    spec=importlib.util.spec_from_file_location('director_scenario',frozen)
    director=importlib.util.module_from_spec(spec);spec.loader.exec_module(director)
    resumed=config.get('integration_resume_ashen',False)
    report=None if resumed else director.run(client,session)
    cases=[] if resumed else list(report['cases'])
    def record(name,facts):
        cases.append({'case':name,'passed':True,'facts':facts});write(session/'scenario-progress.json',{'cases':cases})
    def wait(predicate,timeout=240):
        end=time.monotonic()+timeout
        while time.monotonic()<end:
            try:status=client.status()
            except (TimeoutError,FileNotFoundError):time.sleep(.3);continue
            if status.get('Stopped'):raise RuntimeError(client.call('jobs.status'))
            if predicate(status):return status
            time.sleep(.3)
        raise TimeoutError(str(client.status()))
    def ready():return client.wait_ready(240)
    def advance(day):
        client.call('technical.advance',{'Day':day});wait(lambda s:s.get('Day',0)>=day and s['Ready'],360)
        client.call('world.pause',{'Paused':True})
    def event_ready(ident):return wait(lambda s:s['EventID']==ident and s['EventVisible'] and not s['EventAnimating'])
    def choose(ident,choice):
        index=client.call('technical.choice',{'ID':choice});client.call('event.choose',{'Event':ident,'Index':index});event_ready(ident)
    def close(ident):
        client.call('event.choose',{'Event':ident,'Index':0});ready();client.call('world.pause',{'Paused':True})
    def scene(ident,choice):
        opened=client.call('technical.open',{'ID':ident})
        if not opened:raise AssertionError({'event':ident,'admission':client.call('technical.explain',{'ID':ident})})
        event_ready(ident);choose(ident,choice)
        shown=client.call('event.inspect');assert 'conversation breaks off' not in shown['Text'] and 'conversation ends before' not in shown['Text']
        close(ident);return shown

    if resumed:
        director.environment(client,session)
        expected=Path(config['integration_expected']);assert sha(expected)==config['integration_expected_sha256']
        client.call('campaign.load',{'Suffix':'TechnicalAshen'});client.wait_ready(240,after_epoch=0)
        state=client.call('technical.snapshot');assert state==read(expected)
        record('independent_native_ashen_checkpoint_continuation',state)
    else:
        # Host timings are explicit upper bounds, with separate noop controls.
        # The preceding resolved scene established a real quiet period; the plugin
        # explicitly clears it for each synthetic scale's positive control.
        noop=[]
        for _ in range(3):
            start=time.perf_counter();assert client.call('technical.noop');noop.append(time.perf_counter()-start)
        measurements=[]
        for size in (50,500,5000):
            samples=[];native=[]
            for _ in range(3):
                start=time.perf_counter();row=client.call('technical.benchmark',{'Size':size});elapsed=time.perf_counter()-start
                assert row['Rows'][0]['GatewayScore']==6 and row['Rows'][0]['Evaluated']==size*3
                assert row['Rows'][0]['ProviderQueries']==0 and elapsed<2.0
                samples.append(elapsed);native.append(row)
            measurements.append({'size':size,'hostUpperBoundSeconds':samples,'medianHostUpperBoundSeconds':statistics.median(samples),'native':native})
        record('native_scale_upper_bounds_and_overhead_controls',{'noopSeconds':noop,'sizes':measurements,'hostBudgetSecondsPerThreeSweeps':2.0,
            'scope':'Whole synchronous native action including host polling/IPC, not frame time. Noop is reported separately; subtracting it is not an exact engine timer.'})

        seeded=client.call('technical.seed');record('native_audit_roster_fixture',seeded)
        currency=client.call('technical.currency');assert all(currency.values())
        record('native_shared_and_older_currency_f32_refusal_and_exact_delivery',currency)
        refs=read(Path(config['integration_native_refs']))
        assert sha(Path(config['integration_native_refs']))==config['integration_native_refs_sha256']
        references=client.call('technical.refs',{'Rows':refs});assert references['Constructors']==len(refs) and references['EffectSelector']
        record('native_declared_resource_identity_and_effect_namespace',references)
        battle=client.call('technical.battle');wait(lambda s:s['Mode']=='tactical');ready()
        providers=client.call('technical.providers')
        assert providers['FirstKill'] and providers['SharedBattle'] and providers['Memory'] and providers['NativeBattleFresh']
        assert not providers['ExplicitObserved'] and providers['Counter']>=1 and providers['CompanyBattles']==battle['Before']+1
        record('actual_native_battle_public_dcd_dcp_context_and_explicit_award_refusal',providers)
        advance(130);assert client.call('technical.old_context')['Rejected']
        location=client.call('technical.qualify');record('native_day_and_chain_prerequisite_fixtures',location)
        # Actual choice handlers, inherited native screens, chain ledgers and public rewards.
        scene('event.ne_ashen_discovery','Investigate')
        early=client.call('technical.explain',{'ID':'event.ne_ashen_trial'});assert early['Reason']=='chain_earliest'
        blockers=client.call('technical.blockers');assert blockers=={'Contract':'chain_active_contract','Escort':'chain_escorting','Battle':'chain_recent_battle','Unblocked':'eligible'}
        record('native_director_declared_blockers_with_controlled_world_queries',blockers)
        day=client.status()['Day'];advance(day+23);client.call('technical.position');client.call('world.pause',{'Paused':False})
        late=client.call('technical.explain',{'ID':'event.ne_ashen_trial'});assert late['Reason']=='eligible' and late['UrgencyStage']==5 and late['GatewayScore']==400
        record('native_director_late_chain_urgency_and_ordinary_priority_cap',late)
        scene('event.ne_ashen_trial','Candidate1')
        state=client.call('technical.snapshot');assert state['Stories']['Ashen']['Status']=='success' and state['Swords']==1
        record('native_director_ashen_earliest_resolution_and_unique_item',state)
        client.call('campaign.save',{'Suffix':'TechnicalAshen'});time.sleep(3)
        epoch=client.status()['Epoch'];client.call('campaign.load',{'Suffix':'TechnicalAshen'});client.wait_ready(240,after_epoch=epoch)
        assert client.call('technical.snapshot')==state
        record('native_chain_state_reward_and_recipient_reload',state)
    scene('event.ne_tale_discovery','Investigate')
    advance(client.status()['Day']+1)
    scene('event.ne_tale_investigation','Follow')
    scene('event.ne_tale_commitment','Candidate1')
    advance(client.status()['Day']+1)
    scene('event.ne_tale_finale','Reject')
    state=client.call('technical.snapshot')
    assert state['Stories']['Tale']['Status']=='success' and any(p['LastTale'] for p in state['People'])
    record('native_director_last_tale_order_claim_and_public_reward',state)
    # Court prerequisites age through actual world updates; the reward must have eight real obituaries.
    scene('event.ne_ninth_rumor','Pursue')
    advance(client.status()['Day']+3);client.call('technical.night')
    wait(lambda s:s['Ready'] and client.call('technical.light')['Night']);client.call('technical.position')
    before=client.call('technical.snapshot')
    scene('event.ne_ninth_court','Accept')
    state=client.call('technical.snapshot')
    assert state['Stories']['Ninth']['Status']=='success' and state['NativeFallen']==before['NativeFallen']+8
    assert len(state['People'])==len(before['People'])-8 and sum(p['Ninth'] for p in state['People'])==1
    record('native_director_court_fixed_donors_and_actual_archives',state)
    # This fixture supplies the habitat prerequisite; receiving the letter uses its real choice.
    craft=client.call('technical.old_craft');assert craft=={'Stage':'Fish','Bucket':'continuation'}
    scene('event.ne_old_craft_road','TakeLetter')
    state=client.call('technical.snapshot');assert state['OldCraft']['Letter']
    record('native_old_craft_continuation_classification_and_letter_receipt',state)
    clearance_source=Path(config['integration_scheduler_clearance'])
    assert sha(clearance_source)==config['integration_scheduler_clearance_sha256']
    clearance_frozen=session/'scheduler-clearance.nut';copy_verified(clearance_source,clearance_frozen)
    clearance_code=clearance_frozen.read_text(encoding='utf-8')
    for kind in ('ordinary','news','post_battle','special'):
        clearance=client.call('dev.eval',{'Code':clearance_code});assert clearance['HostilesAfter']==0,clearance
        client.call('world.pause',{'Paused':False})
        if clearance['NativeClock']<5.0:time.sleep(6)
        picked=client.call('technical.scheduler',{'Kind':kind});picked['Clearance']=clearance
        selected=picked['Selected'];assert selected,picked
        if kind=='ordinary':assert selected.startswith('event.ne_vignette_')
        else:assert selected=='event.ne_technical_scheduler'
        event_ready(selected);client.call('event.choose',{'Event':selected,'Index':0})
        if kind=='ordinary':event_ready(selected);close(selected)
        else:ready();client.call('world.pause',{'Paused':True})
        record('native_scheduler_'+kind+'_coexistence',picked)
    client.call('world.pause',{'Paused':True});final=client.call('technical.snapshot')
    client.call('campaign.save',{'Suffix':'TechnicalResolved'});time.sleep(3)
    epoch=client.status()['Epoch'];client.call('campaign.load',{'Suffix':'TechnicalResolved'});client.wait_ready(240,after_epoch=epoch)
    assert client.call('technical.snapshot')==final
    write(session/'expected-technical-cold.json',final)
    record('native_all_chain_and_provider_state_warm_reload',final)
    return {'schema':1,'all_passed':True,'cases':cases,'fixtures':'Controlled roster, stats, public milestone prerequisites, accelerated calendar, isolated AI/events, forced native combat kill, habitat prerequisite and controlled native selector inputs. Full real choice handlers and native save/load; no natural pacing/art approval.'}
