// Real authored definitions and native message-screen routing. The fixture supplies the world and stash.
local project = vargv[0];
::NEProject <- project;
dofile(project + "/tests/stage1-harness.nut");

local relics = [
    { Key = "last_due", File = "96_last_due", Prefix = "NE.LastDue", Day = 90, Name = "The Last Due" },
    { Key = "blacksmiths_hammer", File = "97_blacksmiths_hammer", Prefix = "NE.BlacksmithsHammer", Day = 45, Name = "The Blacksmith's Hammer" },
    { Key = "coffin_knife", File = "98_coffin_knife", Prefix = "NE.CoffinKnife", Day = 60, Name = "The Coffin Knife" }
];
local definitions = {};
foreach (relic in relics)
{
    dofile(project + "/mod/narrative_expansion_stage1/content/events/" + relic.File + ".nut");
    local id = "event.ne_" + relic.Key;
    foreach (definition in ::NarrativeExpansion.Registry.Definitions)
        if (definition.ID == id) definitions[relic.Key] <- definition;
    ::check(relic.Key in definitions && definitions[relic.Key].StatePrefix == relic.Prefix, "Missing authored relic " + id);
}

::Tactical <- { State = null };
local stash = { Items = [], Capacity = 1,
    function getItems() { return this.Items; },
    function getNumberOfEmptySlots() { return this.Capacity - this.Items.len(); },
    function hasEmptySlot() { return this.getNumberOfEmptySlots() > 0; },
    function add(item) { this.Items.push(item); return this.Items.len() - 1; }
};
local creations = [];
local selected = null;
::World.Assets.getStash = function() { return stash; };
::new = function(path) {
    local key = selected.Key;
    local name = selected.Name;
    ::check(path == "scripts/items/weapons/ne_" + key, "Wrong relic constructor: " + path);
    creations.push(path);
    return { Flags = ::makeFlags(),
        function getFlags() { return this.Flags; },
        function getName() { return name; },
        function getID() { return "weapon.ne_" + key; },
        function getIcon() { return "weapons/melee/ne_" + key + "_70x70.png"; }
    };
};

local reset = function(day) {
    ::World.Flags = ::makeFlags();
    ::World.clock.Days = day;
    ::World.State.paused = false;
    ::World.State.player.travelling = true;
    ::World.roster.brothers = [::makeBrother()];
    stash.Items = [];
    stash.Capacity = 1;
    creations.clear();
};
local offer = function(relic) {
    selected = relic;
    local result = clone ::ne_narrative_event;
    result.m = clone result.m;
    result.m.Screens = [];
    result.buildText <- function(text) { return text; };
    result.create();
    result.configure(definitions[relic.Key]);
    foreach (screen in result.m.Screens) screen.setdelegate(getroottable());
    return result;
};
local blocked = function(event, expected) {
    event.onUpdateScore();
    ::check(event.getScore() == 0 && event.getBlockReason() == expected, "Expected relic blocker " + expected);
};

foreach (relic in relics)
{
    reset(relic.Day - 1);
    local event = offer(relic);
    blocked(event, "before_minimum_day");
    ::World.clock.Days = relic.Day;
    ::World.State.paused = true;
    blocked(event, "paused");
    ::World.State.paused = false;
    ::World.State.player.travelling = false;
    blocked(event, "not_travelling");
    ::World.State.player.travelling = true;
    stash.Capacity = 0;
    blocked(event, "full_stash");
    stash.Capacity = 1;
    event.onUpdateScore();
    ::check(event.getScore() > 0, "Eligible relic has no score: " + relic.Key);
    event.fire();
    ::check(event.processInput(0), "Take did not reach its result");
    ::check(stash.Items.len() == 1 && stash.Items[0].getID() == "weapon.ne_" + relic.Key && creations.len() == 1,
        "Take did not deliver the exact relic once");
    event.setScreen(event.getScreen("Take"));
    ::check(stash.Items.len() == 1 && creations.len() == 1, "Redisplaying Take duplicated a relic");

    local savedFlags = clone ::World.Flags.values;
    ::World.Flags = ::makeFlags();
    foreach (key, value in savedFlags) ::World.Flags.set(key, value);
    blocked(offer(relic), "already_completed");

    reset(relic.Day);
    event = offer(relic);
    event.fire();
    stash.Capacity = 0;
    ::check(event.processInput(0) && creations.len() == 0 && !::World.Flags.get(relic.Prefix + ".Completed"),
        "A full-stash race should leave the relic encounter unspent");

    reset(relic.Day);
    event = offer(relic);
    event.fire();
    ::check(event.processInput(1) && creations.len() == 0 && stash.Items.len() == 0, "Leave has inventory effects");
    ::check(::World.Flags.get(relic.Prefix + ".Completed") && ::World.Flags.get(relic.Prefix + ".Outcome") == "left",
        "Leave did not retire the encounter");
}

reset(90);
stash.Capacity = relics.len();
foreach (relic in relics)
{
    local event = offer(relic);
    event.onUpdateScore();
    ::check(event.getScore() > 0, "Another relic's receipt blocked " + relic.Key);
    event.fire();
    ::check(event.processInput(0), "Cannot accept independent relic " + relic.Key);
}
::check(stash.Items.len() == relics.len() && creations.len() == relics.len(), "Relics share a once-only receipt");
print("PASS relic acquisitions, separate once-only flags, native reward choices and stash race guards.\n");
