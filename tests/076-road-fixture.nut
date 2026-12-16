// Native event routing and level progression; transport is exercised in-game.
local root=vargv[0],reference=vargv[1],dcd=vargv[2];
::Road <- {Roster=[],Stash=[],Archives={},Fallen=[],Day=100,Random=0,Terrain=7,Daytime=true,Passed=0,Errors=[],Food=100};
function check(value,label){if(!value)throw label;::Road.Passed++;}
function rejects(fn){try{fn();return false;}catch(e){return true;}}
function flags(){return {Values={},has=function(k){return k in this.Values;},get=function(k){return k in this.Values ? this.Values[k]:false;},set=function(k,v){this.Values[k] <- v;}};}
::Math <- {floor=::floor,ceil=::ceil,round=function(v){return ::floor(v+0.5).tointeger();},pow=::pow,abs=::abs,
    min=function(a,b){return a<b ? a:b;},max=function(a,b){return a>b ? a:b;},rand=function(a,b){return ::Road.Random==0 ? a:b;}};::Math.minf <- ::Math.min;
::Time <- {getVirtualTimeF=function(){return 500.0;}};
::logInfo <- function(text){};::logError <- function(text){throw text;};
::Const <- {SkillType={None=0,Trait=1,Background=2,StatusEffect=4,Special=8,Active=16,PermanentInjury=32,TemporaryInjury=64,SemiInjury=128},SkillOrder={Any=0,Trait=10,Background=1},
    MoraleCheckType={Default=0},MoodState={Neutral=2},MoodStateIcon=["skills/status_effect_44.png","skills/status_effect_45.png","skills/status_effect_46.png","skills/status_effect_64.png","skills/status_effect_47.png","skills/status_effect_48.png","skills/status_effect_49.png"],Injury={Brawl=[],Helping=[]},FatalityType={None=0},ProjectileType={None=0},
    World={TerrainType={Mountains=7,Swamp=8,Forest=9,LeaveForest=10,AutumnForest=11,SnowyForest=12,Plains=1,Steppe=2,Farmland=3,Hills=4,Snow=5,Ocean=6}}};
dofile(root+"/artifacts/reference/ninth075/attributes.nut");
::World <- {Flags=flags(),State={getCombatStartTime=function(){return 0;},isPaused=function(){return false;},getPlayer=function(){return {hasPath=function(){return true;},getTile=function(){return {Type=::Road.Terrain,HasRoad=true,hasNextTile=function(i){return true;},getNextTile=function(i){return {Type=::Const.World.TerrainType.Ocean};},getDistanceTo=function(t){return 20;}};}};}},
    EntityManager={getSettlements=function(){return [];}},getTime=function(){return {Days=::Road.Day,IsDaytime=::Road.Daytime,SecondsPerDay=86400};},
    Roster={getAll=function(){return clone ::Road.Roster;},getSize=function(){return ::Road.Roster.len();},add=function(bro){::Road.Roster.push(bro);},remove=function(bro){::Road.Roster.remove(::Road.Roster.find(bro));bro.getName=function(){throw "Removed native actor name read";};bro.getNameOnly=bro.getName;}},
    getPlayerRoster=function(){return this.Roster;},
    Temporary={Rows=[],getAll=function(){return clone this.Rows;},remove=function(bro){this.Rows.remove(this.Rows.find(bro));},create=function(path){local b=::roadBrother(50);this.Rows.push(b);return b;}},getTemporaryRoster=function(){return this.Temporary;},
    Assets={Money=1000,Medicine=100,Tools=100,Ammo=100,FoodUpdates=0,
        getMoney=function(){return this.Money;},addMoney=function(n){this.Money+=n;},getMedicine=function(){return this.Medicine;},addMedicine=function(n){this.Medicine+=n;},getArmorParts=function(){return this.Tools;},addArmorParts=function(n){this.Tools+=n;},getAmmo=function(){return this.Ammo;},addAmmo=function(n){this.Ammo+=n;},getFood=function(){return ::Road.Food;},
        getFoodItems=function(){return [{getAmount=function(){return ::Road.Food;},setAmount=function(n){::Road.Food=n;}}];},updateFood=function(){this.FoodUpdates++;},getBrothersMax=function(){return 20;},
        getOrigin=function(){return {getID=function(){return "scenario.southern_mercenaries";},onUpdateHiringRoster=function(r){},onUpdateLevel=function(b){}};},
        Stash={getItems=function(){return ::Road.Stash;},hasEmptySlot=function(){return true;},getNumberOfEmptySlots=function(){return 200-::Road.Stash.len();},add=function(item){::Road.Stash.push(item);return item;}},getStash=function(){return this.Stash;}},
    Statistics={addFallen=function(row){::Road.Fallen.push(row);::Road.Archives[row.UID] <- {UID=row.UID,Outcomes=::DynamicCharacterDossier.Store.copy(row.Story)};}}};
