// Opt-in fixture safety, settings callbacks and isolated actor ownership.
local project=vargv[0],checks=0;::NEProject <- project;dofile(project+"/tests/stage1-harness.nut");
local expect=function(ok,message){if(!ok)throw "FAIL "+message;checks++;};local rejects=function(callback){try{callback();return false;}catch(error){return true;}};
local N=::NarrativeExpansion;N.ID <- "mod_narrative_expansion_stage1";
::TestFixtureUI <- {Settings={}};
local setting=function(id,value){local entry={ID=id,Value=value,Persistence=true,Callback=null,function setPersistence(value){this.Persistence=value;},function addBeforeChangeCallback(callback){this.Callback=callback;}};::TestFixtureUI.Settings[id] <- entry;return entry;};
N.SettingsMod <- {ModSettings={function getPage(name){return {function addBooleanSetting(id,value,...){return setting(id,value);},function addButtonSetting(id,value,...){return setting(id,value);}};}}};
expect(rejects(function(){local module=::loadfile(project+"/mod/narrative_expansion_stage1/integration/test_060.nut");module();}),"normal package refuses all disposable0.6 fixture controls");
N.TestMode=true;::Tactical <- {State=null};::World.State.combat <- 0;::World.State.getCombatStartTime=function(){return this.combat;};
::World.Assets.ironman <- false;::World.Assets.isIronman <- function(){return this.ironman;};
::World.Assets.origin.onUpdateHiringRoster <- function(roster){};
::Const.ItemSlot <- {Mainhand=0,Offhand=1,Ammo=2};::Const.Events <- {GlobalMinDelay=30};
::FixtureMilestones <- [];
::Dossier <- {function addMilestone(bro,id,data){::FixtureMilestones.push({Actor=bro,ID=id,Data=data});}};
dofile(project+"/mod/narrative_expansion_stage1/integration/deed_reactions.nut");dofile(project+"/mod/narrative_expansion_stage1/core/technique_ledger.nut");
N.Techniques <- {LastDayKey="NE.Techniques.LastDisplayedDay",SpacingDays=3};
::World.temporary.getAll <- function(){return clone this.brothers;};
::World.temporary.create=function(path){local bro=::makeBrother();bro.skills.update <- function(){};bro.setStartValuesEx=function(backgrounds){if(backgrounds[0]!="militia_background")throw "Unexpected fixture background";this.background.id="background.militia";};
    bro.items <- {slots={},function getItemAtSlot(slot){return slot in this.slots ? this.slots[slot] : null;},function unequip(item){foreach(k,v in clone this.slots)if(v==item)this.slots.rawdelete(k);},function equip(item){this.slots[item.Script] <- item;}};
    bro.getItems=function(){return this.items;};this.brothers.push(bro);return bro;};
