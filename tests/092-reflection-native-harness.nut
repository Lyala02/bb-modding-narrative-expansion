// Actual installed native trait/perk callbacks, never copies of their logic.
local root=vargv[0],reference=vargv[1],checks=0;
function check(ok,label){if(!ok)throw label;checks++;}
::Const <- {MoodState={Disgruntled=2,Neutral=3},MoraleState={Wavering=2,Steady=3,Confident=4},ItemSlot={Bag=5,Mainhand=0},Items={ItemType={RangedWeapon=1}}};
::Math <- {min=function(a,b){return a<b ? a:b;}};
::IO <- {scriptFilenameByHash=function(value){return value;}};
::NarrativeExpansion <- {};
::inherit <- function(path,definition){return definition;};
dofile(root+"/mod/narrative_expansion_stage1/integration/reflections.nut");
dofile(root+"/mod/scripts/entity/tactical/ne_reflection.nut");
foreach(name in ["traits/determined_trait","traits/dastard_trait","traits/oath_of_honor_trait","perks/perk_gifted","perks/perk_student"])
    dofile(reference+"/scripts/skills/"+name+".nut");
function flags(){return {Rows={},get=function(k){return k in this.Rows ? this.Rows[k]:false;},has=function(k){return k in this.Rows;},set=function(k,v){this.Rows[k] <- v;}};}
function skill(script,m={}){return {ClassNameHash=script,m=m,isGarbage=function(){return false;}};}
local R=::NarrativeExpansion.Reflections,sourceSkills=[skill("scripts/skills/perks/perk_gifted",{IsApplied=true}),
    skill("scripts/skills/injury_permanent/missing_finger_injury",{IsFresh=false}),skill("scripts/skills/traits/determined_trait"),skill("scripts/skills/perks/perk_student")];
local source={m={Body=1,Ethnicity=0},Flags=flags(),Mood=3,Level=11,
    getName=function(){return "Otto";},getBaseProperties=function(){return {Hitpoints=60,getClone=function(){return clone this;}};},getHitpoints=function(){return 45;},
    getMoodState=function(){return this.Mood;},getLevel=function(){return this.Level;},getFlags=function(){return this.Flags;},
    getSkills=function(){return {m={Skills=sourceSkills},hasSkill=function(id){return false;}};},getItems=function(){return {getAllItems=function(){return [];}};},getSprite=function(name){return {HasBrush=false};}};
source.Flags.set("PotionLastUsed",123.5);source.Flags.set("ArenaFights",20);source.Flags.set("ArenaFightsWon",18);
source.Flags.set("DCD.UID",73);source.Flags.set("NE070.MasterUID",73);
local row=R.snapshot(source);
check(R.skillAllowed("scripts/skills/injury_permanent/missing_finger_injury"),"actual native permanent-injury directory is admitted");
check(!R.skillAllowed("scripts/skills/permanent_injury/missing_finger_injury"),"nonexistent reversed injury directory is not a supported native script");
check(row.Skills.len()==4,"all native combat skills/wounds retained");
check(row.Skills[0].State.IsApplied,"Gifted rolls already included in base properties");
check(row.NativeFlags.len()==3 && !("DCD.UID" in row.NativeFlags) && !("NE070.MasterUID" in row.NativeFlags),"only exact mundane flags cross identity boundary");
local actor={m=clone ::ne_reflection.m,Flags=flags(),Morale=3,HP=0,Skills={},
    getMoodState=::ne_reflection.getMoodState,getLevel=::ne_reflection.getLevel,
    setName=function(name){},getFlags=function(){return this.Flags;},getSkills=function(){return this.Skills;},
    getMoraleState=function(){return this.Morale;},setMoraleState=function(value){this.Morale=value;},
    getItems=function(){return {getItemAtSlot=function(slot){return null;}};},getAIAgent=function(){return this.m.AIAgent;},
    getHitpointsMax=function(){return 60;},setHitpoints=function(hp){this.HP=hp;}};
actor.m.BaseProperties <- null;actor.m.Body <- 0;actor.m.Ethnicity <- 0;actor.m.AIAgent <- null;
actor.Skills={Rows={},hasSkill=function(id){return id in this.Rows;},add=function(s){this.Rows[s.ID] <- s;s.Owner <- actor;if("onAdded" in s)s.onAdded();},
    update=function(){foreach(id,s in this.Rows)if("onUpdate" in s)s.onUpdate({XPGainMult=1.0});}};
::new <- function(script){
    if(script.find("scripts/ai/")==0)return {setActor=function(actor){}};
    local nativeDef=script=="scripts/skills/perks/perk_gifted" ? ::perk_gifted:script=="scripts/skills/perks/perk_student" ? ::perk_student:
        script=="scripts/skills/traits/determined_trait" ? ::determined_trait:null;
    local s=nativeDef==null ? {}:clone nativeDef;s.m <- nativeDef==null ? {IsFresh=true,Lessons=[]}:clone nativeDef.m;s.ID <- script;s.getID <- function(){return this.ID;};
    s.getContainer <- function(){local owner=this.Owner;return {getActor=function(){return owner;}};};s.Const <- ::Const;return s;
};
R.apply(actor,row);
check(actor.getMoodState()==3 && actor.getLevel()==11 && actor.HP==45,"bounded source mood, level and HP applied before native skill refresh");
check(!("LevelUps" in actor.m),"Gifted native onAdded never attempts NPC level-ups");
check(actor.Flags.get("PotionLastUsed")==123.5 && actor.Flags.get("ArenaFightsWon")==18 && !actor.Flags.has("DCD.UID"),"mundane timing/totals restored without campaign identity");
check(source.Flags.get("DCD.UID")==73 && sourceSkills[0].m.IsApplied && source.Level==11,"source actor unchanged");
foreach(entry in [[::determined_trait,3,4],[::determined_trait,2,3],[::dastard_trait,3,2],[::dastard_trait,1,3],[::oath_of_honor_trait,3,4],[::oath_of_honor_trait,2,3]]){
    local s=clone entry[0];s.Const <- ::Const;s.getContainer <- function(){return {getActor=function(){return actor;}};};
    actor.m.ReflectionMoodState=entry[1];actor.Morale=3;s.onCombatStarted();check(actor.Morale==entry[2],"actual native mood callback respects copied mood");
}
local student=clone ::perk_student;student.getContainer <- function(){return {getActor=function(){return actor;}};};
local p={XPGainMult=1.0};student.onUpdate(p);check(p.XPGainMult==1.0,"level-eleven Student is not reactivated at NPC default level one");
actor.m.ReflectionLevel=10;p={XPGainMult=1.0};student.onUpdate(p);check(p.XPGainMult==1.2,"lower-level native Student retains normal behavior");
print("PASS "+checks+" reflection092 native callback checks\n");
