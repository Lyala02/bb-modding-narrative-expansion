// Exact installed native constructors, item-property/tooltip methods, named
// randomizer, generic-item skill and skill-container update are private inputs.
// Actor/inventory/tag/graphics services below are explicit engine facades.
local root=vargv[0];dofile(vargv[1]);::BalanceChecks <- 0;
function expect(value,label){if(!value)throw "LEGENDARY BALANCE FAIL "+label;::BalanceChecks++;}
function close(a,b){return ::Math.abs(a-b)<0.000001;}
::BalanceRolls <- [];
::Math <- {floor=function(v){return ::floor(v).tointeger();},round=function(v){return ::floor(v+0.5).tointeger();},
    min=function(a,b){return a<b ? a:b;},max=function(a,b){return a>b ? a:b;},minf=function(a,b){return a<b ? a:b;},abs=function(v){return v<0 ? -v:v;},
    rand=function(low,high){if(::BalanceRolls.len()==0)return low;local row=::BalanceRolls.remove(0);expect(row[0]==low && row[1]==high,"native named randomizer draw bounds");return row[2];}};
::inherit <- function(path,definition){return definition;};
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",Packs={Enabled=true,enabled=function(pack){return this.Enabled;}},
    EchoMarkers={remember=function(actor){},forget=function(actor){}},
    SettingsMod={ModSettings={addPage=function(id,name=null){throw "player tuning page must stay absent";}}},
    MH={hook=function(path,callback){local q={m={},update=null,isBusy=null,use=null,payForAction=null,buildPropertiesForUse=null,hasZoneOfControl=null,onTurnStart=null,onMovementStep=null,onUpdate=null,onTargetKilled=null,onAdded=null};callback(q);}},
    Artifacts={Calls=0,configure=function(item,key){this.Calls++;item.m.NEArtifactKey <- key;},Items={}}};
dofile(root+"/mod/narrative_expansion_stage1/core/echo_ledger.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/echoes.nut");
dofile(root+"/mod/scripts/items/weapons/ne_ashen_oath.nut");
dofile(root+"/mod/scripts/skills/traits/ne_bladebound_trait.nut");
foreach(path in ["weapons/ne_nine_notches","weapons/ne_last_man_falchion","weapons/ne_bridgekeeper_spear","weapons/ne_ashglass_crossbow","weapons/ne_late_bell","armor/ne_mournmail","armor/ne_pilgrims_coat","shields/ne_hollow_kings_buckler"]){
    try{dofile(root+"/mod/scripts/items/"+path+".nut");}catch(e){throw "Failed loading actual artifact "+path+": "+e;}
}
function flags(){return {Values={},has=function(key){return key in this.Values;},get=function(key){return key in this.Values ? this.Values[key]:null;},set=function(key,value){this.Values[key] <- value;},remove=function(key){if(key in this.Values)delete this.Values[key];}};}
function makeItem(prototype,parent,nativeCreate,nativeProperties){
    local item=clone prototype;item.m={};foreach(field in ::BalanceFields)item.m[field] <- null;
    foreach(field,value in ::BalanceNativeWeaponDefaults)item.m[field] <- value;
    foreach(field,value in {Container=null,Upgrade=null,StunChance=0,MagicNumber=0,Flags=null,Condition=0,ConditionMax=0,CurrentSlot=::Const.ItemSlot.Mainhand})item.m[field] <- value;
    item.Const <- ::Const;item.Math <- ::Math;
    item.new <- function(path){if(path=="scripts/tools/tag_collection")return flags();return null;};
    item.item <- {create=::BalanceNativeItemCreate.bindenv(item)};
    item.weapon <- {create=::BalanceNativeWeaponCreate.bindenv(item),onUpdateProperties=::BalanceNativeWeaponOnUpdateProperties.bindenv(item),getTooltip=::BalanceNativeWeaponGetTooltip.bindenv(item)};
    item.armor <- {create=::BalanceNativeArmorCreate.bindenv(item),onUpdateProperties=::BalanceNativeArmorOnUpdateProperties.bindenv(item)};
    item.shield <- {create=::BalanceNativeShieldCreate.bindenv(item),onUpdateProperties=::BalanceNativeShieldOnUpdateProperties.bindenv(item),getTooltip=::BalanceNativeShieldGetTooltip.bindenv(item)};
    item[parent] <- {create=nativeCreate.bindenv(item),onUpdateProperties=nativeProperties.bindenv(item),getTooltip=::BalanceNativeWeaponGetTooltip.bindenv(item),updateVariant=function(){}};
    item.getContainer <- function(){return this.m.Container;};item.getFlags <- function(){return this.m.Flags;};item.getID <- function(){return this.m.ID;};
    item.getName <- function(){return this.m.Name;};item.getDescription <- function(){return this.m.Description;};item.getIconLarge <- function(){return this.m.IconLarge;};item.getIcon <- function(){return this.m.Icon;};
    item.getCondition <- function(){return this.m.Condition;};item.getConditionMax <- function(){return this.m.ConditionMax;};item.getValueString <- function(){return "native value service";};
    item.getSlotType <- function(){return this.m.SlotType;};item.getCurrentSlotType <- function(){return this.m.CurrentSlot;};
    item.isItemType <- function(kind){return (this.m.ItemType & kind)!=0;};item.getStaminaModifier <- function(){return this.m.StaminaModifier;};
    item.updateVariant <- function(){}; // Native art/brush placement does not own balance fields.
    if(!("onUpdateProperties" in item))item.onUpdateProperties <- nativeProperties;
    item.create();return item;
}
function baseProperties(){return {DamageRegularMin=0,DamageRegularMax=0,DamageArmorMult=1.0,DamageDirectAdd=0.0,HitChance=[0,0],
    Stamina=100,Bravery=50,MeleeSkill=60,MeleeDefense=0,RangedDefense=0,Initiative=100,Armor=[0,0],ArmorMax=[0,0],ActionPoints=9,
    IsSpecializedInShields=false,IsProficientWithHeavyWeapons=false,
    getClone=function(){local p=clone this;p.HitChance=this.HitChance.slice(0);p.Armor=this.Armor.slice(0);p.ArmorMax=this.ArmorMax.slice(0);return p;}};}
