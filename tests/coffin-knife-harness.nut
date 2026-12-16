// Pass the checkout and the extracted vanilla reference root.
local root = vargv[0], reference = vargv[1], checks = 0, hooks = {};
function check(value, label) { if (!value) throw label; ++checks; }

::inherit <- function(path, definition) { return definition; };
::Const <- {
    ItemSlot = {Mainhand = 0, Bag = 1, None = 2},
    Bodies = {AllMale = []},
    Items = {ItemType = {None = 0, Weapon = 1, MeleeWeapon = 2, OneHanded = 4}, Property = {None = 0}},
    SkillType = {None = 0, Active = 1}, SkillOrder = {Any = 0, OffensiveTargeted = 1},
    ProjectileType = {None = 0}, Sound = {DefaultWeaponEquip = []}, Combat = {WeaponDurabilityLossOnHit = 1},
    Injury = {PiercingBody = [], PiercingHead = []},
    FatalityType = {None = 0, Decapitated = 1, Smashed = 2, Unconscious = 3, Disemboweled = 4},
    Corpse = {Tile = null, Type = null, Faction = null, CorpseName = "", Value = 0.0, Hitpoints = 1.0,
        Name = "", Armor = null, Items = null, Color = null, Saturation = 0, Custom = null,
        IsConsumable = false, IsResurrectable = false, IsHeadAttached = true},
    FactionType = {Zombies = 9}
};
::NarrativeExpansion <- {MH = {hook = function(path, callback) {
    local q = {m = {}, onDeath = null, generateCorpse = null, onResurrect = null};
    callback(q);
    hooks[path] <- q;
}}};
foreach (file in ["tools/weak_table_ref", "items/item", "items/weapons/weapon", "skills/skill",
    "items/weapons/dagger", "skills/actives/stab", "skills/actives/puncture",
    "entity/tactical/human", "entity/tactical/enemies/zombie", "skills/actives/raise_undead"])
    dofile(reference + "/scripts/" + file + ".nut");
foreach (file in ["narrative_expansion_stage1/integration/scene_safety.nut",
    "narrative_expansion_stage1/integration/coffin_knife.nut", "scripts/items/weapons/ne_coffin_knife.nut"])
    dofile(root + "/mod/" + file);

function makeWeapon(custom)
{
    local w = custom ? clone ::ne_coffin_knife : clone ::dagger;
    w.m = clone ::item.m;
    foreach (key, value in ::weapon.m) w.m[key] <- value;
    w.m.IsDoubleGrippable <- false;
    w.Const <- ::Const;
    w.weapon <- {create = function() {}};
    w.dagger <- {create = function() { return ::dagger.create.call(w); }, getTooltip = function() { return []; }};
    w.getID <- function() { return this.m.ID; };
    w.Skills <- [];
    w.new <- function(path) {
        local name = path.slice("scripts/skills/actives/".len());
        local skill = clone ::getroottable()[name];
        skill.m = clone ::skill.m;
        skill.Const <- ::Const;
        skill.getID <- function() { return this.m.ID; };
        skill.AttachedItem <- ::WeakTableRef(w);
        skill.getItem <- function() { return this.AttachedItem; };
        skill.create();
        return skill;
    };
    w.addSkill <- function(skill) { this.Skills.push(skill); };
    w.weapon.onEquip <- function() {};
    w.create();
    ::dagger.onEquip.call(w);
    return w;
}

function actor(blade)
{
    local items = {Blade = blade, getItemAtSlot = function(slot) { return ::WeakTableRef(this.Blade); }};
    return {getItems = function() { return items; }};
}

local manager = hooks["scripts/entity/tactical/tactical_entity_manager"];
local autoRaise = manager.onResurrect(function(corpse, force = false) { return {Raised = corpse, Force = force}; });
local knife = makeWeapon(true), ordinaryDagger = makeWeapon(false);
local killer = actor(knife), otherKiller = actor(ordinaryDagger);
local stab = knife.Skills[0], puncture = knife.Skills[1];
check(stab.getID() == "actives.stab" && puncture.getID() == "actives.puncture", "retains both ordinary dagger skills");
foreach (stat in ["RegularDamage", "RegularDamageMax", "ArmorDamageMult", "DirectDamageMult", "Condition", "ConditionMax"])
    check(knife.m[stat] == ordinaryDagger.m[stat], "retains native dagger stat " + stat);
check(knife.m.ArmamentIcon == "ne_coffin_knife_armament" && knife.getTooltip()[0].text.find("killed") != null,
    "custom brush and clear rule");

