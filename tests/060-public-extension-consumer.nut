// Actual DCD 0.6 public API/core/runtime with the actual NE module/technique consumer.
// Native world/actor/skill services are disposable test seams.
local project=vargv[0],library=vargv[1],checks=0;::NEProject <- project;dofile(project+"/tests/stage1-harness.nut");
local originalFlags=::makeFlags;
::makeFlags=function(){local f=originalFlags();f.has <- function(key){return key in this.values;};return f;};
local expect=function(ok,message){if(!ok)throw "FAIL "+message;checks++;};
::NarrativeExpansion.ID <- "mod_narrative_expansion_stage1";::NarrativeExpansion.Version <- "0.6.0";::NarrativeExpansion.DossierTest <- false;
::Tactical <- {State=null,function isActive(){return this.State!=null;}};::World.State.combat <- 0;::World.State.getCombatStartTime=function(){return this.combat;};
::Const.ItemSlot <- {Mainhand=0,Offhand=1};::Const.Items <- {ItemType={Shield=1},WeaponType={Bow=2}};
::logWarning <- function(message){};::ProviderHooks <- {};
::DynamicCharacterDossier <- {CampaignEpoch=1,Loading=false,TestMode=false,MH={function hook(path,callback){local q={onUpdate=null,onCombatFinished=null,onHired=null,onHireRosterEntry=null,onInit=null,onDeserialize=null};callback(q);::ProviderHooks[path] <- q;}}};
local D=::DynamicCharacterDossier;
D.MH.hookTree <- function(path,callback){callback({onSpawnAssets=null});};
foreach(module in ["store","milestones","extensions","distinctions","camp_mentor","vanilla_memories","builtin_queries","archive_pages","narrative","apocryphal"])dofile(library+"/mod/dynamic_character_dossier/core/"+module+".nut");
D.Characters <- {function unwrap(value){return value;},function alive(bro){return bro!=null && bro.isAlive();},function active(bro){return ::World.getPlayerRoster().brothers.find(bro)!=null;},function callable(owner,key){return owner!=null && key in owner && typeof owner[key]=="function";},function savedUID(flags){return flags.get("DCD.UID");},function get(bro){return bro.m.DCDData;},function uid(bro){return bro.m.DCDData.UID;},function day(){return ::World.getTime().Days;},function snapshot(bro){return ::DynamicCharacterDossier.Store.copy(bro.m.DCDData);}};
D.Personalization <- {function ready(){return !::DynamicCharacterDossier.Loading;},function advanceEpoch(){::DynamicCharacterDossier.CampaignEpoch++;}};
D.DistinctionRuntime <- {Pending=false,CombatLocked=false,function locked(){return this.CombatLocked || ::Tactical.State!=null;}};
dofile(library+"/mod/dynamic_character_dossier/integration/extensions.nut");dofile(library+"/mod/dynamic_character_dossier/integration/narrative.nut");dofile(library+"/mod/dynamic_character_dossier/integration/company_history.nut");dofile(library+"/mod/dynamic_character_dossier/api.nut");
local N=::NarrativeExpansion;
N.BB.log=function(message){if(message.find("FAILED")!=null || message.find("ABORTED")!=null)print(message+"\n");};
dofile(project+"/mod/narrative_expansion_stage1/core/packs.nut");dofile(project+"/mod/narrative_expansion_stage1/core/technique_ledger.nut");
dofile(project+"/mod/narrative_expansion_stage1/integration/dossier.nut");dofile(project+"/mod/narrative_expansion_stage1/integration/deed_reactions.nut");
dofile(project+"/mod/narrative_expansion_stage1/integration/modules.nut");dofile(project+"/mod/narrative_expansion_stage1/integration/techniques.nut");
expect(::Dossier.APIVersion==1 && ::Dossier.hasCapability("extension_interface_v1") && N.Extension.ExtensionVersion==1 && N.Extension.hasCapability("presentation_rows_v1"),"required public API and exact extension capabilities negotiate at startup");
getroottable()["new"]=function(path){if(path!="scripts/skills/effects/ne_earned_technique_effect")throw "Unexpected effect creation";return {m={ID="effects.ne_earned_technique"},Owned=null,function configure(row){this.Owned=clone row;}};};
local makeBro=function(uid){local bro=::makeBrother();bro.uid <- uid;bro.m <- {DCDData=D.Store.newData(uid,1,1,0,0,false)};bro.flags.set("DCD.UID",uid);
    bro.skills.entries["actives.knock_back"] <- {m={ID="actives.knock_back"}};bro.skills.getSkillByID <- function(id){return id in this.entries ? this.entries[id] : null;};bro.skills.removeByID <- function(id){this.entries.rawdelete(id);};
    bro.getItems=function(){return {function getAllItems(){return [];},function getItemAtSlot(slot){return {function isItemType(type){return true;},function isWeaponType(type){return true;}};}};};return bro;};
