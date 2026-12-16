// Existing recruitment/prototype scenes: real native screen and tag routing.
// Native roster/effect services are fixtures; this is not a native save test.
local project=vargv[0],checks=0;
::NEProject <- project;dofile(project+"/tests/stage1-harness.nut");
function expect(value,message){if(!value)throw "FAIL "+message;checks++;}
::Tactical <- {State=null};
::World.State.combat <- 0;::World.State.getCombatStartTime <- function(){return this.combat;};
local makeEvent=function(definition=null){
    if(definition==null)definition=::NarrativeExpansion.Registry.Definitions[0];
    local e=clone ::ne_narrative_event;e.m=clone e.m;e.m.Screens=[];
    e.buildText <- function(text){return text;};e.create();e.configure(definition);
    foreach(screen in e.m.Screens)screen.setdelegate(getroottable());return e;
};
local reset=function(){
    ::World.Flags=::makeFlags();::World.clock.Days=2;
    ::World.State.combat=0;::Tactical.State=null;::World.State.paused=false;::World.State.player.travelling=true;
    ::World.Assets.money=1000;::World.Assets.medicine=10;::World.Assets.maximum=20;
    ::World.Assets.origin.id="scenario.southern_mercenaries";::World.temporary.clear();
    local bro=::makeBrother();bro.uid <- 1;
    ::World.roster.brothers=[bro];return bro;
};
local refused=function(e,index){
    expect(e.processInput(index),"refused choice remains on a native result screen");
    expect(e.m.ActiveScreen.Text.find("Nothing is agreed.")!=null,"refused result does not claim success");
    expect(e.m.ActiveScreen.Options[0].Event==e && !e.processInput(0),"native refusal close button is fully bound");
};
local bro=reset(),e=makeEvent();e.fire();
::World.roster.brothers=[::makeBrother()];refused(e,1);
expect(::World.Assets.money==1000 && !bro.skills.hasSkill("trait.ne_stage1_ruthless"),"removed robbery actor cannot receive effects or crowns");
bro=reset();bro.rawdelete("isAlive");bro.setdelegate({function isAlive(){return this.alive;}});
expect(!("isAlive" in bro) && ::NarrativeExpansion.SceneSafety.active(bro),"native inherited alive method is resolved through table delegation");
bro.alive=false;expect(!::NarrativeExpansion.SceneSafety.active(bro),"inherited alive method still rejects a dead actor");

// Changed native actor/campaign handles must reject before any authored effect.
::Dossier <- {function get(bro){return {UID=bro.uid};}};
foreach(change in ["dead","impostor","flags","uid","epoch","world","deployment","tactical"]) {
    bro=reset();e=makeEvent();e.fire();local cooldown=e.m.CooldownUntil;
    if(change=="dead")bro.alive=false;
    else if(change=="impostor"){local replacement=::makeBrother();replacement.uid <- bro.uid;::World.roster.brothers[0]=replacement;}
    else if(change=="flags")bro.flags=::makeFlags();
    else if(change=="uid")bro.uid=2;
    else if(change=="epoch")::NarrativeExpansion.SceneSafety.advanceEpoch();
    else if(change=="world")::World.Flags=::makeFlags();
    else if(change=="deployment")::World.State.combat=1;
    else ::Tactical.State={};
    refused(e,1);
    expect(::World.Assets.money==1000 && !bro.skills.hasSkill("trait.ne_stage1_ruthless")
        && !::World.Flags.get("NEStage1.Stranger.Completed"),"all mutation refused for "+change);
    expect(e.m.CooldownUntil==(["world","epoch"].find(change)!=null ? cooldown : 0),"only current untouched refusal resets its native cooldown: "+change);
}
getroottable().rawdelete("Dossier");
foreach(change in ["medicine","roster","overflow","origin"]) {
    bro=reset();e=makeEvent();e.fire();
    if(change=="medicine")::World.Assets.medicine=1;
    else if(change=="roster")::World.Assets.maximum=1;
    else if(change=="origin")::World.Assets.origin.id="scenario.manhunters";
    else ::World.Assets.money=2147483640;
    local money=::World.Assets.money,medicine=::World.Assets.medicine;
    refused(e,change=="overflow" ? 1 : 0);
    expect(::World.Assets.money==money && ::World.Assets.medicine==medicine && ::World.roster.getSize()==1
        && !::World.Flags.get("NEStage1.Stranger.Completed"),"post-prompt resource race changes nothing: "+change);
}
foreach(answer in ["Help","Leave"]) {
    bro=reset();e=makeEvent();e.fire();::World.roster.brothers=[::makeBrother()];
    expect(e.processInput(answer=="Help" ? 0 : 2),"irrelevant departed robber does not block "+answer);
    expect(::World.Assets.money==1000 && ::World.Assets.medicine==(answer=="Help" ? 8 : 10)
        && ::World.Flags.get("NEStage1.Stranger.Outcome")== (answer=="Help" ? "helped" : "left"),"only the actors required by the current answer are guarded");
}
// Recover an untouched refusal through the real update/fire path.
bro=reset();e=makeEvent();e.fire();::World.Assets.medicine=0;refused(e,0);
::World.Assets.medicine=10;e.clear();e.update();expect(e.getScore()==30,"refused choice remains schedulable after resources recover");
e.fire();e.processInput(0);expect(::World.Assets.medicine==8 && ::World.roster.getSize()==2,"recovered rescue applies exactly once");

