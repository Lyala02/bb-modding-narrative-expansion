// Execute the actual top-level load decision; mechanical adapters have separate tests.
local root=vargv[0],passed=0;
function check(v,label){if(!v)throw label;passed++;}
local includes=[],pages=[];
::MSU <- {Class={function Mod(id,version,name){return {ModSettings={function addPage(id,title){pages.push(id);return {function addStringSetting(id,value,title,description){return {function setPersistence(v){},function lock(reason){}};}};}}};}}};
::logInfo <- function(message){};
::include <- function(path){includes.push(path);};
foreach(paired in [false,true]){
    ::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",Version="0.9.0"};includes=[];pages=[];
    if(paired)::Dossier <- {APIVersion=1};else if("Dossier" in getroottable())delete ::Dossier;
    dofile(root+"/mod/narrative_expansion_stage1/load.nut");
    check(::NarrativeExpansion.HasDossier==paired,"actual provider presence controls loading");
    check((includes.find("narrative_expansion_stage1/load_dossier")!=null)==paired,"only a real DCD enables legacy catalogue");
    foreach(name in ["core/old_craft_ledger","content/encounters/old_craft","integration/old_craft_history","integration/old_craft_treatments","integration/old_craft","integration/old_craft_hooks"])
        check(includes.find("narrative_expansion_stage1/"+name)!=null,"complete chapter loaded in both modes");
    check((pages.len()==1)==!paired,"without DCD visible settings explain pack availability");
}
print("PASS "+passed+" Old Craft load boundary checks\n");
