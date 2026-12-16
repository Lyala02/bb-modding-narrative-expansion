local root=vargv[0],native=vargv.len()>1 ? vargv[1] : "",checks=0;
function check(value,label){if(!value)throw label;checks++;}
::Math <- {min=function(a,b){return a<b?a:b;},max=function(a,b){return a>b?a:b;},minf=function(a,b){return a<b?a:b;},maxf=function(a,b){return a>b?a:b;},floor=function(a){return ::floor(a);},round=function(a){return ::floor(a+0.5).tointeger();},ceil=function(a){return ::ceil(a);},rand=function(a,b){return a;}};
::Const <- {ItemSlot={Mainhand=0,Body=1,Offhand=2,Accessory=3},SkillType={StatusEffect=1,PermanentInjury=2,DamageOverTime=4},MoraleState={Fleeing=0},BodyPart={Head=0,Body=1},Combat={ArmorDirectDamageMitigationMult=0.1,PlayPainSoundMinDamage=5},SkillCounter=1};
::Time <- {getFrame=function(){return 77;}};
::Const.UI <- {getColorizedEntityName=function(actor){return "test actor";}};
::Tactical <- {TurnSequenceBar={Round=1,getCurrentRound=function(){return this.Round;}},EventLog={logEx=function(text){}}};
::Patches <- {};
::NarrativeExpansion <- {MH={hook=function(path,callback){if(!(path in ::Patches))::Patches[path] <- [];::Patches[path].push(callback);}}};
dofile(root+"/mod/narrative_expansion_stage1/integration/scene_safety.nut");
::inherit <- function(path,definition){foreach(key,value in {ID="",Name="",Description="",Icon="",Type=0,IsActive=false,IsStacking=false,IsSerialized=false,IsRemovedAfterBattle=false})if(!(key in definition.m))definition.m[key] <- value;
 foreach(key,value in {isGarbage=function(){return false;},softReset=function(){},executeScheduledChanges=function(){},onTargetKilled=function(t,s){},onDamageReceived=function(a,hp,armour){},onUpdate=function(p){},onAfterUpdate=function(p){}})if(!(key in definition))definition[key] <- value;
 return definition;};
dofile(root+"/mod/narrative_expansion_stage1/integration/artifacts.nut");
dofile(root+"/mod/scripts/skills/effects/ne_artifact_effect.nut");
dofile(root+"/mod/scripts/skills/effects/ne_artifact_last_breath_effect.nut");
dofile(root+"/mod/scripts/skills/effects/ne_artifact_hollow_king_effect.nut");
::new <- function(path){local key=path.slice(path.find("ne_artifact_")),proto=::getroottable()[key],obj=clone proto;obj.m=clone proto.m;obj.create();return obj;};
local A=::NarrativeExpansion.Artifacts;
// Item inspection and its worn status must tell the same concise rule.
foreach(key,def in A.Items){
    local shown=::new("scripts/skills/effects/ne_artifact_effect");shown.configure(key);
    local itemRows=A.tooltip({m={NEArtifactKey=key}},[]),effectRows=shown.getTooltip();
    check(effectRows[0].text==def.Name && effectRows.len()<=5,"compact named artifact tooltip: "+key);
    check(shown.m.Icon=="ui/items/"+def.Icon+"_70x70.png","worn relic uses gfx-rooted recognizable item art: "+key);
    check(itemRows.len()+1==effectRows.len(),"same rule on item and status: "+key);
    foreach(i,row in itemRows)check(row.icon==effectRows[i+1].icon && row.text==effectRows[i+1].text,
        "identical icon/value on item and status: "+key);
}
function hook(path,obj){foreach(callback in ::Patches[path]){local q=clone obj;q.m={};callback(q);foreach(key,value in q){if(key=="m"){foreach(field,initial in value)obj.m[field] <- initial;}else if(value!=obj[key])obj[key] <- value(obj[key].bindenv(obj));}}return obj;}
function properties(){return {MeleeSkill=60,MeleeDefense=10,RangedDefense=5,RangedSkill=50,Bravery=50,DamageTotalMult=1.0,DamageDirectAdd=0.0,ActionPoints=9,Hitpoints=60,Stamina=100,IsStunned=false,
 IsImmuneToCriticals=false,IsImmuneToHeadshots=false,DamageReceivedTotalMult=1.0,DamageReceivedRangedMult=1.0,DamageReceivedMeleeMult=1.0,DamageRegularReduction=0,DamageArmorReduction=0,DamageReceivedRegularMult=1.0,DamageReceivedArmorMult=1.0,
 Armor=[0,0],ArmorMult=[1.0,1.0],FatigueEffectMult=1.0,FatigueReceivedPerHitMult=1.0,FatigueLossOnAnyAttackMult=1.0,DamageReceivedDirectMult=1.0,ActionPointsMult=1.0,
 getClone=function(){return clone this;}};}
