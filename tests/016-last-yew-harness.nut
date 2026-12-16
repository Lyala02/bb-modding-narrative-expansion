// Actual installed native shot update/use methods are loaded from private test
// extracts. Inheritance, actor and arrow inventory are explicit engine facades.
local root=vargv[0];dofile(vargv[1]);::YewChecks <- 0;
function expect(v,label){if(!v)throw "LAST YEW FAIL "+label;::YewChecks++;}
::Const <- {Combat={WeaponSpecFatigueMult=0.75}};
::inherit <- function(path,definition){return definition;};
dofile(root+"/mod/scripts/skills/actives/ne_last_yew_aimed_shot.nut");
dofile(root+"/mod/scripts/items/weapons/ne_last_yew.nut");
local bow=clone ::ne_last_yew;bow.m={};bow.NativeEquip <- 0;bow.Added <- [];bow.Arrows <- 10;
foreach(key in ["ID","Name","Description","Categories","IconLarge","Icon","SlotType","BlockedSlotType","ItemType","EquipSound","AddGenericSkill","ShowQuiver","ShowArmamentIcon","ArmamentIcon","Value","RangeMin","RangeMax","RangeIdeal","StaminaModifier","Condition","ConditionMax","RegularDamage","RegularDamageMax","ArmorDamageMult","DirectDamageMult"])bow.m[key] <- null;
bow.Const <- ::Const;bow.weapon <- {onEquip=function(){::YewNativeEquip++;}};::YewNativeEquip <- 0;
bow.war_bow <- {create=::YewNativeWarBowCreate};
bow.getID <- function(){return this.m.ID;};bow.getRangeMax <- function(){return this.m.RangeMax;};bow.getAdditionalAccuracy <- function(){return 0;};
bow.new <- function(path){return path;};bow.addSkill <- function(skill){this.Added.push(skill);};
::NarrativeExpansion <- {Artifacts={configure=function(item,key){item.m.Name="The Last Yew";item.m.NEArtifactKey <- key;},equip=function(item){::YewArtifactEquips++;}}};::YewArtifactEquips <- 0;
// Exact native create refers to sound/type/slot constants only for assignment.
::Const.ItemSlot <- {Mainhand=1,Offhand=2};::Const.Items <- {ItemType={Weapon=1,RangedWeapon=2,Defensive=4}};::Const.Sound <- {ArmorLeatherImpact=[]};
bow.weapon.create <- function(){};bow.war_bow.create=::YewNativeWarBowCreate.bindenv(bow);bow.create();
expect(bow.m.RegularDamage==65 && bow.m.RegularDamageMax==91,"strong named-equivalent damage endpoints");
expect(bow.m.RangeMax==8 && bow.m.RangeIdeal==8,"one weapon range tile over native War Bow");
expect(bow.m.StaminaModifier==-6 && bow.m.ArmorDamageMult==0.6 && bow.m.DirectDamageMult==0.35,"native equipment Fatigue, armor damage and penetration preserved");
expect(bow.m.Condition==100.0 && bow.m.ConditionMax==100.0,"native War Bow durability remains ordinary");
bow.onEquip();expect(::YewNativeEquip==1 && ::YewArtifactEquips==1,"one native weapon equip and artifact attachment");
expect(bow.Added.len()==2 && bow.Added[0]=="scripts/skills/actives/quick_shot" && bow.Added[1]=="scripts/skills/actives/ne_last_yew_aimed_shot","only this bow gets the owned derived Aimed Shot");
// A mirror keeps physical named-quality damage, but must delegate equipment to
// the actual native War Bow class and its two ordinary native actives.
dofile(root+"/mod/narrative_expansion_stage1/integration/reflections.nut");
::IO <- {scriptFilenameByHash=function(value){return value;}};
function yewFlags(){return {Values={},has=function(k){return k in this.Values;},get=function(k){return k in this.Values ? this.Values[k]:false;},set=function(k,v){this.Values[k] <- v;}};}
bow.ClassNameHash <- "scripts/items/weapons/ne_last_yew";bow.Flags <- yewFlags();
bow.getFlags <- function(){return this.Flags;};bow.getName <- function(){return this.m.Name;};
bow.Flags.set("NE012.Artifact.Item","last_yew");bow.m.IsDroppedAsLoot <- true;
::new <- function(script){
    if(script!="scripts/items/weapons/war_bow")throw "Expected native mundane bow projection";
    local out={ClassNameHash=script,m=clone bow.m,Flags=yewFlags(),Added=[]};delete out.m.NEArtifactKey;
    out.Const <- ::Const;out.weapon <- {create=function(){},onEquip=function(){::YewNativeEquip++;}};
    out.getFlags <- function(){return this.Flags;};out.new <- function(path){return path;};out.addSkill <- function(skill){this.Added.push(skill);};
    out.onEquip <- ::YewNativeWarBowEquip;::YewNativeWarBowCreate.call(out);return out;
};
local projection=::NarrativeExpansion.Reflections.item(bow);projection.onEquip();
expect(projection.ClassNameHash=="scripts/items/weapons/war_bow" && projection.m.RangeMax==7 && projection.m.RangeIdeal==7,"mirror restores exact native weapon range");
expect(projection.Added.len()==2 && projection.Added[0]=="scripts/skills/actives/quick_shot" && projection.Added[1]=="scripts/skills/actives/aimed_shot","actual native mirror equip creates ordinary Quick and Aimed Shot");
expect(projection.m.RegularDamage==65 && projection.m.RegularDamageMax==91 && projection.m.ConditionMax==100.0,"mirror retains actual mundane damage and condition");
expect(!projection.m.IsDroppedAsLoot && projection.Flags.has("NE080.Reflection") && !projection.Flags.has("NE012.Artifact.Item") && !("NEArtifactKey" in projection.m) && ::YewArtifactEquips==1,"mirror has no relic callback, entitlement or loot duplication");
function shot(native,aimed=false){local s=aimed ? clone ::ne_last_yew_aimed_shot:{};s.m <- {Item=bow,MaxRange=0,AdditionalAccuracy=0,FatigueCostMult=1.0};s.Const <- ::Const;
    s.getItem <- function(){return this.m.Item;};
    if(aimed)s.aimed_shot <- {onAfterUpdate=native.bindenv(s)};else s.onAfterUpdate <- native;
    return s;
}
local quick=shot(::YewNativeQuickUpdate),aimed=shot(::YewNativeAimedUpdate,true);
foreach(mastered in [false,true,false,true]){
    local p={IsSpecializedInBows=mastered};
    for(local i=0;i<5;i++){
        quick.onAfterUpdate(p);aimed.onAfterUpdate(p);
        expect(quick.m.MaxRange==(mastered ? 8:7),"native Quick Shot range with current mastery");
        expect(aimed.m.MaxRange==(mastered ? 10:9),"native Aimed Shot plus one owned tile, without accumulated updates");
        expect(quick.m.FatigueCostMult==(mastered ? 0.75:1.0) && aimed.m.FatigueCostMult==quick.m.FatigueCostMult,"native mastery fatigue preserved after range extension");
        expect(quick.m.AdditionalAccuracy==0 && aimed.m.AdditionalAccuracy==0,"no hidden accuracy improvement");
    }
}
local ordinary={getID=function(){return "weapon.war_bow";},getRangeMax=function(){return 7;},getAdditionalAccuracy=function(){return 0;}};
aimed.m.Item=ordinary;aimed.onAfterUpdate({IsSpecializedInBows=false});expect(aimed.m.MaxRange==7,"defensive ownership guard never gives another item the extra tile");
aimed.m.Item=bow;
// The derived skill inherits native costs and the exact paid-shot use method.
// Execute native quick and aimed use with actual ammo consumption stand-in.
local paid={Ammo=3,Attacks=0,Busy=false,Const=::Const,m={Delay=1000},
    consumeAmmo=function(){this.Ammo--;},attackEntity=function(user,target){this.Attacks++;return true;},
    getContainer=function(){return this;},setBusy=function(v){this.Busy=v;}};
local hidden={isHiddenToPlayer=function(){return true;},isPlayerControlled=function(){return true;}},tile={IsVisibleForPlayer=false,getEntity=function(){return {};}};
expect(::YewNativeQuickUse.call(paid,hidden,tile) && paid.Ammo==2 && paid.Attacks==1,"native Quick Shot consumes exactly one real arrow");
expect(::YewNativeAimedUse.call(paid,hidden,tile) && paid.Ammo==1 && paid.Attacks==2,"native Aimed Shot consumes exactly one real arrow");
expect(::YewNativeQuickCosts.AP==4 && ::YewNativeQuickCosts.Fatigue==15 && ::YewNativeAimedCosts.AP==7 && ::YewNativeAimedCosts.Fatigue==20,"native action and fatigue costs unchanged");
print("LAST YEW MECHANICS PASS "+::YewChecks+" checks; exact installed native shot bodies with explicit engine facades\n");