// Native failures after medicine/payout are terminal and keep a bound close.
foreach(answer in ["Help","Rob"]) {
    bro=reset();e=makeEvent();e.fire();
    local originalCreate=::World.temporary.create,originalNew=getroottable()["new"];
    if(answer=="Help")::World.temporary.create=function(path){throw "native recruit failure after medicine";};
    else getroottable()["new"]=function(path){throw "native trait failure after crowns";};
    expect(e.processInput(answer=="Help" ? 0 : 1),"native failure returns a result");
    ::World.temporary.create=originalCreate;getroottable()["new"]=originalNew;
    expect(e.m.ActiveScreen.Text.find("cannot be called back.")!=null && e.m.ActiveScreen.Options[0].Event==e,"partial result has honest text and a native close");
    expect(::World.Flags.get("NEStage1.Stranger.Completed") && ::World.Flags.get("NEStage1.Stranger.ChoiceStatus")=="interrupted"
        && ::World.Flags.get("NEStage1.Stranger.Outcome")=="interrupted","partial native failure persists a terminal interruption");
    local money=::World.Assets.money,medicine=::World.Assets.medicine;
    expect(money==(answer=="Help" ? 1000 : 1150) && medicine==(answer=="Help" ? 8 : 10),"partial native consequence is retained");
    e.clear();e=makeEvent();e.fire();e.setScreen(e.getScreen(answer));
    expect(::World.Assets.money==money && ::World.Assets.medicine==medicine && ::World.roster.getSize()==1
        && e.m.ActiveScreen.Text.find("Nothing is agreed.")!=null,"fresh event cannot replay a saved interrupted choice");
}
// Completed and in-progress saved results cannot be presented as another choice.
bro=reset();e=makeEvent();e.fire();e.processInput(1);e.setScreen(e.getScreen("Help"));
expect(::World.Assets.money==1150 && ::World.Assets.medicine==10 && ::World.roster.getSize()==1
    && e.m.ActiveScreen.Text.find("cannot be called back.")!=null,"different replay cannot falsely claim a rescue");
foreach(status in ["started","interrupted"]) {
    bro=reset();::World.Flags.set("NEStage1.Stranger.Completed",true);::World.Flags.set("NEStage1.Stranger.Outcome","robbed");
    ::World.Flags.set("NEStage1.Stranger.ChoiceStatus",status);::World.Flags.set("NEStage1.Stranger.ChoiceID","Rob");
    e=makeEvent();e.fire();e.setScreen(e.getScreen("Rob"));
    expect(::World.Assets.money==1000 && e.m.ActiveScreen.Text.find("Nothing is agreed.")!=null,"saved "+status+" answer cannot claim authored success");
}
// Unsupported old completion metadata is refused; use new saves for this build.
bro=reset();::World.Flags.set("NEStage1.Stranger.Completed",true);::World.Flags.set("NEStage1.Stranger.Outcome","robbed");
e=makeEvent();e.fire();e.setScreen(e.getScreen("Rob"));
expect(::World.Assets.money==1000 && e.m.ActiveScreen.Text.find("Nothing is agreed.")!=null,"old completion metadata cannot claim a supported successful result");

