// Actual native skill base, with narrow world/tile facades; no game launch.
local root=vargv[0],reference=vargv[1],passed=0,blocked=false,roster=[];
function check(value,label){if(!value)throw label;passed++;}
::Math <- {min=function(a,b){return a<b ? a:b;},max=function(a,b){return a>b ? a:b;},abs=::abs,floor=::floor};
::Const <- {ProjectileType={None=0},ItemSlot={Free=0,COUNT=1},SkillType={None=0,StatusEffect=1,Special=2,Active=4,DamageOverTime=8,Trait=16},SkillOrder={Any=0,VeryLast=100,NonTargeted=50},
    Tactical={Common={getBlockedTiles=function(origin,tile,faction,flag){return blocked ? [origin]:[];}}}};
::World <- {getPlayerRoster=function(){return {getAll=function(){return roster;}};}};
::createVec <- function(x,y){return {X=x,Y=y};};
::Tactical <- {worldToTile=function(position){return position;},getTile=function(position){return {Level=0};}};
::NarrativeExpansion <- {};
dofile(reference+"/scripts/skills/skill.nut");
dofile(reference+"/scripts/skills/skill_container.nut");
::WeakTableRef <- function(value){return value;};
::inherit <- function(path,definition){return definition;};
dofile(root+"/mod/narrative_expansion_stage1/core/ninth_ledger.nut");
::NarrativeExpansion.Ninth <- {giftText=function(family){return "A remembered trade.";}};
foreach(name in ["effects/ne_eight_keep_watch_effect","actives/ne_lend_a_heartbeat","effects/ne_soul_memory_effect"])dofile(root+"/mod/scripts/skills/"+name+".nut");
function flags(){return {Values={},get=function(k){return k in this.Values ? this.Values[k]:null;},set=function(k,v){this.Values[k] <- v;}};}
function actor(id){local f=flags(),props={IsAbleToUseSkills=true,IsAbleToUseWeaponSkills=true};
    return {ID=id,HP=70,MaxHP=100,Fatigue=0,Flags=f,Tile=null,Alive=true,
        getFlags=function(){return this.Flags;},getID=function(){return this.ID;},getHitpoints=function(){return this.HP;},getHitpointsMax=function(){return this.MaxHP;},setHitpoints=function(n){this.HP=n;},
        getFatigue=function(){return this.Fatigue;},setFatigue=function(n){this.Fatigue=n;},getCurrentProperties=function(){return props;},getTile=function(){return this.Tile;},getFaction=function(){return 1;},
        isAlliedWith=function(other){return other.ID<10;},isAlive=function(){return this.Alive;},isDying=function(){return !this.Alive;},isAttackable=function(){return true;},setDirty=function(n){},
        getSkills=function(){return {hasSkill=function(id){return false;}};}};}
function tile(entity,x){local value={X=x,Level=0,IsEmpty=entity==null,IsVisibleForPlayer=true,IsVisibleForEntity=true,Pos={X=x,Y=0},getEntity=function(){return entity;},getDistanceTo=function(other){return ::abs(this.X-other.X);}};if(entity!=null)entity.Tile=value;return value;}
function instance(def,owner){local result=clone ::skill;result.m=clone ::skill.m;foreach(key,value in def)if(key=="m")foreach(k,v in value)result.m[k] <- v;else result[key] <- value;
    result.setdelegate(getroottable());result.m.Container={getActor=function(){return owner;}};
    result.skill <- {isUsable=function(){return ::skill.isUsable.call(result);},getTooltip=function(){return ::skill.getTooltip.call(result);},onVerifyTarget=function(a,b){return ::skill.onVerifyTarget.call(result,a,b);}};
    result.spawnIcon <- function(brush,tile){check(brush=="perk_55","native healing cue, no attack animation");};result.create();return result;}
