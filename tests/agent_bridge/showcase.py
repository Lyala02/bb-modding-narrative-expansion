"""Author two small, explicitly synthetic, same-build human review checkpoints."""
import time
from bb_agent_bridge.files import write


def run(client,session):
    cases=[]
    def wait(predicate,timeout=240):
        end=time.monotonic()+timeout
        while time.monotonic()<end:
            try:s=client.status()
            except (FileNotFoundError,TimeoutError):time.sleep(.3);continue
            if s.get('Stopped'):raise RuntimeError(client.call('jobs.status'))
            if predicate(s):return s
            time.sleep(.3)
        raise TimeoutError(str(client.status()))
    epoch=client.status()['Epoch'];client.call('campaign.load',{'Suffix':'Gallery'});client.wait_ready(180,after_epoch=epoch)
    client.call('world.pause',{'Paused':True});client.call('audit.initialize')
    initial=client.call('review.prepare_owner');assert initial['Owned']
    prepared=client.script('''local D=::DynamicCharacterDossier;
        D.TestStory.prepare();::World.Assets.addMoney(200000);
        local roster=::World.getPlayerRoster();
        while(roster.getSize()<9){local temporary=::World.getTemporaryRoster(),bro=temporary.create("scripts/entity/tactical/player");
            bro.setStartValuesEx(["farmhand_background"]);bro.setName("Review companion "+roster.getSize());
            bro.getBackground().buildDescription(true);bro.getItems().equip(::new("scripts/items/weapons/dagger"));roster.add(bro);temporary.clear();bro.onHired();}
        ::World.State.getPlayer().setVisibilityMult(0.0);::World.State.m.AIEngageCallback=null;
        return {Roles=D.TestDeeds.brothers().len(),Roster=::World.getPlayerRoster().getSize()};''')
    assert prepared['Roles']==3 and prepared['Roster']==9
    cases.append({'case':'explicit_existing_career_story_and_distinction_review_fixtures','passed':True,'facts':prepared})
    queued=client.script('''::AgentBridge.waitDay(400,function(w){
        if(::World.Assets.getMoney()<10000)::World.Assets.addMoney(100000);
        if(::World.Assets.getFood()<50){local food=::new("scripts/items/supplies/bread_item");food.setAmount(100);::World.Assets.getStash().add(food);::World.Assets.updateFood();}
        foreach(bro in ::World.getPlayerRoster().getAll())bro.improveMood(5.0,"Disposable review calendar fixture");
        });return ::AgentBridge.Jobs.len();''')
    wait(lambda s:s['Ready'] and s['Day']>=400 and s['Index']==s['Jobs']==queued,360)
    archives=client.script('''local D=::DynamicCharacterDossier,uid=::World.Flags.getAsInt("DCD.NextUID");
        for(local i=1;i<=2;i++){
            local s=D.FixtureArchive.snapshot(++uid,"representative",2,40);
            s.Name="SYNTHETIC Fallen "+i;s.NameOnly=s.Name;s.Fixture="Release review — synthetic memorial";
            ::World.Statistics.addFallen({Name=s.Name,Time=s.Death.Day,TimeWithCompany=s.DaysWithCompany,Kills=s.Counters.kills,
                Battles=s.Counters.battles,KilledBy=s.Death.Cause,Expendable=false,DCDSnapshot=s});
        }
        local former=D.FormerBrothers.current();
        for(local i=1;i<=2;i++)if(!D.FormerArchive.add(former,D.TestMemorial.formerSnapshot(++uid,"review",i,2,D.Characters.day())))throw "Review archive collision";
        ::World.Flags.set("DCD.NextUID",uid);
        return {Fallen=D.MemorialArchive.count(D.Memorials.current()),Former=D.FormerArchive.count(former)};''')
    assert archives=={'Fallen':2,'Former':2}
    client.call('audit.road')
    exchange=client.script('''local O=::OldExchangeRuntime,c=O.Store.capture(),s=c.State,town=null;
        foreach(t in ::World.EntityManager.getSettlements())if(t.isAlive() && t.isAlliedWithPlayer()){town=t;break;}
        if(town==null)throw "No native review appointment town";
        ::World.State.getPlayer().setPos(town.getTile().Pos);::World.getCamera().moveTo(::World.State.getPlayer());
        if(!O.Core.intro(s,10,true))throw "Review account fixture failed";
        local first=clone s;first.Visit=O.Core.next(s.Visit);
        if(!O.Core.open(s,13,town.getID(),town.getName(),O.Native.selectTarget(first)))throw "Review first appointment failed";
        local next=clone s;next.Visit=O.Core.next(s.Visit);local dispatch=O.Native.selectDispatch(next,town);
        if(!O.Core.open(s,O.Native.day(),town.getID(),town.getName(),O.Native.selectTarget(next),dispatch==null ? 0:dispatch.ID,dispatch==null ? "":dispatch.Name))throw "Review appointment fixture failed";
        O.Catalogue.refit(s);O.Native.prepareStock(s);s.Notice="Review fixture: supplied Tallies and appointment. Reload the review save to reset purchases.";O.Store.save(c,s);
        local donor=::new("scripts/items/armor/mail_hauberk"),recipient=::new("scripts/items/armor/named/heraldic_mail_armor"),upgrade=::new("scripts/items/armor_upgrades/bone_platings_upgrade"),stash=::World.Assets.getStash();
        donor.setUpgrade(upgrade);if(stash.add(donor)==null || stash.add(recipient)==null)throw "No review armor space";
        return {Balance=s.Balance,Visit=s.Visit,Refit=s.O2_Kind,Town=town.getName()};''')
    assert exchange['Balance']==3 and exchange['Visit']==2 and exchange['Refit']=='refit'
    client.call('audit.provider')
    careers=client.call('campaign.save',{'Suffix':'Careers'});time.sleep(3)
    cases.append({'case':'native_review_careers_archives_and_refit_checkpoint','passed':True,'facts':{'Save':careers,'Archives':archives,'Exchange':exchange}})
    rare=client.script('''local roster=::World.getPlayerRoster(),D=::DynamicCharacterDossier;
        local brothers=roster.getAll();foreach(i,bro in brothers){bro.m.Level=i==brothers.len()-1 ? 1:7;bro.m.XP=::Const.LevelXP[bro.m.Level-1];bro.m.LevelUps=0;bro.getSkills().update();}
        local sites=[],focus=null;foreach(site in ::World.EntityManager.getLocations())if(site.isAlive()){
            site.setDiscovered(true);sites.push({ID=site.getID(),Name=site.getName(),Type=site.getTypeID()});
            if(site.getTypeID()=="location.ne_third_witness")focus=site;
        }
        if(focus!=null){::World.State.getPlayer().setPos(focus.getTile().Pos);::World.getCamera().moveTo(::World.State.getPlayer());}
        ::DynamicCompanyProfile.Runtime.refresh();
        return {Roster=roster.getSize(),Sites=sites,Vessel=brothers[brothers.len()-1].getName()};''')
    assert rare['Roster']==9
    saved=client.call('campaign.save',{'Suffix':'Rare'});time.sleep(3)
    cases.append({'case':'native_review_rare_content_starting_checkpoint','passed':True,'facts':{'Save':saved,'Fixture':rare}})
    expected=client.call('review.snapshot');write(session/'showcase.json',{'Careers':careers,'Rare':saved,'Snapshot':expected})
    epoch=client.status()['Epoch'];client.call('campaign.load',{'Suffix':'Rare'});wait(lambda s:s['Ready'] and s['Epoch']>epoch)
    assert client.call('review.snapshot')==expected
    cases.append({'case':'native_populated_review_archives_and_rare_checkpoint_roundtrip','passed':True,'facts':{'Fallen':2,'Former':2,'Living':9}})
    return {'schema':1,'all_passed':True,'cases':cases,'fixtures':'Explicit synthetic career/medal/archive fixtures, supplied crowns/upkeep/Tallies/gear/level eligibility and accelerated native calendar. Review checkpoints are not earned economy, organic progression or gameplay acceptance of the represented outcomes.'}
