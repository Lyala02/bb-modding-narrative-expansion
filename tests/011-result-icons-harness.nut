// Exercise actual result writers. Fixtures replace world services, not icon routing.
local root=vargv[0],checks=0;
local check=function(ok,label){if(!ok)throw label;checks++;};
::NarrativeExpansion <- {MH={function hook(path,callback){}}};
::Math <- {function abs(value){return value<0 ? -value:value;},function minf(a,b){return a<b ? a:b;}};
::Const <- {
    Difficulty={MaxResources=[{ArmorParts=100,Medicine=100,Ammo=100}]},
    MoodStateIcon=["skills/status_effect_44.png","skills/status_effect_45.png","skills/status_effect_46.png",
        "skills/status_effect_64.png","skills/status_effect_47.png","skills/status_effect_48.png","skills/status_effect_49.png"],
    MoodStateEvent=[" miserable"," unhappy"," dissatisfied"," neutral"," content"," happy"," euphoric"]
};
::World <- {function getTime(){return {Days=10};},Assets={
    Money=100,Food=20,m={ArmorParts=20,Medicine=20,Ammo=20,ArmorPartsMaxAdditional=0,MedicineMaxAdditional=0,AmmoMaxAdditional=0},
    function getEconomicDifficulty(){return 0;},function getMoney(){return this.Money;},function addMoney(value){this.Money+=value;},
    function getArmorParts(){return this.m.ArmorParts;},function addArmorParts(value){this.m.ArmorParts+=value;},
    function getMedicine(){return this.m.Medicine;},function addMedicine(value){this.m.Medicine+=value;},
    function getAmmo(){return this.m.Ammo;},function addAmmo(value){this.m.Ammo+=value;},
    function getFood(){return this.Food;},function updateFood(){},
    function getFoodItems(){return [{function getAmount(){return ::World.Assets.Food;},function setAmount(value){::World.Assets.Food=value;}}];}
}};
::new <- function(path){return {Path=path};};
local N=::NarrativeExpansion;
dofile(root+"/mod/narrative_expansion_stage1/integration/battle_brothers.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/scene_safety.nut");
N.SceneSafety.checkCampaign=function(event){};N.SceneSafety.checkActor=function(ctx,actor){};
dofile(root+"/mod/narrative_expansion_stage1/integration/scene_effects.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/vignettes.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/deed_reactions.nut");
local bro={Mood=3.0,State=3,XP=0,Flags={function set(key,value){this[key] <- value;}},Skills={
    function hasSkill(id){return false;},function add(skill){},function update(){}},
    function getName(){return "Icon tester";},function getNameOnly(){return this.getName();},function getMoodState(){return this.State;},
    function improveMood(value,reason){this.Mood+=value;this.State=4;},function worsenMood(value,reason){this.Mood-=value;this.State=2;},
    function addXP(value){this.XP+=value;},function getFlags(){return this.Flags;},function getSkills(){return this.Skills;}
};
local event={m={NEActors={brother=bro}}},screen={List=[]},results=[];
local cases=[
    ["lose_crowns_small","ui/icons/asset_money.png"],["lose_medicine_small","ui/icons/asset_medicine.png"],
    ["lose_tools_small","ui/icons/asset_supplies.png"],["lose_ammo_small","ui/icons/asset_ammo.png"],
    ["lose_provisions_small","ui/icons/asset_food.png"],["gain_xp_small","ui/icons/xp_received.png"],
    ["rested_one_day","ui/icons/fatigue.png"],["mood_small_up","skills/status_effect_47.png"],
    ["mood_small_down","skills/status_effect_46.png"]
];
foreach(row in cases){screen.List=[];bro.State=3;N.VignetteRuntime.apply(event,{id=row[0],actor="brother"},screen);
    check(screen.List.len()==1 && screen.List[0].icon==row[1],"vignette result icon "+row[0]);
    if(row[0]=="mood_small_up" || row[0]=="mood_small_down")check(screen.List[0].text==bro.getNameOnly()+::Const.MoodStateEvent[bro.getMoodState()],"vignette result uses resulting native mood wording "+row[0]);
    results.extend(screen.List);}
check(::World.Assets.Money==80 && ::World.Assets.m.Medicine==19 && ::World.Assets.m.ArmorParts==19
    && ::World.Assets.m.Ammo==18 && ::World.Assets.Food==18,"vignette resource deltas remain exact");
check(bro.XP==15 && bro.Flags["NE010.RestedUntil"]==11 && bro.Mood==3.0,"XP, rest and mood deltas remain unchanged");
screen.List=[];N.VignetteRuntime.apply(event,{id="no_effect"},screen);check(screen.List.len()==0,"no-effect emits no receipt");
local ctx={sceneEvent=event,sceneScreen=screen,actors={brother=bro}};
foreach(row in [["crowns","ui/icons/asset_money.png"],["medicine","ui/icons/asset_medicine.png"],
    ["tools","ui/icons/asset_supplies.png"],["ammo","ui/icons/asset_ammo.png"],["food","ui/icons/asset_food.png"]]){
    screen.List=[];N.SceneEffects.Resource.apply(ctx,{resource=row[0],amount=-2});
    check(screen.List.len()==1 && screen.List[0].icon==row[1],"older scene resource icon "+row[0]);
    results.extend(screen.List);
}
check(::World.Assets.Money==78 && ::World.Assets.m.Medicine==17 && ::World.Assets.m.ArmorParts==17
    && ::World.Assets.m.Ammo==16 && ::World.Assets.Food==16,"older resource deltas remain exact");
foreach(amount in [0.25,-0.25]){screen.List=[];bro.State=3;N.SceneEffects.Mood.apply(ctx,{actor="brother",amount=amount,reason="Icon test"});
    check(screen.List.len()==1 && screen.List[0].icon==::Const.MoodStateIcon[bro.getMoodState()],"older scene uses resulting native mood icon");results.extend(screen.List);}
N.Reactions.checkActor=function(ctx,key,optional){return ctx.actors[key];};
ctx.reactionEvent <- {m={NEDefinition={Reaction={Actor="brother"}}}};ctx.reactionChoice <- {};ctx.reactionPersonality <- "ordinary";ctx.reactionScreen <- screen;
foreach(amount in [0.25,-0.25]){screen.List=[];bro.State=3;N.Reactions.changeMood(ctx,"brother",amount,"Icon test");
    check(screen.List.len()==1 && screen.List[0].icon==::Const.MoodStateIcon[bro.getMoodState()],"reaction mood path is verbatim native gfx-relative path");results.extend(screen.List);}
print("PASS "+checks+" event-result icon routing checks\n");
if(vargv.len()>1 && vargv[1]=="--export")foreach(row in results)print("ICON_RESULT\t"+row.icon+"\t"+row.text+"\n");
