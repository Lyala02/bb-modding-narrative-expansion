foreach (file in ["core/state_store", "core/company_ledger", "core/story_ledger", "core/ninth_ledger", "core/echo_ledger", "core/packs", "core/technique_ledger", "core/conditions", "core/effects", "core/event_registry",
    "core/event_runner", "integration/battle_brothers", "integration/scene_safety", "core/scene_ledger", "integration/scenes", "integration/scene_effects", "integration/company_scenes", "integration/scene_records", "integration/cross_mod_pilots", "integration/observed_rivals", "custom/event_hooks"])
    ::include("narrative_expansion_stage1/" + file);
local files = ::IO.enumerateFiles("narrative_expansion_stage1/content/events/");
files.sort();
foreach (file in files) ::include(file);
::include("narrative_expansion_stage1/integration/dossier");
::include("narrative_expansion_stage1/integration/deed_reactions");
::include("narrative_expansion_stage1/integration/modules");
::include("narrative_expansion_stage1/content/rewards");
::include("narrative_expansion_stage1/integration/stories");
::include("narrative_expansion_stage1/integration/ninth");
::include("narrative_expansion_stage1/integration/echoes");
::include("narrative_expansion_stage1/integration/echo_markers");
::include("narrative_expansion_stage1/integration/backgrounds");
::include("narrative_expansion_stage1/integration/personal_lives");
::include("narrative_expansion_stage1/integration/company_lives");
::include("narrative_expansion_stage1/integration/company_support");
::include("narrative_expansion_stage1/integration/company_pay");
::include("narrative_expansion_stage1/integration/techniques");
::include("narrative_expansion_stage1/core/mirror_ledger");
::include("narrative_expansion_stage1/content/encounters/third_witness");
::include("narrative_expansion_stage1/integration/reflections");
::include("narrative_expansion_stage1/integration/mirror");
::include("narrative_expansion_stage1/integration/mirror_rewards");
::include("narrative_expansion_stage1/integration/mirror_hooks");
::include("narrative_expansion_stage1/integration/test_controls");
if(::NarrativeExpansion.TestMode)::include("narrative_expansion_stage1/integration/test_060");
::include("narrative_expansion_stage1/integration/hooks");
if(::NarrativeExpansion.TestMode) ::include("narrative_expansion_stage1/integration/native_batch");
::NarrativeExpansion.BB.log("MOD_LOADED version=" + ::NarrativeExpansion.Version
    + " test_mode=" + ::NarrativeExpansion.TestMode
    + " definitions=" + ::NarrativeExpansion.Registry.Definitions.len());
