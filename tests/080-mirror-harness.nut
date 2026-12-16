local root=vargv[0],dcd=vargv[1],passed=0;
function check(value,label){if(!value)throw label;passed++;}
function rejects(fn){try{fn();return false;}catch(e){return true;}}
function flags(){return {Values={},get=function(k){return k in this.Values ? this.Values[k]:false;},has=function(k){return k in this.Values;},set=function(k,v){this.Values[k] <- v;}};}
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1"};
::DynamicCharacterDossier <- {};
foreach(name in ["store","milestones","extensions","narrative"])dofile(dcd+"/mod/dynamic_character_dossier/core/"+name+".nut");
foreach(name in ["core/mirror_ledger","integration/mirror","integration/reflections","integration/mirror_rewards"])dofile(root+"/mod/narrative_expansion_stage1/"+name+".nut");
local N=::NarrativeExpansion,L=N.MirrorLedger,rows=[];
for(local i=1;i<=16;i++)rows.push({UID=i,Name="Brother "+i});
local f=flags();check(L.status(f)=="unspent","fresh campaign not committed");
check(rejects(function(){L.freeze(f,rows.slice(0,7),100);}) && L.status(f)=="unspent","fewer than eight cannot spend opportunity");
local repeated=clone rows;repeated[15]=rows[0];check(rejects(function(){L.freeze(f,repeated,100);}) && !f.has(L.Prefix+"Count"),"identity rejection before saved mutation");
L.freeze(f,rows,100);check(L.status(f)=="committed" && L.participants(f).len()==16,"full sixteen participants retained");
foreach(i,row in L.participants(f))check(row.UID==rows[i].UID && row.Name==rows[i].Name,"all original UID/name pairs retained");
check(L.peers(rows,1).len()==8 && L.peers(rows.slice(0,8),1).len()==7,"bounded peer subset for both formations");
local living={};for(local i=1;i<=14;i++)living[i] <- true;
local prioritized=L.peers(rows,1,living);
check(prioritized.len()==8 && prioritized[0].UID==15 && prioritized[1].UID==16 && prioritized[2].UID==2,"casualties outside the first eight precede living peers");
foreach(won in [true,false])foreach(casualties in [true,false])foreach(row in rows){
    local outcome=N.Mirror.outcome(won,casualties,L.peers(rows,row.UID));
    ::DynamicCharacterDossier.Narrative.validateOutcome(N.ID,outcome);
    check(outcome.Participants.len()==8,"actual public outcome envelope valid at maximum deployment");
    check(outcome.Text.find("men lost")==null || casualties,"victory never invents a casualty");
    check(outcome.Text.find("men left behind")==null || casualties,"withdrawal never invents a casualty");
}
check(L.finish(f,true) && !L.finish(f,true),"native result receipt idempotent");
check(rejects(function(){L.finish(f,false);}),"victory cannot turn into withdrawal");
check(rejects(function(){L.freeze(f,rows,110);}),"cannot refight spent mirror");
local copy=flags();foreach(k,v in f.Values)copy.set(k,v);check(L.participants(copy)[15].UID==16 && L.status(copy)=="victory","primitive receipts survive save copy");
check(rejects(function(){L.finish(flags(),true);}),"no prize without actual committed battle");
foreach(script in ["scripts/skills/perks/perk_berserk","scripts/skills/traits/tough_trait","scripts/skills/injury/broken_nose_injury","scripts/skills/injury_permanent/maimed_foot_injury"])
    check(N.Reflections.skillAllowed(script),"native training/injury admitted");
foreach(script in ["scripts/skills/effects/dcd_milestone_effect","scripts/skills/effects/ne_echo_effect","scripts/skills/actives/ne_lend_a_heartbeat","scripts/skills/traits/ne_ninth_trait","scripts/skills/backgrounds/ne_uncounted_background","scripts/skills/effects/ne_soul_memory_effect"])
    check(!N.Reflections.skillAllowed(script),"foreign deity/identity effects excluded");
local itemsMade=[],upgradeAdds=0;
::IO <- {scriptFilenameByHash=function(value){return value;}};
::Const <- {MoodState={Neutral=3},ItemSlot={Bag=5},Faction={Enemy=3},FatalityType={Decapitated=1},Corpse={Items="unsafe",IsConsumable=true,IsResurrectable=true,Value=8.0,Tile=null,Faction=0,CorpseName="",Name="",Type="",Hitpoints=1.0,IsHeadAttached=true}};
::new <- function(script){local out={ClassNameHash=script,m={ID=script,Name="",Description="",Condition=90.0,ConditionMax=90.0,StaminaModifier=-8,RegularDamage=10,RegularDamageMax=15,Icon="",IconLarge="",ArmamentIcon="",IsDroppedAsLoot=true,Upgrade=null,ConditionModifier=0,RangeMax=7,RangeIdeal=7},Flags=flags(),
    getFlags=function(){return this.Flags;},getName=function(){return this.m.Name;},getID=function(){return this.m.ID;},getCondition=function(){return this.m.Condition;},
    setUpgrade=function(upgrade){this.m.Upgrade=upgrade;this.m.ConditionMax+=upgrade.m.ConditionModifier;this.m.Condition+=upgrade.m.ConditionModifier;this.m.StaminaModifier-=upgrade.m.StaminaModifier;upgradeAdds++;}};itemsMade.push(out);return out;};
