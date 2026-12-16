// Standalone Squirrel tests of the real event using vanilla event screen routing.
// Native game services are substituted; these tests do not prove in-game persistence.
local project = "NEProject" in getroottable() ? ::NEProject : vargv[0];
local checks = 0;
::check <- function(_condition, _message) {
    if (!_condition) throw _message;
};
::makeFlags <- function() {
    return {
        values = {},
        function get(_key) { return _key in this.values ? this.values[_key] : false; },
        function has(_key) { return _key in this.values; },
        function set(_key, _value) { this.values[_key] <- _value; }
    };
};
::NarrativeExpansion <- {
    TestMode = false,
    PromptTests = true,
    CompletedFlag = "NEStage1.Stranger.Completed",
    OutcomeFlag = "NEStage1.Stranger.Outcome",
    DayFlag = "NEStage1.Stranger.Day",
    MinimumDay = 2,
    function log(_message) {},
    function snapshot(_phase) {}
};
::Const <- { SkillType = {Trait = 1}, SkillOrder = {Trait = 1} };
::Time <- { function getVirtualTimeF() { return 500.0; } };
::logError <- function(_message) { throw _message; };
::logInfo <- function(_message) {};
::makeBrother <- function() {
    return {
        name = "Test Brother", title = "", hired = false, alive = true,
        flags = ::makeFlags(),
        skills = {
            entries = {},
            function hasSkill(_id) { return _id in this.entries; },
            function add(_skill) { this.entries[_skill.m.ID] <- _skill; }
        },
        background = {
            id = "background.farmhand", m = {},
            function getID() { return this.id; },
            function getIcon() { return "ui/backgrounds/background_32.png"; },
            function buildDescription(_final) {}
        },
        function getName() { return this.name + " " + this.title; },
        function isAlive() {return this.alive;},
        function setName(_name) { this.name = _name; },
        function setTitle(_title) { this.title = _title; },
        function getFlags() { return this.flags; },
        function getSkills() { return this.skills; },
        function getBackground() { return this.background; },
        function getImagePath() { return "test-portrait"; },
        function getItems() { return {function getAllItems() {return [];}}; },
        function onHired() { this.hired = true; },
        function setStartValuesEx(_backgrounds) {
            ::check(_backgrounds[0] == "ne_stage1_roadside_stranger_background", "Recruit uses wrong background path");
            this.background.id = "background.ne_stage1_roadside_stranger";
        }
    };
};
::World <- {
    Flags = ::makeFlags(),
    clock = {Days = 2, SecondsPerDay = 86400},
    State = {
        paused = false,
        player = {travelling = true, function hasPath() {return this.travelling;}},
        function isPaused() {return this.paused;},
        function getCombatStartTime() {return 0;},
        function getPlayer() {return this.player;}
    },
    Assets = {
        medicine = 10, money = 1000, maximum = 20,
        origin = {id = "scenario.southern_mercenaries", function getID() {return this.id;}},
        function getMedicine() {return this.medicine;},
        function addMedicine(_delta) {this.medicine += _delta;},
        function getMoney() {return this.money;},
        function addMoney(_delta) {this.money += _delta;},
        function getBrothersMax() {return this.maximum;},
        function getOrigin() {return this.origin;}
        function getStash() {return {function getItems() {return [];}, function hasEmptySlot() {return true;},function getNumberOfEmptySlots(){return 1;}};}
    },
    roster = {
        brothers = [],
        function getAll() {return clone this.brothers;},
        function getSize() {return this.brothers.len();},
        function add(_brother) {this.brothers.push(_brother);}
    },
    temporary = {
        brothers = [],
        function getAll(){return clone this.brothers;},
        function remove(bro){local index=this.brothers.find(bro);if(index!=null)this.brothers.remove(index);},
        function create(_path) {
            ::check(_path == "scripts/entity/tactical/player", "Wrong recruit class");
            local bro = ::makeBrother(); this.brothers.push(bro); return bro;
        },
        function clear() {this.brothers.clear();}
    },
    function getTime() {return this.clock;},
    function getPlayerRoster() {return this.roster;},
    function getTemporaryRoster() {return this.temporary;}
};
::inherit <- function(_path, _body) {
    local parentPrototype = ::event;
    local result = clone _body;
    result.setdelegate(parentPrototype);
    result.m = clone parentPrototype.m;
    foreach (key, value in _body.m) result.m[key] <- value;
    result.m.Screens = [];
    return result;
};
getroottable()["new"] <- function(_path) {
    ::check(_path == "scripts/skills/traits/ne_stage1_ruthless_trait", "Wrong trait class");
    return {m = {ID = "trait.ne_stage1_ruthless"}, function getName() {return "Ruthless";}, function getIcon() {return "ui/traits/trait_icon_42.png";}};
};
try {
    dofile("C:/path/to/.../reference/vanilla/scripts/events/event.nut");
    ::event.setdelegate(getroottable());
    foreach (module in ["core/state_store", "core/conditions", "core/effects", "core/event_registry", "core/event_runner", "integration/battle_brothers", "integration/scene_safety", "custom/event_hooks", "content/events/01_stranger"])
        dofile(project + "/mod/narrative_expansion_stage1/" + module + ".nut");
    dofile(project + "/mod/scripts/events/ne_narrative_event.nut");
    local makeEvent = function() {
        local event = clone ::ne_narrative_event;
        event.m = clone event.m;
        event.m.Screens = [];
        event.buildText <- function(_text) {return _text;};
        event.create();
        event.configure(::NarrativeExpansion.Registry.Definitions[0]);
        foreach (screen in event.m.Screens) screen.setdelegate(getroottable());
        return event;
    };
    local reset = function() {
        ::World.Flags = ::makeFlags(); ::World.roster.brothers = [::makeBrother()];
        ::World.temporary.clear(); ::World.clock.Days = 2;
        ::World.State.paused = false; ::World.State.player.travelling = true;
        ::World.Assets.medicine = 10; ::World.Assets.money = 1000;
        ::World.Assets.maximum = 20; ::World.Assets.origin.id = "scenario.southern_mercenaries";
    };
    reset(); local event = makeEvent();
    ::World.clock.Days = 1; event.onUpdateScore(); check(event.getScore() == 0, "Minimum day not enforced"); checks++;
    ::World.clock.Days = 2; ::World.State.paused = true; event.onUpdateScore(); check(event.getScore() == 0, "Pause not enforced"); checks++;
    ::World.State.paused = false; ::World.State.player.travelling = false; event.onUpdateScore(); check(event.getScore() == 0, "Travel not enforced"); checks++;
    ::World.State.player.travelling = true; event.onUpdateScore(); check(event.getScore() == 30, "Eligible score missing"); checks++;
    event.fire(); check(event.m.ActiveScreen.Options.len() == 3, "Expected all three choices"); checks++;
    check(event.processInput(0), "Help did not reach result screen");
    check(event.m.ActiveScreen.ID == "Help", "Wrong help result");
    check(::World.Assets.medicine == 8 && ::World.Assets.money == 1000, "Wrong help resource delta"); checks++;
    check(::World.roster.getSize() == 2 && ::World.temporary.brothers.len() == 0, "Recruit transfer failed"); checks++;
    local recruit = ::World.roster.brothers[1];
    check(recruit.hired && recruit.getFlags().get("NEStage1.Rescued"), "Recruit history/hire missing"); checks++;
    check(::World.Flags.get(::NarrativeExpansion.OutcomeFlag) == "helped", "Help outcome not stored"); checks++;
    event.onUpdateScore(); check(event.getScore() == 0 && event.getBlockReason() == "already_completed", "Once-only flag not enforced"); checks++;
    event.setScreen(event.getScreen("Help")); check(::World.roster.getSize() == 2 && ::World.Assets.medicine == 8, "Help effect applied twice"); checks++;
    check(!event.processInput(0), "Result did not close"); checks++;
    reset(); event = makeEvent(); event.fire(); event.processInput(1);
    check(event.m.ActiveScreen.ID == "Rob" && ::World.Assets.money == 1150 && ::World.Assets.medicine == 10, "Wrong robbery resources"); checks++;
    check(::World.roster.brothers[0].getSkills().hasSkill("trait.ne_stage1_ruthless"), "Robbery trait missing"); checks++;
    check(::World.Flags.get(::NarrativeExpansion.OutcomeFlag) == "robbed", "Robbery outcome missing"); checks++;
    event.setScreen(event.getScreen("Rob")); check(::World.Assets.money == 1150, "Robbery effect applied twice"); checks++;
    reset(); event = makeEvent(); event.fire(); event.processInput(2);
    check(event.m.ActiveScreen.ID == "Leave" && ::World.Assets.money == 1000 && ::World.Assets.medicine == 10 && ::World.roster.getSize() == 1, "Leave changed mechanics"); checks++;
    check(::World.Flags.get(::NarrativeExpansion.OutcomeFlag) == "left", "Leave outcome missing"); checks++;
    reset(); ::World.Assets.medicine = 1; event = makeEvent(); event.fire(); check(event.m.ActiveScreen.Options.len() == 2, "Help offered without medicine"); checks++;
    reset(); ::World.Assets.maximum = 1; event = makeEvent(); event.fire(); check(event.m.ActiveScreen.Options.len() == 2, "Help offered with full roster"); checks++;
    reset(); ::World.Assets.origin.id = "scenario.manhunters"; event = makeEvent(); event.onUpdateScore(); check(event.getScore() == 0, "Manhunters should be excluded"); checks++;
    reset(); ::World.roster.brothers.clear(); event = makeEvent(); event.onUpdateScore(); check(event.getScore() == 0, "Empty roster should be excluded"); checks++;
    // Test the actual custom trait's mechanical callback separately.
    ::inherit = function(_path, _body) {return _body;};
    dofile(project + "/mod/scripts/skills/traits/ne_stage1_ruthless_trait.nut");
    local properties = {Bravery = 40}; ::ne_stage1_ruthless_trait.onUpdate(properties);
    check(properties.Bravery == 45, "Ruthless resolve effect incorrect"); checks++;
    print("PASS " + checks + " behavior checks using vanilla screen routing and mocked native services.\n");
} catch (error) {
    print("FAIL " + error + "\n");
    exit(1);
}
