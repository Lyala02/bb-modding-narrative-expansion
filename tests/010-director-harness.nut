// Production director + real native event manager/base, with explicit world-service fixtures.
::NEProject <- vargv[0];dofile(::NEProject+"/tests/stage1-harness.nut");
local root=::NEProject,checks=0;
function require(ok,message){if(!ok)throw message;}
local check=function(ok,message){require(ok,message);checks++;};
local refused=function(callback,message){local failed=false;try{callback();}catch(error){failed=true;}check(failed,message);};
local N=::NarrativeExpansion;N.HasDossier <- false;N.PromptTests=false;N.TestMode=false;
::MSU <- {Serialization={IsLoading=false,IsSaving=false}};
::Tactical <- {State=null};::LoadingScreen <- null;
::Math <- {function rand(a,b){return b;},function max(a,b){return a>b ? a:b;}};
::Time.getVirtualTimeF=function(){return 500.0;};
::Const.DLC <- {Desert=false};::Const.Events <- {GlobalMinDelay=48.0};
::Const.World <- {TerrainType={Forest=1,LeaveForest=2,AutumnForest=3,SnowyForest=4,Mountains=5,Swamp=6}};
::World.clock.IsDaytime <- true;::World.clock.SecondsPerDay=100.0;
::World.clock.Days=120;
::World.getSpeedMult <- function(){return 1;};
::World.Statistics <- {function isNewsReady(){return false;}};
::World.getAllEntitiesAtPos <- function(pos,distance){return [];};
::World.State.player.getPos <- function(){return 0;};
::World.State.player.getTile <- function(){return {HasRoad=true,Type=1};};
::World.State.getMenuStack <- function(){return {function hasBacksteps(){return false;},function pop(value){}};};
::World.State.getEventScreen <- function(){return {function show(event){}};};
::World.State.m <- {EventScreen={function isVisible(){return false;},function isAnimating(){return false;}}};
::World.State.showEventScreen <- function(event){::LastShown <- event;return true;};
::World.Assets.parts <- 10;::World.Assets.food <- 10;
::Const.Difficulty <- {MaxResources=[{ArmorParts=300,Ammo=300,Medicine=300},{ArmorParts=300,Ammo=300,Medicine=300}]};
::World.Assets.m <- {ArmorParts=10,Medicine=10,Ammo=10,ArmorPartsMaxAdditional=0,MedicineMaxAdditional=0,AmmoMaxAdditional=0};
::World.Assets.getEconomicDifficulty <- function(){return 1;};
::World.Assets.getArmorParts <- function(){return this.parts;};::World.Assets.addArmorParts <- function(amount){this.parts+=amount;this.m.ArmorParts=this.parts;};
::World.Assets.getFood <- function(){return this.food;};
N.OldCraft <- {function settled(){return ::Tactical.State==null;},function road(){return null;}};
local brother=function(id,name,service,battles){local b=::makeBrother();b.id <- id;b.name=name;b.service <- service;b.battles <- battles;b.mood <- 1.0;b.xp <- 0;
    b.getNameOnly <- function(){return this.name;};b.getID <- function(){return this.id;};b.isGuest <- function(){return false;};
    b.getDaysWithCompany <- function(){return this.service;};b.getBaseProperties <- function(){return {Bravery=60};};
    b.getHitpoints <- function(){return 55;};b.getHitpointsMax <- function(){return 60;};b.getMood <- function(){return this.mood;};
    b.improveMood <- function(amount,reason){this.mood+=amount;};b.worsenMood <- function(amount,reason){this.mood-=amount;};
    b.getXP <- function(){return this.xp;};b.addXP <- function(amount){this.xp+=amount;};return b;};
::FirstBro <- brother(1,"Alrik",100,120);::SecondBro <- brother(2,"Bert",2,0);
::World.roster.brothers=[::FirstBro,::SecondBro];
::VanillaFixture <- {m={Score=0},function getID(){return "event.vanilla_fixture";},function isSpecial(){return false;},function getScore(){return this.m.Score;},
    function update(){},function clear(){this.m.Score=0;},function reset(){},function onSerialize(out){out.writeF32(0);}};
dofile("C:/path/to/.../reference/vanilla/scripts/events/event_manager.nut");
dofile(root+"/mod/narrative_expansion_stage1/content/story_director.nut");
dofile(root+"/mod/narrative_expansion_stage1/core/director_rules.nut");
N.MH <- {function hook(path,callback){}};
dofile(root+"/mod/narrative_expansion_stage1/integration/story_context.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/vignettes.nut");
::inherit=function(path,body){local result=clone body;result.setdelegate(::event);result.m=clone ::event.m;
    foreach(key,value in body.m)result.m[key] <- value;result.m.Screens=[];return result;};