function actor(id=1,faction=1){local obj={
 m={Hitpoints=60,Fatigue=0,ActionPoints=9,IsAlive=true,IsDying=false,IsAbleToDie=true,IsSkippingTurn=false,IsTurnStarted=false,IsTurnDone=false,NEArtifactIncoming=null,NEArtifactActivationEligible=false,NEArtifactCompletedRound=-1},
 ID=id,Faction=faction,Alive=true,Dying=false,Placed=true,Injuries=0,Allies=0,Enemies=0,Morale=3,XP=100,Combat={Kills=0},Lifetime={Kills=0},P=properties(),Items=null,Skills=null,
 getID=function(){return this.ID;},isAlive=function(){return this.Alive;},isDying=function(){return this.Dying;},isPlacedOnMap=function(){return this.Placed;},isAlliedWith=function(other){return this.Faction==other.Faction;},
 getItems=function(){return this.Items;},getSkills=function(){return this.Skills;},getCurrentProperties=function(){return this.P;},setCurrentProperties=function(p){this.P=p;},getBaseProperties=function(){return properties();},
 getHitpoints=function(){return this.m.Hitpoints;},getHitpointsMax=function(){return 60;},getHitpointsPct=function(){return ::Math.minf(1.0,this.m.Hitpoints/60.0);},setHitpointsPct=function(n){this.m.Hitpoints=::Math.round(60*n);},
 getActionPoints=function(){return this.m.ActionPoints;},setActionPoints=function(n){this.m.ActionPoints=n;},getActionPointsMax=function(){return this.P.ActionPoints;},getFatigue=function(){return this.m.Fatigue;},setFatigue=function(n){this.m.Fatigue=n;},getFatigueMax=function(){return 100;},
 getMoraleState=function(){return this.Morale;},isTurnStarted=function(){return this.m.IsTurnStarted;},isPlayerControlled=function(){return false;},isHiddenToPlayer=function(){return true;},getXPValue=function(){return this.XP;},getCombatStats=function(){return this.Combat;},getLifetimeStats=function(){return this.Lifetime;},
 onActorKilled=function(target,tile,skill){if(target.getXPValue()>0)this.Combat.Kills++;},
 onSkillsUpdated=function(){},updateOverlay=function(){},setDirty=function(v){},showArrow=function(v){},
 onRoundStart=function(){this.m.IsTurnStarted=false;this.m.IsTurnDone=false;},onTurnStart=function(){this.m.IsTurnStarted=true;this.Skills.onTurnStart();},
 onTurnEnd=function(){this.m.IsTurnStarted=false;this.m.IsTurnDone=true;this.Skills.onTurnEnd();this.m.ActionPoints=0;},onDamageReceived=function(attacker,skill,info){return 0;},
 getTile=function(){local me=this;return {hasNextTile=function(i){return i<me.Allies+me.Enemies;},getNextTile=function(i){local friend=i<me.Allies;return {IsOccupiedByActor=true,getEntity=function(){return {isAlive=function(){return true;},isDying=function(){return false;},isAlliedWith=function(a){return friend;}};}};}};}
 };
 obj.m.CurrentProperties <- obj.P;
 obj.Items={Slots={},getItemAtSlot=function(slot){return slot in this.Slots ? this.Slots[slot] : null;},onBeforeDamageReceived=function(a,s,h,p){}};
 local owner=obj;
 obj.Skills={m={IsUpdating=false,IsBusy=false,BusyStack=0,ScheduledChangesSkills=[],Skills=[],Actor=obj},Effects={},Rescues={},Updates=0,
 getActor=function(){return owner;},hasSkill=function(id){return id in this.Effects;},getSkillByID=function(id){return id in this.Rescues ? this.Rescues[id] : null;},
 add=function(effect){effect.Container <- this;effect.getContainer <- function(){return this.Container;};effect.removeSelf <- function(){this.m.IsGarbage <- true;};this.Effects[effect.m.ID] <- effect;this.m.Skills.push(effect);},
 query=function(type,hidden){local result=[];for(local i=0;i<owner.Injuries;i++)result.push({});return result;},
 update=function(){this.Updates++;owner.m.Hitpoints=::Math.min(owner.m.Hitpoints,60);},collectGarbage=function(value){},removeByType=function(type){},
 buildPropertiesForBeingHit=function(a,s,h){return owner.P;},
 onTurnStart=function(){foreach(effect in this.Effects)effect.onTurnStart();},onTurnEnd=function(){foreach(effect in this.Effects)effect.onTurnEnd();},
 onDamageReceived=function(a,hp,armour){this.update();}
 };
 obj.m.Skills <- obj.Skills;obj.m.Items <- obj.Items;
 obj.Math <- ::Math;obj.Const <- ::Const;obj.Time <- ::Time;obj.Tactical <- ::Tactical;obj.Skills.Math <- ::Math;
 return obj;
}
function item(key,owner,slot=0){local obj={m={SlotType=slot,Name="",Icon="",IconLarge=""},Owner=owner,Condition=100.0,
 getContainer=function(){local me=this;return {getActor=function(){return me.Owner;}};},getCondition=function(){return this.Condition;},
 addSkill=function(effect){effect.Item <- this;effect.getItem <- function(){return this.Item;};this.Owner.Skills.add(effect);}};
 ::NarrativeExpansion.Artifacts.configure(obj,key);owner.Items.Slots[slot] <- obj;::NarrativeExpansion.Artifacts.begin(obj);::NarrativeExpansion.Artifacts.equip(obj);return obj;}
function effect(item){return item.Owner.Skills.Effects["effects.ne_artifact_"+item.m.NEArtifactKey];}
function skill(item,paid=true,id="actives.cleave"){local obj={m={NEArtifactPaidUse=paid,NEArtifactResolvingShot=-1,NEArtifactUseToken={AimHostile=true},NEArtifactAttackTarget=null},Item=item,ID=id,
 getItem=function(){return this.Item;},getID=function(){return this.ID;},isAttack=function(){return true;},isRanged=function(){return false;},isType=function(type){return false;}};return obj;}
function near(a,b){return ::fabs(a-b)<0.0001;}

check(A.Items.len()==11,"all eleven mechanical candidates exist");
// Mournmail: genuine condition deltas, battle reset, zero baseline and transfers.
local user=actor(),mail=item("mournmail",user,1);
check(A.mournSteps(mail)==0,"damaged entry cannot grant momentum");
foreach(pair in [[80,1],[60,2],[40,3],[20,4],[0,4]]){mail.m.NEArtifactLowCondition=pair[0];mail.Condition=pair[0];check(A.mournSteps(mail)==pair[1],"mourn thresholds and cap");}
mail.Condition=100;check(A.mournSteps(mail)==0,"repairing armour removes momentum without minting stacks");
mail.Condition=20;A.begin(mail);check(A.mournSteps(mail)==0,"new damaged baseline starts empty");
mail.m.NEArtifactLowCondition=0;mail.Condition=0;check(A.mournSteps(mail)==4,"loss relative to exact new baseline");
A.unequip(mail);check(A.mournSteps(mail)==0,"changing armour cannot preserve momentum");
mail.Condition=0;A.begin(mail);check(A.mournSteps(mail)==0,"zero starting condition safe");
A.finish(mail);check(A.mournSteps(mail)==0,"no worldmap bonus");
mail.Condition=210;A.begin(mail);
foreach(pair in [[42,1],[84,2],[126,3],[168,4],[209,4],[210,4]]){
    mail.Condition=210-pair[0];mail.m.NEArtifactLowCondition=mail.Condition;
    check(typeof mail.m.NEArtifactStartCondition=="integer" && A.mournSteps(mail)==pair[1],"production integer-210 armour loss accrues each 20-percent step");
}
mail.Condition=168;A.begin(mail);check(A.mournSteps(mail)==0,"damaged integer entry grants no step");
mail.Condition=134;mail.m.NEArtifactLowCondition=134;check(A.mournSteps(mail)==1,"damaged integer baseline counts only further loss");
mail.Condition=168;check(A.mournSteps(mail)==0,"integer repair clamps momentum to actual remaining loss");