getroottable()["new"]=function(path){return {Script=path};};
::FixtureEvents <- {};foreach(id in ["event.ne_tools_for_the_dead","event.ne_shield_and_door","event.ne_ten_breaths_before_shot"])::FixtureEvents[id] <- {m={CooldownUntil=999.0}};
::World.Events <- {m={LastEventTime=500.0},function getEvent(id){return id in ::FixtureEvents ? ::FixtureEvents[id] : null;}};
dofile(project+"/mod/narrative_expansion_stage1/integration/test_060.nut");local F=N.Test060;
local original=::makeBrother();::World.roster.brothers=[original];::World.clock.Days=10;
// Native getters allocate fresh instance facades on every read. The bindings
// belong to class templates; the getter and campaign guards must also match.
class NativeFixtureRoster {
    Backing=null;__getTable=null;__setTable=null;
    constructor(backing,read,write){this.Backing=backing;this.__getTable=read;this.__setTable=write;}
    function getAll(){return this.Backing.getAll();}
    function getSize(){return this.Backing.getSize();}
    function add(bro){return this.Backing.add(bro);}
    function create(path){return this.Backing.create(path);}
    function remove(bro){return this.Backing.remove(bro);}
    function clear(){return this.Backing.clear();}
}
local playerRead={},playerWrite={},temporaryRead={},temporaryWrite={};
::World.getPlayerRoster=function(){return NativeFixtureRoster(::World.roster,playerRead,playerWrite);};
::World.getTemporaryRoster=function(){return NativeFixtureRoster(::World.temporary,temporaryRead,temporaryWrite);};
F.request("event.ne_shield_and_door");expect(F.Pending==null && ::World.roster.getSize()==1,"request without explicit acknowledgement changes nothing");
::TestFixtureUI.Settings.Disposable060.Callback(true);::World.Assets.ironman=true;
expect(rejects(function(){F.request("event.ne_shield_and_door");}) && ::World.roster.getSize()==1,"Ironman is refused before any fixture mutation");::World.Assets.ironman=false;
expect(rejects(function(){F.request("invalid.route");}),"unknown fixture target is rejected");
F.request("event.ne_shield_and_door");::World.State.paused=true;F.update();expect(F.Pending!=null && ::World.roster.getSize()==1,"fixture waits until native menus/world pause end");::World.State.paused=false;
::World.Assets.maximum=4;expect(rejects(function(){F.update();}) && ::World.roster.getSize()==1,"roster cap preflight creates no partial fixture set");::World.Assets.maximum=20;
F.request("event.ne_shield_and_door");::World.temporary.brothers=[{}];expect(rejects(function(){F.update();}) && ::World.roster.getSize()==1 && ::World.temporary.getAll().len()==1,"occupied temporary native roster is preserved and refused");::World.temporary.clear();
F.request("event.ne_shield_and_door");local money=::World.Assets.money;F.update();
expect(::World.roster.getSize()==5 && ::World.Assets.money==money && ::World.roster.brothers[0]==original && original.flags.values.len()==0 && original.skills.entries.len()==0,"only four isolated new actors change; original brothers and company money remain exact");
foreach(role in ["teacher","1","2","3"]){local bro=F.find(role);expect(bro!=null && bro.hired && bro.background.getID()=="background.militia","native constructor and onHired complete for each isolated role");expect(N.TechniqueLedger.read(bro.flags)==null,"fixture creates no technique reward before human native choice");}
expect(::FixtureMilestones.len()==2 && ::FixtureMilestones[0].Actor==F.find("teacher") && ::FixtureMilestones[1].Actor==F.find("teacher"),"synthetic qualification applies only to the isolated mentor");
expect(::World.Flags.get(N.Techniques.LastDayKey)==7 && ::FixtureEvents["event.ne_shield_and_door"].m.CooldownUntil==0 && F.Target=="event.ne_shield_and_door" && N.PromptTests,"labelled fixture changes only scheduler eligibility for selected route");
local owner={Flags=::World.Flags,Epoch=N.SceneSafety.Epoch,Generation=F.Generation,State=::World.State,Assets=::World.Assets,Events=::World.Events,
    Roster=::World.getPlayerRoster(),Temporary=::World.getTemporaryRoster()};
owner.RosterOwner <- N.SceneSafety.rosterOwner(owner.Roster,::World.getPlayerRoster);
owner.TemporaryOwner <- N.SceneSafety.rosterOwner(owner.Temporary,::World.getTemporaryRoster);
F.checkOwner(owner);expect(::World.temporary.getAll().len()==0,"all transferred native fixtures leave the temporary roster empty");
local oldRead=playerRead,oldWrite=temporaryWrite,oldGetter=::World.getTemporaryRoster;
playerRead={};expect(rejects(function(){F.checkOwner(owner);}),"changed player binding refuses before further native effects");playerRead=oldRead;
temporaryWrite={};expect(rejects(function(){F.checkOwner(owner);}),"changed temporary binding refuses cleanup into a replaced owner");temporaryWrite=oldWrite;
::World.getTemporaryRoster=function(){return NativeFixtureRoster(::World.temporary,temporaryRead,temporaryWrite);};
expect(rejects(function(){F.checkOwner(owner);}),"rebound temporary getter refuses even with unchanged class bindings");::World.getTemporaryRoster=oldGetter;
expect(N.SceneSafety.rosterOwner({},null)==null && N.SceneSafety.rosterOwner({__getTable={}},::World.getTemporaryRoster)==null,
    "unknown getter and incomplete binding pairs fail closed");