local source=::new("scripts/items/weapons/ne_ashen_oath");source.m.ID="weapon.ne_ashen_oath";source.m.RegularDamage=80;source.Flags.set("NE070.MasterUID",9);
local item=N.Reflections.item(source);
check(item.ClassNameHash=="scripts/items/weapons/greatsword" && item.m.RegularDamage==80,"Ashen physical projection uses ordinary class and actual steel damage");
check(!item.m.IsDroppedAsLoot && item.Flags.get(N.Reflections.Marker)==true && !item.Flags.has("NE070.MasterUID"),"non-drop marker without original ownership flags");
check(source.m.IsDroppedAsLoot && source.Flags.get("NE070.MasterUID")==9,"original sword untouched");
source=::new("scripts/items/weapons/ne_last_yew");source.m.ID="weapon.ne_last_yew";source.m.RegularDamage=65;source.m.RegularDamageMax=91;
source.m.RangeMax=8;source.m.RangeIdeal=8;source.m.Condition=77.0;source.m.ConditionMax=100.0;
source.m.Icon="weapons/ranged/ne_last_yew_70x70.png";source.m.ArmamentIcon="icon_war_bow";source.Flags.set("NE012.Artifact.Item","last_yew");
source.onEquip <- function(){throw "Legendary bow callback must not cross the mirror boundary";};item=N.Reflections.item(source);
check(item.ClassNameHash=="scripts/items/weapons/war_bow" && !("onEquip" in item),"Last Yew projection has native bow class without the source's custom callbacks");
check(item.m.RangeMax==7 && item.m.RangeIdeal==7 && item.m.RegularDamage==65 && item.m.RegularDamageMax==91,"Last Yew keeps physical damage but loses legendary range");
check(item.m.Condition==77.0 && item.m.ConditionMax==100.0 && item.m.Icon==source.m.Icon && item.m.ArmamentIcon==source.m.ArmamentIcon,"Last Yew mundane condition and appearance retained");
check(!item.m.IsDroppedAsLoot && item.Flags.get(N.Reflections.Marker)==true && !item.Flags.has("NE012.Artifact.Item"),"reflected bow is nonloot without campaign relic flags");
check(source.m.RangeMax==8 && source.m.RangeIdeal==8 && source.Flags.get("NE012.Artifact.Item")=="last_yew","original legendary bow untouched");
source=::new("scripts/items/weapons/war_bow");source.m.ID="weapon.war_bow";source.m.RangeMax=9;source.m.RangeIdeal=9;item=N.Reflections.item(source);
check(item.m.RangeMax==9 && item.m.RangeIdeal==9,"ordinary bow projections retain their actual physical range");
source=::new("scripts/items/ammo/legendary/quiver_of_coated_arrows");source.m.ID="ammo.arrows";item=N.Reflections.item(source);
check(item.ClassNameHash=="scripts/items/ammo/quiver_of_arrows","shared ammo ID mapped by actual legendary class");
source=::new("scripts/items/weapons/legendary/unknown");check(rejects(function(){N.Reflections.item(source);}),"unmapped legendary cannot leak magic callbacks");
source=::new("scripts/items/armor/coat_of_plates");source.m.ConditionMax=350.0;source.m.Condition=300.0;source.m.StaminaModifier=-30;
local upgrade=::new("scripts/items/armor_upgrades/metal_plating_upgrade");upgrade.m.PreviousCondition <- 320.0;upgrade.m.PreviousStamina <- -27;upgrade.m.ConditionModifier=30;upgrade.m.StaminaModifier=3;
source.getUpgrade <- function(){return upgrade;};item=N.Reflections.item(source);
check(upgradeAdds==1 && item.m.ConditionMax==350.0 && item.m.Condition==300.0 && item.m.StaminaModifier==-30,"attachment does not double-count armour/fatigue");
check(!item.m.Upgrade.m.IsDroppedAsLoot && item.m.Upgrade.Flags.get(N.Reflections.Marker)==true,"attachment itself marked nonloot");
// The corpse method must not call native human.generateCorpse: it can schedule
// undead-crisis resurrection before returning, even if a caller clears flags.
::inherit <- function(path,definition){return definition;};
dofile(root+"/mod/scripts/entity/tactical/ne_reflection.nut");
local actor={getFaction=function(){return 3;},getName=function(){return "Reflection";},human={generateCorpse=function(){throw "Unsafe native resurrection path";}}};
local corpse=::ne_reflection.generateCorpse.call(actor,null,0,null);
check(corpse.Items==null && !corpse.IsResurrectable && !corpse.IsConsumable && corpse.Value==0.0,"native visual corpse has no items/revival/ghoul food");
// Saved entitlements remain pending until a real delivery/decline receipt.
::World <- {Flags=f};check(N.MirrorRewards.pending(),"victory leaves unresolved rewards");
f.set(L.Prefix+"Helm",true);check(N.MirrorRewards.pending(),"claiming helm alone does not silently decline recruit");
f.set(L.Prefix+"RecruitDeclined",true);check(!N.MirrorRewards.pending(),"explicit decline plus delivery completes entitlements");
print("PASS "+passed+" mirror080 mechanics checks\n");
