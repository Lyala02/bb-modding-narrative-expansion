// Native event screen routing, actual native mood methods and real DCD API/store.
// Native serialization/visual acceptance remains in the paired manual test batch.
local project=vargv[0],library=vargv[1],checks=0;
::NEProject <- project;dofile(project+"/tests/stage1-harness.nut");
function expect(value,message){if(!value)throw "FAIL "+message;checks++;}
function rejected(callback,message){local caught=false;try{callback();}catch(error){caught=true;}expect(caught,message);}
function close(a,b){return fabs(a-b)<0.0001;}
::DynamicCharacterDossier <- {};
dofile(library+"/mod/dynamic_character_dossier/core/store.nut");
dofile(library+"/mod/dynamic_character_dossier/core/milestones.nut");
local S=::DynamicCharacterDossier.Store,M=::DynamicCharacterDossier.Milestones;
::DynamicCharacterDossier.Characters <- {
    function unwrap(value){
        if(typeof value=="weakref")return this.unwrap(value.ref());
        if(typeof value=="instance" && "WeakTableRef" in getroottable() && value instanceof ::WeakTableRef)return this.unwrap(value.get());
        return value;
    },
    function get(bro){return bro.data;},function uid(bro){return bro.uid;},
    function day(){return ::World.getTime().Days;},function snapshot(bro){return ::DynamicCharacterDossier.Store.copy(bro.data);}
};
// Keep the focused data-store seam, but exercise the provider's real actor
// admission/reference code. The previous seam omitted active() entirely.
local storeCharacters=::DynamicCharacterDossier.Characters;
dofile(library+"/mod/dynamic_character_dossier/integration/characters.nut");
local nativeCharacters=::DynamicCharacterDossier.Characters;
foreach(method in ["unwrap","active","callable","alive"])storeCharacters[method] <- nativeCharacters[method];
::DynamicCharacterDossier.Characters=storeCharacters;
dofile(library+"/mod/dynamic_character_dossier/core/vanilla_memories.nut");
dofile(library+"/mod/dynamic_character_dossier/core/builtin_queries.nut");
dofile(library+"/mod/dynamic_character_dossier/api.nut");
::NarrativeExpansion.DossierTest <- false;
dofile(project+"/mod/narrative_expansion_stage1/integration/dossier.nut");
dofile(project+"/mod/narrative_expansion_stage1/integration/deed_reactions.nut");
foreach(name in ["04_ferryman","05_applause","06_hundred_fires","07_stitch_left_open","08_count_the_packs","09_name_behind_the_boast","10_dry_blanket","11_water_in_the_basin"])
    dofile(project+"/mod/narrative_expansion_stage1/content/events/"+name+".nut");
local N=::NarrativeExpansion,R=N.Reactions;
expect(R.displayedDay()==::World.getTime().Days,"reaction calendar matches the native topbar day without an offset");
local definitions={};foreach(def in N.Registry.Definitions)if("Reaction" in def)definitions[def.Reaction.Kind] <- def;
// Read native bodies; their mood clamp/history/update behavior is not reimplemented.
::inherit=function(path,body){return body;};
::Const.FatalityType <- {None=0};
::Const.MoraleCheckType <- {Default=0};
dofile("C:/path/to/.../reference/vanilla/scripts/entity/tactical/player.nut");
local nativeMood=::player;
dofile("C:/path/to/.../reference/vanilla/scripts/entity/world/settlement.nut");
local nativeSettlement=::settlement;
dofile("C:/path/to/.../reference/vanilla/scripts/entity/world/entity_manager.nut");
local nativeManager=::entity_manager;
::Math <- {function minf(a,b){return a<b?a:b;},function maxf(a,b){return a>b?a:b;},function floor(v){return ::floor(v);}};
::Const.MoodState <- [0,1,2,3,4,5];
::Const.MoodStateIcon <- ["icons/mood_0.png","icons/mood_1.png","icons/mood_2.png","icons/mood_3.png","icons/mood_4.png","icons/mood_5.png"];
::Const.MoodStateEvent <- [" is miserable"," is unhappy"," is dissatisfied"," is content"," is happy"," is euphoric"];
::Tactical <- {State=null};
::World.State.combat <- 0;
delete ::World.State.getCombatStartTime;
::World.State.setdelegate({getCombatStartTime=function(){return this.combat;}}.setdelegate(::World.State.getdelegate()));
expect(!("getCombatStartTime" in ::World.State),"settled-world fixture exercises a delegated native script method");
dofile("C:/path/to/.../reference/vanilla/scripts/tools/weak_table_ref.nut");
local realWorld=::World.State;::World.State=::WeakTableRef(realWorld);
expect(R.settled(),"real native weak world handle permits settled state");
realWorld.combat=123;expect(!R.settled(),"real native weak world handle rejects deployment");
realWorld.combat=0;::World.State=realWorld;
::World.State.player.distance <- 3;
::World.State.player.getTile <- function(){return {function getDistanceTo(tile){return ::World.State.player.distance;}};};
::World.EntityManager <- {m={Settlements=[]},getSettlements=nativeManager.getSettlements};
local arena={m={Buildings=[{function getID(){return "building.arena";}}]},hasBuilding=nativeSettlement.hasBuilding,
    function getTile(){return {};}};
