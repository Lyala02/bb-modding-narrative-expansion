// Exercise vanilla's actual onAdded branches, rather than imitating acceptance.
local root=vargv[0],reference=vargv[1],passed=0,hooks={};
function check(value,message){if(!value)throw message;passed++;}
::Math <- {rand=function(a,b){return 1;},max=function(a,b){return a>b ? a : b;}};
::Const <- {ItemSlot={Mainhand=0}};
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",Packs={enabled=function(pack){return true;}},
    EchoMarkers={Forgotten=0,forget=function(actor){this.Forgotten++;}},
    MH={hook=function(path,callback){local q={m={},update=null,use=null,isBusy=null,buildPropertiesForUse=null,payForAction=null,hasZoneOfControl=null,onTurnStart=null,onMovementStep=null,onUpdate=null,onTargetKilled=null,onAdded=null};callback(q);hooks[path] <- q;}}};
::inherit <- function(path,definition){return definition;};
dofile(root+"/mod/narrative_expansion_stage1/core/echo_ledger.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/echoes.nut");
dofile(reference+"/scripts/skills/effects/disarmed_effect.nut");
local N=::NarrativeExpansion,L=N.EchoLedger,echo={m={State=null}},props={IsResistantToAnyStatuses=false,IsImmuneToDisarm=false},weapon={getInstanceID=function(){return 123;}};
local updates=0,restores=0,removed=[];
local owner={getCurrentProperties=function(){return props;},getItems=function(){return {getItemAtSlot=function(slot){return weapon;}};},
    getID=function(){return 7;},isAlive=function(){return true;},isPlacedOnMap=function(){return true;},getTile=function(){return {};},
    setZoneOfControl=function(tile,value){if(value)restores++;},setDirty=function(value){},isHiddenToPlayer=function(){return true;},
    getSkills=function(){return {getSkillByID=function(id){return id=="effects.ne_echo" ? echo : null;},update=function(){updates++;}};}};
function fresh(){local state=L.newState();state.Active=true;state.Recording=true;state.Pending=true;state.Spent=1;state.Records=[{Skill="actives.overhead_strike",Coords=[{X=2,Y=3}]}];echo.m.State=state;return state;}
function effect(){local fx=clone ::disarmed_effect;fx.m=clone ::disarmed_effect.m;fx.m.IsGarbage <- false;
    fx.m.Container <- {getActor=function(){return owner;},removeByID=function(id){removed.push(id);}};
    fx.getContainer <- function(){return this.m.Container;};fx.removeSelf <- function(){this.m.IsGarbage=true;};fx.Math <- ::Math;fx.Const <- ::Const;
    fx.onAdded=hooks["scripts/skills/effects/disarmed_effect"].onAdded(fx.onAdded);return fx;}
local state=fresh(),fx=effect();fx.onAdded();
check(fx.m.WeaponID==123 && !fx.m.IsGarbage,"native acceptance captures the equipped weapon identity");
check(!state.Active && !state.Pending && !state.Recording && state.Records.len()==0,"accepted Disarmed status immediately clears stance and queue");
check(state.Spent==1 && !("Bank" in state),"disarm cannot rearm the activation or create a second AP wallet");
check(updates==1 && restores==1 && N.EchoMarkers.Forgotten==1,"accepted cleanup recomputes properties, restores ordinary ZOC and removes marker ownership");
check(removed.len()==3,"native onAdded still performs its ordinary spearwall/riposte/return-favor cleanup");
state=fresh();props.IsResistantToAnyStatuses=true;fx=effect();fx.onAdded();
check(fx.m.IsGarbage && fx.m.WeaponID=="","actual native resistance rejects the effect before weapon binding");
check(state.Active && state.Pending && state.Records.len()==1 && updates==1 && restores==1 && N.EchoMarkers.Forgotten==1,"resisted Disarm preserves stance, bonuses, records and marker ownership");
props.IsResistantToAnyStatuses=false;props.IsImmuneToDisarm=true;state=fresh();fx=effect();fx.onAdded();
check(fx.m.IsGarbage && state.Active && state.Records.len()==1 && updates==1,"native immunity cannot spuriously break the stance");
props.IsImmuneToDisarm=false;weapon=null;state=fresh();fx=effect();fx.onAdded();
check(fx.m.IsGarbage && state.Active && updates==1,"garbage no-weapon addition cannot masquerade as accepted disarm");
weapon={getInstanceID=function(){return 123;}};state=fresh();L.breakStance(state);fx=effect();fx.onAdded();
check(!state.Active && state.Spent==1 && updates==1 && restores==1,"an inactive stance stays spent; repeated cleanup does not invent a reward or recompute active bonuses");
print("PASS "+passed+" disarm070\n");
