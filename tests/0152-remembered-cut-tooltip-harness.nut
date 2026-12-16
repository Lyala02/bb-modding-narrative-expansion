// Production tooltip/config selection; native utility-description shell is an
// explicit fixture. No battle/actor or Echo replay is executed by this test.
local root=vargv[0],checks=0,current=null,configured=null;
function expect(v,label){if(!v)throw label;checks++;}
::Const <- {SkillType={Active=1},SkillOrder={NonTargeted=1}};
::inherit <- function(path,definition){
    foreach(key in ["ID","Name","Description","Icon","IconDisabled","Overlay","Type","Order","IsActive","IsTargeted","ActionPointCost","FatigueCost","IsSerialized"])definition.m[key] <- null;
    return definition;
};
::NarrativeExpansion <- {Echoes={effect=function(actor){return current;}},SwordBalance={snapshot=function(){return configured;}}};
dofile(root+"/mod/scripts/skills/actives/ne_remembered_cut.nut");
local skill=clone ::ne_remembered_cut;skill.m=clone skill.m;skill.Const <- ::Const;skill.create();
skill.getContainer <- function(){return {getActor=function(){return {};}};};
skill.getDefaultUtilityTooltip <- function(){return [{id=1,type="title",text=skill.m.Name},{id=2,type="description",text=skill.m.Description}];};
expect(skill.m.Description.find("Repeat your sword attacks") == 0 && skill.m.Description.find("fresh hit rolls")!=null && skill.m.Description.find("cannot move, rotate, be displaced or stunned")!=null,"native body leads with the repeated attacks and keeps fresh rolls/full anchor restrictions");
expect(skill.m.ActionPointCost==0 && skill.m.FatigueCost==15,"native AP/Fatigue costs unchanged");
foreach(row in [
    {Uses=1,Recorded=0,Accuracy=100,Outside=false,Words="1 use / battle; 0 attacks recorded",AccuracyWords="Normal hit chance"},
    {Uses=1,Recorded=1,Accuracy=50,Outside=false,Words="1 use / battle; 1 attack recorded",AccuracyWords="50% of normal Melee Skill"},
    {Uses=2,Recorded=2,Accuracy=150,Outside=false,Words="2 uses / battle; 2 attacks recorded",AccuracyWords="150% of normal Melee Skill"},
    {Uses=3,Recorded=1,Accuracy=0,Outside=false,Words="3 uses / battle; 1 attack recorded",AccuracyWords="0% of normal Melee Skill"},
    {Uses=1,Recorded=0,Accuracy=100,Outside=true,Words="1 use / battle; 0 attacks recorded",AccuracyWords="Normal hit chance"},
    {Uses=2,Recorded=0,Accuracy=75,Outside=true,Words="2 uses / battle; 0 attacks recorded",AccuracyWords="75% of normal Melee Skill"}
]){
    configured={EchoAccuracy=row.Accuracy,Activations=row.Uses,EchoDamage=100,ActivationFatigue=15,SuppressZoneOfControl=true};
    current=row.Outside ? null:{m={InBattle=true,Config=configured,State={Records=array(row.Recorded)}}};
    local rows=skill.getTooltip(),byID={};foreach(entry in rows)byID[entry.id] <- entry;
    expect(byID[11].text==row.AccuracyWords && byID[11].icon=="ui/icons/melee_skill.png","accuracy row describes native skill multiplier, not guaranteed hits");
    expect(byID[12].text==row.Words,"use and recorded-attack counts have correct singular/plural");
    expect(byID[10].text=="100% Echo damage" && byID[13].text=="No zone of control while anchored." && rows.len()==6,"damage and zone-of-control rules retained");
    print("CUT_TOOLTIP\t"+row.Uses+"\t"+row.Recorded+"\t"+row.Accuracy+"\t"+byID[11].text+"\t"+byID[12].text+"\n");
}
print("PASS "+checks+" Remembered Cut tooltip0152 checks\n");