local makeBro=function(uid,days=105){
    local bro=::makeBrother();bro.setdelegate(getroottable());bro.uid <- uid;bro.days <- days;bro.alive <- true;
    bro.data <- S.newData(uid,1,1,0,0,false);bro.m <- {Mood=3.0,MoodChanges=[]};
    bro.name="Brother "+uid;bro.skills.updates <- 0;bro.skills.update <- function(){this.updates++;};
    bro.isAlive <- function(){return this.alive;};bro.getDaysWithCompany <- function(){return this.days;};
    foreach(method in ["getMood","getMoodState","getMoodChanges","improveMood","worsenMood"])
        bro[method] <- nativeMood[method];
    local inherited={isAlive=bro.isAlive,getBackground=bro.getBackground}.setdelegate(getroottable());
    delete bro.isAlive;delete bro.getBackground;return bro.setdelegate(inherited);
};
local reset=function(kind){
    ::World.Flags=::makeFlags();R.advanceEpoch();::World.clock.Days=110;
    ::World.State.paused=false;::World.State.combat=0;::World.State.player.travelling=true;
    ::World.State.player.distance=3;::World.EntityManager.m.Settlements=[arena];::Tactical.State=null;
    ::World.Assets.money=1000;::World.Assets.origin.id="scenario.southern_mercenaries";
    local main=makeBro(1),one=makeBro(2,70),two=makeBro(3,80);
    ::World.roster.brothers=[main,one,two];
    local medal=kind=="survival"?"survivor":kind=="arena"?"arena_champion":"old_guard";
    M.award(main.data,medal,108,"observed",null,false);return main;
};
local makeEvent=function(kind){
    local e=clone ::ne_narrative_event;e.m=clone e.m;e.m.Screens=[];
    e.buildText <- function(text){return text;};e.create();e.configure(definitions[kind]);
    foreach(screen in e.m.Screens)screen.setdelegate(getroottable());return e;
};
local prompt=function(kind){local e=makeEvent(kind);e.onUpdateScore();expect(e.getScore()==5,"qualified scene has restrained native weight");e.fire();return e;};
local choose=function(e,index){expect(e.processInput(index),"native option reaches result");};
local refused=function(e,index,message){
    choose(e,index);
    expect(e.m.ActiveScreen.Text.find("Nothing is agreed.")!=null && e.m.ActiveScreen.Options[0].Text=="Back to the road."
        && e.m.ActiveScreen.Options[0].Event==e,message+" shows an honest fully bound close button");
};
local completed=function(kind){return ::World.Flags.get(definitions[kind].StatePrefix+".Completed");};

// All nine authored choices: exact costs/native mood/dedupe/replay, including witnesses.
foreach(kind in ["survival","arena","service"])for(local i=0;i<3;i++) {
    local bro=reset(kind),e=prompt(kind),money=1000;
    local deltas=kind=="survival"?[-60,0,0]:kind=="arena"?[100,-120,0]:[-60,-30,0];
    local mood=kind=="survival"?[0.5,0.2,-0.2]:kind=="arena"?[-0.35,0.5,0.15]:[0.35,0.5,-0.15];
    expect(e.m.ActiveScreen.Characters.len()==1,"primary portrait only");choose(e,i);
    expect(::World.Assets.money==money+deltas[i],"authored crown consequence");
    expect(close(bro.getMood(),3+mood[i]),"actual native primary mood consequence");
    expect(bro.getMoodChanges().len()==1 && bro.skills.updates==1,"native reason and skill refresh");
    expect(S.count(bro.data,"narrative_event")==1 && ::Dossier.has(bro,e.m.ID,definitions[kind].Choices[i].ID),"one public anchored history record");
    expect(completed(kind) && ::World.Flags.get(definitions[kind].StatePrefix+".ReactionStatus")=="completed","terminal normal completion");
    expect(::World.Flags.get(R.LastDayKey)==110,"shared spacing uses displayed day");
    local before=::World.Assets.money,oldMood=bro.getMood();e.setScreen(e.getScreen(definitions[kind].Choices[i].ID));
    expect(::World.Assets.money==before && bro.getMood()==oldMood && S.count(bro.data,"narrative_event")==1,"same result cannot replay effects or anchor");
    e.onUpdateScore();expect(e.getScore()==0 && e.getBlockReason()=="already_completed","once per company fast gate");
    local witness=(kind=="survival" && i==2)||(kind=="service" && i==0);
    expect(close(::World.roster.brothers[1].getMood(),witness?3.15:3) && close(::World.roster.brothers[2].getMood(),witness?3.15:3),"only authored two witnesses change mood");
    local restored=S.restore(S.copy(bro.data),bro.uid);expect(S.count(restored,"narrative_event")==1,"public history survives real Store round trip");
}