function actor(){local a={Alive=true,Flags=flags(),Effect=null,Current=baseProperties(),Base=baseProperties(),AP=9,Fatigue=0,
    isAlive=function(){return this.Alive;},getFlags=function(){return this.Flags;},getItems=function(){return this.Items;},getSkills=function(){return this.Skills;},
    getCurrentProperties=function(){return this.Current;},getBaseProperties=function(){return this.Base;},setCurrentProperties=function(p){this.Current=p;},
    getHitpointsMax=function(){return 0;},getActionPoints=function(){return this.AP;},setActionPoints=function(v){this.AP=v;},getActionPointsMax=function(){return this.Current.ActionPoints;},
    getFatigue=function(){return this.Fatigue;},setFatigue=function(v){this.Fatigue=v;},getFatigueMax=function(){return this.Current.Stamina;},onSkillsUpdated=function(){},updateOverlay=function(){}};
    a.Items <- {m={Actor=a,Items=[]},Const=::Const,getActor=function(){return this.m.Actor;},getItemAtSlot=::BalanceNativeItemsGetItemAtSlot};
    for(local i=0;i<::Const.ItemSlot.COUNT;i++)a.Items.m.Items.push([null]);
    a.Skills <- {m={Actor=a,IsUpdating=false,Skills=[]},Math=::Math,getActor=function(){return this.m.Actor;},collectGarbage=function(force){},update=::BalanceNativeContainerUpdate,
        getSkillByID=function(id){return id=="effects.ne_echo" ? this.m.Actor.Effect:null;},hasSkill=function(id){return false;}};
    return a;
}
function equip(a,item,slot){foreach(row in a.Items.m.Items)row[0]=null;if(item!=null){item.m.Container=a.Items;item.m.CurrentSlot=slot;a.Items.m.Items[slot][0]=item;}}
function generic(item){return {m={Item=item},onUpdate=::BalanceNativeGenericOnUpdate,onAfterUpdate=function(p){},removeSelf=function(){throw "lost generic-item owner";}};}
function trait(a){local t=clone ::ne_bladebound_trait;t.m={Type=0,Order=0,ID="",Name="",Icon="",Description=""};t.Const <- ::Const;t.Math <- ::Math;
    t.character_trait <- {create=::BalanceNativeTraitCreate.bindenv(t)};t.Container <- a.Skills;
    t.getContainer <- function(){return this.Container;};t.getName <- function(){return this.m.Name;};t.getDescription <- function(){return this.m.Description;};t.onAfterUpdate <- function(p){};t.create();return t;}
