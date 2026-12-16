local project=vargv[0],checks=0;
::NarrativeExpansion <- {};
dofile(project+"/mod/narrative_expansion_stage1/core/technique_ledger.nut");
::Math <- {function max(a,b){return a>b?a:b;},function ceil(v){return ::ceil(v);},function round(v){return ::floor(v+0.5);}};
::Const <- {ProjectileType={None=0,Arrow=1},SkillType={None=0,Special=1,Active=2},SkillOrder={Any=0,VeryLast=999,UtilityTargeted=10,RangedTargeted=20,OffensiveTargeted=30},Combat={WeaponSpecFatigueMult=0.75},UI={Color={PositiveValue="#0f0",NegativeValue="#f00"}}};
::Const.Injury <- {PiercingBody=[],PiercingHead=[]};
dofile((vargv.len()>1 ? vargv[1] : "C:/path/to/.../reference/vanilla")+"/scripts/skills/skill.nut");
::inherit <- function(path,body){local own=body.m;body.m=clone ::skill.m;foreach(key,value in own)body.m[key] <- value;body.setdelegate(::skill);return body;};
::skill.setdelegate(getroottable());
dofile(project+"/mod/scripts/skills/effects/ne_earned_technique_effect.nut");
dofile((vargv.len()>1 ? vargv[1] : "C:/path/to/.../reference/vanilla")+"/scripts/skills/actives/knock_back.nut");
dofile((vargv.len()>1 ? vargv[1] : "C:/path/to/.../reference/vanilla")+"/scripts/skills/actives/aimed_shot.nut");
local native=::skill,check=function(ok,msg){if(!ok)throw "FAIL "+msg;checks++;};
local props={FatigueOnSkillUse=0,FatigueEffectMult=1.0,SkillCostAdjustments=[],IsSpecializedInBows=false,IsProficientWithShieldSkills=false};
local actor={function getCurrentProperties(){return props;}};
local container={skills=[],function getActor(){return actor;},function query(type,all,hidden){return this.skills;}};
local effect=clone ::ne_earned_technique_effect;effect.m=clone effect.m;effect.getContainer <- function(){return container;};effect.create();
foreach(id in ["shield_drill","bow_routine"]){
    effect.configure({ID=id,Status="earned",Day=8,Source="mod_narrative_expansion_stage1:"+id,TeacherUID=1});
    local skill=clone(id=="shield_drill" ? ::knock_back : ::aimed_shot);skill.m=clone skill.m;skill.create();skill.m.Container=container;
    skill.getActionPointCost <- function(){return 4;};
    skill.isAffordableBasedOnAPPreview <- function(){return true;};skill.isAffordableBasedOnFatiguePreview <- function(){return true;};
    skill.m.Item={function getRangeMax(){return 6;},function getAdditionalAccuracy(){return 0;}};container.skills=[skill];
    foreach(mastered in [false,true])foreach(multiplier in [1.0,0.8])foreach(adjust in [0,-1]){
        props.FatigueEffectMult=multiplier;props.FatigueOnSkillUse=adjust;
        for(local repeat=0;repeat<20;repeat++){
            // Actual MSU resets the derived raw cost before each cycle.
            skill.m.FatigueCost=20;props.IsSpecializedInBows=mastered;props.IsProficientWithShieldSkills=mastered;skill.onAfterUpdate(props);
            effect.onAfterUpdate(props);
            local raw=20-::NarrativeExpansion.TechniqueLedger.definition(id).Reduction;
            local expected=::Math.max(0,::Math.ceil(raw*skill.m.FatigueCostMult*multiplier)+adjust);
            check(skill.m.FatigueCost==raw && skill.getFatigueCost()==expected,"recomputed native cost composes exactly once");
            check(skill.getCostString().find("]"+expected+" Fatigue")!=null,"native displayed and actual fatigue cost agree");
        }
    }
    skill.m.FatigueCost=1;effect.onAfterUpdate(props);check(skill.m.FatigueCost==0,"raw reduction floored at zero");
    skill.m.ID="actives.shieldwall";skill.m.FatigueCost=20;effect.onAfterUpdate(props);check(skill.m.FatigueCost==20,"other skill costs untouched");
}
print("PASS "+checks+" NE0.6 native displayed/actual cost checks\n");
