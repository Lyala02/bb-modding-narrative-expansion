// Native Old Craft is independent; old packs retain their real DCD provider.
local N=::NarrativeExpansion;
::include("narrative_expansion_stage1/core/last_due");
N.HasDossier <- "Dossier" in getroottable();
if(N.HasDossier) ::include("narrative_expansion_stage1/load_dossier");
else {
    foreach(file in ["core/state_store","integration/battle_brothers","integration/scene_safety","core/event_registry"])
        ::include("narrative_expansion_stage1/"+file);
    N.SettingsMod <- ::MSU.Class.Mod(N.ID,N.Version,"Narrative Expansion");
    local page=N.SettingsMod.ModSettings.addPage("ContentPacks","Content");
    local status=page.addStringSetting("DCDPacks","Old Craft and camp stories","Available content","Character stories, backgrounds and earned techniques require Dynamic Character Dossier.");
    status.setPersistence(false);status.lock("Install Dynamic Character Dossier to enable character stories on a new campaign.");
}
foreach(file in ["core/old_craft_ledger","content/encounters/old_craft","integration/old_craft_history","integration/old_craft_treatments","integration/old_craft","integration/old_craft_hooks"])
    ::include("narrative_expansion_stage1/"+file);
::include("narrative_expansion_stage1/integration/vanilla_backgrounds");
::include("narrative_expansion_stage1/integration/coffin_knife");
foreach(file in ["content/story_director","core/director_rules","integration/story_context","integration/vignettes","integration/director"])
    ::include("narrative_expansion_stage1/"+file);
::include("narrative_expansion_stage1/integration/story_packs");
foreach(file in ["integration/artifacts","content/artifact_stories","integration/artifact_stories"])
    ::include("narrative_expansion_stage1/"+file);
::logInfo("[NE] OLD_CRAFT_LOADED version="+N.Version+" dossier="+N.HasDossier+" last_form=false");