// World load reuses native Flags; the production wrapper invalidates old prompts.
::worldWrappers <- null;
::NarrativeExpansion.MH <- {function hook(path,callback){if(path!="scripts/states/world_state")return;local q={onShow=null,onUpdate=null,onInit=null,onSerialize=null,onDeserialize=null};callback(q);::worldWrappers=q;}};
dofile(project+"/mod/narrative_expansion_stage1/integration/hooks.nut");
foreach(phase in ["onInit","onDeserialize"]) {
    bro=reset();e=makeEvent();e.fire();local flags=::World.Flags;
    local wrapped=::worldWrappers[phase](function(...){return 7;});
    expect(phase=="onInit" ? wrapped()==7 : wrapped(null)==7,"native world wrapper retains the original result");
    expect(::World.Flags==flags,"reused flag identity fixture");refused(e,1);
    expect(::World.Assets.money==1000,"old prompt cannot cross a native "+phase);
}

// Both test-only scenes use the same guards, while keeping their saved identities.
dofile(project+"/mod/narrative_expansion_stage1/content/events/02_resolve_drill.nut");
dofile(project+"/mod/narrative_expansion_stage1/content/events/03_keepsake_blade.nut");
local drill=::NarrativeExpansion.Registry.Definitions[1],blade=::NarrativeExpansion.Registry.Definitions[2];
bro=reset();e=makeEvent(drill);e.fire();::World.roster.brothers=[::makeBrother()];refused(e,0);
expect(!bro.skills.hasSkill("trait.ne_stage1_ruthless") && !::World.Flags.get(drill.StatePrefix+".Completed"),"removed learner cannot gain a test trait");
bro=reset();e=makeEvent(drill);e.fire();bro.skills.add({m={ID="trait.ne_stage1_ruthless"}});e.processInput(0);
expect(::World.Flags.get(drill.StatePrefix+".Outcome")=="trained","idempotent existing trait preserves the authored prototype path");
local originalNew=getroottable()["new"],originalStash=::World.Assets.getStash;
::testSafetyStash <- {items=[],capacity=1,function getItems(){return this.items;},function hasEmptySlot(){return this.items.len()<this.capacity;},
    function getNumberOfEmptySlots(){return this.capacity-this.items.len();},
    function add(item){if(!this.hasEmptySlot())return null;this.items.push(item);return this.items.len()-1;}};
::World.Assets.getStash=function(){return ::testSafetyStash;};
getroottable()["new"]=function(path){return {flags=::makeFlags(),function getFlags(){return this.flags;},function getIcon(){return "weapons/melee/sword_01_70x70.png";},function getName(){return "Shortsword";},function getID(){return "weapon.shortsword";}};};
bro=reset();e=makeEvent(blade);e.fire();::testSafetyStash.capacity=0;refused(e,0);
expect(::testSafetyStash.items.len()==0 && !::World.Flags.get(blade.StatePrefix+".Completed"),"full-stash race refuses before item creation");
::testSafetyStash.capacity=1;bro=reset();e=makeEvent(blade);e.fire();e.processInput(0);
expect(::testSafetyStash.items.len()==1 && ::testSafetyStash.items[0].flags.get("NarrativeExpansion.DisplayName")=="Roadkeeper","prototype native item/tag path remains intact");
::World.Assets.getStash=originalStash;getroottable()["new"]=originalNew;

