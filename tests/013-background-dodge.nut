// Actual native property publication, Initiative getter, Dodge and MSU update.
// Actor/engine edges are declared facades; no game process is started.
local root=vargv[0],reference=vargv[1],dossier=vargv[2],checks=0;
// Expected native-call exceptions are asserted below. An unhandled failure
// still omits the mandatory final PASS marker consumed by the Python runner.
seterrorhandler(function(error){if(typeof error=="string" && error.find("FAIL ")==0)print(error+"\n");});
function check(value,message){if(!value)throw "FAIL "+message;checks++;}
::Math <- {rand=function(a,b){return a;},round=function(v){return ::floor(v+0.5);},floor=::floor,pow=::pow,
    min=function(a,b){return a<b?a:b;},max=function(a,b){return a>b?a:b;},minf=function(a,b){return a<b?a:b;}};
::Const <- {SkillType={Background=1,DamageOverTime=2,Trait=4,StatusEffect=8},SkillOrder={Background=1},Faces={AllMale=[]},Hair={CommonMale=[],UntidyMale=[]},HairColors={All=[],Young=[],Old=[]},Beards={All=[],Tidy=[],Untidy=[]},Bodies={AllMale=[],Skinny=[],Muscular=[]},Strings={CharacterNames=[]},
    BloodType={None=0},MoraleState={Steady=0,Confident=1},MoraleCheckType={Default=0},FatalityType={None=0},DefaultMovementAPCost=[],DefaultMovementFatigueCost=[],Movement={LevelDifferenceActionPointCost=[],LevelDifferenceFatigueCost=[]},Tactical={MovementType={Default=0}},ShakeCharacterLayers=[]};
::createColor <- function(value){return value;};::createVec <- function(x,y){return {X=x,Y=y};};
::isKindOf <- function(value,kind){return typeof value=="table" && "getID" in value;};
::inherit <- function(path,value){return value;};
dofile(reference+"/scripts/entity/tactical/actor.nut");
::skill <- {m={ID="",Name="",Description="",Icon="",IconMini="",Type=0,Order=0,Container=null,IsActive=false,IsRemovedAfterBattle=false,IsNew=false},function create(){},function getID(){return this.m.ID;},function getContainer(){return this.m.Container;},
    function onUpdate(p){},function onAfterUpdate(p){},function onAnySkillUsed(skill,target,p){},function onBeingAttacked(a,s,p){},function getTooltip(){return [];},
    function isGarbage(){return false;},function softReset(){},function executeScheduledChanges(){},function isStacking(){return false;},function getOrder(){return this.m.Order;},function setOrder(value){this.m.Order=value;},function setContainer(value){this.m.Container=value;},function onAdded(){},function onRemoved(){}};::skill.setdelegate(getroottable());
::inherit <- function(path,body){local name=split(path,"/").top(),parent=getroottable()[name],own=body.m;body.m=clone parent.m;
    foreach(k,v in own)body.m[k] <- v;body.setdelegate(parent);local alias=clone parent;alias.m=body.m;body[name] <- alias;return body;};
dofile(reference+"/scripts/skills/backgrounds/character_background.nut");
foreach(name in ["miner","messenger","retired_soldier"])dofile(reference+"/scripts/skills/backgrounds/"+name+"_background.nut");
foreach(id in ["siege_sapper","broken_banner_veteran"])dofile(root+"/mod/scripts/skills/backgrounds/ne_"+id+"_background.nut");
dofile(reference+"/scripts/skills/skill_container.nut");::skill_container.setdelegate(getroottable());
dofile(reference+"/scripts/tools/weak_table_ref.nut");
dofile(reference+"/scripts/skills/effects/dodge_effect.nut");
::Hooks <- {getMod=function(id){return {getVersion=function(){return 2;}};},SQClass={ModVersion=function(text){return 1;}}};
::MSUHook <- null;::MSU <- {MH={hook=function(path,callback){
    local q=clone ::skill_container;q.m=clone q.m;callback(q);::MSUHook=q.update;
}}};
dofile(reference+"/../msu/hooks/skills/skill_container.nut");
::World <- {Flags={}};::Tactical <- {State=null};
::NEHooks <- {};::NarrativeExpansion <- {MH={function hook(path,callback){local q={getCurrentProperties=null,onUpdate=null,update=null};callback(q);::NEHooks[path] <- q;}}};
dofile(root+"/mod/narrative_expansion_stage1/integration/scene_safety.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/personal_lives.nut");
local makeBackground=function(id,baseName){local bg=clone getroottable()["ne_"+id+"_background"];bg.m=clone bg.m;
    local alias=clone getroottable()[baseName+"_background"];alias.m=bg.m;bg[baseName+"_background"] <- alias;
    local common=clone ::character_background;common.m=bg.m;alias.character_background <- common;bg.create();bg.m.IsNew=false;return bg;};
