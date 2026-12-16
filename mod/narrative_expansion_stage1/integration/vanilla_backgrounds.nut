// Extend the three native apprenticeship selectors. Native screens, effects,
// learned flags, manager cooldowns and DCD observers remain the original ones.
// Actual background IDs, actors and shared roster contents are never changed.
local N=::NarrativeExpansion;
N.NativeBackgrounds <- {
    function apprentice(bro){return ["background.apprentice","background.ne_restored_apprentice"].find(bro.getBackground().getID())!=null;},
    function updateLesson(event,kind){
        local brothers=::World.getPlayerRoster().getAll(),hasRestored=false;
        foreach(bro in brothers)if(bro.getBackground().getID()=="background.ne_restored_apprentice")hasRestored=true;
        if(!hasRestored)return;
        if(kind=="martial" && brothers.len()<3)return;
        if(kind!="martial" && (!("Paladins" in ::Const.DLC) || !::Const.DLC.Paladins))return;
        if(kind=="oathtaker" && ::World.Assets.getOrigin().getID()!="scenario.paladins")return;
        local students=[],teachers=[];
        foreach(bro in brothers){
            local id=bro.getBackground().getID();
            if(kind=="martial"){
                if(this.apprentice(bro) && bro.getLevel()>3 && !bro.getFlags().has("learned"))students.push(bro);
                if(bro.getLevel()>=6 && ["background.swordmaster","background.old_swordmaster","background.retired_soldier","background.hedge_knight","background.sellsword"].find(id)!=null)teachers.push(bro);
            }else if(kind=="anatomist"){
                if(this.apprentice(bro) && !bro.getFlags().has("learnedFromAnatomist") && !bro.getSkills().hasSkill("effects.trained"))students.push(bro);
                else if(id=="background.anatomist")teachers.push(bro);
            }else{
                if(this.apprentice(bro) && !bro.getFlags().has("learnedFromOathtaker"))students.push(bro);
                else if(id=="background.paladin")teachers.push(bro);
            }
        }
        if(students.len()==0 || teachers.len()==0)return;
        event.m.Apprentice=students[::Math.rand(0,students.len()-1)];
        event.m[kind=="martial" ? "Teacher":kind=="anatomist" ? "Anatomist":"Oathtaker"]=teachers[::Math.rand(0,teachers.len()-1)];
        event.m.Score=(students.len()+teachers.len())*3;
    }
};
N.MH.hook("scripts/events/events/apprentice_learns_event",function(q){
    q.onUpdateScore=@(__original)function(){local result=__original();::NarrativeExpansion.NativeBackgrounds.updateLesson(this,"martial");return result;};
});
if("DLC" in ::Const && "Paladins" in ::Const.DLC && ::Const.DLC.Paladins){
    foreach(entry in [{Path="apprentice_vs_anatomist_event",Kind="anatomist"},{Path="apprentice_vs_oathtaker_event",Kind="oathtaker"}]){
        local kind=entry.Kind;
        N.MH.hook("scripts/events/events/dlc8/"+entry.Path,function(q){
            q.onUpdateScore=@(__original)function(){local result=__original();::NarrativeExpansion.NativeBackgrounds.updateLesson(this,kind);return result;};
        });
    }
}