// All arena personalities: explicit precedence and consistent primary text/mood.
foreach(profile in ["former_slave","greedy","brutal"])for(local i=0;i<3;i++) {
    local bro=reset("arena");
    if(profile=="former_slave") {bro.background.id="background.slave";bro.skills.entries["trait.greedy"] <- {};bro.skills.entries["trait.bloodthirsty"] <- {};}
    else if(profile=="greedy") {bro.skills.entries["trait.greedy"] <- {};bro.skills.entries["trait.bloodthirsty"] <- {};}
    else bro.skills.entries["trait.bloodthirsty"] <- {};
    expect(R.personality(bro)==profile,"native personality precedence");
    local e=prompt("arena");choose(e,i);local variant=definitions.arena.Choices[i].Personality[profile];
    expect(close(bro.getMood(),3+variant.Mood) && e.m.ActiveScreen.Text==variant.Text,"authored personality prose agrees with native mood");
    expect(bro.getMoodChanges().len()==(variant.Mood==0?0:1),"neutral personality branch invents no mood history");
}
local bro=reset("arena");bro.skills.entries["trait.ne_stage1_ruthless"] <- {};expect(R.personality(bro)=="brutal","existing NE Ruthless participates");

// Real public dated provenance; no legacy dates fabricated.
foreach(elapsed in [1,2,14,15]) {
    bro=reset("survival");::World.clock.Days=108+elapsed;
    expect((R.proof(bro,"survival")!=null)==(elapsed>=2 && elapsed<=14),"survival displayed-day window boundary");
}
foreach(source in ["explicit","inferred","legacy"]) {
    bro=reset("survival");bro.data.MilestoneDetails.survivor.source=source;
    expect(R.proof(bro,"survival")==null,"only observed survival date qualifies");
}
bro=reset("survival");bro.data.Milestones.survivor=null;bro.data.MilestoneDetails.survivor.day=null;expect(R.proof(bro,"survival")==null,"unknown observed date is not recent");
M.award(bro.data,"twice_born",108,"observed",null,false);expect(R.proof(bro,"survival")=="twice_born","second observed recovery still qualifies");
foreach(days in [99,100,110,111]) {bro=reset("service");bro.days=days;expect((R.proof(bro,"service")!=null)==(days>=100 && days<=110),"native service-day boundary");}
bro=reset("service");bro.data.Milestones.clear();expect(R.proof(bro,"service")==null,"service requires actually earned old_guard");
foreach(distance in [3,4]) {bro=reset("arena");::World.State.player.distance=distance;expect((R.proof(bro,"arena")!=null)==(distance==3),"actual arena building proximity");}
bro=reset("arena");arena.m.Buildings=[];expect(R.proof(bro,"arena")==null,"southern town without arena cannot qualify");arena.m.Buildings=[{function getID(){return "building.arena";}}];
bro=reset("arena");bro.data.Milestones.arena_champion=null;bro.data.MilestoneDetails.arena_champion.day=null;expect(R.proof(bro,"arena")!=null,"arena fame does not invent a recent-date requirement");
::World.Assets.origin.id="scenario.manhunters";local e=makeEvent("arena");e.onUpdateScore();expect(e.getScore()==0,"arena slave dialogue excludes Manhunters");

// Shared spacing, witnesses, isolated one-brother company and exact actor identity.
bro=reset("survival");e=prompt("survival");choose(e,1);
foreach(elapsed in [6,7]) {::World.clock.Days=110+elapsed;expect(R.spaced()==(elapsed==7),"seven displayed-day scene spacing boundary");}
bro=reset("service");::World.roster.brothers=[bro];e=prompt("service");choose(e,0);expect(close(bro.getMood(),3.35),"missing optional witnesses are supported");
bro=reset("service");expect(R.witness(bro,0)==::World.roster.brothers[2] && R.witness(bro,1)==::World.roster.brothers[1],"longest native service order chooses witnesses");
local tieA=makeBro(4,70),tieB=makeBro(5,70),senior=makeBro(6,90);
::World.roster.brothers=[bro,tieA,tieB,senior];
expect(R.witness(bro,0)==senior && R.witness(bro,1)==tieA,"sorting a later senior does not reverse equal-service roster order");
bro=reset("service");
::World.roster.brothers[2].alive=false;expect(R.witness(bro,0)==::World.roster.brothers[1] && R.witness(bro,1)==null,"dead witness cannot be selected");
foreach(change in ["dead","removed","impostor","uid","epoch","world","deployment","tactical","poor"]) {
    bro=reset("survival");e=prompt("survival");local money=::World.Assets.money;
    local cooldown=e.m.CooldownUntil;
    if(change=="dead")bro.alive=false;
    else if(change=="removed")::World.roster.brothers.remove(0);
    else if(change=="impostor") {local cloneBro=makeBro(bro.uid);cloneBro.data=S.copy(bro.data);::World.roster.brothers[0]=cloneBro;}
    else if(change=="uid")bro.data.UID=42;
    else if(change=="epoch")R.advanceEpoch();
    else if(change=="world")::World.Flags=::makeFlags();
    else if(change=="deployment")::World.State.combat=123;
    else if(change=="tactical")::Tactical.State={};
    else {::World.Assets.money=0;money=0;}
    refused(e,0,"stale or unaffordable scene: "+change);
    expect(::World.Assets.money==money && close(bro.getMood(),3) && S.count(bro.data,"narrative_event")==0 && !completed("survival"),"preflight prevents all mutation: "+change);
    expect(e.m.CooldownUntil==(["epoch","world"].find(change)!=null ? cooldown : 0),"only current untouched scene can reset native once-company cooldown: "+change);
}
bro=reset("survival");::World.Assets.money=59;e=prompt("survival");expect(e.m.ActiveScreen.Options.len()==2,"insufficient crowns hide paid option");
bro=reset("arena");::World.Assets.money=2147483640;e=prompt("arena");refused(e,0,"crown overflow refused before native payout");expect(!completed("arena") && ::World.Assets.money==2147483640,"overflow has no mutation");
e.clear();::World.Assets.money=1000;e.update();expect(e.getScore()==5,"untouched refused scene re-enters native scheduling after recovery");e.fire();choose(e,2);
expect(completed("arena") && ::World.Assets.money==1000 && ::Dossier.has(bro,e.m.ID,"Refuse"),"recovered refusal allows exactly one subsequent normal answer");
local plan={Money=100};R.checkMoney(plan,-60);rejected(function(){R.checkMoney(plan,-60);},"cumulative preflight money prevents aggregate overspend");
bro=reset("service");e=prompt("service");::World.roster.brothers.remove(2);
refused(e,0,"witness removed after prompt refuses entire branch");expect(::World.Assets.money==1000 && close(bro.getMood(),3),"all actor preflights precede supper charge");
bro=reset("survival");bro.m.Mood=5.9;e=prompt("survival");choose(e,0);expect(close(bro.getMood(),5.95),"native mood maximum clamps the authored reward");

