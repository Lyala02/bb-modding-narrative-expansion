// All authored recruitment answers via actual native event screen routing.
local project=vargv[0],checks=0;::NEProject <- project;dofile(project+"/tests/stage1-harness.nut");
local expect=function(ok,message){if(!ok)throw "FAIL "+message;checks++;};
local N=::NarrativeExpansion;N.ID <- "mod_narrative_expansion_stage1";N.DossierTest <- false;
::Tactical <- {State=null};::World.State.combat <- 0;::World.State.getCombatStartTime=function(){return this.combat;};
::BackgroundSceneTest <- {Records=[],Allow=true,Coast=true,Qualification=true,Failure=null};
::Dossier <- {APIVersion=1,function get(bro){return {UID=bro.uid};},function getMilestones(bro){return [];},function hasMilestone(bro,id){return id=="grave_walker" && ::BackgroundSceneTest.Qualification;},function record(bro,kind,payload,...){if(::BackgroundSceneTest.Failure=="record")throw "Public record fixture failure";if(::BackgroundSceneTest.Failure=="denied")return false;::BackgroundSceneTest.Records.push({Bro=bro,Payload=payload});return true;},function has(...){return false;},function count(...){return 0;},function hasCapability(id){return true;},function getEligibility(bro,id){if(id=="grave_walker")throw "Unknown built-in eligibility ID";return {Eligible=::BackgroundSceneTest.Qualification};}};
dofile(project+"/mod/narrative_expansion_stage1/core/packs.nut");dofile(project+"/mod/narrative_expansion_stage1/integration/dossier.nut");dofile(project+"/mod/narrative_expansion_stage1/integration/deed_reactions.nut");
N.MH <- {function hook(path,callback){},function hookTree(path,callback){}};
::World.EntityManager <- {function getSettlements(){return [{function isCoastal(){return ::BackgroundSceneTest.Coast;},function getTile(){return {};}}];}};
::World.State.player.getTile <- function(){return {function getDistanceTo(tile){return 1;}};};
::World.Assets.origin.onUpdateDraftList <- function(draft){if(!::BackgroundSceneTest.Allow)draft.clear();};
::World.Assets.origin.onUpdateHiringRoster <- function(roster){if(::BackgroundSceneTest.Failure=="native_filter")roster.clear();};
dofile(project+"/mod/narrative_expansion_stage1/integration/backgrounds.nut");
local makeBro=function(){local bro=::makeBrother();bro.uid <- 1;bro.background.isCombatBackground <- function(){return ::BackgroundSceneTest.Qualification;};return bro;};
::World.temporary.getAll <- function(){return clone this.brothers;};
::World.temporary.remove <- function(bro){local index=this.brothers.find(bro);if(index!=null)this.brothers.remove(index);};
::World.temporary.create=function(path){if(::BackgroundSceneTest.Failure=="create")throw "Native player creation fixture failure";local bro=makeBro();bro.uid=9;bro.setStartValuesEx=function(backgrounds){this.background.id="background."+backgrounds[0].slice(0,backgrounds[0].len()-11);};if(::BackgroundSceneTest.Failure=="name")bro.setName=function(name){throw "Native name setter fixture failure";};this.brothers.push(bro);return bro;};
foreach(name in ["12_tools_for_the_dead","13_broken_ferry","14_wrong_colours"])dofile(project+"/mod/narrative_expansion_stage1/content/events/"+name+".nut");
local definitions=[];foreach(def in N.Registry.Definitions)if(def.ID.find("event.ne_stage1_")!=0)definitions.push(def);
local makeEvent=function(def){local e=clone ::ne_narrative_event;e.m=clone e.m;e.m.Screens=[];e.buildText <- function(text){return text;};e.create();e.configure(def);foreach(screen in e.m.Screens)screen.setdelegate(getroottable());return e;};
local reset=function(){::World.Flags=::makeFlags();::World.clock.Days=10;::World.State.combat=0;::Tactical.State=null;::World.State.paused=false;::World.State.player.travelling=true;::World.Assets.money=1000;::World.Assets.medicine=10;::World.Assets.maximum=20;::World.temporary.clear();::World.roster.brothers=[makeBro()];N.SceneSafety.advanceEpoch();N.Packs.request("Backgrounds",true);::BackgroundSceneTest.Records=[];::BackgroundSceneTest.Allow=true;::BackgroundSceneTest.Coast=true;::BackgroundSceneTest.Qualification=true;::BackgroundSceneTest.Failure=null;};
foreach(def in definitions){
    reset();local loaderEvent=makeEvent(def);loaderEvent.fire();local moneyReads=0,originalMoney=::World.Assets.getMoney;
    ::World.Assets.getMoney=function(){
        moneyReads++;
        if(moneyReads==2){::NarrativeExpansion.SceneSafety.advanceEpoch();::World.Flags.values.clear();::World.Flags.set("loaded_marker",true);}
        return originalMoney.call(this);
    };
    loaderEvent.processInput(0);::World.Assets.getMoney=originalMoney;
    expect(moneyReads==2 && ::World.Flags.values.len()==1 && ::World.Flags.get("loaded_marker") && ::World.Assets.money==1000 && ::World.roster.getSize()==1 && ::BackgroundSceneTest.Records.len()==0,"same-holder load in final preflight native money read cannot publish old completion into the loaded campaign");
    reset();local occupied=makeBro();::World.temporary.brothers.push(occupied);local occupiedEvent=makeEvent(def);occupiedEvent.fire();occupiedEvent.processInput(0);
    expect(::World.Assets.money==1000 && ::World.roster.getSize()==1 && ::World.temporary.getAll().len()==1 && ::World.temporary.getAll()[0]==occupied && ::BackgroundSceneTest.Records.len()==0,"occupied shared temporary roster refuses before payment and preserves unrelated actor");
    reset();local failingEvent=makeEvent(def);failingEvent.fire();::BackgroundSceneTest.Failure="name";failingEvent.processInput(0);
    expect(::World.Assets.money<1000 && ::World.roster.getSize()==1 && ::World.temporary.getAll().len()==0 && ::BackgroundSceneTest.Records.len()==0,"failed new recruit initialization cleans up only its own temporary actor after terminal payment");
    foreach(index,choice in def.Choices){reset();local e=makeEvent(def);e.update();expect(e.getScore()>0,"background scene schedules with required native eligibility");e.fire();expect(e.processInput(index),"authored recruitment answer reaches native result");
        local cost=0,medicine=0;foreach(effect in choice.Effects){if(effect.Name=="SpendCrowns")cost=(def.ID=="event.ne_tools_for_the_dead"?75:def.ID=="event.ne_broken_ferry"?(choice.ID=="Hire"?90:20):(choice.ID=="Hire"?110:10));if(effect.Name=="SpendMedicine")medicine=2;}
        expect(::World.Assets.money==1000-cost && ::World.Assets.medicine==10-medicine && ::World.Flags.get(def.StatePrefix+".Outcome")==choice.Outcome,"each choice has exact native resource result");
        expect(::World.roster.getSize()==(choice.ID=="Hire"?2:1) && ::BackgroundSceneTest.Records.len()==(choice.ID=="Hire"?1:0),"only hiring adds one brother and a public provenance fact");
        if(choice.ID=="Hire")expect(::BackgroundSceneTest.Records[0].Bro==::World.roster.brothers[1] && ::BackgroundSceneTest.Records[0].Payload.event==def.ID && ::World.roster.brothers[1].hired,"record names the actual successful event recruit");
        e.setScreen(e.getScreen(choice.ID));expect(::World.Assets.money==1000-cost && ::World.Assets.medicine==10-medicine && ::World.roster.getSize()==(choice.ID=="Hire"?2:1),"duplicate answer cannot replay any consequence");
    }
    foreach(change in ["money","cap","pack","origin","epoch","world","deployment","tactical","witness","proof","coast"]){
        if(["witness","proof"].find(change)!=null && def.Actors.len()==0 || change=="coast" && def.ID!="event.ne_broken_ferry")continue;
        reset();local e=makeEvent(def);e.fire();if(change=="money")::World.Assets.money=0;else if(change=="cap")::World.Assets.maximum=1;else if(change=="pack")N.Packs.request("Backgrounds",false);
        else if(change=="origin")::BackgroundSceneTest.Allow=false;else if(change=="epoch")N.SceneSafety.advanceEpoch();else if(change=="world")::World.Flags=::makeFlags();else if(change=="deployment")::World.State.combat=1;
        else if(change=="tactical")::Tactical.State={};else if(change=="witness")::World.roster.brothers=[];else if(change=="proof")::BackgroundSceneTest.Qualification=false;else ::BackgroundSceneTest.Coast=false;
        local money=::World.Assets.money,count=::World.roster.getSize();e.processInput(0);
        expect(::World.Assets.money==money && ::World.roster.getSize()==count && ::BackgroundSceneTest.Records.len()==0,"qualification race refuses before payment/recruitment: "+change);
        expect(e.m.ActiveScreen.Text.find("Nothing is agreed.")!=null && e.m.ActiveScreen.Options[0].Event==e,"refused recruitment stays honest and closeable");
    }
    foreach(failure in ["create","native_filter","record","denied"]){reset();local e=makeEvent(def);e.fire();::BackgroundSceneTest.Failure=failure;e.processInput(0);local money=::World.Assets.money,size=::World.roster.getSize();
        expect(money<1000 && ::World.Flags.get(def.StatePrefix+".ChoiceStatus")=="interrupted" && e.m.ActiveScreen.Text.find("cannot be called back.")!=null,"native failure after payment is terminal with honest partial result");
        e.setScreen(e.getScreen("Hire"));expect(::World.Assets.money==money && ::World.roster.getSize()==size && ::BackgroundSceneTest.Records.len()==0,"interrupted recruit cannot farm payment or provenance");
    }
}
// All eight pack combinations keep ownership independent and route allocation exact.
for(local mask=0;mask<8;mask++){foreach(i,pack in N.Packs.Names)N.Packs.request(pack,(mask&(1<<i))!=0);N.Packs.settle();foreach(def in definitions){::BackgroundSceneTest.Allow=true;::BackgroundSceneTest.Coast=true;::BackgroundSceneTest.Qualification=true;::World.Flags=::makeFlags();::World.roster.brothers=[makeBro()];::World.State.combat=0;::Tactical.State=null;local e=makeEvent(def);e.update();expect((e.getScore()>0)==((mask&2)!=0),"all eight switches schedule recruitment only from Backgrounds");}}
print("PASS "+checks+" NE0.6 native recruitment answers/races/interruptions/eight-pack checks\n");
