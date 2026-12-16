// Real native event screen routing and NE typed instruction effects.
// DCD facade/world services are fixtures; actual provider contract is tested separately.
local project=vargv[0],checks=0;::NEProject <- project;dofile(project+"/tests/stage1-harness.nut");
local expect=function(ok,message){if(!ok)throw "FAIL "+message;checks++;};
local N=::NarrativeExpansion;N.ID <- "mod_narrative_expansion_stage1";
N.Modules <- {Ready=true,Pending=false,function canWrite(handle){return this.Ready && handle!=null;}};
::Tactical <- {State=null};::World.State.combat <- 0;::World.State.getCombatStartTime=function(){return this.combat;};
::Const.ItemSlot <- {Mainhand=0,Offhand=1};::Const.Items <- {ItemType={Shield=1},WeaponType={Bow=2}};
::Dossier <- {function get(bro){return {UID=bro.uid};},function hasMilestone(bro,id){return id=="veteran" ? bro.veteran : id=="teacher" ? bro.taught : id=="learned_on_road" ? bro.learned : false;}};
dofile(project+"/mod/narrative_expansion_stage1/core/packs.nut");dofile(project+"/mod/narrative_expansion_stage1/core/technique_ledger.nut");
dofile(project+"/mod/narrative_expansion_stage1/integration/deed_reactions.nut");dofile(project+"/mod/narrative_expansion_stage1/integration/techniques.nut");
local previousContext=N.BB.context;
N.BB.context=function(event,screen=null){local ctx=previousContext(event,screen);ctx.reactions <- ::NarrativeExpansion.Reactions;return ctx;};
::TrainingTest <- {Rows={},Teaching=[],Failure=null};
N.Extension <- {
    function capture(bro){if(::TrainingTest.Failure=="capture")return null;return {UID=bro.uid,Actor=bro,Flags=bro.getFlags(),World=::World.Flags,Epoch=::NarrativeExpansion.SceneSafety.Epoch};},
    function resolve(handle){return handle.World==::World.Flags && handle.Epoch==::NarrativeExpansion.SceneSafety.Epoch && handle.Flags==handle.Actor.getFlags() && handle.UID==handle.Actor.uid && ::NarrativeExpansion.SceneSafety.active(handle.Actor) ? handle.Actor : null;},
    function setPresentation(handle,id,row){
        if(::TrainingTest.Failure=="presentation")throw "provider presentation fixture failure";
        if(::TrainingTest.Failure=="denied")return false;
        if(::TrainingTest.Failure=="load") {::NarrativeExpansion.SceneSafety.advanceEpoch();return false;}
        if(this.resolve(handle)==null || id!="mod_narrative_expansion_stage1:training" || row.Icon.find("ui/")!=0 || row.len()!=5)throw "Invalid public typed presentation contract";
        ::TrainingTest.Rows[handle.UID] <- clone row;return true;
    },
    function recordTeaching(teacher,learner,options){
        if(::TrainingTest.Failure=="teaching")throw "provider teaching fixture failure";
        if(::TrainingTest.Failure=="teaching_denied")return false;
        if(::TrainingTest.Failure=="teaching_repeat"){teacher.Actor.taught=true;learner.Actor.learned=true;return false;}
        if(this.resolve(teacher)==null || this.resolve(learner)==null || options.source.find("mod_narrative_expansion_stage1:")!=0)throw "Invalid teaching references/source";
        teacher.Actor.taught=true;learner.Actor.learned=true;::TrainingTest.Teaching.push({Teacher=teacher.UID,Learner=learner.UID,Source=options.source});return true;
    }
};
getroottable()["new"]=function(path){if(path!="scripts/skills/effects/ne_earned_technique_effect")throw "Unexpected native construction";return {m={ID="effects.ne_earned_technique"},Owned=null,function configure(row){this.Owned=clone row;}};};
local makeBro=function(uid,veteran=false){local bro=::makeBrother();bro.uid <- uid;bro.veteran <- veteran;bro.taught <- false;bro.learned <- false;bro.name="Brother "+uid;bro.gear <- true;
    bro.skills.entries["actives.knock_back"] <- {m={ID="actives.knock_back"}};bro.skills.entries["actives.aimed_shot"] <- {m={ID="actives.aimed_shot"}};
    bro.skills.getSkillByID <- function(id){return id in this.entries ? this.entries[id] : null;};bro.skills.removeByID <- function(id){this.entries.rawdelete(id);};
    bro.getItems=function(){local own=this;return {function getAllItems(){return [];},function getItemAtSlot(slot){return own.gear ? {function isItemType(type){return true;},function isWeaponType(type){return true;}} : null;}};};return bro;};
local reset=function(){::World.Flags=::makeFlags();::World.clock.Days=10;::World.State.combat=0;::Tactical.State=null;::World.State.paused=false;::World.State.player.travelling=true;::World.Assets.money=1000;
    N.SceneSafety.advanceEpoch();N.Packs.request("Techniques",true);N.Packs.settle();N.Modules.Ready=true;::TrainingTest.Rows={};::TrainingTest.Teaching=[];::TrainingTest.Failure=null;
    local actors=[makeBro(1,true),makeBro(2),makeBro(3),makeBro(4)];::World.roster.brothers=actors;return actors;};