// Scalar terminal metadata and cooldown survive real native serializers.
dofile("C:/path/to/.../reference/vanilla/scripts/tools/tag_collection.nut");
local tags=clone ::tag_collection;tags.m={};
foreach(key,value in ::World.Flags.values)tags.set(key,value);
local stream={values=[],position=0};
foreach(suffix in ["U16","U8","I32","F32","Bool","String"]) {
    stream["write"+suffix] <- function(value){this.values.push(value);};
    stream["read"+suffix] <- function(){return this.values[this.position++];};
}
tags.onSerialize(stream);local loaded=clone ::tag_collection;loaded.m={};loaded.onDeserialize(stream);
expect(loaded.get(blade.StatePrefix+".Completed") && loaded.get(blade.StatePrefix+".ChoiceStatus")=="completed"
    && loaded.get(blade.StatePrefix+".ChoiceID")=="Keep","native tag serializer preserves terminal choice metadata");
::World.Flags=loaded;e.onSerialize(stream);local restored=makeEvent(blade);restored.onDeserialize(stream);
expect(restored.m.CooldownUntil==e.m.CooldownUntil,"native event serializer preserves once-company cooldown");
restored.onUpdateScore();expect(restored.getScore()==0,"restored completed prototype remains excluded");

// Synchronous native hooks can invalidate a choice between or inside effects.
foreach(change in ["removed","flags","epoch","reload","factory"]) {
    bro=reset();e=makeEvent();e.fire();local oldFlags=::World.Flags;
    local originalMoney=::World.Assets.addMoney,originalNew=getroottable()["new"];
    ::World.Assets.addMoney=function(delta){
        this.money+=delta;
        if(change=="removed")::World.roster.brothers=[::makeBrother()];
        else if(change=="flags")bro.flags=::makeFlags();
        else if(change=="epoch")::NarrativeExpansion.SceneSafety.advanceEpoch();
        else if(change=="reload"){::World.Flags.values={};::NarrativeExpansion.SceneSafety.advanceEpoch();}
    };
    if(change=="factory")getroottable()["new"]=function(path){
        ::World.roster.brothers=[::makeBrother()];return originalNew(path);
    };
    expect(e.processInput(1),"synchronous native race retains result routing: "+change);
    ::World.Assets.addMoney=originalMoney;getroottable()["new"]=originalNew;
    expect(::World.Assets.money==1150 && !bro.skills.hasSkill("trait.ne_stage1_ruthless") && !bro.flags.get("NEStage1.RobbedStranger"),
        "later trait/flag effects cannot touch a stale actor: "+change);
    expect(e.m.ActiveScreen.Options[0].Event==e && e.m.ActiveScreen.Text.find("The conversation")!=null,"race has an honest bound close: "+change);
    if(change=="reload")expect(::World.Flags==oldFlags && ::World.Flags.values.len()==0,"failure handler cannot write into in-place restored campaign flags");
    else expect(oldFlags.get("NEStage1.Stranger.Completed")
        && oldFlags.get("NEStage1.Stranger.ChoiceStatus")== (change=="epoch" ? "started" : "interrupted"),
        "original campaign retains a terminal guard without epoch-crossing writes: "+change);
}
bro=reset();e=makeEvent();e.fire();local oldFlags=::World.Flags,oldAssets=::World.Assets,originalMedicine=oldAssets.addMedicine;
oldAssets.addMedicine=function(delta){
    this.medicine+=delta;::World.Flags=::makeFlags();::World.Assets=clone this;
    ::World.Assets.money=777;::World.Assets.medicine=99;
};
expect(e.processInput(0),"medicine callback campaign change stays closeable");
expect(oldAssets.medicine==8 && ::World.Assets.medicine==99 && ::World.Assets.money==777
    && ::World.roster.getSize()==1 && ::World.Flags.values.len()==0,"later recruitment and failure state cannot mutate replacement campaign assets/flags");
