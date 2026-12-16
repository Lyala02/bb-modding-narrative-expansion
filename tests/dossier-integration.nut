// Actual consumer adapter/probe against the library's real API and data store.
local project=vargv[0], library=vargv[1], checks=0;
::NEProject <- project;
dofile(project+"/tests/stage1-harness.nut");
::DynamicCharacterDossier <- {};
dofile(library+"/mod/dynamic_character_dossier/core/store.nut");
dofile(library+"/mod/dynamic_character_dossier/core/milestones.nut");
local Store=::DynamicCharacterDossier.Store;
::DynamicCharacterDossier.Characters <- {
    function unwrap(bro){return bro;},
    function get(bro){if(!("data" in bro))bro.data <- Store.newData(bro.uid,3,3,0,0,false);return bro.data;},
    function uid(bro){return bro.uid;},function day(){return 3;},function snapshot(bro){return Store.copy(this.get(bro));}
};
dofile(library+"/mod/dynamic_character_dossier/core/vanilla_memories.nut");
dofile(library+"/mod/dynamic_character_dossier/core/builtin_queries.nut");
dofile(library+"/mod/dynamic_character_dossier/api.nut");
function check(v,m){if(!v)throw "FAIL "+m;checks++;}
::NarrativeExpansion.DossierTest <- false;
dofile(project+"/mod/narrative_expansion_stage1/integration/dossier.nut");
local stranger=::NarrativeExpansion.Registry.Definitions[0];
local bro={uid=1},other={uid=2};
local roster=::World.getPlayerRoster();roster.brothers=[bro,other];
local ctx={actors={stranger=bro},event={ID=stranger.ID},dossier=::NarrativeExpansion.DossierBridge};
stranger.onChoice(ctx,"Help");
check(::Dossier.has(bro,stranger.ID,"Help") && !::Dossier.has(other,stranger.ID),"consumer writes isolated library history");
dofile(project+"/mod/narrative_expansion_stage1/custom/dossier_probe.nut");
local probe=::NarrativeExpansion.Registry.Definitions.top();
local witness=probe.Actors[0].select(ctx);
check(witness==bro,"selector queries public fact");
local gate=probe.Conditions.top();
check(!gate.matches({actors={witness=null}}) && gate.matches({actors={witness=witness}}),"event condition requires dossier witness");
local snapshot=Store.copy(bro.data);bro.data=null;bro.data=Store.restore(snapshot,1);
check(probe.Actors[0].select(ctx)==bro,"query remains true after structured round trip");
local savedAPI=::Dossier;getroottable().rawdelete("Dossier");
check(!::NarrativeExpansion.DossierBridge.available() && ::NarrativeExpansion.DossierBridge.firstWithNarrative(stranger.ID,"Help")==null,"normal consumer tolerates absent library");
::Dossier <- savedAPI;
local deedGate=::NarrativeExpansion.Conditions.DossierMilestone("witness","deaths_companion");
check(!deedGate.matches({actors={witness=bro}}) && !deedGate.matches({actors={witness=other}}),"legendary consumer condition fails before threshold");
bro.data.Counters.kills=200;::DynamicCharacterDossier.Milestones.evaluate(bro.data,0);
check(deedGate.matches({actors={witness=bro}}) && !deedGate.matches({actors={witness=other}}) && !deedGate.matches({actors={witness=null}}),"legendary eligibility uses the public API and one brother's earned fact");
check(::Dossier.hasMilestone(bro,"killer") && ::Dossier.hasMilestone(bro,"seasoned_killer"),"consumer can still query hidden prior ranks");
local completeAPI=::Dossier;
::Dossier={APIVersion=1,get=completeAPI.get,record=completeAPI.record,has=completeAPI.has};
check(::NarrativeExpansion.DossierBridge.available() && ::NarrativeExpansion.DossierBridge.firstWithNarrative(stranger.ID,"Help")==bro,
    "older API1 remains a usable ordinary narrative consumer");
check(!deedGate.matches({actors={witness=bro}}),"optional medal predicate safely fails when older API1 has no medal-query capability");
::Dossier.hasMilestone <- 17;
check(!deedGate.matches({actors={witness=bro}}),"optional medal predicate requires a callable capability");
::Dossier=completeAPI;
print("PASS "+checks+" dossier consumer checks\n");