::Tactical <- {State=null};
::inherit <- function(path,definition){return definition;};dofile(reference+"/scripts/entity/tactical/player.nut");
::DynamicCharacterDossier <- {};
foreach(name in ["store","milestones","extensions","narrative","story_rewards"])dofile(dcd+"/mod/dynamic_character_dossier/core/"+name+".nut");
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",TestMode=false,PromptTests=false,Modules={Pending=false},Reactions={settled=function(){return true;}},Backgrounds={allowed=function(id){return true;}}};
local N=::NarrativeExpansion,D=::DynamicCharacterDossier;
::Dossier <- {get=function(bro){return {UID=bro.UID};},getMilestones=function(bro){return bro.Awards;}};
N.Extension <- {hasCapability=function(id){return true;},isReady=function(){return true;},
    registerStoryReward=function(id,def){::DynamicCharacterDossier.StoryRewards.register(::NarrativeExpansion.ID,id,def);},
    registerStoryDistinction=function(id,def){::DynamicCharacterDossier.Narrative.validateDefinition(::NarrativeExpansion.ID,id,def);},
    capture=function(bro){return ::Road.Roster.find(bro)==null ? null:{UID=bro.UID,Actor=bro,Epoch=::NarrativeExpansion.SceneSafety.Epoch};},
    resolve=function(h){return h!=null && h.Epoch==::NarrativeExpansion.SceneSafety.Epoch && ::Road.Roster.find(h.Actor)!=null ? h.Actor:null;},
    recordOutcome=function(h,row){return ::DynamicCharacterDossier.Narrative.record(::NarrativeExpansion.ID,h.Actor.m.DCDData,row,::Road.Day);},
    getOutcomes=function(h){return h==null ? null:h.Actor.m.DCDData.StoryData.Outcomes;},
    grantStoryReward=function(h,id,proof){return ::DynamicCharacterDossier.StoryRewards.grant(::NarrativeExpansion.ID,h.Actor.m.DCDData,id,proof,::Road.Day);},
    getStoryRewards=function(h){return h==null ? null:h.Actor.m.DCDData.StoryRewards.Rewards;},
    awardStoryDistinction=function(h,id,proof){foreach(row in h.Actor.Awards)if(row.ID==id)return false;h.Actor.Awards.push({ID=id});return true;},
    getArchivedNarrative=function(kind,uid){return uid in ::Road.Archives ? ::Road.Archives[uid]:null;}};
foreach(name in ["core/state_store","core/conditions","core/effects","core/event_registry","core/event_runner","core/scene_ledger","integration/battle_brothers","integration/scene_safety","integration/scenes","integration/scene_effects","integration/scene_records","custom/event_hooks","content/rewards"])dofile(root+"/mod/narrative_expansion_stage1/"+name+".nut");
N.BB.snapshot=function(phase){};N.BB.log=function(text){if(text.find("CHOICE_ABORTED")!=null)::Road.Errors.push(text);};
::new <- function(path){local name=split(path,"/").top(),id=path.find("/traits/")!=null ? "trait."+name.slice(0,name.len()-6):name;
    return {m={ID=id},Flags=flags(),getID=function(){return this.m.ID;},getFlags=function(){return this.Flags;},getIcon=function(){return "fixture.png";},getName=function(){return "Fixture item/trait";},onUpdate=function(p){}};};