function stat(a,item,t){a.Skills.m.Skills=[generic(item),t];a.Skills.update();return a.Current;}
function textRow(rows,icon){foreach(row in rows)if(row.type=="text" && "icon" in row && row.icon==icon)return row;return null;}
local N=::NarrativeExpansion;
local sword=makeItem(::ne_ashen_oath,"greatsword",::BalanceNativeGreatswordCreate,::BalanceNativeWeaponOnUpdateProperties),master=actor();
local instance=N.ID+":ashen_oath";
sword.getFlags().set("NE070.StoryInstance",instance);sword.bindMaster(7,"Alwin");
master.Flags.set("NE070.Bladebound",true);master.Flags.set("NE070.BladeboundUID",7);master.Flags.set("NE070.BladeboundInstance",instance);
equip(master,sword,::Const.ItemSlot.Mainhand);local bound=trait(master),p=stat(master,sword,bound);
expect(p.DamageRegularMin==110 && p.DamageRegularMax==130,"actual native base plus separate owner damage endpoints");
expect(close(sword.m.DirectDamageMult+p.DamageDirectAdd,0.41) && close(p.DamageArmorMult,1.0),"41 percent armor penetration and ordinary armor effectiveness");
expect(p.Stamina==88 && sword.m.Condition==101 && sword.m.ConditionMax==101,"-12 native equipment Fatigue and attainable101durability");
expect(p.Bravery==58 && p.MeleeSkill==62 && p.MeleeDefense==0 && p.RangedDefense==0,"sword plus trait total8Resolve/2MeleeSkill and no defence");
expect(sword.m.RegularDamage==85 && sword.m.RegularDamageMax==100 && close(sword.m.DirectDamageAdd,0.0),"awakening never mutates item damage bases");
for(local i=0;i<8;i++){p=stat(master,sword,bound);expect(p.DamageRegularMin==110 && p.DamageRegularMax==130 && p.Bravery==58 && p.MeleeSkill==62 && p.Stamina==88,"native cloned-property rebuild never accumulates bonuses");}
// Use native primary row IDs/colors, retaining every non-awakening row.
for(local i=0;i<4;i++){
    local nativeRows=::BalanceNativeWeaponGetTooltip.call(sword),rows=sword.getTooltip(),damage=textRow(rows,"ui/icons/regular_damage.png"),direct=textRow(rows,"ui/icons/direct_damage.png");
    expect(damage!=null && damage.id==4 && damage.text=="Damage of [color="+::Const.UI.Color.DamageValue+"]110[/color] - [color="+::Const.UI.Color.DamageValue+"]130[/color]","awake tooltip projects both effective native primary damage values");
    expect(direct!=null && direct.id==64 && direct.text.find("]41%[/color]")!=null,"awake native penetration row shows41percent");
    expect(textRow(rows,"ui/icons/bravery.png").text=="+5 Resolve","sword Resolve is separate from Bladebound Resolve");
    foreach(row in nativeRows)if(row.type!="text" || !("icon" in row) || ["ui/icons/regular_damage.png","ui/icons/direct_damage.png"].find(row.icon)==null){
        local same=false;foreach(projected in rows)if(projected.id==row.id && projected.type==row.type && (!("icon" in row) || "icon" in projected && projected.icon==row.icon)){
            if("text" in row && "text" in projected && projected.text==row.text)same=true;else if(!("text" in row))same=true;}
        expect(same,"non-awakened native tooltip rows keep IDs and text");
    }
    expect(sword.m.RegularDamage==85 && sword.m.RegularDamageMax==100 && close(sword.m.DirectDamageAdd,0.0),"repeated tooltip reads are pure");
}
local nativeTraitProps=baseProperties();bound.onUpdate(nativeTraitProps);expect(nativeTraitProps.Bravery==53 && nativeTraitProps.MeleeSkill==62,"trait alone contributes exactly3Resolve/2Skill");
local swordOnly=baseProperties();sword.onUpdateProperties(swordOnly);expect(swordOnly.Bravery==55 && swordOnly.MeleeSkill==60,"sword alone contributes exactly5Resolve");
function dormant(a,item,t,label){local v=stat(a,item,t);expect(v.DamageRegularMin==85 && v.DamageRegularMax==100 && close(item.m.DirectDamageMult+v.DamageDirectAdd,0.25) && v.Bravery==50 && v.MeleeSkill==60,label);
    local rows=item.getTooltip();expect(textRow(rows,"ui/icons/regular_damage.png").text.find("]85[/color]")!=null && textRow(rows,"ui/icons/direct_damage.png").text.find("]25%[/color]")!=null,label+" native dormant tooltip");}