dofile(root+"/mod/scripts/events/ne_story_gateway.nut");
dofile(root+"/mod/scripts/events/ne_vignette_event.nut");
N.OldCraftText <- {Screens={}};dofile(root+"/mod/scripts/events/ne_old_craft_event.nut");
::IO <- {function enumerateFiles(path){return ["scripts/events/fixture_vanilla"];}};
getroottable()["new"]=function(path){
    if(path=="scripts/events/fixture_vanilla")return clone ::VanillaFixture;
    local source=path=="scripts/events/ne_story_gateway" ? ::ne_story_gateway:path=="scripts/events/ne_vignette_event" ? ::ne_vignette_event:path=="scripts/events/ne_old_craft_event" ? ::ne_old_craft_event: ::ne_narrative_event;
    local event=clone source;event.m=clone source.m;event.m.Screens=[];
    event.buildText <- function(text){return text;};event.create();return event;
};
::World.Events <- clone ::event_manager;::World.Events.setdelegate(getroottable());::World.Events.m=clone ::event_manager.m;
::World.Events.m.Events=[];::World.Events.m.SpecialEvents=[];
N.MH <- {function hook(path,callback){if(path!="scripts/events/event_manager")return;
    local manager=::World.Events,q={m=manager.m,create=manager.create,getEvent=manager.getEvent,clear=manager.clear,processInput=manager.processInput};callback(q);
    foreach(key in ["create","getEvent","clear","processInput"])if(q[key]!=manager[key])manager[key]=q[key](manager[key]);}};
dofile(root+"/mod/narrative_expansion_stage1/integration/director.nut");
local D=N.Director,V=N.VignetteRuntime,L=N.DirectorRules;
::World.Events.create();
check(::World.Events.m.Events.len()==6,"only five NE gateways join the native vanilla pool");
local gateways=0;foreach(e in ::World.Events.m.Events)if(e.getID().find("event.ne_gateway_")==0)gateways++;
check(gateways==5,"all five gateway IDs are registered exactly once");
local sourceIDs={},vignetteIDs={};
foreach(meta in N.DirectorContent.Stories) {
    check(!(meta.id in sourceIDs),"current source metadata has no duplicate story IDs");sourceIDs[meta.id] <- true;
    check(meta.id in D.Index && D.Index[meta.id]==meta,"every current source story is indexed exactly once");
}
foreach(row in N.DirectorContent.Vignettes) {
    check(!(row.id in vignetteIDs),"current source vignettes have no duplicate IDs");vignetteIDs[row.id] <- true;
    check(row.id in D.Vignettes && D.Vignettes[row.id]==row && row.id in sourceIDs
        && D.Index[row.id].provider=="compositional","every source vignette has its matching definition and metadata");
}
check(D.Index.len()==sourceIDs.len() && D.Vignettes.len()==vignetteIDs.len(),"runtime catalogue has exactly the current source IDs, with no omissions or extra definitions");
foreach(id in ["event.ne_vignette_quiet_work","event.ne_vignette_road_interval","event.ne_vignette_short_account","event.ne_vignette_small_purchase"])
    check(id in vignetteIDs,"original proof vignette remains available alongside the expanded catalogue");
check(D.explain("event.ne_vignette_short_account").Reason=="dcd_unavailable","DCD is optional, genuine history gates only its own vignette");
check(D.explain("event.ne_vignette_quiet_work").Reason=="eligible","ordinary vignette works standalone");
check(::World.Events.getEvent("event.ne_stage1_stranger_by_the_road")==null,"legacy DCD view is unavailable standalone");
N.HasDossier=true;
local lazy=::World.Events.getEvent("event.ne_stage1_stranger_by_the_road");
check(lazy!=null && lazy.getID()=="event.ne_stage1_stranger_by_the_road","legacy story ID remains available as a lazy view");
check(::World.Events.m.Events.len()==6,"debug lookup never adds a story competitor");N.HasDossier=false;
local technicalID=null;foreach(id,meta in D.Index)if(meta.test_only)technicalID=id;
local technical=clone N.Registry.Definitions[0];technical.ID=technicalID;technical.TestOnly <- true;N.Registry.Definitions.push(technical);N.HasDossier=true;
check(::World.Events.getEvent(technicalID)==null,"normal native lookup cannot expose a Test-only definition");
N.TestMode=true;check(::World.Events.getEvent(technicalID)!=null,"explicit Test mode can inspect its technical example");
N.TestMode=false;check(::World.Events.getEvent(technicalID)==null,"a retained technical view cannot bypass Test-off admission");N.HasDossier=false;
local originalReason=D.reason,originalBucket=D.Buckets.vignette;
D.reason=function(meta,manager){return "eligible";};
foreach(count in [50,500,5000]){
    local rows=[];for(local i=0;i<count;i++)rows.push({id="fixture_"+i,bucket="vignette",rarity="common",family="fixture",provider="authored"});
    D.Buckets.vignette=rows;check(D.score("vignette",::World.Events)==6,"content count cannot inflate the native gateway score");
    check(::World.Events.m.Events.len()==6,"large internal library adds no native registrations");
}
D.reason=originalReason;D.Buckets.vignette=originalBucket;
foreach(frequency in ["low","default","high"])foreach(vignette in ["sparse","default","frequent"])foreach(bucket,data in N.DirectorContent.Buckets){
    local score=L.gateway(bucket,frequency,vignette,true);check(score>0 && score<500,"all supported settings/urgency remain ordinary native events");}
