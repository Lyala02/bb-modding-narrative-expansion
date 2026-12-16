// Exercise the real native background wage calculation, not a duplicate formula.
local root=vargv[0],reference=vargv[1],passed=0,level=3,origin="scenario.militia",addition=0;
function check(value,label){if(!value)throw label;passed++;}
::inherit <- function(path,definition){return definition;};
::Const <- {Bodies={AllMale=[]},Strings={CharacterNames=[]},Faces={AllMale=["fixture_face"]},Hair={CommonMale=["fixture_hair"]},HairColors={All=["fixture_color"]},Beards={All=["fixture_beard"]}};
::World <- {State={},Assets={getOrigin=function(){return {getID=function(){return origin;}};}}};
::Math <- {round=function(v){return ::floor(v+0.5).tointeger();},pow=::pow,min=function(a,b){return a<b ? a:b;}};
dofile(reference+"/scripts/skills/backgrounds/character_background.nut");
dofile(root+"/mod/scripts/skills/backgrounds/ne_uncounted_background.nut");
local bg=::ne_uncounted_background;bg.character_background <- {onUpdate=::character_background.onUpdate.bindenv(bg)};bg.Math <- ::Math;bg.getID <- function(){return "background.ne_uncounted";};
bg.m=clone ::character_background.m;foreach(key in ["ID","Name","Icon"])bg.m[key] <- "";
bg.Const <- ::Const;bg.character_background.create <- function(){};bg.create();
check(bg.m.Faces.len()>0 && bg.m.Hairs.len()>0 && bg.m.HairColors.len()>0 && bg.m.Beards.len()>0,"native appearance pools supplied before setAppearance");
bg.m={DailyCost=30,DailyCostMult=1.0};bg.getContainer <- function(){return {hasSkill=function(id){return false;},getActor=function(){return {getLevel=function(){return level;},getBaseProperties=function(){return {DailyWage=addition};}};}};};
foreach(l in [1,3,11,15]){level=l;local p={DailyWage=0.0,DailyWageMult=0.9,ActionPoints=9,XPGainMult=1.0};bg.onUpdate(p);
 check(p.DailyWage==30.0 && p.DailyWageMult==0.9,"fixed daily base wage without erasing native company modifiers at level "+l);
 check(p.ActionPoints==10,"one maximum AP at level "+l);}
origin="scenario.manhunters";local p={DailyWage=0.0,DailyWageMult=1.0,ActionPoints=9,XPGainMult=1.0};bg.onUpdate(p);
check(p.XPGainMult==0.9 && p.DailyWage==30,"native origin XP adjustment retained");
addition=12;bg.onUpdate(p);check(p.DailyWage==42,"native additive raises remain effective on the fixed base");
print("PASS "+passed+" uncounted080 salary checks\n");