foreach(name in ["15_shield_and_door","16_ten_breaths_before_shot"])dofile(project+"/mod/narrative_expansion_stage1/content/events/"+name+".nut");
local definitions={};foreach(def in N.Registry.Definitions)if("Training" in def)definitions[def.Training] <- def;
local makeEvent=function(id){local e=clone ::ne_narrative_event;e.m=clone e.m;e.m.Screens=[];e.buildText <- function(text){return text;};e.create();e.configure(definitions[id]);foreach(screen in e.m.Screens)screen.setdelegate(getroottable());return e;};
local L=N.TechniqueLedger,P=N.Packs,T=N.Techniques;
foreach(id in ["shield_drill","bow_routine"]){
    local actors=reset(),e=makeEvent(id);e.update();expect(e.getScore()>0,"eligible instruction uses native scheduling");e.fire();expect(e.m.ActiveScreen.Options.len()==2,"paid lesson and decline are native options");
    local variables=[];e.onPrepareVariables(variables);expect(e.m.ActiveScreen.Characters.len()==2 && variables.len()==2,"native training prompt identifies both teacher and learner with portraits/name variables");
    expect(e.processInput(0),"paid instruction reaches native result");local row=L.read(actors[1].getFlags());
    expect(::World.Assets.money==850 && row.ID==id && row.Status=="earned" && row.Day==10 && row.TeacherUID==1,"exact paid cost and completed native actor ownership");
    expect(actors[1].skills.hasSkill("effects.ne_earned_technique") && ::TrainingTest.Rows[2].Day==10 && ::TrainingTest.Rows[2].Enabled,"earned effect and correctly dated typed training row");
    expect(::TrainingTest.Teaching.len()==1 && ::TrainingTest.Teaching[0].Teacher==1 && ::TrainingTest.Teaching[0].Learner==2,"only actual successful learner reaches public teaching recorder");
    e.setScreen(e.getScreen("Learn"));expect(::World.Assets.money==850 && ::TrainingTest.Teaching.len()==1,"duplicate result cannot charge or teach twice");
    local fresh=makeEvent(id);fresh.update();expect(fresh.getScore()==0,"shared spacing suppresses rapid second learner");
    ::World.clock.Days=13;fresh.update();expect(fresh.getScore()>0 && fresh.m.NEActors.learner==actors[2],"same instruction route selects another eligible learner after spacing");fresh.fire();fresh.processInput(0);
    expect(::World.Assets.money==700 && L.read(actors[2].getFlags()).ID==id && ::TrainingTest.Teaching.len()==2,"repeat route grants only the new learner");
    expect(T.learner(id,actors[0])==actors[3],"completed learners are skipped, teacher is never self learner");
    P.request("Techniques",false);expect(P.enabled("Techniques") && actors[1].skills.hasSkill("effects.ne_earned_technique"),"combat-setting request preserves applied effects until settled");
    P.settle();T.restore(actors[1]);expect(!actors[1].skills.hasSkill("effects.ne_earned_technique") && L.read(actors[1].getFlags()).ID==id && ::TrainingTest.Rows[2].Day==10 && !::TrainingTest.Rows[2].Enabled,"disabled effect/row preserve exact ownership and original date");
    P.request("Techniques",true);P.settle();T.restore(actors[1]);expect(actors[1].skills.hasSkill("effects.ne_earned_technique") && ::TrainingTest.Rows[2].Day==10 && ::TrainingTest.Rows[2].Enabled && ::TrainingTest.Teaching.len()==2,"re-enable restores one owned effect without new teaching fact");
    P.request("Techniques",false);P.settle();::TrainingTest.Failure="denied";local toggleRefused=false;try{T.restore(actors[1]);}catch(error){toggleRefused=true;}
    expect(toggleRefused && L.read(actors[1].flags).PresentationEnabled && actors[1].skills.hasSkill("effects.ne_earned_technique") && ::TrainingTest.Rows[2].Enabled,"silent provider toggle denial changes no actor ownership flag or existing effect");::TrainingTest.Failure=null;P.request("Techniques",true);P.settle();
    // Real native tag serialization, then rebuild the unserialized owned effect.
    dofile("C:/path/to/.../reference/vanilla/scripts/tools/tag_collection.nut");local tags=clone ::tag_collection;tags.m={};foreach(k,v in actors[1].flags.values)tags.set(k,v);
    local stream={values=[],position=0};foreach(suffix in ["U16","U8","I32","F32","Bool","String"]){stream["write"+suffix] <- function(value){this.values.push(value);};stream["read"+suffix] <- function(){return this.values[this.position++];};}
    tags.onSerialize(stream);local loaded=clone ::tag_collection;loaded.m={};loaded.onDeserialize(stream);actors[1].flags=loaded;actors[1].skills.removeByID("effects.ne_earned_technique");T.restore(actors[1]);
    expect(L.read(loaded).ID==id && L.read(loaded).Day==10 && actors[1].skills.hasSkill("effects.ne_earned_technique") && ::TrainingTest.Teaching.len()==2,"native scalar roundtrip restores gameplay without replaying award");
    actors[1].flags=::makeFlags();T.restore(actors[1]);expect(L.read(actors[1].flags)==null && !actors[1].skills.hasSkill("effects.ne_earned_technique"),"rollback to pre-award actor flags removes owned effect");
    actors=reset();e=makeEvent(id);e.fire();e.processInput(1);expect(::World.Assets.money==1000 && L.read(actors[1].flags)==null && ::TrainingTest.Teaching.len()==0,"decline has no cost, reward or teaching fact");
    ::World.clock.Days=13;fresh=makeEvent(id);fresh.update();expect(fresh.getScore()>0 && fresh.m.NEActors.learner==actors[2],"declined terminal receipt cannot suppress later eligible trainees");
    foreach(change in ["money","dead_teacher","dead_learner","removed_teacher","removed_learner","flags_teacher","flags_learner","uid","epoch","world","deployment","tactical","gear","medal","pack"]){
        actors=reset();e=makeEvent(id);e.fire();
        if(change=="money")::World.Assets.money=149;else if(change=="dead_teacher")actors[0].alive=false;else if(change=="dead_learner")actors[1].alive=false;
        else if(change=="removed_teacher")::World.roster.brothers.remove(0);else if(change=="removed_learner")::World.roster.brothers.remove(1);
        else if(change=="flags_teacher")actors[0].flags=::makeFlags();else if(change=="flags_learner")actors[1].flags=::makeFlags();else if(change=="uid")actors[1].uid=44;
        else if(change=="epoch")N.SceneSafety.advanceEpoch();else if(change=="world")::World.Flags=::makeFlags();else if(change=="deployment")::World.State.combat=1;
        else if(change=="tactical")::Tactical.State={};else if(change=="gear")actors[1].gear=false;else if(change=="medal")actors[0].veteran=false;else {P.request("Techniques",false);P.settle();}
        local money=::World.Assets.money;e.processInput(0);
        expect(::World.Assets.money==money && L.read(actors[1].flags)==null && ::TrainingTest.Teaching.len()==0,"changed qualification/identity refuses all mutations: "+change);
        expect(e.m.ActiveScreen.Text.find("Nothing is agreed.")!=null && e.m.ActiveScreen.Options[0].Event==e,"refusal remains honest and closeable: "+change);
    }
    actors=reset();e=makeEvent(id);e.fire();::TrainingTest.Failure="capture";e.processInput(0);
    expect(::World.Assets.money==1000 && L.read(actors[1].flags)==null && ::TrainingTest.Teaching.len()==0,"provider capture denial is detected in preflight before money/ownership");
    actors=reset();e=makeEvent(id);e.fire();N.Modules.Ready=false;e.processInput(0);
    expect(::World.Assets.money==1000 && L.read(actors[1].flags)==null && ::TrainingTest.Rows.len()==0 && ::TrainingTest.Teaching.len()==0,"known initial/reset readiness window refuses before payment despite valid capture handles");
    foreach(failure in ["presentation","teaching","load","denied","teaching_denied"]){
        actors=reset();e=makeEvent(id);e.fire();::TrainingTest.Failure=failure;e.processInput(0);
        expect(::World.Assets.money==850 && e.m.ActiveScreen.Text.find("cannot be called back.")!=null || failure=="load" && ::World.Assets.money==850 && e.m.ActiveScreen.Text.find("Nothing is agreed.")!=null,"exceptional paid instruction has honest terminal result: "+failure);
        if(failure=="presentation" || failure=="denied")expect(L.read(actors[1].flags).Status=="interrupted" && !actors[1].skills.hasSkill("effects.ne_earned_technique") && ::TrainingTest.Rows.len()==0,"fee survives late row denial but no completed technique or fabricated row survives");
        if(failure=="teaching" || failure=="teaching_denied")expect(L.read(actors[1].flags).Status=="earned" && actors[1].skills.hasSkill("effects.ne_earned_technique") && ::TrainingTest.Rows.len()==1,"completed native lesson and accepted row survive a later attestation failure honestly");
        local money=::World.Assets.money;e.setScreen(e.getScreen("Learn"));expect(::World.Assets.money==money && ::TrainingTest.Teaching.len()==0,"partial provider failure cannot farm/replay paid reward: "+failure);
    }
    actors=reset();e=makeEvent(id);e.fire();::TrainingTest.Failure="teaching_repeat";e.processInput(0);
    expect(::World.Assets.money==850 && L.read(actors[1].flags).Status=="earned" && e.m.ActiveScreen.Text.find("cannot be called back.")==null,"Changedfalse is accepted when exact participants retain canonical teaching qualifications");
}
print("PASS "+checks+" NE0.6 native instruction scene/cost/identity/replay/toggle/tag roundtrip checks\n");
