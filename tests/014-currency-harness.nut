// Crown transactions must survive the native F32 save format exactly.
local root=vargv[0],checks=0;
local check=function(ok,label){if(!ok)throw label;checks++;};
::NarrativeExpansion <- {};
::World <- {Assets={Value=1000,getMoney=function(){return this.Value;},getMedicine=function(){return 0;},getArmorParts=function(){return 0;},getAmmo=function(){return 0;},getFood=function(){return 0;}}};
local N=::NarrativeExpansion;
dofile(root+"/mod/narrative_expansion_stage1/integration/scene_safety.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/deed_reactions.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/scene_effects.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/old_craft.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/company_pay.nut");
local cases=[{Money=16777216,Delta=1},{Money=16777218,Delta=-1},{Money=16777217,Delta=-1},{Money=2147483520,Delta=1},{Money=2147483520,Delta=-1}];
foreach(row in cases)foreach(kind in ["shared","reaction","resource"]){
    local plan={Money=row.Money},failed=false;::World.Assets.Value=row.Money;
    try{
        if(kind=="shared")N.SceneSafety.checkMoney(plan,row.Delta);
        else if(kind=="reaction")N.Reactions.checkMoney(plan,row.Delta);
        else N.SceneEffects.Resource.preflight({},plan,{resource="crowns",amount=row.Delta});
    }catch(e){failed=true;}
    check(failed,"unsafe F32 "+kind+" transaction must refuse");
    check(plan.Money==row.Money && ::World.Assets.Value==row.Money,"refused transaction changes no balance");
}
foreach(row in [{Money=1000.0,Delta=-150},{Money=0,Delta=20},{Money=16777216,Delta=2},{Money=16777218,Delta=-2},{Money=2147483520,Delta=-128}]){
    local plan={Money=row.Money};N.SceneSafety.checkMoney(plan,row.Delta);
    check(plan.Money==row.Money+row.Delta && plan.Money.tofloat().tointeger()==plan.Money,"representable transaction remains usable");
}
::World.Flags <- {get=function(key){return 1;}};
N.CompanyPay.quotePrefix=function(ctx){return "Fixture.";};
foreach(value in [16777218,2147483520]){
    ::World.Assets.Value=value;
    check(!N.OldCraft.canPay(1),"Old Craft does not offer a rounded payment");
    check(!N.CompanyPay.canBonus({}),"company bonus does not offer a rounded payment");
}
::World.Assets.Value=1000.0;
check(N.OldCraft.canPay(1) && N.OldCraft.canPay(0),"ordinary and zero-crown Old Craft requirements remain usable");
check(N.CompanyPay.canBonus({}),"ordinary company bonus remains usable");
print("PASS "+checks+" currency014 exact-save checks\n");