function nativeCorpse(zombie, attacker, skill, fatality = 0, queued = false, special = false, placed = true)
{
    local script = zombie ? ::zombie : ::human;
    local path = zombie ? "enemies/zombie" : "human";
    local q = hooks["scripts/entity/tactical/" + path];
    local tile = placed ? {ID = 21} : null;
    local sprite = {getBrush = function() { return {Name = "native"}; }, Color = {}, Saturation = 1, HasBrush = true};
    local scheduled = [];
    local target = {Const = ::Const, m = clone q.m, generateCorpse = q.generateCorpse(script.generateCorpse),
        Math = {rand = function(minimum, maximum) { return minimum; }},
        getName = function() { return "Target"; }, getFaction = function() { return 2; },
        getItems = function() { return {prepareItemsForCorpse = function(user) { return "native possessions"; }}; },
        getSprite = function(part) { return sprite; }, TimeUnit = {Rounds = 1},
        Time = {scheduleEvent = function(unit, delay, callback, corpse) { scheduled.push(corpse); }},
        Tactical = {Entities = {resurrect = function(corpse) {}}, State = {
            isScenarioMode = function() { return !queued; },
            getStrategicProperties = function() { return {IsArenaMode = false}; }}},
        World = {FactionManager = {isUndeadScourge = function() { return queued; },
            getFactionOfType = function(type) { return {getID = @() 9}; }}}
    };
    foreach (key, value in script.m) target.m[key] <- value;
    target.m.BaseProperties <- {Armor = [8, 3]};
    target.m.IsResurrected <- !queued;
    target.m.IsResurrectingOnFatality <- special;
    local death = q.onDeath(function(user, ability, corpseTile, cause) { return this.generateCorpse(corpseTile, cause, user); });
    local corpse = death.call(target, attacker, skill, tile, fatality);
    check(!target.m.NECoffinKnifeDeath, "death scope is restored");
    check(corpse.Tile == tile && corpse.IsHeadAttached == (fatality != ::Const.FatalityType.Decapitated), "native corpse identity");
    check(corpse.Items == (fatality == ::Const.FatalityType.Unconscious && !zombie ? null : "native possessions"),
        "native possessions");
    if (queued) check(scheduled.len() == 1 && scheduled[0] == corpse, "native scheduled callback owns the exact corpse");
    return corpse;
}

function mayRaise(corpse)
{
    local verifier = {skill = {onVerifyTarget = function(origin, target) { return true; }}};
    local tile = {IsCorpseSpawned = true, IsEmpty = true, Properties = {get = function(name) { return corpse; }}};
    return ::raise_undead.onVerifyTarget.call(verifier, null, tile);
}

foreach (family in [false, true])
{
    foreach (skill in [stab, puncture])
    {
        local corpse = nativeCorpse(family, killer, skill);
        check(corpse.NECoffinKnifeBuried && !mayRaise(corpse) && corpse.IsConsumable, "native Raise Undead rejects exact dagger kill");
    }

    foreach (pair in [[otherKiller, ordinaryDagger.Skills[0]], [otherKiller, stab],
        [killer, ordinaryDagger.Skills[0]], [killer, null], [null, stab]])
    {
        local control = nativeCorpse(family, pair[0], pair[1]);
        check(!("NECoffinKnifeBuried" in control) && mayRaise(control), "unrelated kill remains raiseable");
    }
    local blocked = nativeCorpse(family, killer, stab, 0, true);
    local allowed = nativeCorpse(family, otherKiller, ordinaryDagger.Skills[0], 0, true);
    check(autoRaise(blocked) == null && autoRaise(blocked, true) == null, "automatic and forced manager paths reject marked corpse");
    check(autoRaise(allowed, true).Raised == allowed && autoRaise(allowed, true).Force, "unrelated queue entry delegates unchanged");

    local relocated = nativeCorpse(family, killer, stab, 0, false, false, false);
    check(relocated.Tile == null && relocated.NECoffinKnifeBuried && !mayRaise(relocated), "unplaced corpse carries its own mark");
}

local knight = nativeCorpse(true, killer, stab, ::Const.FatalityType.Decapitated, true, true);
check(!("NECoffinKnifeBuried" in knight) && autoRaise(knight).Raised == knight, "native Fallen Hero resurrection stays intact");
local unconscious = nativeCorpse(false, killer, puncture, ::Const.FatalityType.Unconscious);
check(!("NECoffinKnifeBuried" in unconscious), "unconscious body is untouched");

print("PASS " + checks + " Coffin Knife checks\n");
