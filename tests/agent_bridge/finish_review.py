"""Cold review checkpoint, real company population and two populated UI reviews."""
import time
from bb_agent_bridge.files import write


def run(client,session):
    cases=[]
    def record(name,facts):cases.append({'case':name,'passed':True,'facts':facts})
    def review(name):
        write(session/('review-'+name+'.json'),{'surface':name});print('REVIEW',name,flush=True)
        end=time.monotonic()+900
        while not (session/('review-'+name+'-ack.json')).exists():
            if time.monotonic()>end:raise TimeoutError('Native screenshot not acknowledged')
            time.sleep(.3)
    epoch=client.status()['Epoch'];client.call('campaign.load',{'Suffix':'Careers'});client.wait_ready(180,after_epoch=epoch)
    client.call('audit.initialize');assert client.call('review.prepare_owner')['Owned']
    before=client.call('review.snapshot');assert len(before['People'])==9
    archives=client.script('local D=::DynamicCharacterDossier;return {Fallen=D.MemorialArchive.count(D.Memorials.current()),Former=D.FormerArchive.count(D.FormerBrothers.current())};')
    assert archives=={'Fallen':2,'Former':2}
    record('cold_populated_review_careers_and_archives_loaded',{'Living':9,**archives})
    # Use the actual native manager and its real cooldown, never fake party IDs,
    # counts, clock values or DCP scores. The owned player remains hidden here.
    script='''::World.EntityManager.manageAIMercenaries();local D=::DynamicCompanyProfile,live=0;
        foreach(key,r in D.Data.Rivals.Charters)if(r.State=="live")live++;
        return {Generic=::World.EntityManager.getMercenaries().len(),Charters=live,Published=D.Data.Companies.Current!=null};'''
    population=client.script(script)
    for attempt in range(4):
        if population['Generic']>=2 and population['Charters']==4 and population['Published']:break
        client.script('::World.State.m.AIEngageCallback=null;::World.State.setPause(false);::World.State.m.LastWorldSpeedMult=1.0;return true;')
        time.sleep(4)
        client.call('world.pause',{'Paused':True});population=client.script(script)
    assert population['Generic']>=2 and population['Charters']==4 and population['Published'],population
    client.script('::World.State.getPlayer().setVisibilityMult(1.0);::World.State.m.AIEngageCallback=null;::World.State.setPause(true);return true;')
    record('native_review_population_and_four_actual_charters_with_published_standings',population)
    client.script('::World.State.DCP_openCompany();return true;');time.sleep(1)
    review('populated-company')
    client.call('ui.click',{'Selector':'.dcp-close'});client.wait_ready(120)
    assert client.script('return ::OldExchangeRuntime.UI.open();')
    time.sleep(1);review('populated-exchange');client.script('::OldExchangeRuntime.UI.close();return true;')
    saved=client.call('campaign.save',{'Suffix':'Careers'});time.sleep(2)
    record('native_populated_company_and_refitting_screens_reviewed',saved)
    rare=client.script('''local bros=::World.getPlayerRoster().getAll(),focus=null;
        foreach(i,bro in bros){bro.m.Level=i==bros.len()-1 ? 1:7;bro.m.XP=::Const.LevelXP[bro.m.Level-1];bro.m.LevelUps=0;bro.getSkills().update();}
        foreach(site in ::World.EntityManager.getLocations())if(site.isAlive()){
            site.setDiscovered(true);if(site.getTypeID()=="location.ne_third_witness")focus=site;
        }
        if(focus==null)throw "Actual rare encounter absent";
        ::World.State.getPlayer().setPos(focus.getTile().Pos);::World.getCamera().moveTo(::World.State.getPlayer());
        ::DynamicCompanyProfile.Runtime.refresh();return {Site=focus.getName(),Vessel=bros[bros.len()-1].getName()};''')
    rare_save=client.call('campaign.save',{'Suffix':'Rare'});time.sleep(2)
    expected=client.call('review.snapshot');epoch=client.status()['Epoch']
    client.call('campaign.load',{'Suffix':'Rare'});client.wait_ready(180,after_epoch=epoch)
    assert client.call('review.snapshot')==expected
    write(session/'showcase.json',{'Careers':saved,'Rare':rare_save,'Snapshot':expected,'Population':population,'RareStart':rare})
    record('final_visible_player_populated_review_files_and_rare_reload',{'Careers':saved,'Rare':rare_save,'Start':rare})
    return {'schema':1,'all_passed':True,'cases':cases,'fixtures':'Existing explicit review histories/resources/levels plus actual native company-manager population and real charter parties. Short unpaused clock intervals, isolated ambient AI. Player visibility restored for human review. Not organic economy or long-term pacing.'}