::World.Assets=oldAssets;oldAssets.addMedicine=originalMedicine;
bro=reset();e=makeEvent();e.fire();local originalCreate=::World.temporary.create;
::World.temporary.create=function(path){local created=originalCreate.call(this,path);created.onHired=function(){::World.roster.brothers.remove(1);};return created;};
expect(e.processInput(0),"native hire callback ownership change stays closeable");::World.temporary.create=originalCreate;
expect(::World.Assets.medicine==8 && ::World.roster.getSize()==1 && !e.m.NEActors.stranger.flags.get("NEStage1.Rescued")
    && ::World.Flags.get("NEStage1.Stranger.ChoiceStatus")=="interrupted","removed newly hired brother receives neither rescue flag nor successful completion");
foreach(phase in ["constructor","setup"]) {
    bro=reset();e=makeEvent();e.fire();local originalCreate=::World.temporary.create;
    ::World.temporary.create=function(path){
        local created=originalCreate.call(this,path);
        if(phase=="constructor")::World.Assets.maximum=1;
        else {local originalSetup=created.setStartValuesEx;created.setStartValuesEx=function(backgrounds){originalSetup.call(this,backgrounds);::World.Assets.maximum=1;};}
        return created;
    };
    expect(e.processInput(0),"within-recruit roster race retains result routing");::World.temporary.create=originalCreate;
    expect(::World.Assets.medicine==8 && ::World.roster.getSize()==1 && ::World.Flags.get("NEStage1.Stranger.ChoiceStatus")=="interrupted",
        "native "+phase+" cannot exceed the now full active roster");
}
bro=reset();e=makeEvent();e.fire();local originalCreate=::World.temporary.create;
::World.temporary.create=function(path){local created=originalCreate.call(this,path);::NarrativeExpansion.SceneSafety.advanceEpoch();return created;};
expect(e.processInput(0),"recruit constructor campaign change remains closeable");::World.temporary.create=originalCreate;
expect(::World.temporary.brothers[0].background.id=="background.farmhand" && ::World.roster.getSize()==1,"no recruit setup continues after constructor changes campaign");
bro=reset();e=makeEvent();e.fire();local originalAdd=::World.roster.add;
::World.roster.add=function(created){originalAdd.call(this,created);::NarrativeExpansion.SceneSafety.advanceEpoch();};
expect(e.processInput(0),"recruit transfer campaign change remains closeable");::World.roster.add=originalAdd;
expect(::World.roster.getSize()==2 && !::World.roster.brothers[1].hired && ::World.temporary.brothers.len()==1,
    "temporary clear/onHired cannot continue after native transfer changes campaign");
bro=reset();e=makeEvent(drill);e.fire();::World.roster.brothers=[::makeBrother()];refused(e,1);
expect(!::World.Flags.get(drill.StatePrefix+".Completed"),"required prepared learner still guards the no-effect answer");
bro=reset();bro.alive=false;::World.roster.brothers.push(::makeBrother());e=makeEvent();e.fire();
expect(e.m.NEActors.robber==::World.roster.brothers[1],"generic selector ignores dead retained roster entries");

