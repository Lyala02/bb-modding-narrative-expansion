// Actual native Swing creation, admission and payment with deterministic attack and inventory fixtures.
local root = vargv[0], native = vargv[1], passed = 0;
function check(ok, label) { if (!ok) throw label; ++passed; }
function near(a, b) { return ::fabs(a - b) < 0.0001; }

::NarrativeExpansion <- {};
::inherit <- function(path, definition) { return definition; };
::Math <- { abs = function(n) { return n < 0 ? -n : n; },
    min = function(a,b) { return a < b ? a : b; }, max = function(a,b) { return a > b ? a : b; },
    rand = function(minimum, maximum) { return minimum; } };
::Const <- { SkillCounter = 0, ItemSlot = {Mainhand = 0, Offhand = 1},
    Items = {ItemType = {Weapon = 1, MeleeWeapon = 2, TwoHanded = 4}},
    ProjectileType = {None = 0}, SkillType = {None = 0, Active = 1}, SkillOrder = {Any = 0, OffensiveTargeted = 1},
    Injury = {CuttingBody = [], CuttingHead = []}, Combat = {WeaponSpecFatigueMult = 0.75},
    Tactical = {AttackEffectSwing = 6}, Sound = {Volume = {Skill = 1.0}} };
dofile(native + "/scripts/tools/weak_table_ref.nut");
dofile(native + "/scripts/skills/skill.nut");
dofile(native + "/scripts/skills/actives/swing.nut");
dofile(native + "/scripts/items/weapons/greatsword.nut");
foreach (file in ["mod/narrative_expansion_stage1/core/last_due.nut", "mod/narrative_expansion_stage1/integration/scene_safety.nut",
    "mod/scripts/skills/traits/ne_hollowed_trait.nut", "mod/scripts/skills/actives/ne_last_due_swing.nut",
    "mod/scripts/items/weapons/ne_last_due.nut"])
    dofile(root + "/" + file);

function fixtureObject(prototype, nativeDefaults = null)
{
    local obj = clone prototype;
    obj.m = nativeDefaults == null ? {} : clone nativeDefaults;
    foreach (key, value in prototype.m) obj.m[key] <- value;
    obj.Const <- ::Const;
    obj.Math <- ::Math;
    return obj;
}

function makeTrait()
{
    local trait = fixtureObject(::ne_hollowed_trait);
    trait.character_trait <- { create = function() {
        foreach (key in ["ID", "Name", "Description", "Icon"]) trait.m[key] <- "";
        trait.m.IsSerialized <- true;
    },
        getTooltip = function() { return [{text = trait.m.Description}]; } };
    trait.create();
    return trait;
}

function makeActor(friendly, hp = 400)
{
    local actor = {Friendly = friendly, HP = hp, AP = 9, Fatigue = 0, Alive = true, Tile = null, Dirty = false,
        getActionPoints = function() { return this.AP; }, setActionPoints = function(value) { this.AP = value; },
        getFatigue = function() { return this.Fatigue; }, setFatigue = function(value) { this.Fatigue = value; },
        getFatigueMax = function() { return 100; }, getTile = function() { return this.Tile; },
        getCurrentProperties = function() { return {IsAbleToUseSkills = true, IsAbleToUseWeaponSkills = true,
            AdditionalActionPointCost = 0, IsSpecializedInSwords = false}; },
        getName = function() { return "Brother"; }, setPreviewSkillID = function(id) {},
        getPos = function() { return {}; }, getSoundPitch = function() { return 1.0; }, playAttackSound = function() {},
        getSkills = function() { return this.Skills; }, getItems = function() { return this.Items; },
        isAlive = function() { return this.Alive; }, isDying = function() { return !this.Alive; },
        isAttackable = function() { return this.Alive; }, isAlliedWith = function(other) { return this.Friendly == other.Friendly; },
        setDirty = function(value) { this.Dirty = value; } };
    actor.Tile = {Level = 0, IsVisibleForPlayer = false, getDistanceTo = function(tile) { return tile.Distance; }};
    actor.Items <- {Blade = null, getItemAtSlot = function(slot) { return this.Blade; }};
    actor.Skills <- {Traits = [], getActor = function() { return ::WeakTableRef(actor); },
        add = function(trait) { this.Traits.push(trait); }, hasSkill = function(id) {
            foreach (trait in this.Traits) if (trait.m.ID == id) return true;
            return false;
        }};
    return actor;
}