user=hook("scripts/entity/tactical/actor",actor());local blade=item("nine_notches",user),attack=skill(blade),enemy=actor(2,2),e=effect(blade);enemy.Dying=true;
foreach(pair in [[0,1.0],[9,1.0],[10,1.02],[50,1.1],[100,1.2],[200,1.2]]){user.m.Fatigue=pair[0];local p=properties();e.onAnySkillUsed(attack,enemy,p);check(near(p.DamageTotalMult,pair[1]),"nine notches damage cap");}
user.m.Fatigue=50;attack.m.NEArtifactAttackTarget=enemy;A.use(blade,attack);user.onActorKilled(enemy,null,attack);check(user.m.Fatigue==47,"one native-credited paid kill recovers three");user.onActorKilled(enemy,null,attack);check(user.m.Fatigue==47,"multiple kill callbacks cannot multiply recovery");
attack.m.NEArtifactPaidUse=false;A.use(blade,attack);user.onActorKilled(enemy,null,attack);check(user.m.Fatigue==47,"free attack recovers none");
attack.m.NEArtifactPaidUse=true;A.use(blade,attack);user.onActorKilled(actor(3,1),null,attack);check(user.m.Fatigue==47,"allied kill earns no recovery");
local zeroXP=actor(8,2);zeroXP.XP=0;zeroXP.Dying=true;A.use(blade,attack);attack.m.NEArtifactAttackTarget=zeroXP;user.onActorKilled(zeroXP,null,attack);check(user.m.Fatigue==47,"zero-XP target earns no credited kill recovery");
A.use(blade,attack);attack.m.NEArtifactUseToken=null;user.onActorKilled(enemy,null,attack);check(user.m.Fatigue==47,"stale opportunity outside actual use cannot refund later bleeding");attack.m.NEArtifactUseToken={};
user.Items.Slots[0]=null;local p=properties();e.onAnySkillUsed(attack,enemy,p);check(p.DamageTotalMult==1.0,"unequipped weapon grants no damage");
user.Items.Slots[0]=blade;
attack=skill(blade);local wielder=user,owned=blade;
attack.use <- function(target,free=false){::NarrativeExpansion.Artifacts.use(owned,this);return this.attackEntity(wielder,target);};
attack.attackEntity <- function(who,target,allow=true){target.Dying=true;who.onActorKilled(target,null,this);return true;};
attack.getFatigueCost <- function(){return 10;};attack.onScheduledTargetHit <- function(info){};
attack=hook("scripts/skills/skill",attack);user.m.Fatigue=50;attack.use(enemy);check(user.m.Fatigue==47,"real paid-use and attack wrappers admit native credit");
check(attack.m.NEArtifactUseToken==null && blade.m.NEArtifactRefundToken==null && !blade.m.NEArtifactRefundReady,"refund opportunity expires when paid use returns");
user.m.Fatigue=50;attack.use(enemy,true);check(user.m.Fatigue==50,"free wrapped attack cannot refund");
local nested=actor(14,2),outer=actor(15,2);
// A reaction reached through the same skill object during an outer paid use
// must not inherit that use's permission to recover Fatigue.
attack=skill(blade);attack.use <- function(target,free=false){::NarrativeExpansion.Artifacts.use(owned,this);return this.attackEntity(wielder,target);};
attack.attackEntity <- function(who,target,allow=true){if(target.ID==outer.ID)return this.attackEntity(who,nested,false);target.Dying=true;who.onActorKilled(target,null,this);return true;};
attack.getFatigueCost <- function(){return 10;};attack.onScheduledTargetHit <- function(info){};
attack=hook("scripts/skills/skill",attack);user.m.Fatigue=50;attack.use(outer);check(user.m.Fatigue==50,"nested free reaction cannot borrow outer paid attack token");
attack=skill(blade);attack.use <- function(target,free=false){::NarrativeExpansion.Artifacts.use(owned,this);return this.attackEntity(wielder,target);};
attack.attackEntity <- function(who,target,allow=true){throw "attack interrupted";};attack.getFatigueCost <- function(){return 10;};attack.onScheduledTargetHit <- function(info){};
attack=hook("scripts/skills/skill",attack);local interrupted=false;try{attack.use(enemy);}catch(error){interrupted=true;}
check(interrupted && attack.m.NEArtifactAttackDepth==0 && attack.m.NEArtifactUseToken==null && !blade.m.NEArtifactRefundReady,"interrupted attack expires all refund permission");

