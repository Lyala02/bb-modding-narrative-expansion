// Differential eligibility tests against the installed native selectors. No
// proprietary source is embedded; pass private reference/vanilla as argv[1].
local root=vargv[0],reference=vargv[1],checks=0,roster=[],origin="scenario.paladins";
function check(ok,label){if(!ok)throw label;checks++;}
::Const <- {DLC={Paladins=true}};
::Math <- {rand=function(low,high){return low;}};
::World <- {getPlayerRoster=function(){return {getAll=function(){return roster;}};},Assets={getOrigin=function(){return {getID=function(){return origin;}};}}};
::inherit <- function(path,definition){definition.setdelegate(getroottable());return definition;};
local wrappers={};::NarrativeExpansion <- {MH={hook=function(path,callback){local q={onUpdateScore=null};callback(q);wrappers[path] <- q.onUpdateScore;}}};
dofile(root+"/mod/narrative_expansion_stage1/integration/vanilla_backgrounds.nut");
function actor(id,level,learned=false,trained=false){return {ID=id,Level=level,Learned=learned,Trained=trained,
    getBackground=function(){local a=this;return {getID=function(){return a.ID;}};},getLevel=function(){return this.Level;},
    getFlags=function(){local a=this;return {has=function(key){return a.Learned;}};},
    getSkills=function(){local a=this;return {hasSkill=function(key){return a.Trained;}};}};}
foreach(row in [{Path="apprentice_learns_event",Kind="martial",Teacher="background.hedge_knight",Field="Teacher"},
    {Path="dlc8/apprentice_vs_anatomist_event",Kind="anatomist",Teacher="background.anatomist",Field="Anatomist"},
    {Path="dlc8/apprentice_vs_oathtaker_event",Kind="oathtaker",Teacher="background.paladin",Field="Oathtaker"}]){
    local file="scripts/events/events/"+row.Path,name=split(row.Path,"/").top();dofile(reference+"/"+file+".nut");local native=getroottable()[name];
    foreach(level in [1,3,4,6,11])foreach(teacherLevel in [1,5,6,11])foreach(learned in [false,true])foreach(trained in [false,true])foreach(dlc in [false,true])foreach(rightOrigin in [false,true]){
        ::Const.DLC.Paladins=dlc;origin=rightOrigin ? "scenario.paladins":"scenario.militia";
        local student=actor("background.apprentice",level,learned,trained),teacher=actor(row.Teacher,teacherLevel),other=actor("background.farmhand",1);
        roster=[student,teacher,other];local control={m={Score=0,Apprentice=null,Teacher=null,Anatomist=null,Oathtaker=null}};control.setdelegate(getroottable());native.onUpdateScore.call(control);
        student.ID="background.ne_restored_apprentice";
        local actual={m={Score=0,Apprentice=null,Teacher=null,Anatomist=null,Oathtaker=null}};actual.setdelegate(getroottable());local bound=wrappers[file](native.onUpdateScore.bindenv(actual));bound.call(actual);
        check(actual.m.Score==control.m.Score,"native eligibility parity "+row.Kind);
        check(actual.m.Score==0 || actual.m.Apprentice==student && actual.m[row.Field]==teacher,"real actors bound without ID substitution");
        check(student.getBackground().getID()=="background.ne_restored_apprentice","unique identity preserved");
    }
    // No custom apprentice: the wrapper delegates the native result unchanged.
    roster=[actor("background.apprentice",6),actor(row.Teacher,11),actor("background.farmhand",1)];::Const.DLC.Paladins=true;origin="scenario.paladins";
    local calls=0,marker={m={Score=0}};marker.setdelegate(getroottable());local wrapped=wrappers[file](function(){calls++;this.m.Score=987;return 123;});
    check(wrapped.call(marker)==123 && calls==1 && marker.m.Score==987,"native-only and foreign score contribution unchanged");
}
print("PASS "+checks+" native apprenticeship eligibility comparisons\n");