// MSU service facade follows documented getValue/callback behavior. Native
// save deserialize and the installed MSU classes remain separate manual checks.
local savedN=::NarrativeExpansion;
::include <- function(path){};
::Hooks <- {function register(id,version,name){return {function require(...){},function conflictWith(spec){if(spec!="mod_dynamic_character_dossier < 0.10.4")throw "Unexpected optional-provider minimum";},function queue(...){}};}};
dofile(project+"/mod/scripts/!mods_preload/mod_narrative_expansion_stage1.nut");
expect(!::NarrativeExpansion.PromptTests,"production preload defaults ordered fixtures off");
::controlFixture <- {Saved=null,Setting=null,Count=0};
local page={function addBooleanSetting(id,value,name,description){
    expect(id=="PromptTests" && value==false,"new MSU prompt setting defaults off");::controlFixture.Count++;
    local setting={Value=::controlFixture.Saved==null ? value : ::controlFixture.Saved,Persistence=true,Callbacks=[],
        function getValue(){return this.Value;},function setPersistence(value){this.Persistence=value;},
        function addBeforeChangeCallback(callback){this.Callbacks.push(callback);},
        function set(value){foreach(callback in this.Callbacks)callback.call(this,value);this.Value=value;}};
    ::controlFixture.Setting=setting;return setting;
}};
::MSU <- {Class={Mod=function(id,version,name){return {ModSettings={function addPage(id){return page;}}};}}};
::NarrativeExpansion.BB <- {function log(message){}};::NarrativeExpansion.TestMode=true;
dofile(project+"/mod/narrative_expansion_stage1/integration/test_controls.nut");
expect(!::NarrativeExpansion.PromptTests && !::controlFixture.Setting.Persistence,"new test control is off and does not persist across campaigns");
::controlFixture.Setting.set(true);expect(::NarrativeExpansion.PromptTests,"explicit prompt opt-in propagates");
::controlFixture.Setting.set(false);expect(!::NarrativeExpansion.PromptTests,"explicit normal scheduling propagates");
::controlFixture.Saved=true;dofile(project+"/mod/narrative_expansion_stage1/integration/test_controls.nut");
expect(::NarrativeExpansion.PromptTests && ::controlFixture.Setting.Value,"already restored true setting is retained without a reset");
::controlFixture.Setting.set(false);::controlFixture.Setting.set(true);
expect(::NarrativeExpansion.PromptTests,"campaign restored setting callback remains active");
::NarrativeExpansion.TestMode=false;local count=::controlFixture.Count;
dofile(project+"/mod/narrative_expansion_stage1/integration/test_controls.nut");
expect(::controlFixture.Count==count,"Release does not create an ordered fixture control");
getroottable().rawdelete("MSU");::NarrativeExpansion=savedN;
bro=reset();e=makeEvent();e.fire();e.clear();
expect(e.m.NEActors.len()==0 && e.m.NESceneActors.len()==0 && e.m.NESceneItems.len()==0
    && e.m.NESceneWorld==null && e.m.NESceneEpoch==null,"native clear releases all prepared actor/item/campaign captures");
e.setScreen(e.getScreen("Help"));
expect(e.m.ActiveScreen.Text.find("Nothing is agreed.")!=null && e.m.ActiveScreen.Options[0].Event==e
    && ::World.Assets.medicine==10 && ::World.roster.getSize()==1 && !::World.Flags.get("NEStage1.Stranger.Completed"),
    "direct stale result after native clear cannot rescue or spend medicine");
bro=reset();e=makeEvent();e.fire();e.processInput(1);e.clear();
expect(::World.Flags.get("NEStage1.Stranger.Completed") && ::World.Flags.get("NEStage1.Stranger.Outcome")=="robbed"
    && ::World.Assets.money==1150,"capture cleanup preserves saved completed outcome and already applied consequences");
// A compiled choice can request more than one recruit/item. Reserve the whole
// capacity before charging or creating anything, rather than checking the same
// still-empty slot independently for each effect.
local safety=::NarrativeExpansion.SceneSafety,E=::NarrativeExpansion.Effects;
foreach(kind in ["recruits","items","item_as_character"]) {
    bro=reset();e=makeEvent();e.fire();::World.Assets.maximum=2;
    local effects=kind=="recruits" ? [E.AddCrowns(-100),E.Recruit("one","farmhand_background","One",""),E.Recruit("two","farmhand_background","Two","")]
        : kind=="items" ? [E.AddCrowns(-100),E.AddItem("one","scripts/items/weapons/shortsword"),E.AddItem("two","scripts/items/weapons/shortsword")]
        : [E.AddItem("blade","scripts/items/weapons/shortsword"),E.CharacterFlag("blade","WrongActor",true)];
    local refused=false;
    try{safety.preflight(e,{Effects=effects},::NarrativeExpansion.Runner.context(e));}catch(error){refused=true;}
    expect(refused && ::World.Assets.money==1000 && ::World.roster.getSize()==1 && ::World.temporary.brothers.len()==0
        && !::World.Flags.get(e.m.NEDefinition.StatePrefix+".Completed"),"whole-choice capacity/type refusal has no partial native effects: "+kind);
}

print("PASS "+checks+" existing scene safety checks.\n");