// Rollback is ordinary save state, with no unsaved global eligibility ledger.
bro=reset("arena");local earlier={Flags=S.copy(::World.Flags.values),Data=S.copy(bro.data),Mood=S.copy(bro.m),Money=::World.Assets.money};
e=prompt("arena");choose(e,0);expect(completed("arena") && ::Dossier.has(bro,e.m.ID),"future outcome exists before rollback");
::World.Flags.values=S.copy(earlier.Flags);bro.data=S.restore(earlier.Data,bro.uid);bro.m=S.copy(earlier.Mood);::World.Assets.money=earlier.Money;R.advanceEpoch();
expect(!completed("arena") && !::Dossier.has(bro,e.m.ID) && R.spaced() && bro.getMood()==3 && ::World.Assets.money==1000,"earlier saved fields restore flag, crowns, native mood and dossier together");
e=prompt("arena");choose(e,2);expect(::World.Assets.money==1000 && ::Dossier.has(bro,e.m.ID,"Refuse"),"earlier state can take its own independent outcome");

// Partial native exceptions are terminal, honest and cannot duplicate a payout.
bro=reset("arena");e=prompt("arena");bro.worsenMood=function(a,r){throw "simulated native failure after fee";};
choose(e,0);
expect(e.m.ActiveScreen.Text.find("What has already been paid or done cannot be called back.")!=null
    && e.m.ActiveScreen.Options[0].Event==e,"partial native mutation has an honest fully bound result");
expect(::World.Assets.money==1100 && completed("arena") && ::World.Flags.get(definitions.arena.StatePrefix+".ReactionStatus")=="interrupted","partial payout persists terminal guard");
expect(e.m.CooldownUntil>0,"partial native failure preserves once-company cooldown");
expect(S.count(bro.data,"narrative_event")==0,"partial failure does not claim a completed anchored choice");
e=makeEvent("arena");e.fire();e.setScreen(e.getScreen("Fee"));expect(::World.Assets.money==1100,"fresh event after saved terminal state cannot repay");
expect(e.m.ActiveScreen.Text.find("Nothing is agreed.")!=null,"interrupted replay cannot claim the authored successful outcome");
bro=reset("arena");e=prompt("arena");choose(e,0);e.setScreen(e.getScreen("Freedom"));
expect(::World.Assets.money==1100 && close(bro.getMood(),2.65) && e.m.ActiveScreen.Text.find("cannot be called back.")!=null
    && !::Dossier.has(bro,e.m.ID,"Freedom"),"a different repeated answer cannot claim freeing a captive or change the saved outcome");
R.advanceEpoch();e.setScreen(e.getScreen("Fee"));
expect(e.m.ActiveScreen.Text.find("Nothing is agreed.")!=null && ::World.Assets.money==1100,"completed flag cannot bypass stale-campaign presentation guard or claim retained payment");