local owner=actor(1),ally=actor(2),enemy=actor(10),origin=tile(owner,0),near=tile(ally,1),far=tile(enemy,3);
roster=[owner,ally];local watch=instance(::ne_eight_keep_watch_effect,owner),attack={isAttack=function(){return true;},isType=function(mask){return false;}},dot={isAttack=function(){return false;},isType=function(mask){return true;}};
watch.onCombatStarted();check(watch.ready(),"watch ready on battle start");
for(local i=0;i<10;i++){local p={DamageReceivedTotalMult=1.0};watch.onBeforeDamageReceived(enemy,attack,{},p);check(p.DamageReceivedTotalMult==0.5 && watch.ready(),"property preview scales but never consumes protection");}
watch.onDamageReceived(enemy,0,0);check(watch.ready(),"miss or shield-only packet does not consume watch");
local p={DamageReceivedTotalMult=0.4};watch.onBeforeDamageReceived(enemy,attack,{},p);watch.onDamageReceived(enemy,3,20);
check(p.DamageReceivedTotalMult==0.2 && !watch.ready(),"confirmed armour/HP damage consumes first packet, composing native multiplier");
p={DamageReceivedTotalMult=1.0};watch.onBeforeDamageReceived(enemy,attack,{},p);check(p.DamageReceivedTotalMult==1.0,"later multistrike packet gets no protection");
check(!watch.ready(),"wait/resume has no refresh callback");watch.onTurnStart();check(watch.ready(),"true owner turn renews watch");
foreach(pair in [[enemy,dot],[null,attack],[owner,attack],[ally,attack]]){p={DamageReceivedTotalMult=1.0};watch.onBeforeDamageReceived(pair[0],pair[1],{},p);watch.onDamageReceived(pair[0],5,0);check(p.DamageReceivedTotalMult==1.0 && watch.ready(),"DOT, environment, self and allies excluded");}
dot.isAttack=function(){return true;};p={DamageReceivedTotalMult=1.0};watch.onBeforeDamageReceived(enemy,dot,{},p);watch.onDamageReceived(enemy,5,0);check(p.DamageReceivedTotalMult==1.0 && watch.ready(),"typed damage-over-time remains excluded even when its skill advertises an attack");
watch.onBeforeDamageReceived(enemy,attack,{},p);watch.onDamageReceived(enemy,0,1);check(!watch.ready(),"armour-only hostile strike consumes protection");
local heartbeat=instance(::ne_lend_a_heartbeat,owner);heartbeat.onCombatStarted();
check(heartbeat.m.ActionPointCost==3 && heartbeat.m.FatigueCost==0 && heartbeat.isUsable(),"native active has exact 3AP/zero Fatigue base costs");
check(!heartbeat.m.IsDoingAttackMove && !heartbeat.m.IsDoingForwardMove,"utility never plays a hand/weapon strike animation");
ally.HP=90;ally.Fatigue=8;local before=owner.HP;check(heartbeat.onUse(owner,near),"valid recipient accepts a heartbeat");
check(owner.HP==before-25 && ally.HP==100 && ally.Fatigue==0,"full 25HP price with independently capped healing and fatigue");
check(!heartbeat.isUsable() && !heartbeat.onUse(owner,near),"saved one-use flag rejects duplicates");
local rebuilt=instance(::ne_lend_a_heartbeat,owner);check(!rebuilt.isUsable(),"equipment reconstruction preserves spent battle use");rebuilt.onCombatStarted();owner.HP=26;
ally.HP=75;check(rebuilt.onUse(owner,near) && owner.HP==1,"strictly-more-than-25 requirement safely leaves one HP");
rebuilt.onCombatStarted();owner.HP=25;check(!rebuilt.isUsable(),"exactly 25HP cannot pay");owner.HP=70;
check(!rebuilt.onVerifyTarget(origin,origin),"self target excluded");check(!rebuilt.onVerifyTarget(origin,far),"out-of-range/enemy excluded");
local pet=actor(3),petTile=tile(pet,1);check(!rebuilt.onVerifyTarget(origin,petTile),"allied animal/NPC outside company roster excluded");
ally.HP=100;ally.Fatigue=0;check(!rebuilt.onVerifyTarget(origin,near),"unbeneficial target excluded");ally.Fatigue=30;
check(rebuilt.onVerifyTarget(origin,near),"full-HP fatigued brother is a valid beneficiary");
near.IsVisibleForEntity=false;check(!rebuilt.onVerifyTarget(origin,near),"native entity visibility required");near.IsVisibleForEntity=true;
near.IsVisibleForPlayer=false;check(!rebuilt.onVerifyTarget(origin,near),"unseen tile excluded");near.IsVisibleForPlayer=true;
near.X=2;blocked=true;check(!rebuilt.onVerifyTarget(origin,near),"native line-of-sight blocker excludes target");blocked=false;
check(rebuilt.onVerifyTarget(origin,near),"clear native two-hex line of sight admits a beneficiary");
near.X=1;ally.Alive=false;check(!rebuilt.onVerifyTarget(origin,near),"dead recipient excluded");ally.Alive=true;
foreach(family in ["war","hunt","labour","counsel"])foreach(rank in [1,2]){
    local memory=instance(::ne_soul_memory_effect,owner);memory.configure(family,rank,"Aldo, Bertram");
    local uiContainer={m={Skills=[memory]}};uiContainer.setdelegate(getroottable());
    local visible=::skill_container.querySortedByItems.call(uiContainer,::Const.SkillType.StatusEffect,::Const.SkillType.Trait)[::Const.ItemSlot.Free];
    check(visible.len()==1 && visible[0].getID()=="effects.ne_memory_"+family && visible[0].getIconColored()=="ui/skills/ne_memory_"+family+".png","actual native character-panel status query exposes each earned trade and unique icon");
    p={DamageArmorMult=1.0,RangedSkill=40,Initiative=90,FatigueRecoveryRate=15,XPGainMult=1.2,Bravery=50};memory.onUpdate(p);
    check(memory.m.Name.find(rank==1 ? " I":" II")!=null && memory.m.Description.find("Aldo, Bertram")!=null,"memory tooltip has rank and donor names");
    check(p.DamageArmorMult==(family=="war" ? 1.0+rank*0.1:1.0),"War native armour multiplier");
    check(p.RangedSkill==40+(family=="hunt" ? rank*5:0) && p.Initiative==90+(family=="hunt" ? rank*5:0),"Hunt native skill/initiative");
    check(p.FatigueRecoveryRate==15+(family=="labour" ? rank*2:0),"Labour native fatigue recovery");
    check(::abs(p.XPGainMult-(1.2+(family=="counsel" ? rank*0.1:0)))<0.0001 && p.Bravery==50+(family=="counsel" ? rank*5:0),"Counsel XP composes with Student-style existing bonus and Resolve");
}
print("PASS "+passed+" ninth075 powers\n");
