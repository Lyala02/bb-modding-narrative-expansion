"""Actual paid training, recovery, fatality and dismissal on one Ironman timeline."""
import time
from bb_agent_bridge.files import write


def run(client,session):
    cases=[]
    def record(name,facts):
        cases.append({'case':name,'passed':True,'facts':facts});write(session/'scenario-progress.json',{'cases':cases})
    def wait(predicate,timeout=180):
        end=time.monotonic()+timeout
        while time.monotonic()<end:
            try:s=client.status()
            except (FileNotFoundError,TimeoutError):time.sleep(.3);continue
            if s.get('SettingsVisible') and not s.get('SettingsAnimating'):client.call('settings.accept_defaults')
            if s.get('Stopped'):raise RuntimeError(client.call('jobs.status'))
            if predicate(s):return s
            time.sleep(.3)
        raise TimeoutError(str(client.status()))
    def ready():return wait(lambda s:s['Ready'])
    def review(label):
        marker=session/('review-'+label+'.json');ack=session/('review-'+label+'-ack.json')
        write(marker,{'surface':label,'ack':ack.name});print('REVIEW',label,flush=True)
        end=time.monotonic()+900
        while not ack.exists():
            if time.monotonic()>end:raise TimeoutError('Screenshot review not acknowledged: '+label)
            time.sleep(.3)
    def event_ready(ident):return wait(lambda s:s['EventID']==ident and s['EventVisible'] and not s['EventAnimating'])
    wait(lambda s:s['Mode']=='menu');client.call('campaign.start',{'Ironman':True,'Seed':'PERSONALIRON'})
    wait(lambda s:s['EventVisible'] and not s['EventAnimating'])
    client.call('event.choose',{'Event':'event.southern_quickstart_scenario_intro','Index':0});ready()
    client.call('world.pause',{'Paused':True});client.call('audit.initialize');client.call('audit.road')
    prepared=client.call('audit.personal_prepare');record('native_water_skin_recovery_and_lifetime_injury_retention',prepared)
    client.call('world.pause',{'Paused':False});ident='event.ne_shield_and_door';client.call('audit.event',{'ID':ident});event_ready(ident)
    review('training')
    index=client.call('audit.choice_index',{'ID':'Learn'});client.call('event.choose',{'Event':ident,'Index':index});event_ready(ident)
    shown=client.call('event.inspect');assert 'Shield Drill' in shown['Text']
    index=client.call('audit.choice_index',{'ID':'Close'});client.call('event.choose',{'Event':ident,'Index':index});ready();client.call('world.pause',{'Paused':True})
    learned=client.call('audit.personal_training')
    assert learned['Money']==prepared['Before']['Money']-150 and learned['Cost']==prepared['Before']['Cost']-3
    assert learned['TeacherAward'] and learned['LearnerAward'] and learned['Row']['Status']=='earned'
    assert learned['Row']['TeacherUID']==prepared['Teacher']
    record('native_ironman_paid_training_exact_cost_and_owner',learned)
    native=client.call('campaign.autosave')['Name'];time.sleep(3);epoch=client.status()['Epoch']
    client.call('campaign.load_native',{'Name':native});wait(lambda s:s['Ready'] and s['Epoch']>epoch)
    assert client.call('audit.personal_training')==learned
    record('native_ironman_training_recovery_reload',learned)
    battle=client.call('audit.personal_battle');wait(lambda s:s['Mode']=='tactical')
    wait(lambda s:client.call('audit.personal_phase')==1);review('fatality-battle')
    client.call('audit.personal_finish');ready()
    args={'Learner':prepared['Learner'],'Former':prepared['Former']}
    archives=client.call('audit.personal_archives',args)
    assert archives['NativeFallen']==battle['Fallen']+1 and archives['Fallen']['UID']==prepared['Learner']
    assert archives['Fallen']['CurrentPermanentInjuries']==[] and archives['Fallen']['Counters']['permanent_injuries']==prepared['Before']['Permanent']
    assert archives['Company']['fallen']==battle['Before']['fallen']+1 and archives['Company']['battles']==battle['Before']['battles']+1
    record('native_ironman_trained_recovered_fallen_company_and_personal',archives)
    # The battle itself creates this native Ironman checkpoint. Do not replace it.
    time.sleep(3);epoch=client.status()['Epoch'];client.call('campaign.load_native',{'Name':native})
    wait(lambda s:s['Ready'] and s['Epoch']>epoch)
    loaded=client.call('audit.personal_archives',args);assert loaded==archives
    record('actual_engine_battle_autosave_retains_fallen_and_training',loaded)
    client.call('dev.js',{'Code':'var previous=CharacterScreen.prototype.show; CharacterScreen.prototype.show=function(){window.agentAuditCharacter=this;return previous.apply(this,arguments);};return true;'})
    client.script('::World.State.showCharacterScreen();return true;');time.sleep(2)
    client.call('ui.click',{'Selector':'.dcd-entry-button'});time.sleep(.7)
    review('living-dossier')
    dismissed=client.call('audit.personal_dismiss');assert dismissed['Success'] and dismissed['Committed']
    client.script('::World.State.character_screen_onClosePressed();return true;');ready()
    final=client.call('audit.personal_archives',args)
    assert len(final['Roster'])==1 and final['Former']['UID']==prepared['Former'] and final['NativeFallen']==archives['NativeFallen']
    assert final['Company']['dismissed']==archives['Company']['dismissed']+1
    record('native_confirmed_dismissal_with_separate_former_and_fallen',final)
    client.call('campaign.autosave');time.sleep(3)
    write(session/'expected-personal-cold.json',{'args':args,'state':final,'native':native})
    write(session/'cold-checkpoint.json',{'filename':native+'.sav'})
    return {'schema':1,'all_passed':True,'cases':cases,'fixtures':'Native equipment/injury/old-age/Water Skin supplied; public Veteran prerequisite and upkeep crowns supplied; forced tactical fatality and enemy deaths. Actual training payment, native cleanup, archives and engine saves. No natural pacing/balance claim.'}