F.request("event.ne_ten_breaths_before_shot");F.update();expect(::World.roster.getSize()==5 && ::World.Assets.money==money && F.Target=="event.ne_ten_breaths_before_shot","second preparation reuses isolated roles without recruit or money duplication");
expect("scripts/items/weapons/short_bow" in F.find("teacher").getItems().slots && "scripts/items/ammo/quiver_of_arrows" in F.find("1").getItems().slots,"bow fixture supplies actual native required equipment paths");
::TestFixtureUI.Settings.Stop060Prompt.Callback();expect(F.Target==null && F.Pending==null && !N.PromptTests,"explicit stop cancels future prompts without fake rollback");
F.reset();expect(!F.Acknowledged && F.Target==null && F.Pending==null,"campaign/load reset revokes transient fixture authorization");
F.Acknowledged=true;F.Target="event.ne_shield_and_door";N.PromptTests=true;F.reset();
expect(!N.PromptTests && !F.Acknowledged && F.Target==null,"load/reset cancels the targeted prompt instead of broadening it to every registered test event");
N.PromptTests=true;F.reset();expect(N.PromptTests,"reset without an owned fixture prompt preserves the separately chosen general prompt switch");
local loadedOriginal=::makeBrother();::FixtureLoadNow <- true;
local originalCreate=::World.temporary.create;::World.temporary.create=function(path){local bro=originalCreate.call(this,path);
    bro.onHired=function(){this.hired=true;if(::FixtureLoadNow){::FixtureLoadNow=false;::World.Flags=::makeFlags();::World.roster.brothers=[loadedOriginal];::World.temporary.clear();::NarrativeExpansion.SceneSafety.advanceEpoch();::NarrativeExpansion.Test060.reset();}};return bro;};
::World.roster.brothers=[original];::World.temporary.clear();F.Acknowledged=true;F.request("event.ne_shield_and_door");
local aborted=rejects(function(){F.update();});
expect(aborted && ::World.roster.getSize()==1 && ::World.roster.brothers[0]==loadedOriginal && loadedOriginal.flags.values.len()==0 && ::World.temporary.getAll().len()==0 && !F.Acknowledged && F.Target==null && !N.PromptTests,"reentrant load during fixture onHired cancels the remaining setup without adding actors or authorization to the loaded company");
::World.temporary.create=originalCreate;
foreach(boundary in ["day","event","time"]){
    F.reset();::World.Flags=::makeFlags();::World.roster.brothers=[original];::World.temporary.clear();
    foreach(id,event in ::FixtureEvents)event.m.CooldownUntil=999.0;
    ::World.Events.m.LastEventTime=500.0;N.PromptTests=false;F.Acknowledged=true;F.request("event.ne_shield_and_door");
    local dayGetter=::World.getTime,eventGetter=::World.Events.getEvent,timeGetter=::Time.getVirtualTimeF;
    local load=function(){::World.Flags=::makeFlags();::World.Flags.set("loaded_marker",true);::World.roster.brothers=[loadedOriginal];
        foreach(id,event in ::FixtureEvents)event.m.CooldownUntil=999.0;
        ::World.Events.m.LastEventTime=500.0;::NarrativeExpansion.SceneSafety.advanceEpoch();::NarrativeExpansion.Test060.reset();};
    if(boundary=="day")::World.getTime=function(){local result=dayGetter.call(this);load();return result;};
    else if(boundary=="event")::World.Events.getEvent=function(id){local result=eventGetter.call(this,id);load();return result;};
    else ::Time.getVirtualTimeF=function(){local result=timeGetter.call(this);load();return result;};
    local stopped=rejects(function(){F.update();});
    ::World.getTime=dayGetter;::World.Events.getEvent=eventGetter;::Time.getVirtualTimeF=timeGetter;
    expect(stopped && ::World.Flags.values.len()==1 && ::World.Flags.get("loaded_marker") && ::World.Events.m.LastEventTime==500.0
        && ::FixtureEvents["event.ne_shield_and_door"].m.CooldownUntil==999.0 && F.Target==null && !N.PromptTests,
        "load in final native fixture scheduler getter cannot write into the loaded company: "+boundary);
}
foreach(id,entry in ::TestFixtureUI.Settings)expect(!entry.Persistence,"fixture settings/actions never persist automatic authorization");
print("PASS "+checks+" NE0.6 disposable fixture opt-in/isolation/cap/equipment/no-auto-reward checks\n");
