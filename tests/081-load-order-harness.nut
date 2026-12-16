// Exercise the real entry point's registration order. Native hooks are omitted;
// their effects are covered separately by source-bound in-game validation.
local root=vargv[0],definitions=[],loaded=[],first=false,count=0;
for(local i=1;i<vargv.len();i++)definitions.push(vargv[i]);
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",Version="0.8.1",TestMode=false,DossierTest=false,PromptTests=false,
    BB={function log(message){},function onceCooldown(){return 0;},function trainingCooldown(){return 0;}}};
local registration=["test_config","core/state_store","core/company_ledger","core/story_ledger","core/ninth_ledger","core/echo_ledger","core/packs","core/technique_ledger","core/conditions","core/effects","core/event_registry","core/event_runner","core/scene_ledger","integration/scenes","integration/scene_effects","integration/scene_records","integration/company_scenes","integration/cross_mod_pilots","custom/event_hooks"];
::IO <- {function enumerateFiles(path){return clone definitions;}};
::include <- function(path){
    if(definitions.find(path)!=null){
        if(!first){if(!("Specialist" in ::NarrativeExpansion.SceneEffects) || !("SongResolve" in ::NarrativeExpansion.SceneEffects))throw "Native content was evaluated before effect registration";first=true;}
        dofile(path);count++;return;
    }
    local prefix="narrative_expansion_stage1/";
    if(path.find(prefix)==0){local short=path.slice(prefix.len());
        if(registration.find(short)!=null){loaded.push(short);dofile(root+"/mod/"+path+".nut");}
    }
};
dofile(root+"/mod/narrative_expansion_stage1/load_dossier.nut");
if(!first || loaded.find("integration/company_scenes")==null)throw "Real native entry point did not register the scene extension";
if(count!=103 || ::NarrativeExpansion.Registry.Definitions.len()!=count)throw "Real native entry point did not load the complete catalogue";
local registered={};foreach(def in ::NarrativeExpansion.Registry.Definitions)registered[def.ID] <- def.ID in registered ? registered[def.ID]+1:1;
foreach(id in ["sapper_recruit","sapper_measure","sapper_finale","bailiff_hire","bailiff_accuse","bailiff_finale","veteran_hire","veteran_rear","veteran_finale","company_intro","company_change","company_end"]){
    local eventID="event.ne_013_"+id;
    if(!(eventID in registered) || registered[eventID]!=1)throw "Real native entry point omitted/duplicated the finite scene: "+eventID;
}
print("PASS 15 native load081 registration checks\n");