// Declared inherited-table controls. Unlike the earlier flat fixtures, these
// require own runtime slots; they do not pretend to implement engine Hooks.m.
function ownsField(table,key){foreach(k,v in table)if(k==key)return true;return false;}
function inheritTransient(obj,names,parent=null){
 if(parent==null)parent={};
 foreach(key in names){if(!(key in parent))parent[key] <- obj.m[key];if(ownsField(obj.m,key))delete obj.m[key];}
 obj.m.setdelegate(parent);return parent;
}
local transientKeys=["NEArtifactPaidUse","NEArtifactUseToken","NEArtifactResolvingShot","NEArtifactAttackTarget","NEArtifactAttackDepth"];
local parentState={NEArtifactPaidUse=false,NEArtifactUseToken=null,NEArtifactResolvingShot=-1,NEArtifactAttackTarget=null,NEArtifactAttackDepth=0};
local scopeOwner=actor(71),scopeBlade=item("nine_notches",scopeOwner),scopeSibling=null,scopeMode="normal",outerToken=null;
local inheritedPaid=skill(scopeBlade),inheritedDefaults={NEArtifactPaidUse=true};
delete inheritedPaid.m.NEArtifactPaidUse;inheritedPaid.m.setdelegate(inheritedDefaults);
check(inheritedPaid.m.NEArtifactPaidUse && !("NEArtifactPaidUse" in inheritedPaid.m),"real Squirrel delegated getter does not establish own membership");
check(!A.paid(scopeBlade,inheritedPaid),"production paid admission refuses inherited permission without an owned slot");
inheritedPaid.m.NEArtifactPaidUse <- true;check(A.paid(scopeBlade,inheritedPaid),"production paid admission accepts exact owned permission");
local scopeSkill=skill(scopeBlade);
scopeSkill.use <- function(target,free=false){
 check(ownsField(this.m,"NEArtifactPaidUse") && ownsField(this.m,"NEArtifactUseToken"),"paid permission and token are owned by this derived skill");
 check(A.paid(scopeBlade,this)==!free,"actual production paid membership follows the current exact use scope");
 check(parentState.NEArtifactPaidUse==false && parentState.NEArtifactUseToken==null,"paid scope never mutates inherited defaults");
 check(scopeSibling.m.NEArtifactPaidUse==false && scopeSibling.m.NEArtifactUseToken==null,"sibling skill cannot inherit another paid scope");
 if(free){check(!this.m.NEArtifactPaidUse && this.m.NEArtifactUseToken!=outerToken,"nested free use has its own excluded token");return false;}
 outerToken=this.m.NEArtifactUseToken;
 if(scopeMode=="exception")throw "disclosed paid-use fault";
 this.use(target,true);
 check(this.m.NEArtifactPaidUse && this.m.NEArtifactUseToken==outerToken,"outer paid scope survives nested free-use return");
 return this.attackEntity(scopeOwner,target);
};
scopeSkill.attackEntity <- function(who,target,allow=true){
 check(ownsField(this.m,"NEArtifactAttackDepth") && ownsField(this.m,"NEArtifactAttackTarget"),"attack depth and target are owned by exact derived skill");
 check(parentState.NEArtifactAttackDepth==0 && parentState.NEArtifactAttackTarget==null,"attack context leaves parent and sibling defaults unchanged");
 if(this.m.NEArtifactAttackDepth==1){
  check(this.m.NEArtifactAttackTarget==target,"first paid owned strike binds its actual target");
  this.attackEntity(who,nested,false);
  check(this.m.NEArtifactAttackDepth==1 && this.m.NEArtifactAttackTarget==target,"nested strike restores the outer target and depth");
 }else check(this.m.NEArtifactAttackDepth==2 && this.m.NEArtifactAttackTarget==null,"nested repeated strike has no refund target");
 return true;
};
scopeSkill.onScheduledTargetHit <- function(info){
 check(ownsField(this.m,"NEArtifactResolvingShot") && this.m.NEArtifactResolvingShot==info.Properties.NEArtifactShotCounter,"scheduled resolution is owned by this derived skill");
 check(parentState.NEArtifactResolvingShot==-1 && scopeSibling.m.NEArtifactResolvingShot==-1,"scheduled shot cannot leak into sibling or parent");
 if(scopeMode=="scheduled-exception")throw "disclosed scheduled-hit fault";
};
scopeSkill.getFatigueCost <- function(){return 12;};scopeSkill=hook("scripts/skills/skill",scopeSkill);
scopeSibling=skill(scopeBlade);inheritTransient(scopeSkill,transientKeys,parentState);inheritTransient(scopeSibling,transientKeys,parentState);
scopeSkill.use(enemy);
check(!scopeSkill.m.NEArtifactPaidUse && scopeSkill.m.NEArtifactUseToken==null && scopeSkill.m.NEArtifactAttackDepth==0 && scopeSkill.m.NEArtifactAttackTarget==null,"derived paid/attack scope unwinds without default-table writes");
scopeMode="exception";interrupted=false;try{scopeSkill.use(enemy);}catch(error){interrupted=true;}
check(interrupted && !scopeSkill.m.NEArtifactPaidUse && scopeSkill.m.NEArtifactUseToken==null && parentState.NEArtifactUseToken==null,"derived paid-use exception restores its own scope only");
scopeMode="normal";scopeSkill.onScheduledTargetHit({Properties={NEArtifactShotCounter=41}});
check(scopeSkill.m.NEArtifactResolvingShot==-1 && ownsField(scopeSkill.m,"NEArtifactResolvingShot"),"successful scheduled-hit callback restores its owned prior value");
scopeMode="scheduled-exception";interrupted=false;try{scopeSkill.onScheduledTargetHit({Properties={NEArtifactShotCounter=42}});}catch(error){interrupted=true;}
check(interrupted && scopeSkill.m.NEArtifactResolvingShot==-1 && parentState.NEArtifactResolvingShot==-1,"scheduled-hit exception restores owned state and preserves inherited defaults");
local actorParent={NEArtifactIncoming=null,NEArtifactCompletedRound=-1,NEArtifactActivationEligible=false};
local derivedActor=actor(72,2),siblingActor=actor(73,2),incomingDepth=0,damageFault=false;
derivedActor.onDamageReceived=function(attacker,skill,info){
 local context=this.m.NEArtifactIncoming;check(ownsField(this.m,"NEArtifactIncoming") && context!=null && context.Skill==skill,"incoming attack context is owned by actual derived actor");
 check(actorParent.NEArtifactIncoming==null && siblingActor.m.NEArtifactIncoming==null,"incoming context cannot leak to another actor");
 incomingDepth++;if(incomingDepth==1){this.onDamageReceived(attacker,skill,info);check(this.m.NEArtifactIncoming==context,"nested damage restores outer owned context");}
 incomingDepth--;if(damageFault)throw "disclosed incoming fault";return 0;
};
derivedActor=hook("scripts/entity/tactical/actor",derivedActor);
inheritTransient(derivedActor,["NEArtifactIncoming","NEArtifactCompletedRound","NEArtifactActivationEligible"],actorParent);
inheritTransient(siblingActor,["NEArtifactIncoming","NEArtifactCompletedRound","NEArtifactActivationEligible"],actorParent);
derivedActor.onDamageReceived(enemy,scopeSkill,{});check(derivedActor.m.NEArtifactIncoming==null,"nested damage restores own empty incoming context");
damageFault=true;interrupted=false;try{derivedActor.onDamageReceived(enemy,scopeSkill,{});}catch(error){interrupted=true;}
check(interrupted && derivedActor.m.NEArtifactIncoming==null && actorParent.NEArtifactIncoming==null,"incoming exception restores only its derived actor context");
derivedActor.onRoundStart();derivedActor.onTurnStart();
check(ownsField(derivedActor.m,"NEArtifactCompletedRound") && ownsField(derivedActor.m,"NEArtifactActivationEligible") && derivedActor.m.NEArtifactActivationEligible,"genuine turn activation owns completion and eligibility state");
check(!siblingActor.m.NEArtifactActivationEligible && siblingActor.m.NEArtifactCompletedRound==-1,"turn admission never changes sibling actor state");
derivedActor.onTurnEnd();check(derivedActor.m.NEArtifactCompletedRound==1 && !derivedActor.m.NEArtifactActivationEligible && actorParent.NEArtifactCompletedRound==-1,"native turn completion remains owned and round-scoped");
check(A.completed(derivedActor) && !A.completed(siblingActor),"actual production Late Bell membership admits only the completed target");
local timingOwner=actor(74),timingMace=item("late_bell",timingOwner),timingAttack=skill(timingMace),timingProperties=properties();
effect(timingMace).onAnySkillUsed(timingAttack,derivedActor,timingProperties);
check(timingProperties.MeleeSkill==70 && near(timingProperties.DamageTotalMult,1.15),"Late Bell receives the current genuine owned completion bonus");
::Tactical.TurnSequenceBar.Round=2;check(!A.completed(derivedActor),"previous-round completion grants no Late Bell opening");
::Tactical.TurnSequenceBar.Round=1;derivedActor.onRoundStart();check(!A.completed(derivedActor),"native round-start reset removes the owned Late Bell opening");