local props=function(){return {Initiative=100,InitiativeMult=1.0,FatigueToInitiativeRate=1.0,Stamina=100,FatigueRecoveryRate=15,MeleeDefense=10,RangedDefense=5,DailyWage=0,getClone=function(){return clone this;}};};
local makeActor=function(bg){local a=clone ::actor;a.m=clone a.m;a.setdelegate(getroottable());
    a.m.BaseProperties=props();a.m.CurrentProperties=props();a.m.Fatigue=0;a.Passes <- 0;a.Callback <- null;
    a.isAlive <- function(){return true;};a.getHitpointsMax <- function(){return 0;};a.getActionPoints <- function(){return 9;};a.getActionPointsMax <- function(){return 9;};a.setActionPoints <- function(v){};
    a.getFatigueMax <- function(){return this.m.CurrentProperties.Stamina;};a.onSkillsUpdated <- function(){if(this.Callback!=null)this.Callback();};a.updateOverlay <- function(){};
    a.setCurrentProperties <- function(p){this.m.CurrentProperties=p;};a.getCurrentProperties <- function(){return this.m.CurrentProperties;};a.getBaseProperties <- function(){return this.m.BaseProperties;};
    local c=clone ::skill_container;c.m=clone c.m;c.m.Skills=[];c.m.SkillsToAdd=[];c.m.ScheduledChangesSkills <- [];c.m.Actor=::WeakTableRef(a);c.collectGarbage <- function(v){};c.setdelegate(getroottable());a.m.Skills=c;
    local d=clone ::dodge_effect;d.m=clone d.m;d.m.Container=c;d.create();
    bg.m.Container=c;c.m.Skills=[bg,d];a.Dodge <- d;a.Background <- bg;
    local native=::skill_container.update;
    local counted=function(){a.Passes++;return native.call(c);};
    local msu=::MSUHook(counted.bindenv(c));
    c.update <- "scripts/skills/skill_container" in ::NEHooks ? ::NEHooks["scripts/skills/skill_container"].update(msu.bindenv(c)).bindenv(c):msu.bindenv(c);
    return a;};