local teacher=makeBro(1),students=[makeBro(2),makeBro(3),makeBro(4)];::World.roster.brothers=[teacher,students[0],students[1],students[2]];::World.Flags=::makeFlags();::World.clock.Days=10;
::Dossier.addMilestone(teacher,"veteran",{fixture="disposable consumer"});
local early=N.Extension.capture(teacher);
expect(early!=null && N.Extension.resolve(early)==teacher && !N.Extension.isReady() && !N.Modules.canWrite(early),"valid pre-ready public reads and captures do not admit a paid consumer write");
expect(D.ExtensionRuntime.tick() && D.Extensions.Frozen && N.Modules.Pending,"first settled provider notification requests consumer synchronization");
expect(N.Modules.canWrite(N.Extension.capture(teacher)),"campaignReady epoch explicitly admits writes for the captured current campaign");
expect(N.Modules.synchronize() && !N.Modules.Pending,"actual consumer synchronizes existing ownership at settled boundary");
// Exercise recruitment against the real public query catalogue.
N.MH <- {function hook(path,callback){},function hookTree(path,callback){}};
::World.EntityManager <- {function getSettlements(){return [];}};
::World.Assets.origin.onUpdateDraftList <- function(draft){};
dofile(project+"/mod/narrative_expansion_stage1/integration/backgrounds.nut");
expect(!N.Backgrounds.qualifies(teacher,"undead"),"real DCD recruitment safely rejects a brother without Grave Walker");
::Dossier.addMilestone(teacher,"grave_walker",{fixture="actual public recruitment qualification"});
expect(N.Backgrounds.qualifies(teacher,"undead") && N.Backgrounds.select("undead")==teacher,
    "real DCD earned Grave Walker proof selects the exact recruitment witness");
dofile(project+"/mod/narrative_expansion_stage1/content/events/12_tools_for_the_dead.nut");
local corpseDefinition=N.Registry.Definitions.top();
local corpseEvent=clone ::ne_narrative_event;corpseEvent.m=clone corpseEvent.m;corpseEvent.m.Screens=[];corpseEvent.create();corpseEvent.configure(corpseDefinition);
corpseEvent.update();expect(corpseEvent.getScore()>0 && corpseEvent.m.NEActors.witness==teacher,
    "generated Tools for the Dead scoring uses the actual public provider without unknown query errors");