// Startup dependency version and capabilities are checked before hook registration.
local api=::Dossier;getroottable().rawdelete("Dossier");rejected(function(){N.DossierBridge.requireCompatible();},"absent mandatory DCD capability fails clearly");
::Dossier <- api;
foreach(method in ["get","getMilestones","hasMilestone","record","has","count","hasCapability","getEligibility"]) {
    local saved=::Dossier[method];::Dossier[method]=17;
    rejected(function(){N.DossierBridge.requireCompatible();},"noncallable required capability rejected: "+method);::Dossier[method]=saved;
}
local previousN=::NarrativeExpansion,previousInclude="include" in getroottable()?::include:null;
::startup <- {required=[],conflict=null,queued=false,loaded=false};
::include <- function(path){if(path.find("/load")!=null)::startup.loaded=true;};
::Hooks <- {function register(id,version,name){return {
    function require(...){foreach(dependency in vargv)::startup.required.push(dependency);},
    function conflictWith(spec){::startup.conflict=spec;},
    function queue(...){expect(::startup.required.len()==2 && !::startup.loaded,"dependencies declared before content registration");::startup.queued=true;}
};}};
dofile(project+"/mod/scripts/!mods_preload/mod_narrative_expansion_stage1.nut");
expect(::startup.required[0]=="mod_modern_hooks >= 0.6.0" && ::startup.required[1]=="mod_msu >= 1.9.0" && ::startup.conflict=="mod_dynamic_character_dossier < 0.10.4" && ::startup.queued,"exact framework dependency contract and optional DCD minimum; absent DCD is not required");
::NarrativeExpansion=previousN;if(previousInclude!=null)::include=previousInclude;

// Exercise the production world hooks: a reused Flags object still advances epoch.
::worldWrappers <- null;
N.MH <- {function hook(path,callback){if(path!="scripts/states/world_state")return;local q={onShow=null,onUpdate=null,onInit=null,onSerialize=null,onDeserialize=null};callback(q);::worldWrappers=q;}};
dofile(project+"/mod/narrative_expansion_stage1/integration/hooks.nut");
bro=reset("survival");e=prompt("survival");local epoch=R.Epoch,flags=::World.Flags;
local wrapper=::worldWrappers.onDeserialize(function(stream){return "loaded";});
expect(wrapper(null)=="loaded" && R.Epoch==epoch+1 && ::World.Flags==flags,"actual deserialize wrapper invalidates even reused flag object");
refused(e,0,"prepared choice cannot survive same-object reload");
epoch=R.Epoch;wrapper=::worldWrappers.onInit(function(){return "new";});expect(wrapper()=="new" && R.Epoch==epoch+1,"new campaign increments transient epoch");
// Actual native manager callback must refresh and close every refused/partial result.
// Previously a thrown start stopped it before both the UI refresh and button binding.
dofile("C:/path/to/.../reference/vanilla/scripts/events/event_manager.nut");
::World.State.screen <- {Shown=0,function show(event){this.Shown++;expect(event.m.ActiveScreen.Options[0].Event==event,"manager presents native-bound result buttons");}};
::World.State.menu <- {Popped=0,function pop(value){expect(value,"manager closes result with native backstep");this.Popped++;}};
::World.State.getEventScreen <- function(){return this.screen;};
::World.State.getMenuStack <- function(){return this.menu;};
foreach(partial in [false,true]) {
    bro=reset("arena");e=prompt("arena");
    if(partial)bro.worsenMood=function(a,r){throw "native failure after fee";};else ::World.Assets.money=2147483640;
    local manager={m={ActiveEvent=e,IsEventShown=true,VictoryScreen=null,DefeatScreen=null,ForceScreen=null,LastEventID=""},processInput=::event_manager.processInput};
    manager.setdelegate(getroottable());local shown=::World.State.screen.Shown,popped=::World.State.menu.Popped;
    manager.processInput(0);
    expect(::World.State.screen.Shown==shown+1 && manager.m.ActiveEvent==e,"native manager refreshes refused or partial result");
    local money=::World.Assets.money;manager.processInput(0);
    expect(manager.m.ActiveEvent==null && !manager.m.IsEventShown && ::World.State.menu.Popped==popped+1
        && ::World.Assets.money==money,"native manager closes without applying the answer again");
}
print("PASS "+checks+" deed reaction checks with native mood and public DCD API\n");