N.Packs.Enabled=false;dormant(master,sword,bound,"Stories disabled outside battle preserves ordinary sword and dormant trait");
N.Packs.Enabled=true;master.Flags.set("NE070.BladeboundUID",8);dormant(master,sword,bound,"another UID cannot awaken original sword");
master.Flags.set("NE070.BladeboundUID","7");dormant(master,sword,bound,"lookalike string UID cannot awaken original sword");
master.Flags.set("NE070.BladeboundUID",7);master.Flags.set("NE070.Bladebound",false);dormant(master,sword,bound,"missing original entitlement cannot awaken sword");
master.Flags.set("NE070.Bladebound",true);master.Flags.set("NE070.BladeboundInstance",instance+".fake");dormant(master,sword,bound,"foreign story instance cannot awaken sword");master.Flags.set("NE070.BladeboundInstance",instance);
local other=actor(),otherTrait=trait(other);equip(other,sword,::Const.ItemSlot.Mainhand);dormant(other,sword,otherTrait,"another actor cannot borrow original master bonuses");
equip(master,sword,::Const.ItemSlot.Bag);dormant(master,sword,bound,"even direct stale generic dispatch refuses awakening in a bag");
equip(master,sword,::Const.ItemSlot.Offhand);dormant(master,sword,bound,"even invalid direct offhand dispatch refuses awakening");
equip(master,sword,::Const.ItemSlot.Mainhand);local lookalike=makeItem(::ne_ashen_oath,"greatsword",::BalanceNativeGreatswordCreate,::BalanceNativeWeaponOnUpdateProperties);
equip(master,lookalike,::Const.ItemSlot.Mainhand);dormant(master,lookalike,bound,"unbound duplicate sword cannot borrow entitlement");
equip(master,sword,::Const.ItemSlot.Mainhand);
master.Effect={m={InBattle=true,Config=N.SwordBalance.snapshot()}};N.Packs.Enabled=false;
p=stat(master,sword,bound);expect(p.Bravery==58 && p.MeleeSkill==62 && p.DamageRegularMin==110,"captured enabled battle config holds sword and trait together after live disable");
master.Effect.m.InBattle=false;dormant(master,sword,bound,"leaving captured battle observes disabled Stories");
master.Effect.m.InBattle=true;master.Effect.m.Config=N.SwordBalance.snapshot();N.Packs.Enabled=true;dormant(master,sword,bound,"captured disabled battle config remains dormant after live enable");
master.Effect.m.InBattle=false;p=stat(master,sword,bound);expect(p.Bravery==58 && p.DamageRegularMin==110,"new settled state observes Stories enabled again");
master.Alive=false;expect(!sword.entitled() && !bound.isAwake(),"dead owner has no awakening entitlement");master.Alive=true;
bound.Container={getActor=function(){return null;}};expect(!bound.isAwake(),"trait tolerates absent actor");bound.Container=master.Skills;
sword.m.Container=null;expect(!sword.entitled(),"unowned item remains dormant");sword.m.Container=master.Items;
// Stale saved player tuning cannot override the authored primitive snapshot.
expect(!("Settings" in N.SwordBalance),"no player tuning registry");N.SwordBalance.Settings <- {OwnerDamageMin={getValue=function(){return 200;}}};
local config=N.SwordBalance.snapshot();expect(config.OwnerDamageMin==25 && config.OwnerDamageMax==30 && config.OwnerPenetration==16 && config.OwnerResolve==5,"stale stored settings do not influence authored configuration");delete N.SwordBalance.Settings;
expect(config.Activations==1 && config.ActivationFatigue==15 && config.EchoDamage==100 && config.EchoAccuracy==100,"Echo ability limits were not buffed with the weapon body");
// Independent ceiling oracle: execute the real named randomizer, forcing one
// legal two-affix path and max independently rolled durability.
local named=makeItem(::ne_ashen_oath,"greatsword",::BalanceNativeGreatswordCreate,::BalanceNativeWeaponOnUpdateProperties);
::BalanceNativeGreatswordCreate.call(named);
::BalanceRolls=[[90,140,140],[0,6,0],[110,130,130],[0,5,2],[8,16,16]];
::BalanceNativeNamedRandomizeValues.call(named);
print("balance native named roll "+named.m.RegularDamage+"-"+named.m.RegularDamageMax+" pen "+(named.m.DirectDamageMult+named.m.DirectDamageAdd)+" dur "+named.m.ConditionMax+" remaining "+::BalanceRolls.len()+"\n");
expect(::BalanceRolls.len()==0 && named.m.RegularDamage==110 && named.m.RegularDamageMax==130 && close(named.m.DirectDamageMult+named.m.DirectDamageAdd,0.41) && named.m.ConditionMax==101.0,"exact native named rolls with the declared rounding facade attain selected damage/penetration/durability ceiling");
expect(named.m.StaminaModifier==-12 && close(named.m.ArmorDamageMult,1.0) && named.m.ChanceToHitHead==5 && named.m.FatigueOnSkillUse==0,"legal two-affix ceiling does not maximize other affixes");
local definitions=[
    [::ne_nine_notches,"butchers_cleaver",::BalanceNativeCleaverCreate,::BalanceNativeWeaponOnUpdateProperties,45,65,1.0,72,-8],
    [::ne_last_man_falchion,"falchion",::BalanceNativeFalchionCreate,::BalanceNativeFalchionOnUpdateProperties,45,55,0.8,64,-8],
    [::ne_bridgekeeper_spear,"fighting_spear",::BalanceNativeSpearCreate,::BalanceNativeSpearOnUpdateProperties,40,50,1.0,72,-11],
    [::ne_ashglass_crossbow,"crossbow",::BalanceNativeCrossbowCreate,::BalanceNativeWeaponOnUpdateProperties,50,70,0.85,64,-10],
    [::ne_late_bell,"winged_mace",::BalanceNativeMaceCreate,::BalanceNativeMaceOnUpdateProperties,40,60,1.1,80,-10]
];
foreach(row in definitions){local item=makeItem(row[0],row[1],row[2],row[3]);expect(item.m.RegularDamage==row[4] && item.m.RegularDamageMax==row[5] && close(item.m.ArmorDamageMult,row[6]) && item.m.Condition==row[7] && item.m.ConditionMax==row[7] && item.m.StaminaModifier==row[8],"actual native constructor then approved artifact weapon override "+row[1]);
    local v=baseProperties();item.onUpdateProperties(v);expect(v.DamageRegularMin==row[4] && v.DamageRegularMax==row[5] && close(v.DamageArmorMult,row[6]) && v.Stamina==100+row[8],"actual native artifact property path "+row[1]);
    expect(v.Initiative==(row[1]=="winged_mace" ? 92:100),"artifact body pass preserves existing Initiative drawback");}