local sapper=makeActor(makeBackground("siege_sapper","miner")),veteran=makeActor(makeBackground("broken_banner_veteran","retired_soldier"));
foreach(pair in [[sapper,"Sapper"],[veteran,"Veteran"]]) {
    local a=pair[0];a.getSkills().update();
    print(pair[1]+" first Initiative="+a.getInitiative()+" MeleeDefense="+a.getCurrentProperties().MeleeDefense+" passes="+a.Passes+"\n");
}
check(sapper.getInitiative()==95 && sapper.getCurrentProperties().MeleeDefense==24 && sapper.getCurrentProperties().RangedDefense==19,"first Sapper publication includes exact native Dodge penalty");
check(veteran.getInitiative()==95 && veteran.getCurrentProperties().MeleeDefense==24 && veteran.getCurrentProperties().RangedDefense==19,"first Veteran publication includes maximum-Fatigue Initiative delta in native Dodge");
check(sapper.Passes==2 && veteran.Passes==2,"each initial background needs exactly one native/MSU convergence pass");
foreach(a in [sapper,veteran]) {
    local c=a.getSkills(),passes=a.Passes;a.m.Fatigue=20;c.update();
    check(a.getInitiative()==75 && a.getCurrentProperties().MeleeDefense==21,"fatigued exact native Dodge uses final background properties");
    check(a.Passes==passes+1,"already published background needs no extra pass for a fatigue-only update");
    for(local i=0;i<10;i++)c.update();
    check(a.getCurrentProperties().MeleeDefense==21 && a.getBaseProperties().Initiative==100 && a.getBaseProperties().Stamina==100,"repeated background and Dodge updates never accumulate");
    passes=a.Passes;local defense=c.buildPropertiesForDefense(null,null);
    check(defense.MeleeDefense==21 && a.Passes==passes,"first native defense clone sees settled cached stats without getter refresh");
    passes=a.Passes;c.removeByID(a.Background.getID());
    check(a.getInitiative()==80 && a.getCurrentProperties().MeleeDefense==22 && a.Passes==passes+2,"removing our background converges once and removes the old Dodge penalty");
    c.update();check(a.getCurrentProperties().MeleeDefense==22,"removal leaves native derived properties stable");
    local bg=makeBackground(a==sapper ? "siege_sapper":"broken_banner_veteran",a==sapper ? "miner":"retired_soldier");
    passes=a.Passes;a.m.Background <- null;c.add(bg);
    check(a.getInitiative()==75 && a.getCurrentProperties().MeleeDefense==21 && a.Passes==passes+2,"native add of a fresh actual background includes the penalty in its own update");
}
// No DCD global exists in the positive cases above: these backgrounds work
// independently of the optional Dossier consumer.
check(!("DynamicCharacterDossier" in getroottable()),"ordinary publication needs no optional Dossier global");
local noDodge=makeActor(makeBackground("siege_sapper","miner"));noDodge.getSkills().m.Skills.remove(1);noDodge.getSkills().update();
check(noDodge.Passes==1 && noDodge.getInitiative()==95 && noDodge.getCurrentProperties().MeleeDefense==10,"no Dodge means one ordinary native update");
local ordinary=makeActor(makeBackground("siege_sapper","miner"));ordinary.Background.m.ID="background.miner";ordinary.Background.onUpdate=function(p){};ordinary.getSkills().update();
check(ordinary.Passes==1 && ordinary.getCurrentProperties().MeleeDefense==25,"unrelated backgrounds receive no added update");
local blocked=makeActor(makeBackground("siege_sapper","miner"));blocked.getSkills().m.IsUpdating=true;blocked.getSkills().update();
check(blocked.Passes==0 && blocked.getSkills().m.IsUpdating,"an existing native iteration remains owned and unentered");
blocked.getSkills().m.IsUpdating=false;blocked.getSkills().update();
check(blocked.Passes==2 && blocked.getCurrentProperties().MeleeDefense==24,"the first later genuine update remains eligible");
local nested=makeActor(makeBackground("siege_sapper","miner")),nativeDodge=nested.Dodge.onAfterUpdate;
nested.Dodge.onAfterUpdate=function(p){nativeDodge.call(this,p);nested.getSkills().update();};nested.getSkills().update();
check(nested.Passes==2 && !nested.getSkills().m.IsUpdating && nested.getCurrentProperties().MeleeDefense==24,"onAfterUpdate recursion does not start a nested native update");
local failed=makeActor(makeBackground("siege_sapper","miner")),originalAfter=failed.Dodge.onAfterUpdate,calls=0,error=null;
failed.Dodge.onAfterUpdate=function(p){originalAfter.call(this,p);calls++;if(calls==2)throw "expected added pass failure";};
try{failed.getSkills().update();}catch(e){error=e;}
check(error=="expected added pass failure" && !failed.getSkills().m.IsUpdating && failed.getSkills().m.NEPersonalInitiativeUpdate==null,"a failing extra pass clears only its own native iteration and reentry guard");
failed.Dodge.onAfterUpdate=originalAfter;failed.getSkills().update();
check(failed.getCurrentProperties().MeleeDefense==24 && failed.Passes==3,"an ordinary later update can settle the failed derived publication");
local replaced=makeActor(makeBackground("siege_sapper","miner")),oldState=replaced.getSkills().m;
replaced.Dodge.onAfterUpdate=function(p){local c=replaced.getSkills();c.m=clone c.m;c.m.IsUpdating=true;throw "expected replaced table failure";};error=null;
try{replaced.getSkills().update();}catch(e){error=e;}
check(error=="expected replaced table failure" && replaced.getSkills().m!=oldState && replaced.getSkills().m.IsUpdating,"exception cleanup never changes a replacement native skills table");
local foreign=makeActor(makeBackground("siege_sapper","miner")),foreignToken={};
foreign.Dodge.onAfterUpdate=function(p){foreign.getSkills().m.NEPersonalInitiativeUpdate=foreignToken;throw "expected foreign token failure";};error=null;
try{foreign.getSkills().update();}catch(e){error=e;}
check(error=="expected foreign token failure" && foreign.getSkills().m.NEPersonalInitiativeUpdate==foreignToken && foreign.getSkills().m.IsUpdating,"exception cleanup leaves a replacement update owner untouched");
local switched=makeActor(makeBackground("siege_sapper","miner")),beforeEpoch=::NarrativeExpansion.SceneSafety.Epoch;
switched.Dodge.onAfterUpdate=function(p){::NarrativeExpansion.SceneSafety.Epoch++;};error=null;
try{switched.getSkills().update();}catch(e){error=e;}
check(error=="Personal properties changed owners during update" && switched.Passes==1 && !switched.getSkills().m.IsUpdating && switched.getSkills().m.NEPersonalInitiativeUpdate==null,"a campaign change forbids added passes and releases only the captured token");
::NarrativeExpansion.SceneSafety.Epoch=beforeEpoch;
local swappedFlags=makeActor(makeBackground("siege_sapper","miner")),priorFlags=::World.Flags;
swappedFlags.Dodge.onAfterUpdate=function(p){::World.Flags={};};error=null;
try{swappedFlags.getSkills().update();}catch(e){error=e;}
check(error=="Personal properties changed owners during update" && swappedFlags.Passes==1 && !swappedFlags.getSkills().m.IsUpdating,"replaced world flags prevent any extra update");::World.Flags=priorFlags;
local swappedActor=makeActor(makeBackground("siege_sapper","miner")),otherActor=makeActor(makeBackground("siege_sapper","miner"));
swappedActor.Dodge.onAfterUpdate=function(p){swappedActor.getSkills().m.Actor=::WeakTableRef(otherActor);};error=null;
try{swappedActor.getSkills().update();}catch(e){error=e;}
check(error=="Personal properties changed owners during update" && swappedActor.Passes==1,"reassigned native container actors prevent convergence on the wrong owner");
local oscillating=makeActor(makeBackground("siege_sapper","miner"));oscillating.Background.onUpdate=function(p){p.Initiative=oscillating.Passes%2==1 ? 95:105;};oscillating.getSkills().update();
check(oscillating.Passes==3 && !oscillating.getSkills().m.IsUpdating,"a deliberately unstable foreign modifier cannot exceed two added passes");
// Compose with the actual Dossier entry point that may request its own bounded
// property refresh. Its unrelated hook registrations are not executed here.
::DynamicCharacterDossier <- {Mod={},Loading=false,CampaignEpoch=1,Characters={unwrap=::NarrativeExpansion.SceneSafety.unwrap.bindenv(::NarrativeExpansion.SceneSafety)},MH={hook=function(path,callback){}}};
dofile(dossier+"/mod/dynamic_character_dossier/integration/distinctions.nut");
local paired=makeActor(makeBackground("broken_banner_veteran","retired_soldier"));
check(::DynamicCharacterDossier.DistinctionRuntime.updateSkills(paired.getSkills()) && paired.getInitiative()==95 && paired.getCurrentProperties().MeleeDefense==24,"actual Dossier updateSkills composes with the NE/MSU publication path");
check(paired.Passes==3,"the outer Dossier caller remains bounded after NE's two native passes");
local stable=paired.Passes;check(::DynamicCharacterDossier.DistinctionRuntime.updateSkills(paired.getSkills()) && paired.Passes==stable+1,"a stable paired update needs only the requested ordinary pass");
print("PASS "+checks+" personal013 native Dodge publication checks\n");