dofile(project+"/mod/narrative_expansion_stage1/content/events/15_shield_and_door.nut");local definition=N.Registry.Definitions.top();
local makeEvent=function(){local e=clone ::ne_narrative_event;e.m=clone e.m;e.m.Screens=[];e.buildText <- function(text){return text;};e.create();e.configure(definition);foreach(screen in e.m.Screens)screen.setdelegate(getroottable());return e;};
foreach(index,student in students){::World.clock.Days=10+index*3;local e=makeEvent();e.update();expect(e.getScore()>0 && e.m.NEActors.teacher==teacher && e.m.NEActors.learner==student,"actual provider milestone selects exact next learner");e.fire();e.processInput(0);
    expect(N.TechniqueLedger.read(student.flags).Status=="earned" && student.skills.hasSkill("effects.ne_earned_technique"),"native NE ownership/effect completes with actual provider facade");
    local facts={Presentations=D.Extensions.getRows(N.ID,student.m.DCDData)};
    expect(facts.Presentations.len()==1 && facts.Presentations[0].Kind=="training" && facts.Presentations[0].Day==::World.clock.Days && facts.Presentations[0].Icon=="ui/skills/active_10.png","real typed row accepts canonical UI path and observed date");
    expect(::Dossier.hasMilestone(student,"learned_on_road") && ::Dossier.hasMilestone(teacher,"teacher"),"actual atomic teaching transaction awards real learner/teacher milestones");
    e.setScreen(e.getScreen("Learn"));expect(::World.Assets.money==1000-(index+1)*150,"duplicate native result never repeats cost/provider teaching transaction");
}
expect(::Dossier.hasMilestone(teacher,"camp_mentor") && ::Dossier.getEligibility(teacher,"camp_mentor").Value==3,"three distinct completed paid students earn actual Camp Mentor through DCD query");
local firstHandle=N.Extension.capture(students[0]),firstFacts={Presentations=D.Extensions.getRows(N.ID,students[0].m.DCDData)},awardDay=firstFacts.Presentations[0].Day;
firstFacts.Presentations[0].Title="caller mutation";expect(D.Extensions.getRows(N.ID,students[0].m.DCDData)[0].Title=="Shield Drill","consumer projections cannot alter provider storage");
N.Modules.changed("Techniques",false);::World.State.combat=1;::Tactical.State={};expect(!N.Modules.synchronize() && N.Packs.Pending && students[0].skills.hasSkill("effects.ne_earned_technique"),"real consumer defers combat toggles at declared settled boundary");
::World.State.combat=0;::Tactical.State=null;expect(N.Modules.synchronize() && !N.Packs.Pending && !students[0].skills.hasSkill("effects.ne_earned_technique"),"world settlement disables only the NE owned effect");
local disabled=D.Extensions.getRows(N.ID,students[0].m.DCDData)[0];expect(!disabled.Enabled && disabled.Day==awardDay,"actual provider preserves original award day for disabled training row");
N.Modules.changed("Techniques",true);N.Modules.synchronize();local restored=D.Extensions.getRows(N.ID,students[0].m.DCDData)[0];
expect(restored.Enabled && restored.Day==awardDay && ::World.Assets.money==550 && students[0].skills.hasSkill("effects.ne_earned_technique"),"actual provider status-only re-enable restores effect without new award/day/cost");
N.Modules.changed("Techniques",false);D.Loading=true;
expect(!N.Modules.synchronize() && N.Packs.Pending && N.Modules.Pending && students[0].skills.hasSkill("effects.ne_earned_technique"),"known provider loading denial leaves applied state and owned effect before synchronization");D.Loading=false;
local originalPresentation=N.Extension.setPresentation;N.Extension.setPresentation=function(handle,id,row){return false;};
expect(!N.Modules.synchronize() && N.Modules.Pending && N.Modules.Retry && N.TechniqueLedger.read(students[0].flags).PresentationEnabled && students[0].skills.hasSkill("effects.ne_earned_technique"),"silent row denial leaves flags/effect intact and pending retry");
local combatWrites=0;N.Extension.setPresentation=function(handle,id,row){combatWrites++;throw "Combat provider writes must not occur";};
students[0].skills.removeByID("effects.ne_earned_technique");::World.State.combat=1;::Tactical.State={};N.Techniques.combatStart(students[0]);
expect(combatWrites==0 && students[0].skills.hasSkill("effects.ne_earned_technique") && N.TechniqueLedger.read(students[0].flags).PresentationEnabled,"combat reconstruction restores last accepted enabled state without provider writes despite pending denied OFF toggle");
local acceptedFlags=students[0].flags;students[0].flags=::makeFlags();N.Techniques.combatStart(students[0]);
expect(combatWrites==0 && !students[0].skills.hasSkill("effects.ne_earned_technique"),"combat reconstruction removes an owned effect after rollback to unearned flags without provider writes");
students[0].flags=acceptedFlags;N.Techniques.combatStart(students[0]);::World.State.combat=0;::Tactical.State=null;
N.Extension.setPresentation=originalPresentation;expect(N.Modules.synchronize() && !N.Modules.Pending && !N.Modules.Retry && !students[0].skills.hasSkill("effects.ne_earned_technique"),"next settled tick retries the denied toggle successfully");
N.Modules.changed("Techniques",true);N.Modules.synchronize();
local prequalified=makeBro(5);::World.roster.brothers.push(prequalified);::World.clock.Days=19;::Dossier.addMilestone(prequalified,"learned_on_road",{fixture="previous qualification"});
local originalTeaching=N.Extension.recordTeaching;
N.Extension.recordTeaching=function(teacherHandle,learnerHandle,options){::DynamicCharacterDossier.DistinctionRuntime.CombatLocked=true;return originalTeaching(teacherHandle,learnerHandle,options);};
local refusedTeaching=makeEvent();refusedTeaching.fire();refusedTeaching.processInput(0);
expect(refusedTeaching.m.ActiveScreen.Text.find("cannot be called back.")!=null && prequalified.flags.get(definition.StatePrefix+".ChoiceStatus")=="interrupted" && N.TechniqueLedger.read(prequalified.flags).Status=="earned" && prequalified.skills.hasSkill("effects.ne_earned_technique"),"provider readiness loss with preexisting Teacher/Learned qualifications reports terminal partial instruction instead of false success");
N.Extension.recordTeaching=originalTeaching;D.DistinctionRuntime.CombatLocked=false;
// Stop after the actual provider accepts the lesson row, before native completion.
local interruptedStudent=makeBro(6);::World.roster.brothers.push(interruptedStudent);::World.clock.Days=22;
N.Extension.setPresentation=function(handle,id,row){local accepted=originalPresentation(handle,id,row);::World.State.combat=1;::Tactical.State={};return accepted;};
local interruptedLesson=makeEvent();interruptedLesson.fire();interruptedLesson.processInput(0);
local interruptedRow=D.Extensions.getRows(N.ID,interruptedStudent.m.DCDData)[0];
expect(!interruptedRow.Enabled && N.TechniqueLedger.read(interruptedStudent.flags).Status=="interrupted"
    && !interruptedStudent.skills.hasSkill("effects.ne_earned_technique"),"accepted provider row never claims an active benefit when combat interrupts native lesson completion");