function body(actor, distance = 1)
{
    return {Distance = distance, Level = 0, IsEmpty = actor == null, IsVisibleForEntity = true,
        getEntity = function() { return actor; }};
}

function equipped(actor, lands = true, saved = null)
{
    local blade = fixtureObject(::ne_last_due), swing = fixtureObject(::ne_last_due_swing, ::skill.m);
    local ledger = saved == null ? {} : clone saved;
    blade.Flags <- { get = function(key) { return key in ledger ? ledger[key] : false; },
        set = function(key, value) { ledger[key] <- value; } };
    blade.Ledger <- ledger;
    blade.ExactRemovals <- 0;
    blade.weapon <- {create = function() {
        foreach (key in ["ID", "Name", "Description", "Categories", "IconLarge", "Icon", "SlotType", "BlockedSlotType",
            "ItemType", "IsAgainstShields", "IsAoE", "AddGenericSkill", "ShowQuiver", "ShowArmamentIcon", "ArmamentIcon",
            "Value", "ShieldDamage", "Condition", "ConditionMax", "StaminaModifier", "RegularDamage", "RegularDamageMax",
            "ArmorDamageMult", "DirectDamageMult", "ChanceToHitHead"])
            blade.m[key] <- null;
    }, onEquip = function() {}, isDroppedAsLoot = function() { return true; }};
    blade.greatsword <- {create = function() { ::greatsword.create.call(blade); }, getTooltip = function() { return []; }};
    blade.getFlags <- function() { return this.Flags; };
    blade.getContainer <- function() { return actor.Items.Blade == blade ? ::WeakTableRef(actor.Items) : null; };
    blade.onUse <- function(attack) {};
    blade.Attacks <- [];
    blade.new <- function(path) { check(path == "scripts/skills/actives/ne_last_due_swing", "only custom Swing constructor"); return swing; };
    blade.addSkill <- function(attack) { this.Attacks.push(attack); attack.m.Item = ::WeakTableRef(blade); };
    blade.removeSelf <- function() { check(actor.Items.Blade == this, "exact equipped instance is consumed");
        ++this.ExactRemovals; actor.Items.Blade = null; swing.m.Item = null; swing.m.Container = null; };
    swing.swing <- {create = function() { ::swing.create.call(swing); }};
    swing.skill <- {use = function(tile, free) { return ::skill.use.call(swing, tile, free); },
        isUsable = function() { return ::skill.isUsable.call(swing); }};
    foreach (method in ["getName", "getItem", "getContainer", "isTargeted", "isHidden", "getMaxRange", "isAffordable", "onVerifyTarget"])
        swing[method] <- ::skill[method];
    swing.logDebug <- function(text) {};
    swing.Sound <- { play = function(...) {} };
    swing.getActionPointCost <- function() { return this.m.ActionPointCost; };
    swing.getFatigueCost <- function() { return this.m.FatigueCost; };
    swing.getDefaultTooltip <- function() { return [{text = this.m.Description}]; };
    swing.spawnOverlay <- function(user, tile) {};
    swing.FX <- 0;
    swing.spawnAttackEffect <- function(tile, effect) { check(effect == ::Const.Tactical.AttackEffectSwing, "native swing visual"); ++this.FX; };
    swing.Hits <- 0;
    swing.OnAttack <- null;
    swing.attackEntity <- function(user, enemy) {
        check(blade.isSpent() && actor.Items.Blade == blade, "marks spent before callbacks, equipped during damage");
        check(near(this.m.DirectDamageMult, blade.m.DirectDamageMult), "tooltip and attack use the same penetration");
        ++this.Hits;
        if (this.OnAttack != null) this.OnAttack.call(this);
        if (lands) { enemy.HP -= blade.m.RegularDamage; if (enemy.HP <= 0) enemy.Alive = false; }
        return lands;
    };
    swing.new <- function(path) { check(path == "scripts/skills/traits/ne_hollowed_trait", "exact scar constructor"); return makeTrait(); };
    swing.create();
    swing.m.Container = ::WeakTableRef(actor.Skills);
    actor.Items.Blade = blade;
    blade.create();
    blade.onEquip();
    return {Blade = blade, Swing = swing};
}

