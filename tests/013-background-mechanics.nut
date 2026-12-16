// Native background constructors and native derived-property/attack dispatch.
// Engine map/roster edges are explicit fixtures; this is not game acceptance.
local root=vargv[0],reference=vargv[1],checks=0;
function expect(ok,message){if(!ok)throw message;checks++;}
::Math <- {rand=function(a,b){return a;},round=function(v){return ::floor(v+0.5);},floor=::floor,pow=::pow,min=function(a,b){return a<b?a:b;},minf=function(a,b){return a<b?a:b;}};
::Const <- {SkillType={Background=1,DamageOverTime=2,Trait=4},SkillOrder={Background=1},Faces={AllMale=[]},Hair={CommonMale=[],UntidyMale=[],YoungMale=[]},HairColors={All=[],Young=[],Old=[]},Beards={All=[],Tidy=[],Untidy=[]},Bodies={AllMale=[],Skinny=[],Muscular=[]},Strings={CharacterNames=[]},
    Items={ItemType={Weapon=1},WeaponType={Axe=1,Hammer=2,Sword=4}},UI={Color={PositiveValue="positive"}}};
::skill <- {m={ID="",Name="",Description="",Icon="",Type=0,Order=0,Container=null},function create(){},function getID(){return this.m.ID;},function getName(){return this.m.Name;},function getDescription(){return this.m.Description;},function getContainer(){return this.m.Container;},function onAfterUpdate(p){},function onAnySkillUsed(skill,target,p){},function getTooltip(){return [];}};::skill.setdelegate(getroottable());
::inherit <- function(path,body){local name=split(path,"/").top(),parent=getroottable()[name],own=body.m;body.m=clone parent.m;
    foreach(k,v in own)body.m[k] <- v;body.setdelegate(parent);local alias=clone parent;alias.m=body.m;body[name] <- alias;return body;};
dofile(reference+"/scripts/skills/backgrounds/character_background.nut");
foreach(baseName in ["miner","messenger","retired_soldier","apprentice"])dofile(reference+"/scripts/skills/backgrounds/"+baseName+"_background.nut");
foreach(id in ["siege_sapper","disgraced_bailiff","broken_banner_veteran","restored_apprentice"])dofile(root+"/mod/scripts/skills/backgrounds/ne_"+id+"_background.nut");
dofile(reference+"/scripts/skills/skill_container.nut");::skill_container.setdelegate(getroottable());
::NativeRoster <- [];::Tactical <- {State={}};::World <- {Flags={},function getPlayerRoster(){return {function getAll(){return clone ::NativeRoster;}};}};
::AudienceHooks <- {};::NarrativeExpansion <- {SceneSafety={function active(bro){return bro!=null && bro.Alive && ::NativeRoster.find(bro)!=null;},function unwrap(bro){return bro;}},
    MH={function hook(path,callback){local q={getCurrentProperties=null,onUpdate=null,update=null};callback(q);::AudienceHooks[path] <- q;}}};
dofile(root+"/mod/narrative_expansion_stage1/integration/personal_lives.nut");
local make=function(id,baseName){local bg=clone getroottable()["ne_"+id+"_background"];bg.m=clone bg.m;local alias=clone getroottable()[baseName+"_background"];alias.m=bg.m;bg[baseName+"_background"] <- alias;
    local common=clone ::character_background;common.m=bg.m;alias.character_background <- common;bg.create();return bg;};
local props=function(){return {Initiative=100,Stamina=100,Bravery=70,FatigueRecoveryRate=15,DamageArmorMult=1.0,DailyWage=0,getClone=function(){return clone this;}};};
local actor=function(bg){local a={m={CurrentProperties=props()},Base=props(),Alive=true,Guest=false,Placed=true,Neighbours=[],Background=bg,
    function getBackground(){return this.Background;},function getSkills(){return this.Skills;},function isAlive(){return this.Alive;},function isGuest(){return this.Guest;},function isPlacedOnMap(){return this.Placed;},
    function getCurrentProperties(){return this.m.CurrentProperties;},function getBaseProperties(){return this.Base;},function setCurrentProperties(p){this.m.CurrentProperties=p;},
    function getLevel(){return 1;},function getHitpointsMax(){return 0;},function getActionPoints(){return 9;},function getActionPointsMax(){return 9;},function setActionPoints(v){},function getFatigue(){return 0;},function getFatigueMax(){return this.m.CurrentProperties.Stamina;},function setFatigue(v){},function onSkillsUpdated(){},function updateOverlay(){},
    function getTile(){local a=this;return {function hasNextTile(i){return i<a.Neighbours.len();},function getNextTile(i){local other=a.Neighbours[i];return {IsOccupiedByActor=other!=null,function getEntity(){return other;}};}};}};
    local c=clone ::skill_container;c.m=clone c.m;c.m.Skills=[bg];c.m.Actor=a;c.collectGarbage <- function(v){};c.hasSkill <- function(id){return false;};a.Skills <- c;
    bg.m.Container=c;a.setdelegate(getroottable());::NativeRoster.push(a);return a;};
