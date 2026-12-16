local root=vargv[0],reference=vargv[1],passed=0,hooks={};
function check(v,label){if(!v)throw label;passed++;}
::inherit <- function(path,definition){return definition;};
::Const <- {MoraleState={Fleeing=1,Steady=0,Confident=2},SkillType={StatusEffect=1},SkillOrder={VeryLast=1},Tactical={TerrainType={Impassable=0}}};
::NarrativeExpansion <- {Packs={enabled=function(id){return true;}},EchoMarkers={forget=function(actor){}},
    MH={hook=function(path,fn){local q={m={}};foreach(key in ["update","isBusy","use","payForAction","buildPropertiesForUse","hasZoneOfControl","onTurnStart","onMovementStep","onUpdate","onTargetKilled","onAdded"])q[key] <- null;fn(q);hooks[path] <- q;}}};
local N=::NarrativeExpansion;
dofile(root+"/mod/narrative_expansion_stage1/core/echo_ledger.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/echoes.nut");
dofile(root+"/mod/scripts/skills/effects/ne_echo_effect.nut");
local effect=clone ::ne_echo_effect;effect.m=clone effect.m;effect.m.State=N.EchoLedger.newState();
function props(){return {IsRooted=false,IsMovable=true,IsImmuneToRotation=false,IsImmuneToKnockBackAndGrab=false,IsImmuneToStun=false,IsStunned=false,Bravery=70,Stamina=100,MeleeDefense=20};}
local p=props(),actor={m={CurrentProperties=p},Morale=0,AP=9,getMoraleState=function(){return this.Morale;},getCurrentProperties=function(){return this.m.CurrentProperties;},isAlive=function(){return true;},isPlacedOnMap=function(){return true;},isAlliedWith=function(other){return true;},getAlliedFactions=function(){return [1];},getTile=function(){return {hasZoneOfControlOtherThan=function(f){return true;}};},setZoneOfControl=function(tile,value){},setDirty=function(value){}};
local skills={getSkillByID=function(id){return id=="effects.ne_echo" ? effect:null;},getActor=function(){return actor;},update=function(){actor.m.CurrentProperties=props();effect.onUpdate(actor.m.CurrentProperties);}};
actor.getSkills <- function(){return skills;};effect.getContainer <- function(){return skills;};
effect.onUpdate(p);check(!p.IsRooted && p.IsMovable,"inactive effect does not anchor");
effect.m.State.Active=true;effect.m.State.Recording=true;skills.update();p=actor.m.CurrentProperties;
check(p.IsRooted && !p.IsMovable && p.IsImmuneToRotation && p.IsImmuneToKnockBackAndGrab && p.IsImmuneToStun,"all native anchor flags applied");
check(p.Bravery==70 && p.Stamina==100 && p.MeleeDefense==20,"anchor adds no vine or defensive penalties");
local tile={IsOccupiedByActor=true,getEntity=function(){return actor;}},nativeSkill={isUsable=function(){return true;},onVerifyTarget=function(a,b){return true;}};
foreach(name in ["footwork","rotation","knock_back","repel","hook","serpent_hook_skill"]){
    dofile(reference+"/scripts/skills/actives/"+name+".nut");local skill=clone getroottable()[name];skill.skill <- nativeSkill;skill.getContainer <- function(){return skills;};
    if(name=="footwork" || name=="rotation")check(!skill.isUsable(),"real native self movement rejected while anchored");
    if(name!="footwork")check(!skill.onVerifyTarget({},tile),"real native displacement target rejected while anchored");
}
// Native actor movement rejects before AP/Fatigue work. The NE wrapper must
// not clear the anchor before the native admission has a chance to check it.
::Const.BloodType <- {None=0};::Const.MoraleCheckType <- {Default=0};::Const.FatalityType <- {None=0};::Const.DefaultMovementAPCost <- [];::Const.DefaultMovementFatigueCost <- [];::Const.Movement <- {LevelDifferenceActionPointCost=0,LevelDifferenceFatigueCost=0};::Const.Tactical.MovementType <- {Default=0};::Const.ShakeCharacterLayers <- [];
::createVec <- function(x,y){return {X=x,Y=y};};
::createColor <- function(value){return {};};
dofile(root+"/artifacts/reference/vanilla/scripts/entity/tactical/actor.nut");
local step=hooks["scripts/entity/tactical/actor"].onMovementStep(::actor.onMovementStep);
check(!step.call(actor,{},0) && effect.m.State.Active && actor.AP==9,"actual native walking is blocked without cancelling stance or spending AP");
effect.onTurnEnd();check(effect.m.State.Active && !effect.m.State.Recording,"end of recording stays anchored");
local start=hooks["scripts/entity/tactical/actor"].onTurnStart(function(){check(actor.m.CurrentProperties.IsRooted,"ordinary next turn begins anchored for replay");});start.call(actor);
check(effect.m.State.Pending && effect.m.State.Active,"next actual turn schedules replay before release");
actor.Morale=1;local flee=hooks["scripts/entity/tactical/actor"].onTurnStart(function(){check(!actor.m.CurrentProperties.IsRooted && actor.m.CurrentProperties.IsMovable,"native flee processing begins after anchor cleanup");});flee.call(actor);
check(!effect.m.State.Active && !effect.m.State.Pending,"flee cancels replay safely");
print("PASS "+passed+" echo080 anchor checks\n");
