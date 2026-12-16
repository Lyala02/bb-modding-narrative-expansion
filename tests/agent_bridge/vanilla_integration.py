"""Real native class getters, teaching effects and serialization; two origins."""
import time
from bb_agent_bridge.files import write,read
from bb_agent_bridge.client import ActionError


def run(client, session):
    cases=[]
    def record(name,facts):
        cases.append({'case':name,'passed':True,'facts':facts});write(session/'scenario-progress.json',{'cases':cases})
    def wait(predicate,timeout=180):
        end=time.monotonic()+timeout
        while time.monotonic()<end:
            try:state=client.status()
            except (FileNotFoundError,TimeoutError):time.sleep(.25);continue
            if state.get('SettingsVisible') and not state.get('SettingsAnimating'):client.call('settings.accept_defaults')
            if predicate(state):return state
            time.sleep(.25)
        raise TimeoutError(str(client.status()))
    def ready():return client.wait_ready(180)
    wait(lambda s:s['Mode']=='menu')
    config=read(session/'session.json');environment=client.call('integration.environment');write(session/'work-environment.json',environment)
    if config.get('integration_require_quiet_window',False):
        assert not environment['Video']['Fullscreen'] and not environment['Video']['Borderless'] and all(v==0 for v in environment['Audio'].values())
    if config.get('integration_require_display_ack',False):
        print('REVIEW work environment',flush=True);end=time.monotonic()+900
        while not (session/'work-environment-ack.json').exists():
            if time.monotonic()>end:raise TimeoutError('Requested display setup not acknowledged')
            time.sleep(.3)
        assert read(session/'work-environment-ack.json')['verified']
    def start(origin,intro):
        wait(lambda s:s['Mode']=='menu');client.call('integration.menu_reset')
        client.call('campaign.start',{'Ironman':False,'Seed':'VANILLAINTEGRATION','Origin':origin})
        wait(lambda s:s['EventID']==intro and s['EventVisible'] and not s['EventAnimating'])
        client.call('event.choose',{'Event':intro,'Index':0});ready();client.call('world.pause',{'Paused':True})
    def lesson(ident,flag):
        before=next(r for r in client.call('integration.snapshot') if r['Role']=='apprentice')
        client.call('world.pause',{'Paused':False});client.call('integration.fire',{'ID':ident})
        wait(lambda s:s['EventID']==ident and s['EventVisible'] and not s['EventAnimating'])
        # Native lesson start screens apply the effects; choose only to close.
        observed=client.call('integration.snapshot');after=next(r for r in observed if r['Role']=='apprentice')
        assert after[flag] and not before[flag]
        if flag=='Learned':assert after['Melee']>before['Melee'] and after['HP']>before['HP'] and after['Stamina']>before['Stamina']
        if flag=='Anatomist':assert after['Trained']
        if flag=='Oathtaker':assert after['Resolve']>before['Resolve']
        client.call('event.choose',{'Event':ident,'Index':0});ready();client.call('world.pause',{'Paused':True})
        return {'before':before,'after':after}
    start('scenario.southern_quickstart','event.southern_quickstart_scenario_intro')
    # Coherent-to-SQ boundary regression: bad return values must settle as
    # explicit failures and leave the next request usable, without UI replay.
    rejected=[]
    for label,code in [
        ('function','window.ABFrontendEffects=(window.ABFrontendEffects||0)+1;return {bad:function(){}};'),
        ('cycle','var x={};x.self=x;return x;'),
        ('undefined_member','return {missing:undefined};'),
        ('nonfinite','return {bad:NaN};'),
        ('opaque_dom','return document.body;'),
        ('malformed_utf16','return String.fromCharCode(0xD800);'),
        ('thrown_malformed_utf16','throw String.fromCharCode(0xD800);'),
        ('throwing_error_message','throw {message:{toString:function(){throw Error("broken error");}}};'),
        ('aggregate_bytes','var s=new Array(100001).join("x");return [s,s,s,s,s,s];')]:
        try:client.call('dev.js',{'Code':code})
        except ActionError as error:
            response=error.response;assert response['Success'] is False and response['Error']
            original=read(session/'commands'/f"{response['ID']:06}.json")
            replay=client.call('integration.cached_frontend_reply',{'Request':original})
            assert replay['Success'] is False and replay['Error']==response['Error']
            rejected.append({'kind':label,'error':response['Error'],'cached_failure_verified':True})
        else:raise AssertionError('Unsafe frontend result accepted: '+label)
    recovered=client.call('dev.js',{'Code':'return {effects:window.ABFrontendEffects,text:"café",values:[null,1,true]};'})
    assert recovered=={'effects':1,'text':'café','values':[None,1,True]}
    record('bridge_native_frontend_result_refusals_cached_replies_and_recovery',{'rejected':rejected,'recovered':recovered})
    rows=client.call('integration.setup',{'Oath':False});by={r['Role']:r for r in rows}
    assert len(rows)==13
    assert all(isinstance(r['Head'],str) and r['Head'] for r in rows)
    for role in ['carter','tollboat','levy','watchman','stranger','uncounted','ninth_lowborn']:assert by[role]['Lowborn'] and not by[role]['Noble']
    for role in ['cantor','ropewalker','apprentice']:assert not by[role]['Lowborn'] and not by[role]['Noble']
    assert by['ninth_noble']['Noble'] and not by['ninth_noble']['Lowborn']
    assert by['levy']['Combat'] and by['uncounted']['Combat'] and by['ninth_lowborn']['Combat']
    assert not by['ninth_lowborn']['Hidden'] and not by['ninth_noble']['Hidden'] and not by['uncounted']['Hidden']
    assert by['uncounted']['AP']==10 and by['uncounted']['Wage']==30 and abs(by['apprentice']['XP']-1.1)<.0001
    record('all_ten_custom_backgrounds_native_classes_visibility_xp_ap_and_wages',rows)
    filtered=client.call('integration.militia_filter');assert set(filtered)=={'carter','tollboat','levy','watchman','stranger','uncounted','ninth_lowborn'}
    record('actual_native_militia_filter_on_isolated_real_actor_collection',filtered)
    record('actual_native_martial_lesson_stats_and_learned_flag',lesson('event.apprentice_learns','Learned'))
    record('actual_native_anatomist_training_and_once_flag',lesson('event.apprentice_vs_anatomist','Anatomist'))
    scores=client.call('integration.repeat_scores',{'IDs':['event.apprentice_learns','event.apprentice_vs_anatomist','event.apprentice_vs_oathtaker']});assert all(r['Score']==0 for r in scores)
    record('native_learning_repeat_and_wrong_origin_negatives',scores)
    expected=client.call('integration.snapshot');client.call('campaign.save',{'Suffix':'ClassLearning'});time.sleep(3)
    epoch=client.status()['Epoch'];client.call('campaign.load',{'Suffix':'ClassLearning'});client.wait_ready(180,after_epoch=epoch)
    assert client.call('integration.snapshot')==expected;record('actual_native_class_conversion_and_learning_reload',expected)
    write(session/'expected-integration-cold.json',expected)
    # Real character UI, rather than direct getIcon alone, establishes visibility.
    client.call('dev.js',{'Code':'var p=CharacterScreen.prototype,original=p.show;p.show=function(){p.show=original;window.ABIntegrationCharacter=this;return original.apply(this,arguments);};return true;'})
    client.script('::World.State.showCharacterScreen();return true;')
    write(session/'review-backgrounds.json',{'surface':'Native character screen with ordinary visible custom backgrounds','ack':'review-backgrounds-ack.json'})
    print('REVIEW backgrounds',flush=True);end=time.monotonic()+900
    while not (session/'review-backgrounds-ack.json').exists():
        if time.monotonic()>end:raise TimeoutError('Native background screenshot not acknowledged')
        time.sleep(.3)
    review=read(session/'review-backgrounds-ack.json');assert review['verified']
    record('native_character_screen_background_icons_and_uncounted_appearance',review)
    client.script('::World.State.character_screen_onClosePressed();return true;');ready()
    client.call('campaign.exit');wait(lambda s:s['Mode']=='menu')
    start('scenario.paladins','event.paladins_scenario_intro')
    client.call('integration.setup',{'Oath':True})
    record('actual_native_oathtaker_lesson_on_real_oathtaker_origin',lesson('event.apprentice_vs_oathtaker','Oathtaker'))
    after=client.call('integration.snapshot');client.call('campaign.save',{'Suffix':'OathLearning'});time.sleep(3)
    epoch=client.status()['Epoch'];client.call('campaign.load',{'Suffix':'OathLearning'});client.wait_ready(180,after_epoch=epoch)
    assert client.call('integration.snapshot')==after;record('actual_native_oathtaker_learning_reload',after)
    return {'schema':1,'all_passed':True,'cases':cases,'fixtures':'Backgrounds, teachers, levels and zero-vector direct Ninth background conversions supplied. Native teaching selection/screens/effects/flags and files are real; no eight-sacrifice rite or organic pacing claim.'}