local sapper=actor(make("siege_sapper","miner")),veteran=actor(make("broken_banner_veteran","retired_soldier")),bailiff=actor(make("disgraced_bailiff","messenger"));
local apprenticeActor=actor(make("restored_apprentice","apprentice")),apprentice=apprenticeActor.Background,rows=apprentice.getTooltip(),xpRows=0,injuryRows=0;
foreach(row in rows)if("icon" in row){if(row.icon=="ui/icons/xp_received.png")xpRows++;if(row.icon=="ui/icons/health.png")injuryRows++;}
expect(xpRows==1 && injuryRows==1,"restored tooltip inherits one native XP row and adds one injury row");
expect(rows.len()==::apprentice_background.getTooltip.call(apprentice).len()+1,"restored tooltip preserves native rows without a second XP disclosure");
local apprenticeProperties={DailyWage=0,XPGainMult=1.0,ThresholdToReceiveInjuryMult=1.0};
apprentice.onUpdate(apprenticeProperties);
expect(::fabs(apprenticeProperties.XPGainMult-1.1)<0.0001 && ::fabs(apprenticeProperties.ThresholdToReceiveInjuryMult-1.25)<0.0001,"shortened tooltip leaves both independent modifiers unchanged");
foreach(pair in [[sapper,"miner"],[bailiff,"messenger"],[veteran,"retired_soldier"]]){
    local bg=pair[0].Background,baseline=getroottable()[pair[1]+"_background"],ordinary=clone baseline;ordinary.m=clone ordinary.m;
    local parent=clone ::character_background;parent.m=ordinary.m;ordinary.character_background <- parent;ordinary.create();
    expect(bg.onChangeAttributes==baseline.onChangeAttributes && bg.onAddEquipment==baseline.onAddEquipment,"native attribute ranges and equipment remain inherited");
    expect(bg.m.Excluded.len()==ordinary.m.Excluded.len(),"native trait exclusions retained");
}
expect(sapper.Background.m.HiringCost==450 && sapper.Background.m.DailyCost==12 && bailiff.Background.m.HiringCost==350 && bailiff.Background.m.DailyCost==10 && veteran.Background.m.HiringCost==650 && veteran.Background.m.DailyCost==20,"fixed fee/base wage terms");
for(local i=0;i<20;i++){sapper.Skills.update();veteran.Skills.update();expect(sapper.m.CurrentProperties.Initiative==95 && sapper.Base.Initiative==100,"sapper penalty derived once");
    expect(veteran.m.CurrentProperties.FatigueRecoveryRate==17 && veteran.m.CurrentProperties.Stamina==95 && veteran.Base.Stamina==100,"veteran recovery and capacity derived once");}
local attack=function(kind,ranged=false,weapon=true,damageOverTime=false,attacking=true){local item={function isItemType(type){return weapon;},function isWeaponType(type){return (kind&type)!=0;}};
    return {m={IsWeaponSkill=weapon},function isAttack(){return attacking;},function isRanged(){return ranged;},function isType(type){return damageOverTime;},function getItem(){return item;},function resetBeforeUse(){}};};
foreach(kind in [::Const.Items.WeaponType.Axe,::Const.Items.WeaponType.Hammer])for(local i=0;i<6;i++){
    local p=sapper.Skills.buildPropertiesForUse(attack(kind),null);expect(::fabs(p.DamageArmorMult-1.10)<0.0001,"native dispatch direct/opportunity/multiple target clones each get one bonus");
    expect(sapper.m.CurrentProperties.DamageArmorMult==1.0,"attack multiplier never contaminates cached properties");
    local copied=p.getClone();expect(copied.DamageArmorMult==p.DamageArmorMult,"copying resolved damage does not reapply Wedgework");
}
foreach(s in [attack(4),attack(1,true),attack(1,false,false),attack(1,false,true,true),attack(1,false,true,false,false)])
    expect(sapper.Skills.buildPropertiesForUse(s,null).DamageArmorMult==1.0,"unrelated, ranged, nonweapon, damage-over-time or nonattack use excluded");
// An independent derived modifier composes with the innate recovery once.
veteran.Skills.m.Skills.push({function onUpdate(p){p.FatigueRecoveryRate+=3;},function onAfterUpdate(p){}});veteran.Skills.update();expect(veteran.m.CurrentProperties.FatigueRecoveryRate==20,"another recovery source composes once");
local live=actor(make("siege_sapper","miner")),guest=actor(make("siege_sapper","miner")),dead=actor(make("siege_sapper","miner")),enemy=actor(make("siege_sapper","miner"));
guest.Guest=true;dead.Alive=false;::NativeRoster.remove(::NativeRoster.find(enemy));
local raw=bailiff.getCurrentProperties;bailiff.getCurrentProperties=::AudienceHooks["scripts/entity/tactical/actor"].getCurrentProperties(raw.bindenv(bailiff));
bailiff.Neighbours=[];expect(bailiff.getCurrentProperties().Bravery==65,"isolated bailiff loses5 resolve");
bailiff.Neighbours=[live];expect(bailiff.getCurrentProperties().Bravery==70,"one brother gives neutral resolve without forced actor update");
bailiff.Neighbours=[live,sapper,guest,dead,enemy];expect(bailiff.getCurrentProperties().Bravery==75,"two actual living company brothers give5 resolve");
bailiff.Neighbours=[guest,dead,enemy];expect(bailiff.getCurrentProperties().Bravery==65,"guest,dead and noncompany actor do not count");
for(local i=0;i<20;i++)expect(bailiff.getCurrentProperties().Bravery==65 && bailiff.Base.Bravery==70,"read refresh does not accumulate or mutate base resolve");
::Tactical.State=null;expect(bailiff.getCurrentProperties().Bravery==70,"leaving combat clears isolation penalty on next native read");
::Tactical.State={};bailiff.Placed=false;expect(bailiff.getCurrentProperties().Bravery==70,"unplaced reserve has no combat penalty");
print("PASS "+checks+" personal013 native derived-property checks\n");
