// Optional MSU UI; neither events nor narrative persistence depend on MSU.
local N = ::NarrativeExpansion;
if ("MSU" in getroottable()) {
    if (!("SettingsMod" in N)) N.SettingsMod <- ::MSU.Class.Mod(N.ID, N.Version, "Narrative Expansion");
    if (N.TestMode) {
        local page = N.SettingsMod.ModSettings.addPage("Testing");
        local setting = page.addBooleanSetting("PromptTests", false, "Prompt test events",
            "On: promptly test registered events in order; an unmet earlier event can hold later ones. Off: normal random scheduling for Stranger and eligible deed encounters. DossierTest instead isolates the rescue and remembered-kindness proof.");
        // Do not carry a temporary test switch into the next game launch.
        // MSU may restore it from a save; check the setting after loading.
        setting.setPersistence(false);
        setting.addBeforeChangeCallback(function(value) {
            ::NarrativeExpansion.PromptTests = value;
            ::NarrativeExpansion.BB.log("TEST_CONTROL prompt_tests=" + value);
        });
        // Read the actual setting; never reset a user's restored campaign value.
        N.PromptTests = setting.getValue();
        N.BB.log("TEST_CONTROL available=MSU prompt_tests=" + N.PromptTests);
    }
}