::roadBrother <- function(uid){
    local p={Hitpoints=100,Stamina=100,Bravery=70,Initiative=100,MeleeSkill=80,RangedSkill=65,MeleeDefense=20,RangedDefense=10,getClone=function(){return clone this;}};
    foreach(k in ["Hitpoints","Stamina","Bravery","Initiative","MeleeSkill","RangedSkill","MeleeDefense","RangedDefense"])p[k+"Mult"] <- 1.0;
    local b={UID=uid,Flags=flags(),Base=p,HP=100,Mood=0.0,Injuries=0,Awards=[],Name="Brother "+uid,Gear=["gear "+uid],
        m={DCDData=::DynamicCharacterDossier.Store.newData(uid,100,1,0,0,false),Level=1,XP=10,LevelUps=0,PerkPoints=0,Attributes=[],Talents=[0,0,0,0,0,0,0,0]},
        getFlags=function(){return this.Flags;},getBaseProperties=function(){return this.Base;},getHitpoints=function(){return this.HP;},getHitpointsMax=function(){return 100;},getName=function(){return this.Name;},getNameOnly=function(){return this.Name;},setName=function(v){this.Name=v;},setTitle=function(v){},getImagePath=function(){return "portrait.png";},isAlive=function(){return true;},isGuest=function(){return false;},getDaysWithCompany=function(){return this.UID==1 ? 5:40;},getMoodState=function(){return 1;},
        getSkills=function(){return this.Skills;},getBackground=function(){return this.Background;},getLevel=function(){return this.m.Level;},getPerkPoints=function(){return this.m.PerkPoints;},getXP=function(){return this.m.XP;},getLifetimeStats=function(){return {Battles=20};},
        getObituaryInfo=function(cause,killer,fatality){return {UID=this.UID,Name=this.Name,Battles=0,Story=this.m.DCDData.StoryData.Outcomes};},
        improveMood=function(n,reason){this.Mood+=n;},worsenMood=function(n,reason){this.Mood-=n;},addLightInjury=function(){this.Injuries++;},addInjury=function(pool){this.Injuries++;},onHired=function(){},
        getItems=function(){local b=this;return {getAllItems=function(){return b.Gear;},transferToStash=function(s){foreach(item in b.Gear)s.add(item);b.Gear=[];}};},
        setStartValuesEx=function(names){this.Background.ID="background.ne_last_watchman";},updateAchievement=function(a,b,c){},
        unlockPerk=function(id){if(this.m.PerkPoints==0)return false;this.m.PerkPoints--;this.Skills.Entries[id] <- {onUpdate=function(p){}};local row=this.m.DCDData.StoryRewards.Rewards[::NarrativeExpansion.ID+":last_lantern"];row.LearnedDay=::Road.Day;return true;}};
    b.Skills <- {Entries={},getAllSkillsOfType=function(mask){return [];},hasSkill=function(id){return id in this.Entries;},add=function(s){this.Entries[s.m.ID] <- s;},update=function(){}};
    b.Background <- {ID=uid==1 ? "background.monk":"background.militia",getID=function(){return this.ID;},getIcon=function(){return "fixture.png";},buildDescription=function(v){}};
    b.fillAttributeLevelUpValues <- ::player.fillAttributeLevelUpValues;b.updateLevel <- ::player.updateLevel;b.setdelegate(getroottable());return b;
};
dofile(reference+"/scripts/events/event.nut");::event.setdelegate(getroottable());
::inherit=function(path,body){local r=clone body;r.setdelegate(::event);r.m=clone ::event.m;foreach(k,v in body.m)r.m[k] <- v;return r;};
dofile(root+"/mod/scripts/events/ne_narrative_event.nut");
::roadEvent <- function(def){local e=clone ::ne_narrative_event;e.m=clone e.m;e.buildText <- function(text){return text;};e.create();e.configure(def);foreach(s in e.m.Screens)s.setdelegate(getroottable());return e;};
::roadFresh <- function(def,random=0){::Road.Random=random;::Road.Roster=[];::Road.Stash=[];::Road.Errors=[];::Road.Archives={};::Road.Fallen=[];::Road.Food=100;::World.Flags=flags();::World.Temporary.Rows=[];
    ::World.Assets.Money=1000;::World.Assets.Medicine=100;::World.Assets.Tools=100;::World.Assets.Ammo=100;::World.Assets.FoodUpdates=0;
    ::NarrativeExpansion.SceneSafety.advanceEpoch();for(local i=1;i<=10;i++)::Road.Roster.push(::roadBrother(i));::Road.Roster[9].HP=50;
    local s=def.Scene.Setting,T=::Const.World.TerrainType;::Road.Terrain=s.terrain=="marsh" ? T.Swamp : s.terrain=="mountains" ? T.Mountains:T.Hills;
    ::Road.Daytime=s.time!="night" && s.time!="evening";
};