N.Extension.setPresentation=originalPresentation;::World.State.combat=0;::Tactical.State=null;N.Modules.Pending=true;
expect(N.Modules.synchronize() && !D.Extensions.getRows(N.ID,interruptedStudent.m.DCDData)[0].Enabled
    && !N.TechniqueLedger.read(interruptedStudent.flags).PresentationEnabled
    && D.Extensions.getRows(N.ID,interruptedStudent.m.DCDData)[0].Day==22,
    "settlement preserves the interrupted lesson's inactive status and original day");
local retryStudent=makeBro(7);::World.roster.brothers.push(retryStudent);::World.clock.Days=25;local presentationCalls=0;
N.Extension.setPresentation=function(handle,id,row){presentationCalls++;return presentationCalls==2 ? false : originalPresentation(handle,id,row);};
local retryLesson=makeEvent(),beforeRetryMoney=::World.Assets.money;retryLesson.fire();retryLesson.processInput(0);
expect(N.Modules.Pending && N.TechniqueLedger.read(retryStudent.flags).Status=="earned"
    && !N.TechniqueLedger.read(retryStudent.flags).PresentationEnabled && !retryStudent.skills.hasSkill("effects.ne_earned_technique")
    && !D.Extensions.getRows(N.ID,retryStudent.m.DCDData)[0].Enabled && ::World.Assets.money==beforeRetryMoney-150,
    "late activation denial preserves paid earned ownership with an inactive row and pending retry");
N.Extension.setPresentation=originalPresentation;
expect(N.Modules.synchronize() && retryStudent.skills.hasSkill("effects.ne_earned_technique")
    && D.Extensions.getRows(N.ID,retryStudent.m.DCDData)[0].Enabled
    && D.Extensions.getRows(N.ID,retryStudent.m.DCDData)[0].Day==25 && ::World.Assets.money==beforeRetryMoney-150,
    "settled activation retry restores the earned benefit with no new fee or award day");
local old=N.Extension.capture(students[0]);D.Personalization.advanceEpoch();expect(!N.Modules.canWrite(N.Extension.capture(students[0])),"captured new epoch is denied before its ready notification even while old ReadyEpoch remains");D.ExtensionRuntime.tick();expect(N.Extension.resolve(old)==null && N.Modules.Pending && N.Modules.canWrite(N.Extension.capture(students[0])),"actual campaign epoch invalidates old handles and notifies ready consumer");N.Modules.synchronize();
local current=N.Extension.capture(students[0]);students[0].m.DCDData=D.Store.copy(students[0].m.DCDData);expect(N.Extension.resolve(current)==null,"provider rejects data replacement instead of trusting UID alone");
::World.Flags=::makeFlags();local sameEpoch=N.Extension.capture(teacher);
expect(sameEpoch!=null && N.Extension.resolve(sameEpoch)==teacher && sameEpoch.Epoch==N.Modules.ReadyEpoch && !N.Extension.isReady() && !N.Modules.canWrite(sameEpoch),"same-epoch world-owner replacement refuses consumer writes despite old cached ready epoch and valid new capture");
D.ExtensionRuntime.tick();expect(N.Extension.isReady() && N.Modules.canWrite(N.Extension.capture(teacher)),"new settled ready notification reopens the exact current world owner");
print("PASS "+checks+" NE0.6 actual public DCD extension consumer/teaching/rows/toggle/lifecycle checks\n");