// 0.5.0 stories use the same actual native mood/screen routing and real DCD API.
local beforeStoryChecks=checks;
local capabilityRead=::Dossier.hasCapability;
::Dossier.hasCapability=function(name){return false;};
rejected(function(){N.DossierBridge.requireCompatible();},"API1 plus method names cannot replace required builtin eligibility capability");
::Dossier.hasCapability=capabilityRead;N.DossierBridge.requireCompatible();
local storyReset=function(kind) {
    local main=reset("service");main.data=S.newData(main.uid,1,1,0,0,false);
    if(kind=="first_kill")main.data.FirstKill={enemy="A credited victim",day=108,first_lifetime=true};
    else if(kind=="withdrawals"){main.data.Counters.company_retreats=3;M.award(main.data,"mark_of_flight",108,"observed",null,false);}
    else if(kind=="champion")M.award(main.data,"champions_bane",108,"observed",{enemy="Named Champion",enemyType=42},false);
    else if(kind=="veteran"){main.data.Counters.battles=25;M.award(main.data,"veteran",108,"observed",null,false);::World.roster.brothers.push(makeBro(4,3));}
    else M.award(main.data,"leviathans_bane",108,"observed",{location="Kraken swamp",battleResult="victory"},false);
    return main;
};
local newKinds=["first_kill","withdrawals","champion","veteran","kraken"];
foreach(kind in newKinds)for(local index=0;index<3;index++) {
    local main=storyReset(kind),scene=prompt(kind),money=::World.Assets.money;
    expect(scene.m.ActiveScreen.Characters.len()==(kind=="veteran"?2:1),"story prompt portraits identify prepared participants");
    local crown=kind=="first_kill"?[-20,0,0]:kind=="withdrawals"?[-25,0,0]:kind=="veteran"?[0,0,-25]:kind=="kraken"?[-30,0,0]:[0,0,0];
    local primaryMood=kind=="first_kill"?[0.2,0.1,-0.15]:kind=="withdrawals"?[0.25,0.1,-0.2]:kind=="champion"?[0.2,-0.2,0.05]:kind=="veteran"?[0.15,-0.15,0.1]:[0.25,0.1,-0.2];
    choose(scene,index);
    expect(::World.Assets.money==money+crown[index] && close(main.getMood(),3+primaryMood[index]),"story's exact authored native cost and mood");
    expect(::Dossier.has(main,scene.m.ID,definitions[kind].Choices[index].ID) && S.count(main.data,"narrative_event")==1,"story writes one owned choice memory");
    expect(completed(kind) && ::World.Flags.get(definitions[kind].StatePrefix+".ReactionStatus")=="completed","story normal completion terminal status");
    local oldMoney=::World.Assets.money,oldMood=main.getMood();scene.setScreen(scene.getScreen(definitions[kind].Choices[index].ID));
    expect(::World.Assets.money==oldMoney && main.getMood()==oldMood && S.count(main.data,"narrative_event")==1,"story result cannot replay effects or memory");
    expect(R.memoryKey(definitions[kind])==definitions[kind].ID,"new scene uses semantic per-event namespaced key");
    if(kind=="veteran")expect(close(::World.roster.brothers[3].getMood(),3+[-0.15,0.2,0.25][index]) && ::World.roster.brothers[1].getMood()==3,"blanket affects actual newcomer, not an older witness");
    else if(kind=="withdrawals")expect(close(::World.roster.brothers[2].getMood(),3+[0.1,0.1,0.15][index]),"pack owner changes selected longest-serving burdened witness");
    else if(kind=="champion")expect(close(::World.roster.brothers[2].getMood(),index==1?3.15:3),"only embellished boast affects witness");
    else if(kind=="kraken")expect(close(::World.roster.brothers[2].getMood(),index==2?3.05:3),"only public basin lesson affects witness");
    scene.onUpdateScore();expect(scene.getScore()==0,"new scene is once per company");
}
foreach(kind,paid in {first_kill={Index=0,Cost=20},withdrawals={Index=0,Cost=25},veteran={Index=2,Cost=25},kraken={Index=0,Cost=30}}) {
    local main=storyReset(kind);::World.Assets.money=paid.Cost-1;local scene=prompt(kind);
    expect(scene.m.ActiveScreen.Options.len()==2,"unaffordable story purchase is hidden while free answers remain");
    main=storyReset(kind);scene=prompt(kind);::World.Assets.money=paid.Cost-1;
    refused(scene,paid.Index,"story purchase became unaffordable after prompt");
    expect(::World.Assets.money==paid.Cost-1 && main.getMood()==3 && !completed(kind) && S.count(main.data,"narrative_event")==0,"purchase race changes neither native resources nor story state");
    main=storyReset(kind);::World.Assets.money=paid.Cost;scene=prompt(kind);choose(scene,paid.Index);
    expect(::World.Assets.money==0 && completed(kind),"exactly affordable story purchase spends once without overdraft");
}
foreach(kind in ["first_kill","kraken"])foreach(elapsed in [-1,0,1,2,14,15,30,31]) {
    local main=storyReset(kind);::World.clock.Days=108+elapsed;
    expect((R.proof(main,kind)!=null)==(elapsed>=2 && elapsed<=(kind=="kraken"?30:14)),"observed story date window boundaries");
}
foreach(kind in ["first_kill","kraken","champion"]) {
    local main=storyReset(kind);
    if(kind=="first_kill")main.data.FirstKill.first_lifetime=false;
    else {local id=kind=="kraken"?"leviathans_bane":"champions_bane";main.data.MilestoneDetails[id].source="explicit";}
    expect(R.proof(main,kind)==null,"non-observed/imported evidence cannot claim story fact");
}
local main=storyReset("first_kill");main.data.FirstKill.day=null;expect(R.proof(main,"first_kill")==null,"undated first kill cannot be recent");
main=storyReset("withdrawals");main.data.Counters.company_retreats=2;main.data.Counters.retreats=20;
expect(R.proof(main,"withdrawals")==null,"mixed individual retreat tally cannot qualify company withdrawal scene");
main=storyReset("withdrawals");main.data.Milestones.clear();main.data.MilestoneDetails.clear();
expect(R.proof(main,"withdrawals")!=null,"undated precise observed withdrawal total qualifies without claiming recency");
::World.roster.brothers=[main];local lonePacks=makeEvent("withdrawals");lonePacks.onUpdateScore();
expect(lonePacks.getScore()==0,"burden dispute needs its actual second participant");
main=storyReset("withdrawals");local lostWitness=prompt("withdrawals");::World.roster.brothers.remove(2);
refused(lostWitness,0,"prepared burdened witness left");
expect(::World.Assets.money==1000 && main.getMood()==3 && !completed("withdrawals"),"witness preflight precedes pack purchase");
main=storyReset("champion");main.data.MilestoneDetails.champions_bane.Data.clear();expect(R.proof(main,"champion")==null,"champion scene needs recorded opponent context");
main=storyReset("champion");main.data.MilestoneDetails.champions_bane.day=null;expect(R.proof(main,"champion")==null,"unknown champion provenance does not claim observed named kill");
main=storyReset("kraken");main.data.MilestoneDetails.leviathans_bane.day=null;expect(R.proof(main,"kraken")==null,"unknown Kraken award date cannot claim recent aftermath");
main=storyReset("veteran");main.data.MilestoneDetails.veteran.day=null;main.data.MilestoneDetails.veteran.source="legacy";
expect(R.proof(main,"veteran")!=null,"legacy earned veteran status needs no fabricated award date");
main=storyReset("first_kill");local snapshotRead=::Dossier.get;
::Dossier.get=function(bro){throw "Full snapshot must not run for thin eligibility";};
expect(R.proof(main,"first_kill")!=null,"eligibility read avoids full Chronicle snapshot");::Dossier.get=snapshotRead;
foreach(days in [-1,0,10,11]) {
    main=storyReset("veteran");::World.roster.brothers[3].days=days;
    expect((R.proof(main,"veteran")!=null)==(days>=0 && days<=10),"newcomer native service bounds");
}
main=storyReset("veteran");local newbro=::World.roster.brothers[3];::World.roster.brothers.push(makeBro(5,2));
expect(R.newcomer(main).uid==5,"youngest service first, stable selection");::World.roster.brothers[4].days=3;
expect(R.newcomer(main)==newbro,"equal newcomer service uses stable roster order");
main=storyReset("veteran");local scene=prompt("veteran");::World.roster.brothers[3].days=11;::World.roster.brothers.push(makeBro(5,1));
refused(scene,2,"prepared newcomer aged out despite another eligible newcomer");expect(::World.Assets.money==1000 && !completed("veteran"),"prepared newcomer preflight precedes purchase");
foreach(kind in newKinds)foreach(change in ["removed","uid","epoch","tactical","qualification"]) {
    main=storyReset(kind);scene=prompt(kind);
    if(change=="removed")::World.roster.brothers.remove(0);
    else if(change=="uid")main.data.UID=99;
    else if(change=="epoch")R.advanceEpoch();
    else if(change=="tactical")::Tactical.State={};
    else if(kind=="first_kill")main.data.FirstKill=null;
    else if(kind=="withdrawals")main.data.Counters.company_retreats=0;
    else if(kind=="veteran"){main.data.Counters.battles=0;main.data.Milestones.clear();}
    else main.data.Milestones.clear();
    refused(scene,0,"prepared story invalidated: "+kind+" "+change);
    expect(::World.Assets.money==1000 && main.getMood()==3 && S.count(main.data,"narrative_event")==0 && !completed(kind),"invalid story mutates nothing");
}
foreach(kind in newKinds) {
    main=storyReset(kind);scene=prompt(kind);main.improveMood=function(a,r){throw "native story mood failure";};
    choose(scene,0);expect(::World.Flags.get(definitions[kind].StatePrefix+".ReactionStatus")=="interrupted" && S.count(main.data,"narrative_event")==0,"interrupted story is terminal without successful memory");
    local partialMoney=::World.Assets.money;scene.setScreen(scene.getScreen(definitions[kind].Choices[0].ID));
    expect(::World.Assets.money==partialMoney,"interrupted story cannot repeat payment");
}
// Earlier-save restoration uses copied native flags and actual Store restore.
// The production load epoch blocks the old screen even when Flags is reused.
foreach(kind in newKinds) {
    main=storyReset(kind);
    local earlierStory={Flags=S.copy(::World.Flags.values),Data=S.copy(main.data),Mood=S.copy(main.m),Money=::World.Assets.money};
    scene=prompt(kind);choose(scene,0);
    local completedFlags=S.copy(::World.Flags.values),completedData=S.copy(main.data);
    ::World.Flags.values=S.copy(completedFlags);main.data=S.restore(completedData,main.uid);R.advanceEpoch();
    local loadedScene=makeEvent(kind);loadedScene.onUpdateScore();
    expect(loadedScene.getScore()==0 && S.count(main.data,"narrative_event")==1,"completed story remains once-company after Store/flag restore");
    ::World.Flags.values=S.copy(earlierStory.Flags);main.data=S.restore(earlierStory.Data,main.uid);main.m=S.copy(earlierStory.Mood);::World.Assets.money=earlierStory.Money;R.advanceEpoch();
    scene.setScreen(scene.getScreen(definitions[kind].Choices[0].ID));
    expect(::World.Assets.money==1000 && main.getMood()==3 && !completed(kind) && S.count(main.data,"narrative_event")==0,"stale story result cannot mutate earlier-save state");
    scene=prompt(kind);choose(scene,0);
    expect(completed(kind) && S.count(main.data,"narrative_event")==1,"fresh earlier-save story can be accepted exactly once");
}
foreach(profile in ["greedy","brutal"])for(local index=0;index<3;index++) {
    main=storyReset("champion");main.skills.entries[profile=="greedy"?"trait.greedy":"trait.bloodthirsty"] <- {};
    scene=prompt("champion");choose(scene,index);local variant=definitions.champion.Choices[index].Personality[profile];
    expect(scene.m.ActiveScreen.Text==variant.Text && close(main.getMood(),3+variant.Mood),"champion personality text and mood agree");
}
main=storyReset("first_kill");scene=prompt("first_kill");choose(scene,1);
main.data.FirstKill=null;main.data.Counters.company_retreats=3;M.award(main.data,"mark_of_flight",108,"observed",null,false);::World.clock.Days=117;
scene=prompt("withdrawals");choose(scene,1);expect(S.count(main.data,"narrative_event")==2,"different story kinds retain independent memories for one brother");
foreach(id in ["survival","arena","service"])expect(R.memoryKey(definitions[id])==definitions[id].ID,"all scene facts use their current semantic event identity");
foreach(kind in ["survival","arena","service","first_kill","withdrawals","champion","veteran","kraken"]) {
    main=newKinds.find(kind)!=null ? storyReset(kind) : reset(kind);
    local def=definitions[kind],answer=def.Choices[0];
    ::World.Flags.set(def.StatePrefix+".Completed",true);::World.Flags.set(def.StatePrefix+".ReactionStatus","started");
    ::World.Flags.set(def.StatePrefix+".Outcome",answer.Outcome);
    scene=makeEvent(kind);scene.fire();scene.setScreen(scene.getScreen(answer.ID));
    expect(scene.m.ActiveScreen.Text.find("Nothing is agreed.")!=null && scene.m.ActiveScreen.Options[0].Event==scene,
        "saved started deed cannot falsely claim a completed authored answer");
    expect(::World.Assets.money==1000 && main.getMood()==3 && S.count(main.data,"narrative_event")==0,
        "saved started deed cannot replay native effects or create a successful memory");
}
foreach(kind in ["survival","arena","service","first_kill","withdrawals","champion","veteran","kraken"])foreach(change in ["epoch","reload"]) {
    main=newKinds.find(kind)!=null ? storyReset(kind) : reset(kind);
    local def=definitions[kind],answer=def.Choices[0];scene=prompt(kind);
    local originalMoney=::World.Assets.addMoney,originalMood=main.improveMood;
    local invalidate=function(){
        if(change=="reload")::World.Flags.values={RestoredCampaign=true};
        R.advanceEpoch();N.SceneSafety.advanceEpoch();
    };
    ::World.Assets.addMoney=function(delta){this.money+=delta;invalidate();};
    main.improveMood=function(amount,reason){originalMood.call(this,amount,reason);invalidate();};
    expect(scene.processInput(0),"synchronous deed callback race retains a native result");
    ::World.Assets.addMoney=originalMoney;main.improveMood=originalMood;
    expect(scene.m.ActiveScreen.Text.find("Nothing is agreed.")!=null && scene.m.ActiveScreen.Options[0].Event==scene,
        "changed-campaign deed has an honest bound refusal");
    expect(S.count(main.data,"narrative_event")==0,"changed-campaign deed cannot anchor a false successful memory");
    expect(change=="reload" ? ::World.Flags.values.len()==1 && ::World.Flags.get("RestoredCampaign")
        : ::World.Flags.get(def.StatePrefix+".Completed") && ::World.Flags.get(def.StatePrefix+".ReactionStatus")=="started",
        "interruption handler cannot overwrite an in-place restored campaign or write across epochs");
}
main=storyReset("first_kill");main.rawdelete("isAlive");
local delegatedActor={function isAlive(){return this.alive;}};delegatedActor.setdelegate(getroottable());main.setdelegate(delegatedActor);
expect(!("isAlive" in main) && R.proof(main,"first_kill")!=null,"native inherited alive method preserves paired eligibility");
main.alive=false;expect(R.proof(main,"first_kill")==null,"native inherited alive method rejects a dead paired actor");
foreach(kind in ["survival","arena","service","first_kill","withdrawals","champion","veteran","kraken"]) {
    main=newKinds.find(kind)!=null ? storyReset(kind) : reset(kind);scene=prompt(kind);scene.clear();
    expect(scene.m.NEActors.len()==0 && scene.m.NEReactionUIDs.len()==0 && scene.m.NEReactionWorld==null
        && scene.m.NEReactionEpoch==null,"native clear releases prepared reaction identities and campaign reference");
    scene.setScreen(scene.getScreen(definitions[kind].Choices[0].ID));
    expect(scene.m.ActiveScreen.Text.find("Nothing is agreed.")!=null && scene.m.ActiveScreen.Options[0].Event==scene
        && ::World.Assets.money==1000 && main.getMood()==3 && !completed(kind) && S.count(main.data,"narrative_event")==0,
        "direct stale reaction result after native clear cannot apply effects, flags or memory");
}
print("PASS "+(checks-beforeStoryChecks)+" story checks with native mood/public thin eligibility\n");