user=actor();blade=item("last_man_falchion",user);e=effect(blade);attack=skill(blade);p=properties();e.onUpdate(p);check(p.MeleeDefense==18,"isolated defense");p=properties();e.onAnySkillUsed(attack,enemy,p);check(p.MeleeSkill==68,"isolated owned-attack skill");
user.Allies=1;p=properties();p.MeleeDefense=18;e.onBeingAttacked(enemy,null,p);check(p.MeleeDefense==10,"ally moves adjacent: immediate cached-defense correction");
p=properties();e.onAnySkillUsed(attack,enemy,p);check(p.MeleeSkill==60,"adjacent allied actor prevents attack bonus");p=properties();e.onUpdate(p);user.Allies=0;e.onBeingAttacked(enemy,null,p);check(p.MeleeDefense==18,"ally moves away: immediate defense");
local foreign=skill(item("nine_notches",actor(7)));p=properties();e.onAnySkillUsed(foreign,enemy,p);check(p.MeleeSkill==60,"falchion does not improve another weapon");

user=actor();mail=item("pilgrims_coat",user,1);e=effect(mail);
foreach(pair in [[0,50,10],[1,55,13],[2,60,16],[3,65,19],[7,65,19]]){user.Injuries=pair[0];p=properties();e.onUpdate(p);check(p.Bravery==pair[1] && p.MeleeDefense==pair[2],"actual permanent injuries only, cap three");}
user.Injuries=0;p=properties();e.onUpdate(p);check(p.Bravery==50,"healed injuries lose coat support");

user=actor();blade=item("bridgekeeper_spear",user);e=effect(blade);user.Enemies=4;e.onTurnStart();check(blade.m.NEArtifactBridge==3,"bridgekeeper caps snapshot at three");user.Enemies=0;p=properties();e.onUpdate(p);check(p.MeleeDefense==19,"spear snapshot remains after enemy moves");
attack=skill(blade,true,"actives.thrust");p=properties();e.onAnySkillUsed(attack,enemy,p);check(p.MeleeSkill==75,"spear snapshot attack bonus");
e.onTurnStart();check(blade.m.NEArtifactBridge==0,"next true turn replaces snapshot");user.Enemies=3;e.onTurnStart();A.unequip(blade);check(blade.m.NEArtifactBridge==0,"unequip clears spear stance");

