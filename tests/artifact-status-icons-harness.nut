// Execute actual effect constructors and the actual artifact catalogue. Native
// inheritance/registration are explicit stand-ins; this is not game acceptance.
local root=vargv[0];
::Const <- {SkillType={StatusEffect=1}};
::NarrativeExpansion <- {MH={hook=function(path,callback){}}};
::inherit <- function(path,definition){
    local m={ID="",Name="",Icon="",Description="",Type=0,IsActive=false,IsStacking=false,IsSerialized=true,IsRemovedAfterBattle=false};
    foreach(key,value in definition.m)m[key] <- value;
    definition.m=m;definition.setdelegate(::getroottable());return definition;
};
dofile(root+"/mod/narrative_expansion_stage1/integration/artifacts.nut");
dofile(root+"/mod/scripts/skills/effects/ne_artifact_effect.nut");
dofile(root+"/mod/scripts/skills/effects/ne_artifact_hollow_king_effect.nut");
dofile(root+"/mod/scripts/skills/effects/ne_artifact_last_breath_effect.nut");
local checks=0;
foreach(key,row in ::NarrativeExpansion.Artifacts.Items){
    ::ne_artifact_effect.create();::ne_artifact_effect.configure(key);
    if(::ne_artifact_effect.m.Icon!="ui/items/"+row.Icon+"_70x70.png")throw "Artifact status icon root: "+key;
    print("STATUS_ICON "+key+" "+::ne_artifact_effect.m.Icon+"\n");checks++;
}
::ne_artifact_hollow_king_effect.create();
if(::ne_artifact_hollow_king_effect.m.Icon!="ui/items/shields/ne_hollow_kings_buckler_70x70.png")throw "Hollow King icon root";
print("STATUS_ICON hollow_king_effect "+::ne_artifact_hollow_king_effect.m.Icon+"\n");checks++;
::ne_artifact_last_breath_effect.create();
if(::ne_artifact_last_breath_effect.m.Icon!="ui/items/accessory/ne_saints_rib_70x70.png")throw "Last Breath icon root";
print("STATUS_ICON last_breath_effect "+::ne_artifact_last_breath_effect.m.Icon+"\n");checks++;
print("ARTIFACT STATUS ICONS PASS "+checks+" constructors\n");
