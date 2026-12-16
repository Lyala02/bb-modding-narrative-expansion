::NarrativeExpansion <- {
    ID = "mod_narrative_expansion_stage1",
    Version = "0.18.1",
    TestMode = false,
    PromptTests = false,
    DossierTest = false,
    MH = null
};
::include("narrative_expansion_stage1/test_config");
::NarrativeExpansion.MH = ::Hooks.register(
    ::NarrativeExpansion.ID, ::NarrativeExpansion.Version,
    "Narrative Expansion"
);
::NarrativeExpansion.MH.require("mod_modern_hooks >= 0.6.0", "mod_msu >= 1.9.0");
::NarrativeExpansion.MH.conflictWith("mod_dynamic_character_dossier < 0.10.4");
::NarrativeExpansion.MH.queue(">mod_msu", ">mod_dynamic_character_dossier", ">mod_dynamic_company_profile", ">mod_old_exchange", function() {
    ::include("narrative_expansion_stage1/load");
});