local user = makeActor(true), target = makeActor(false, 220), ally = makeActor(true), pair = equipped(user);
local blade = pair.Blade, swing = pair.Swing, tile = body(target);
check(blade.Attacks.len() == 1 && swing.m.IsActive && swing.m.IsAttack && swing.m.IsIgnoredAsAOO, "one paid weapon attack only");
check(swing.m.IsTargetingActor && !swing.m.IsAOE && swing.m.MaxRange == 1, "single target range");
check(blade.m.RegularDamage == 220 && blade.m.RegularDamageMax == 260, "original hitpoint damage roll");
check(near(blade.m.DirectDamageMult, 1.0) && near(swing.m.DirectDamageMult, 1.0)
    && near(blade.m.ArmorDamageMult, 0.0), "the sword and its paid Swing bypass armor without damaging it");
check(blade.getTooltip().top().text == swing.getTooltip().top().text && blade.getTooltip().top().text.find("even on a miss") != null,
    "readable and consistent item and skill warning");
local initial = ::Const.SkillCounter;
foreach (rejected in [null, body(null), body(ally), body(target, 2)]) check(!swing.use(rejected), "invalid target does not commit");
user.AP = 5;
check(!swing.use(tile), "unaffordable attack does not commit");
user.AP = 9;
check(!swing.use(tile, true) && !swing.onUse(user, tile), "free and direct callbacks do not commit");
check(!blade.isSpent() && user.Skills.Traits.len() == 0 && user.AP == 9 && user.Fatigue == 0 && ::Const.SkillCounter == initial,
    "refusals preserve blade, actor and native counter");
swing.OnAttack = function() { check(!this.use(tile) && !this.onUse(user, tile), "nested actions cannot repeat the strike"); };
check(swing.use(tile) && !target.Alive && swing.Hits == 1 && swing.FX == 1, "one native paid killing swing and one visual");
check(user.AP == 3 && user.Fatigue == 30 && ::Const.SkillCounter == initial + 1, "native Swing payment");
check(user.Items.Blade == null && blade.ExactRemovals == 1 && user.Skills.Traits.len() == 1 && user.Dirty, "kill still spends blade and adds exactly one scar");
check(!swing.use(tile) && !blade.isDroppedAsLoot(), "spent instance cannot attack or drop as loot");
local loaded = equipped(makeActor(true), true, blade.Ledger);
check(loaded.Blade.isSpent() && loaded.Blade.Attacks.len() == 0 && !loaded.Swing.use(body(makeActor(false))), "reloaded spent receipt stays spent");
local dropped = equipped(makeActor(true));
check(!dropped.Blade.isSpent() && dropped.Blade.isDroppedAsLoot(), "unused blade keeps its normal drop behavior");
local missingUser = makeActor(true), missed = equipped(missingUser, false), intact = makeActor(false);
check(!missed.Swing.use(body(intact)) && intact.HP == 400 && missed.Swing.Hits == 1 && missed.Blade.ExactRemovals == 1
    && missingUser.Skills.Traits.len() == 1, "a paid miss spends the blade and scars its user");
local scar = missingUser.Skills.Traits[0], stats = {Hitpoints = 60, Stamina = 100, Bravery = 55};
scar.onAfterUpdate(stats);
check(scar.m.ID == "trait.ne_hollowed" && scar.m.IsSerialized && stats.Hitpoints == 30 && stats.Stamina == 70 && stats.Bravery == 35,
    "persistent scar with the agreed three penalties");
local low = {Hitpoints = 23, Stamina = 18, Bravery = 12};
scar.onAfterUpdate(low);
check(low.Hitpoints == 5 && low.Stamina == 1 && low.Bravery == 1, "low stats keep a playable floor");
print("PASS " + passed + " Last Due checks\n");