user=actor();blade=item("ashglass_crossbow",user);attack=skill(blade,true,"actives.shoot_bolt");e=effect(blade);
for(local i=1;i<=5;i++){::Const.SkillCounter++;A.use(blade,attack);e.onTargetMissed(attack,enemy);check(blade.m.NEArtifactCorrection==::Math.min(i,3),"paid miss earns bounded correction");e.onTargetMissed(attack,enemy);check(blade.m.NEArtifactCorrection==::Math.min(i,3),"duplicate/diverted miss callback earns no extra");}
p=properties();e.onAnySkillUsed(attack,enemy,p);check(p.RangedSkill==74 && near(p.DamageDirectAdd,0.15),"three correction steps");
attack.m.NEArtifactResolvingShot=blade.m.NEArtifactShot.Counter;e.onTargetHit(attack,enemy,0,10,10);check(blade.m.NEArtifactCorrection==0,"admitted landed projectile consumes stacks");
::Const.SkillCounter++;A.use(blade,attack);e.onTargetMissed(attack,enemy);p=properties();e.onAnySkillUsed(attack,enemy,p);check(p.RangedSkill==50,"diversion cannot use correction earned by this same bolt");
attack.m.NEArtifactResolvingShot=blade.m.NEArtifactShot.Counter;e.onTargetHit(attack,actor(3,1),0,10,10);check(blade.m.NEArtifactCorrection==0,"diverted friendly hit also consumes correction");
attack.m.NEArtifactPaidUse=false;A.use(blade,attack);e.onTargetMissed(attack,enemy);check(blade.m.NEArtifactCorrection==0,"free shots cannot farm correction");
// Native attackEntity may replace the original enemy with an allied blocker
// before the miss callback. Authority remains with this exact original aim.
local shotEffect=e,shotItem=blade,callbackTarget=actor(91,1),aim=enemy;
attack=skill(blade,true,"actives.shoot_bolt");
attack.use <- function(tile,free=false){::Const.SkillCounter++;::NarrativeExpansion.Artifacts.use(shotItem,this);shotEffect.onTargetMissed(this,callbackTarget);return false;};
attack.attackEntity <- function(u,t,a=true){};attack.getFatigueCost <- function(){return 15;};attack.onScheduledTargetHit <- function(info){};
attack=hook("scripts/skills/skill",attack);
local aimTile={IsOccupiedByActor=true,getEntity=function(){return aim;}};
attack.use(aimTile);check(blade.m.NEArtifactCorrection==1,"original hostile paid aim earns correction when an early allied obstruction misses");
e.onTargetMissed(attack,enemy);check(blade.m.NEArtifactCorrection==1,"expired original aim cannot earn a later callback correction");
blade.m.NEArtifactCorrection=0;aim=callbackTarget;callbackTarget=enemy;attack.use(aimTile);
check(blade.m.NEArtifactCorrection==0,"intentional allied aim redirected to enemy cannot earn correction");
aim=enemy;attack.use(aimTile,true);check(blade.m.NEArtifactCorrection==0,"free hostile aim redirected to enemy cannot earn correction");
callbackTarget=enemy;attack.use(aimTile);check(blade.m.NEArtifactCorrection==1,"ordinary paid hostile miss retains correction");
blade.m.NEArtifactCorrection=3;A.unequip(blade);check(blade.m.NEArtifactCorrection==0 && blade.m.NEArtifactShot==null,"swapping crossbow drops stacks and pending projectile ownership");

user=actor();blade=item("hollow_kings_buckler",user,2);blade.Condition=0;A.shieldBroken(blade,user,28,true);check(user.Skills.hasSkill("effects.ne_artifact_hollow_king"),"actual break awards wearer despite unequip");
e=user.Skills.Effects["effects.ne_artifact_hollow_king"];p=properties();e.onUpdate(p);check(p.MeleeSkill==75 && p.Bravery==65 && near(p.DamageTotalMult,1.1),"hollow king full buff");local amount=user.Skills.m.Skills.len();A.shieldBroken(blade,user,28,true);check(user.Skills.m.Skills.len()==amount,"break cannot stack");
user=actor();blade=item("hollow_kings_buckler",user,2);A.unequip(blade);A.shieldBroken(blade,user,0);check(!user.Skills.hasSkill("effects.ne_artifact_hollow_king"),"drop/replace is not break");
blade.Condition=0;A.shieldBroken(blade,user,28,false);check(!user.Skills.hasSkill("effects.ne_artifact_hollow_king"),"damage to a bagged shield is not an equipped break");

user=hook("scripts/entity/tactical/actor",actor());user.onTurnStart();check(user.m.NEArtifactCompletedRound==-1,"activation clears late-bell opening");user.onTurnEnd();check(A.completed(user),"real ending proves completed activation");
user.onTurnStart();check(!A.completed(user),"extra activation clears prior completion");
user.P.IsStunned=true;user.onTurnEnd();check(!A.completed(user),"stunned end grants no late-bell opening");
user.P.IsStunned=false;user.onTurnStart();user.Morale=0;user.onTurnEnd();check(!A.completed(user),"fleeing end excluded");user.Morale=3;
::Tactical.TurnSequenceBar.Round++;check(!A.completed(enemy),"previous round does not qualify");
local target=hook("scripts/entity/tactical/actor",actor(8,2));target.onTurnStart();target.onTurnEnd();user=actor();blade=item("late_bell",user);attack=skill(blade);e=effect(blade);p=properties();e.onAnySkillUsed(attack,target,p);check(p.MeleeSkill==70 && near(p.DamageTotalMult,1.15),"bell admits exactly completed target");target.onTurnStart();p=properties();e.onAnySkillUsed(attack,target,p);check(p.MeleeSkill==60,"bell ignores fresh activation even same round");

user=hook("scripts/entity/tactical/actor",actor());blade=item("watchmans_token",user,3);e=effect(blade);user.onTurnStart();user.m.ActionPoints=4;user.onTurnEnd();check(e.m.Watchful,"four real AP grants watchful before native zero");p=properties();e.onUpdate(p);check(p.MeleeDefense==20 && p.RangedDefense==15,"watchful guards both defenses");
user.onTurnStart();check(!e.m.Watchful,"next genuine turn expires watchful");user.m.ActionPoints=3;user.onTurnEnd();check(!e.m.Watchful,"three AP insufficient");
user.onTurnStart();user.m.ActionPoints=9;check(!e.m.Watchful,"waiting/resume does not call genuine end");user.onTurnEnd();check(e.m.Watchful,"eventual completion after wait may qualify");user.onTurnEnd();check(!e.m.Watchful,"duplicate end cannot reuse AP");