local continuation={bucket="continuation",rarity="common",preferred_after_days=10,urgency_step_days=7};
check(L.weight(continuation,10,0)==100,"continuation has baseline rarity before preferred window");
check(L.weight(continuation,24,0)==400,"overdue continuation gains bounded internal urgency");
check(L.weight(continuation,1000,0)==500,"urgency cannot grow without bound");
local priorVignetteScore=N.DirectorContent.Buckets.vignette.score;N.DirectorContent.Buckets.vignette.score=100;
check(L.gateway("vignette","high","frequent",true)==400,"maximum supported vignette budgets cannot enter native forced priority");N.DirectorContent.Buckets.vignette.score=priorVignetteScore;
local priorContinuationScore=N.DirectorContent.Buckets.continuation.score;N.DirectorContent.Buckets.continuation.score=100;
check(L.gateway("continuation","high","default",true)==400,"maximum urgent continuation budget stays ordinary");N.DirectorContent.Buckets.continuation.score=priorContinuationScore;
refused(function(){L.roll([{Weight=1}],0);},"invalid weighted roll refuses");
// Isolate the known two-role/currency fixture so library growth cannot choose a
// different story for this mechanical receipt test. Restore all normal buckets.
local fullBuckets=D.Buckets,fixtureBuckets={};
foreach(bucket,rows in fullBuckets)fixtureBuckets[bucket] <- bucket=="vignette" ? [D.Index["event.ne_vignette_small_purchase"]]:[];
D.Buckets=fixtureBuckets;
try {local gen=::World.Events.selectEvent();while(resume gen==false){}}
catch(error){D.Buckets=fullBuckets;throw error;}
D.Buckets=fullBuckets;
check(D.Buckets==fullBuckets && D.Buckets.vignette==originalBucket,"full catalogue is restored after isolated weighted native selection");
local active=::World.Events.m.ActiveEvent;
check(active!=null && active.getID()=="event.ne_vignette_small_purchase","actual native selector delegates gateway to concrete story");
check(active.m.Score==6 && active.m.ActiveScreen.Options.len()==2,"native ordinary score and real choices retained");
check(D.pending()==active.getID(),"selected vignette is persisted before presentation");
local saved=clone ::World.Flags.values,body=::World.Flags.get("NE010.Body"),composition=::World.Flags.get("NE010.Composition");
check(typeof saved["NE010.ActorUID.0"]=="integer" && saved["NE010.ActorUID.0"]>0,"saved roles bind an owned UID as well as the reusable native ID");
local makeVignette=function(){local e=::new("scripts/events/ne_vignette_event");e.configure(D.Vignettes["event.ne_vignette_small_purchase"]);e.fire();return e;};
local reset=function(){::World.Flags=::makeFlags();::World.Flags.values=clone saved;N.SceneSafety.advanceEpoch();::World.roster.brothers=[::FirstBro,::SecondBro];::World.Assets.money=1000;::World.Assets.parts=10;::World.Assets.m.ArmorParts=10;};
reset();::Math.rand=function(a,b){return a;};active=makeVignette();
check(::World.Flags.get("NE010.Body")==body && ::World.Flags.get("NE010.Composition")==composition,"same-build reload cannot reroll accepted components");
check(::World.Flags.get("NE010.Count."+active.getID())==1,"resumed story consumes no second occurrence");
local buy=active.m.NEVignette.choices[0],screen={List=[]};
V.choose(active,0,buy,screen);
check(::World.Assets.money==980 && ::World.Assets.parts==11,"real fixed effects pay and deliver once");
V.choose(active,0,buy,screen);check(::World.Assets.money==980 && ::World.Assets.parts==11,"duplicate completed answer is idempotent");
refused(function(){V.choose(active,1,active.m.NEVignette.choices[1],screen);},"other choice cannot replace completed answer");
::World.Events.m.ActiveEvent=active;active.setScreen(active.getScreen("buy"));::World.Events.processInput(0);
check(::World.Events.m.ActiveEvent==null && D.pending()==null,"actual native close retires the pending director instance");
check(active.m.NESceneActors.len()==0 && active.m.NESceneWorld==null,"closed event releases captured actor/world references");
reset();active=makeVignette();::World.Assets.money=19;
refused(function(){V.choose(active,0,buy,screen);},"insufficient resources refuse before receipt or payment");
check(::World.Flags.get("NE010.Status")=="prepared" && ::World.Assets.parts==10,"failed preflight changes no state");
reset();active=makeVignette();::World.roster.brothers=[::FirstBro];
refused(function(){V.choose(active,0,buy,screen);},"a departed displayed participant refuses even a company-only effect");
check(::World.Assets.money==1000,"departure cannot charge the company");D.reconcile();
check(D.pending()==null && ::World.Flags.get("NE010.Status")=="abandoned","lost saved participant retires pending scene without blocking NE");
reset();local replacement=brother(::SecondBro.id,"A different recruit",2,0);::World.roster.brothers=[::FirstBro,replacement];
check(V.savedActors(D.Vignettes["event.ne_vignette_small_purchase"])==null,"reused native ID cannot adopt a saved participant's role");
D.reconcile();check(D.pending()==null && ::World.Assets.money==1000,"identity reuse retires the scene without charging its replacement");
reset();active=makeVignette();local addMoney=::World.Assets.addMoney;
::World.Assets.addMoney=function(delta){this.money+=delta;throw "fixture interrupted after real charge";};
refused(function(){V.choose(active,0,buy,screen);},"partial native effect is reported interrupted");
check(::World.Assets.money==980 && ::World.Assets.parts==10 && ::World.Flags.get("NE010.Status")=="interrupted","partial charge is retained honestly");
refused(function(){V.choose(active,0,buy,screen);},"ambiguous interrupted effect cannot replay");
check(::World.Assets.money==980,"interrupted choice never charges twice");::World.Assets.addMoney=addMoney;
reset();active=makeVignette();local oldFlags=::World.Flags;
::World.Assets.addMoney=function(delta){this.money+=delta;::World.Flags=::makeFlags();::NarrativeExpansion.SceneSafety.advanceEpoch();};
refused(function(){V.choose(active,0,buy,screen);},"reentrant campaign replacement aborts old callback");
check(::World.Flags.values.len()==0 && oldFlags.get("NE010.Status")=="started","old callback never writes into replacement campaign");::World.Assets.addMoney=addMoney;
reset();active=makeVignette();D.Composition=false;D.reconcile();
check(D.pending()==null,"disabling composition retires its interrupted visible instance");D.Composition=true;
::Dossier <- {function getCounter(bro,key){return bro.battles;}};N.HasDossier=true;::World.Flags=::makeFlags();
local contextual=D.Vignettes["event.ne_vignette_short_account"],selected=V.select(contextual);
check(selected.elder==::FirstBro && selected.recruit==::SecondBro,"scarce veteran and distinct newcomer are selected truthfully");
check(V.variantMatches({when={actor="elder",counter="battles",minimum=100}},selected),"public factual positive control");
::FirstBro.battles=99;check(!V.variantMatches({when={actor="elder",counter="battles",minimum=100}},selected),"unearned historical claim stays unavailable");
::FirstBro.battles=120;N.HasDossier=false;delete ::Dossier;
check(V.render("{a} / {b}",{a="{b}",b="Bert"})=="{b} / Bert","inserted names are never recursively substituted");
::FirstBro.name="[img]%randombrother%";local safe=V.name(::FirstBro);
check(safe=="&#91;img&#93;%randombrother%","player name remains literal with display markup safely encoded");::FirstBro.name="Alrik";
::FirstBro.name="";for(local i=0;i<79;i++)::FirstBro.name+="x";::FirstBro.name+="é";
check(V.name(::FirstBro)==::FirstBro.name,"complete UTF8 names retain their spelling within existing rendered-text bounds");::FirstBro.name="Alrik";
refused(function(){D.debugForce("vignette");},"normal packages cannot force stories");
refused(function(){D.debugClearCooldowns();},"normal packages cannot clear pacing");
::World.Flags.set("NE010.Last",121);refused(function(){L.spaced(::World.Flags,"Last",120,3);},"future/corrupt dates are not silently migrated");
print("PASS "+checks+" director010 production/native-scheduler checks\n");