foreach(row in [[::ne_mournmail,250,-24],[::ne_pilgrims_coat,120,-10]]){local item=makeItem(row[0],"mail_shirt",::BalanceNativeMailCreate,::BalanceNativeArmorOnUpdateProperties);item.m.Container=master.Items;
    expect(item.m.Condition==row[1] && item.m.ConditionMax==row[1] && item.m.StaminaModifier==row[2],"actual native armor constructor and approved body");local v=baseProperties();item.onUpdateProperties(v);
    expect(v.Armor[::Const.BodyPart.Body]==row[1] && v.ArmorMax[::Const.BodyPart.Body]==row[1] && v.Stamina==100+row[2],"native body armor and Fatigue properties");}
local shield=makeItem(::ne_hollow_kings_buckler,"buckler_shield",::BalanceNativeBucklerCreate,::BalanceNativeShieldOnUpdateProperties);shield.m.Container=master.Items;
expect(shield.m.MeleeDefense==12 && shield.m.RangedDefense==8 && shield.m.Condition==28 && shield.m.ConditionMax==28 && shield.m.StaminaModifier==-5,"buckler uses native defence fields and retains breakable28durability");
master.Current.IsSpecializedInShields=false;local sp=baseProperties();shield.onUpdateProperties(sp);expect(sp.MeleeDefense==12 && sp.RangedDefense==8 && sp.Stamina==95,"native ordinary shield contribution12/8");
master.Current.IsSpecializedInShields=true;sp=baseProperties();shield.onUpdateProperties(sp);expect(sp.MeleeDefense==15 && sp.RangedDefense==10 && sp.Stamina==95,"native Shield Expert floor multiplication15/10");
shield.m.Condition=0;sp=baseProperties();shield.onUpdateProperties(sp);expect(sp.MeleeDefense==0 && sp.RangedDefense==0 && sp.Stamina==100,"broken native shield no longer contributes defence or equipment Fatigue");
expect(N.Artifacts.Calls==8,"exactly eight approved artifact bodies configured once");
print("LEGENDARY BALANCE PASS "+::BalanceChecks+" checks; exact installed native item/trait/tooltip/named-roll/property dispatch with explicit engine facades\n");