// Saint's Rib: direct-rule guard plus actual private native calculation below.
user=hook("scripts/entity/tactical/actor",actor());blade=item("saints_rib",user,3);attack=skill(null);enemy=actor(2,2);user.m.Hitpoints=10;user.m.NEArtifactIncoming={Skill=attack,Saint=false};
check(!A.trySaint(user,enemy,9),"nonlethal hit cannot consume rib");check(A.trySaint(user,enemy,120),"true overkill reserves exact damage+one");check(user.m.Hitpoints==121 && blade.m.NEArtifactSaintUsed,"reservation and item-owned charge");user.m.Hitpoints-=120;check(user.m.Hitpoints==1,"native subtraction leaves exactly one");
check(!A.trySaint(user,enemy,120),"second hit kills: no same-frame artifact immunity");A.unequip(blade);check(blade.m.NEArtifactSaintUsed,"unequip cannot recharge rib");
e=user.Skills.Effects["effects.ne_artifact_last_breath"];user.m.ActionPoints=9;e.onTurnStart();check(user.m.ActionPoints==13,"one exceptional activation grants four AP");p=properties();e.onUpdate(p);check(p.ActionPoints==13 && p.Bravery==70 && near(p.DamageTotalMult,1.15),"last breath active stats");e.onTurnStart();check(user.m.ActionPoints==13,"repeated start cannot mint another grant");user.m.Fatigue=20;e.onTurnEnd();check(user.m.Fatigue==50 && e.m.IsGarbage,"full turn pays fatigue debt");
user=hook("scripts/entity/tactical/actor",actor());blade=item("saints_rib",user,3);user.m.Hitpoints=10;user.m.NEArtifactIncoming={Skill=attack,Saint=false};A.trySaint(user,enemy,120);user.m.Hitpoints-=120;
local debtor=user,recipient=actor(7);debtor.Items.Slots[3]=null;blade.Owner=recipient;recipient.Items.Slots[3] <- blade;A.equip(blade);
e=debtor.Skills.Effects["effects.ne_artifact_last_breath"];e.onTurnStart();debtor.m.Fatigue=0;e.onTurnEnd();
check(debtor.m.Fatigue==30 && !recipient.Skills.hasSkill("effects.ne_artifact_last_breath"),"transfer cannot move or evade original wearer's debt");
check(blade.m.NEArtifactSaintUsed,"transferred relic retains spent battle charge");
user=hook("scripts/entity/tactical/actor",actor());blade=item("saints_rib",user,3);user.m.Hitpoints=10;user.m.NEArtifactIncoming=null;check(!A.trySaint(user,enemy,120),"direct kill/DoT outside native attack context excluded");user.m.NEArtifactIncoming={Skill=attack,Saint=false};check(!A.trySaint(user,user,120),"self damage excluded");
user.Skills.Rescues["perk.nine_lives"] <- {isSpent=function(){return false;},getLastFrameUsed=function(){return 0;}};check(!A.trySaint(user,enemy,120),"available Nine Lives retains priority");
user.Skills.Rescues["perk.nine_lives"]={isSpent=function(){return true;},getLastFrameUsed=function(){return 77;}};check(!A.trySaint(user,enemy,120),"same-frame Nine Lives protection retains priority");
user.Skills.Rescues.clear();user.Skills.Rescues["effects.lorekeeper_potion"] <- {isSpent=function(){return false;},getLastFrameUsed=function(){return 0;}};check(!A.trySaint(user,enemy,120),"Lorekeeper retains priority");

