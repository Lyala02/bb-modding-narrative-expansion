// Real NE boundary: vanilla restores whole-crown balances with readF32.
local root=vargv[0],checks=0;
::NarrativeExpansion <- {};
::World <- {Assets={Value=0,getMoney=function(){return this.Value;}}};
dofile(root+"/mod/narrative_expansion_stage1/integration/deed_reactions.nut");
function check(ok,label){if(!ok)throw label;checks++;}
foreach(value in [0,2500,2147483647,0.0,60.0,5500000.0,2147483520.0]){
 ::World.Assets.Value=value;local result=::NarrativeExpansion.Reactions.money();
 check(typeof result=="integer" && result==value,"native whole-crown balance normalizes exactly");
 check(typeof ::World.Assets.Value==typeof value && ::World.Assets.Value==value,"reading native money never changes its stored value/type");
}
foreach(value in [null,false,true,"100",{},[],-1,-1.0,0.5,2147483648.0]){
 ::World.Assets.Value=value;local rejected=false;try{::NarrativeExpansion.Reactions.money();}catch(error){rejected=true;}
 check(rejected,"malformed/fractional/out-of-range money remains rejected");
}
print("PASS "+checks+" native money boundary checks\n");
checks=0;dofile(root+"/mod/narrative_expansion_stage1/integration/scene_safety.nut");
foreach(value in [0,2500,16777214,0.0,60.0,5500000.0,16777214.0]){
 local plan={Money=value};::NarrativeExpansion.SceneSafety.checkMoney(plan,1);
 check(typeof plan.Money=="integer" && plan.Money==value+1,"legacy scene preflight accepts exact native whole crowns");
}
foreach(value in [null,false,true,"100",{},[],-1,-1.0,0.5,2147483648.0]){
 local plan={Money=value},rejected=false;try{::NarrativeExpansion.SceneSafety.checkMoney(plan,1);}catch(error){rejected=true;}
 check(rejected,"legacy native payout rejects malformed or fractional balances");
}
foreach(delta in [0,0.5,2147483647,-101]){
 local plan={Money=100.0},rejected=false;try{::NarrativeExpansion.SceneSafety.checkMoney(plan,delta);}catch(error){rejected=true;}
 check(rejected && plan.Money==100.0 && typeof plan.Money=="float","refused payout preserves plan and strict delta/overflow/affordability guards");
}
local cumulative={Money=100.0};::NarrativeExpansion.SceneSafety.checkMoney(cumulative,-60);
local refused=false;try{::NarrativeExpansion.SceneSafety.checkMoney(cumulative,-60);}catch(error){refused=true;}
check(refused && cumulative.Money==40,"normalized native balance still prevents cumulative overspending");
print("PASS "+checks+" native legacy scene currency checks\n");
