// Reuse Stage 1 fixtures and real vanilla screen routing; do not emulate the engine.
local project = vargv[0];
::NEProject <- project;
dofile(project + "/tests/stage1-harness.nut");
local checks = 0;
local assert = function(ok, message) { if (!ok) throw message; checks++; };
local rejects = function(callback) { try { callback(); } catch (error) { return true; } return false; };
::NELogs <- [];
::logInfo = function(message) { ::NELogs.push(message); };
dofile("C:/path/to/.../reference/vanilla/scripts/tools/tag_collection.nut");
::makeTags <- function() { local tags = clone ::tag_collection; tags.m = {}; return tags; };
::testStash <- {
    items = [], capacity = 2,
    function getItems() {return this.items;},
    function hasEmptySlot() {return this.items.len() < this.capacity;},
    function getNumberOfEmptySlots() {return this.capacity-this.items.len();},
    function add(item) {if (!this.hasEmptySlot()) return null; this.items.push(item); return this.items.len() - 1;}
};
::World.Assets.getStash = function() {return ::testStash;};
::makeNarrativeEvent <- function(definition) {
    local event = clone ::ne_narrative_event; event.m = clone event.m;
    event.buildText <- function(text) {return text;};
    event.create(); event.configure(definition);
    return event;
};
getroottable()["new"] = function(path) {
    if (path == "scripts/events/ne_narrative_event") {
        local event = clone ::ne_narrative_event; event.m = clone event.m;
        event.buildText <- function(text) {return text;}; event.create(); return event;
    }
    if (path == "scripts/items/weapons/shortsword") return {
        flags = ::makeTags(),
        function getFlags() {return this.flags;},
        function getID() {return "weapon.shortsword";},
        function getIcon() {return "weapons/melee/sword_01_70x70.png";},
        function getName() {return ::NarrativeExpansion.BB.itemName(this, "Shortsword");}
    };
    if (path != "scripts/skills/traits/ne_stage1_ruthless_trait") throw "Unknown test script: " + path;
    return {m = {ID = "trait.ne_stage1_ruthless"}, function getName() {return "Ruthless";}, function getIcon() {return "ui/traits/trait_icon_42.png";}};
};
local reset = function() {
    ::World.Flags = ::makeFlags(); ::World.roster.brothers = [::makeBrother(), ::makeBrother()];
    ::World.roster.brothers[1].name = "Second Brother";
    ::World.clock.Days = 2; ::World.State.paused = false; ::World.State.player.travelling = true;
    ::World.Assets.medicine = 10; ::World.Assets.money = 1000; ::World.Assets.maximum = 20;
    ::World.Assets.origin.id = "scenario.southern_mercenaries";
    ::testStash.items = []; ::testStash.capacity = 2; ::NELogs.clear();
};
try {
    dofile(project + "/mod/narrative_expansion_stage1/content/events/02_resolve_drill.nut");
    dofile(project + "/mod/narrative_expansion_stage1/content/events/03_keepsake_blade.nut");
    local N = ::NarrativeExpansion;
    local registry = N.Registry;
    assert(registry.Definitions.len() == 3 && registry.active().len() == 1, "Release should expose only Stranger");
    N.TestMode = true;
    assert(registry.active().len() == 3, "Test mode should expose all three events");
    assert(rejects(function() {registry.register(registry.Definitions[0]);}), "Duplicate ID should fail");
    local bad = clone registry.Definitions[0]; bad.ID = "event.test_duplicate_prefix";
    assert(rejects(function() {registry.register(bad);}), "Duplicate state prefix should fail");
    assert(rejects(function() {registry.register({});}), "Incomplete definition should fail");
    bad = clone registry.Definitions[0]; bad.ID = "event.invalid_choices"; bad.StatePrefix = "Test.Invalid";
    bad.Choices = [registry.Definitions[0].Choices[0], registry.Definitions[0].Choices[0]];
    assert(rejects(function() {registry.register(bad);}), "Duplicate choice should fail");
    bad = clone registry.Definitions[0]; bad.ID = "event.invalid_weight"; bad.StatePrefix = "Test.Weight"; bad.Weight = "30";
    assert(rejects(function() {registry.register(bad);}), "Invalid weight type should fail");
    bad = clone registry.Definitions[0]; bad.ID = "event.invalid_actor"; bad.StatePrefix = "Test.Actor";
    bad.Actors = [{ID = "a", select = false}];
    assert(rejects(function() {registry.register(bad);}), "Invalid actor should fail");
    reset();
    local drill = registry.Definitions[1]; local blade = registry.Definitions[2];
    local first = ::makeNarrativeEvent(drill); local second = ::makeNarrativeEvent(drill);
    N.PromptTests = false;
    local stranger = ::makeNarrativeEvent(registry.Definitions[0]);
    stranger.onUpdateScore(); assert(stranger.getScore() == 30, "Normal scheduler must retain Stranger weight");
    first.onUpdateScore(); assert(first.getScore() == 0, "Normal scheduler must exclude technical spikes");
    N.PromptTests = true;
    first.onUpdateScore(); assert(first.getScore() == 0, "Later test event entered random pool before Stranger completed");
    ::World.Flags.set("NEStage1.Stranger.Completed", true);
    first.onUpdateScore(); assert(first.getScore() == 10, "Next test event stayed blocked after Stranger completed");
    ::World.Flags.set("NEStage1.Stranger.Completed", false);
    first.m.NEActors.sample <- true;
    assert(!("sample" in second.m.NEActors), "Event instance actors leaked");
    assert(first.m.Screens != second.m.Screens, "Event screen arrays leaked");
    first.onUpdateScore();
    ::World.roster.brothers[0].skills.add(::new("scripts/skills/traits/ne_stage1_ruthless_trait"));
    first.fire();
    assert(first.m.NEActors.learner == ::World.roster.brothers[1], "Actors should refresh at fire time");
    assert(::NELogs.top().find("EVENT_SHOWN") != null, "Prompt diagnostics missing");
    first.processInput(0);
    assert(::World.roster.brothers[1].skills.hasSkill("trait.ne_stage1_ruthless"), "Trait spike did not add trait");
    assert(::World.roster.brothers[1].flags.get("NEStage2A.Drilled"), "Character state missing");
    assert(::World.Flags.get("NEStage2A.ResolveDrill.Outcome") == "trained", "Trait outcome missing");
    assert(!::World.Flags.get("NEStage1.Stranger.Completed"), "Event state prefixes collide");
    local logCount = ::NELogs.len(); first.setScreen(first.getScreen("Train"));
    assert(::NELogs.len() == logCount + 1, "Duplicate choice should only log its guard");
    reset(); first = ::makeNarrativeEvent(drill); first.fire(); first.processInput(1);
    assert(!::World.roster.brothers[0].skills.hasSkill("trait.ne_stage1_ruthless"), "Skip added trait");
    assert(::World.Flags.get("NEStage2A.ResolveDrill.Outcome") == "skipped", "Skip outcome missing");
    reset(); first = ::makeNarrativeEvent(blade); first.fire(); first.processInput(0);
    assert(::testStash.items.len() == 1, "Stash index zero incorrectly treated as failure");
    local item = ::testStash.items[0];
    assert(item.getName() == "Roadkeeper", "Persistent display name not applied");
    assert(item.flags.get("NEStage2A.Keepsake"), "Custom onChoice history missing");
    assert(::World.Flags.get("NEStage2A.KeepsakeBlade.Outcome") == "kept", "Item outcome missing");
    first.setScreen(first.getScreen("Keep")); assert(::testStash.items.len() == 1, "Item effect duplicated");
    // Round-trip real vanilla tag serialization, without pretending this is a game-save test.
    local stream = {values = [], position = 0};
    foreach (suffix in ["U16", "U8", "I32", "F32", "Bool", "String"]) {
        stream["write" + suffix] <- function(value) {this.values.push(value);};
        stream["read" + suffix] <- function() {return this.values[this.position++];};
    }
    item.flags.onSerialize(stream); local loaded = ::makeTags(); loaded.onDeserialize(stream);
    assert(loaded.get("NarrativeExpansion.DisplayName") == "Roadkeeper" && loaded.get("NEStage2A.Keepsake"), "Vanilla item tag serialization lost state");
    reset(); ::testStash.capacity = 0; first = ::makeNarrativeEvent(blade); first.fire();
    assert(first.m.ActiveScreen.Options.len() == 1, "Full stash should hide Keep");
    first.processInput(0);
    assert(::testStash.items.len() == 0 && ::World.Flags.get("NEStage2A.KeepsakeBlade.Outcome") == "left", "Filtered choice index selected wrong effect");
    local state = N.StateStore.scope(::World.Flags, "Test.");
    state.set("Count", 3); assert(state.get("Count") == 3 && !::World.Flags.get("Count"), "State scope failed");
    assert(rejects(function() {state.set("Bad", {});}), "Non-scalar state should fail");
    reset(); bad = clone blade; bad.Choices = [clone blade.Choices[0]];
    local attempts = 0;
    bad.Choices[0].Effects = [{Name = "Broken", function preflight(ctx,plan) {}, function apply(ctx) {attempts++; throw "deliberate fixture failure";}}];
    first = ::makeNarrativeEvent(bad); first.fire();
    assert(first.processInput(0) && first.m.ActiveScreen.Options[0].Event==first, "Effect failure must retain a bound close button");
    assert(::World.Flags.get("NEStage2A.KeepsakeBlade.Completed") && ::World.Flags.get("NEStage2A.KeepsakeBlade.ChoiceStatus")=="interrupted", "Failed effect needs a saved terminal interruption");
    assert(::NELogs.top().find("CHOICE_ABORTED") != null, "Failed effect diagnostics missing");
    first.setScreen(first.getScreen("Keep")); assert(attempts == 1, "Failed activation was replayed");
    print("PASS " + checks + " architecture checks (real screen routing and tag serialization; native services substituted).\n");
} catch (error) { print("FAIL architecture: " + error + "\n"); exit(1); }