if(native!="") {
    dofile(native);
    ::Const.Tactical <- {MovementType={Default=0}};
    foreach(msu in (("MSUDamage" in ::getroottable()) ? [false,true] : [false]))foreach(mode in ["rib","nine","lore","same-frame","spent"]) {
        user=actor();user.onDamageReceived=::NativeDamage;user.onTurnStart=::NativeActivationPrefix;
        user.Skills.onDamageReceived=msu ? ::MSUDamage : ::NativeContainerDamage;user.Skills.update=::NativeContainerUpdate;
        if(msu){user.Skills.callSkillsFunction <- ::MSUCallSkills;user.Skills.update=::MSUUpdateFactory(::NativeContainerUpdate.bindenv(user.Skills));}
        user=hook("scripts/entity/tactical/actor",user);user.Skills=hook("scripts/skills/skill_container",user.Skills);
        blade=item("saints_rib",user,3);user.m.Hitpoints=10;
        if(mode!="rib") {
            local rescue={Spent=mode=="same-frame" || mode=="spent",Frame=mode=="same-frame" ? 77 : 0,
                isSpent=function(){return this.Spent;},getLastFrameUsed=function(){return this.Frame;},setSpent=function(value){this.Spent=value;this.Frame=77;}};
            user.Skills.Rescues[mode=="lore" ? "effects.lorekeeper_potion" : "perk.nine_lives"] <- rescue;
        }
        local hit={DamageInflictedHitpoints=0,DamageInflictedArmor=0,DamageRegular=120,DamageArmor=0,DamageDirect=1.0,BodyPart=1,BodyDamageMult=1.0,DamageFatigue=0,DamageMinimum=0,IsPlayingArmorSound=false};
        user.onDamageReceived(enemy,attack,hit);
        if(mode=="rib" || mode=="spent")check(user.m.Hitpoints==1 && blade.m.NEArtifactSaintUsed,"native overkill and property clamp still leave one after rib reserve");
        else check(user.m.Hitpoints>1 && !blade.m.NEArtifactSaintUsed,"native existing rescue wins without consuming rib");
        check(user.m.NEArtifactIncoming==null,"damage context unwinds after native dispatch");
        if(mode=="rib"){
            // Genuine rescue above, then exact native activation prefix,
            // native/MSU turn dispatch and native property/AP clamping.
            user.logDebug <- function(text){};user.getName <- function(){return "rescued brother";};user.getAlliedFactions <- function(){return [1];};
            user.getTile=function(){return {getZoneOfControlCountOtherThan=function(factions){return 0;}};};
            foreach(k,v in {PreviewFatigue=0,PreviewSkillID="",OverwhelmCount=[],MaxEnemiesThisTurn=1,CurrentMovementType=0})user.m[k] <- v;
            foreach(k,v in {HitpointsRecoveryRate=0,HitpointsRecoveryRateMult=1.0,FatigueRecoveryRate=15,FatigueRecoveryRateMult=1.0})user.P[k] <- v;
            user.m.CurrentProperties=user.P;user.m.ActionPoints=9;user.Skills.onTurnStart=msu ? ::MSUTurnStart : ::NativeContainerTurnStart;
            if(msu)user.Skills.callSkillsFunctionWhenAlive <- ::MSUCallSkillsWhenAlive;
            user.onTurnStart();check(user.getActionPoints()==13 && user.getActionPointsMax()==13,"native rescued activation grants four AP, not eight");
            check(user.P.Bravery==70 && near(user.P.DamageTotalMult,1.15),"native turn property refresh retains Last Breath Resolve and damage");
            user.Skills.update();check(user.getActionPoints()==13 && user.getActionPointsMax()==13,"native repeat property update cannot mint AP");
            user.onTurnStart();check(user.getActionPoints()==13,"duplicate native activation cannot repeat Last Breath grant");
        }
    }
    foreach(stage in ["before","after"]) {
        user=actor();user.onDamageReceived=stage=="before" ? ::NativeDamage : ::NativeDamageAfterFault;
        user.Skills.onDamageReceived=::NativeContainerDamage;user.Skills.update=::NativeContainerUpdate;
        user=hook("scripts/entity/tactical/actor",user);user.Skills=hook("scripts/skills/skill_container",user.Skills);
        blade=item("saints_rib",user,3);user.m.Hitpoints=10;
        local prior={Skill=null,Saint=false};user.m.NEArtifactIncoming=prior;
        local hit={DamageInflictedHitpoints=0,DamageInflictedArmor=0,DamageRegular=120,DamageArmor=0,DamageDirect=1.0,BodyPart=1,BodyDamageMult=1.0,DamageFatigue=0,DamageMinimum=0,IsPlayingArmorSound=false};
        if(stage=="before") {
            user.P.Armor=[0,10];hit.DamageArmor=10;hit.DamageDirect=0.5;hit.IsPlayingArmorSound=true;
            user.isHiddenToPlayer=function(){return false;};
            user.Items.getAppearance <- function(){throw "before-subtraction injected";};
        }
        local failed=false;try{user.onDamageReceived(enemy,attack,hit);}catch(error){failed=true;}
        check(failed,"faithful native damage interruption is retained");
        check(user.m.Hitpoints==(stage=="before" ? 10 : 1),"unconsumed HP reserve rolls back; actual damage never rolls back");
        check(blade.m.NEArtifactSaintUsed,"ambiguous failure never rearms relic charge");
        check(user.m.NEArtifactIncoming==prior,"failed nested damage restores prior context");
    }
    if("NativeCredit" in ::getroottable())foreach(xp in [0,100]) {
        user=actor();user.onActorKilled=::NativeActorKilled;user=hook("scripts/entity/tactical/actor",user);
        blade=item("nine_notches",user);attack=skill(blade);local creditOwner=user,creditBlade=blade;
        user.Skills.onTargetKilled <- ::NativeContainerKilled;
        local collector={m={},isGarbage=function(){return false;},onTargetKilled=::NativeCredit,getContainer=function(){return creditOwner.Skills;}};
        user.Skills.m.Skills.push(collector);
        attack.use <- function(target,free=false){::NarrativeExpansion.Artifacts.use(creditBlade,this);return this.attackEntity(creditOwner,target);};
        attack.attackEntity <- function(who,target,allow=true){target.Dying=true;who.onActorKilled(target,null,this);return true;};
        attack.getFatigueCost <- function(){return 10;};attack.onScheduledTargetHit <- function(info){};
        attack=hook("scripts/skills/skill",attack);enemy.XP=xp;user.m.Fatigue=50;attack.use(enemy);
        check(user.getCombatStats().Kills==(xp>0 ? 1 : 0),"actual native actor/container/stats collector establishes kill credit");
        check(user.m.Fatigue==(xp>0 ? 47 : 50),"refund follows actual positive native credit after dispatch");
    }
    if("WeakTableRef" in ::getroottable()) {
        foreach(key,row in A.Items) {
            user=actor();blade=item(key,user);local weakItem=::WeakTableRef(blade),weakActor=::WeakTableRef(user),wrapper=::WeakTableRef(blade);
            blade.getContainer=function(){return {getActor=function(){return weakActor;}};};
            e=effect(blade);e.Item=weakItem;attack=skill(wrapper);
            check(A.owner(weakItem)==user,"native weak owner resolves to exact actor");
            check(A.equipped(weakItem) && e.current()==blade,"native weak effect and actual native slot identify same artifact");
            check(A.ownsAttack(blade,attack) && A.ownsAttack(weakItem,attack),"separate native weak wrappers identify same owned attack item");
        }
        local consumable={m={}},ordinaryRef=::WeakTableRef(consumable),completed=false;
        local consumableSkill={m={},getItem=function(){return ordinaryRef;},
            use=function(tile,free=false){completed=true;consumable=null;collectgarbage();return true;},getFatigueCost=function(){return 11;},
            onScheduledTargetHit=function(info){},attackEntity=function(user,target,allow=true){return true;}};
        consumableSkill=hook("scripts/skills/skill",consumableSkill);
        local consumed=consumableSkill.use(null);collectgarbage();
        check(consumed && completed && ordinaryRef.isNull(),"ordinary consumable may disappear without artifact cleanup failure or prolonged lifetime");
        check(!consumableSkill.m.NEArtifactPaidUse && consumableSkill.m.NEArtifactUseToken==null,"ordinary consumable does not enter artifact paid context");
        check(consumableSkill.getFatigueCost()==11 && consumableSkill.attackEntity(null,null),"dead ordinary weak item remains outside unrelated artifact helpers");
        local brokenOwner=actor(),breaking=item("nine_notches",brokenOwner),brokenRef=::WeakTableRef(breaking);
        brokenOwner.Skills.Effects.clear();brokenOwner.Skills.m.Skills.clear();
        local brokenSkill={m={},getItem=function(){return brokenRef;},
            use=function(tile,free=false){::NarrativeExpansion.Artifacts.use(breaking,this);brokenOwner.Items.Slots[0]=null;breaking=null;collectgarbage();return true;},
            getFatigueCost=function(){return 10;},onScheduledTargetHit=function(info){},attackEntity=function(user,target,allow=true){return true;},isAttack=function(){return true;}};
        brokenSkill=hook("scripts/skills/skill",brokenSkill);
        // The wrapper intentionally pins during use; collect only after it unwinds.
        local brokenUsed=brokenSkill.use(null);collectgarbage();
        check(brokenUsed && brokenRef.isNull(),"artifact weapon cleanup pins only through use then allows destroyed item collection");
        check(!brokenSkill.m.NEArtifactPaidUse && brokenSkill.m.NEArtifactUseToken==null,"artifact weapon break restores paid context");
    }
}
print("PASS "+checks+" artifact rules, ownership, costs and native-seam checks\n");
