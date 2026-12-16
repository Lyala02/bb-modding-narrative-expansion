// Load every generated definition with the real registry, without simulating the game.
local project=vargv[0];
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",TestMode=false};
try {
    foreach (module in ["core/technique_ledger","core/conditions","core/effects","core/event_registry","integration/scenes","integration/scene_effects","integration/company_scenes","custom/event_hooks"])
        dofile(project + "/mod/narrative_expansion_stage1/" + module + ".nut");
    for (local i=1; i<vargv.len(); i++) dofile(vargv[i]);
    local count=::NarrativeExpansion.Registry.Definitions.len();
    if (count!=vargv.len()-1 || count==0) throw "Generated registration count mismatch";
    print("PASS " + count + " compiled definitions loaded through real registry.\n");
} catch (error) {print("FAIL compiled registration: " + error + "\n");}
