// Run with the repo root and an extracted vanilla reference root.
local root = vargv[0], native = vargv[1], passed = 0;
function check(ok, label) { if (!ok) throw label; ++passed; }
function near(a, b) { return ::fabs(a - b) < 0.0001; }

::NarrativeExpansion <- {};
::inherit <- function(path, definition) { return definition; };
::Math <- { floor = ::floor, min = function(a, b) { return a < b ? a : b; } };
::Const <- { ItemSlot = {Mainhand = 0, Body = 1}, BodyPart = {Body = 0, Head = 1},
    Items = {ItemType = {Weapon = 1, MeleeWeapon = 2, OneHanded = 4}},
    SkillType = {Active = 1}, SkillOrder = {OffensiveTargeted = 1},
    Sound = {DefaultWeaponEquip = [], ArmorLeatherImpact = []}, Injury = {BluntBody = [], BluntHead = []},
    Tactical = {AttackEffectBash = 1}, Combat = {WeaponDurabilityLossOnHit = 1} };
foreach (file in ["scripts/tools/weak_table_ref.nut", "scripts/items/armor/armor.nut", "scripts/items/weapons/weapon.nut",
    "scripts/items/weapons/warhammer.nut", "scripts/skills/actives/hammer.nut"])
    dofile(native + "/" + file);
dofile(root + "/mod/narrative_expansion_stage1/integration/scene_safety.nut");
dofile(root + "/mod/scripts/items/weapons/ne_blacksmiths_hammer.nut");

function coat(condition, indestructible = false)
{
    local armor = clone ::armor;
    armor.m = clone ::armor.m;
    armor.m.Condition <- condition;
    armor.m.ConditionMax <- 300;
    armor.Math <- ::Math;
    armor.Draws <- 0;
    armor.updateAppearance <- function() { ++this.Draws; };
    armor.isIndestructible <- function() { return indestructible; };
    return armor;
}

function fighter(player, armor)
{
    local actor = { Player = player, Alive = true, Dying = false,
        isPlayerControlled = function() { return this.Player; },
        isAlive = function() { return this.Alive; }, isDying = function() { return this.Dying; },
        isAlliedWith = function(other) { return this.Player == other.Player; },
        getItems = function() { return this.Items; }, getSkills = function() { return this.Skills; },
        getArmorMax = function(part) {
            return part == ::Const.BodyPart.Head ? 300 : this.Items.Body == null ? 0 : this.Items.Body.getArmorMax();
        },
        Skills = { Updates = 0, update = function() { ++this.Updates; } } };
    actor.Items <- { Mainhand = null, Body = armor, getActor = function() { return ::WeakTableRef(actor); },
        getItemAtSlot = function(slot) { return slot == ::Const.ItemSlot.Body ? this.Body : this.Mainhand; } };
    return actor;
}

function equipped(wielder)
{
    local hammer = clone ::ne_blacksmiths_hammer;
    hammer.m = clone ::weapon.m;
    hammer.m.ExchangeLimit <- ::ne_blacksmiths_hammer.m.ExchangeLimit;
    hammer.Const <- ::Const;
    hammer.Math <- ::Math;
    hammer.weapon <- { create = function() {
            foreach (key in ["ID", "Name", "Description", "Categories", "IconLarge", "Icon", "SlotType", "ItemType",
                "Value", "Condition", "ConditionMax"]) hammer.m[key] <- null;
        }, onEquip = function() { ++hammer.BaseEquips; }, getTooltip = function() { return []; },
        onDamageDealt = function(target, skill, hit) { ::weapon.onDamageDealt.call(hammer, target, skill, hit); } };
    hammer.warhammer <- { create = function() { ::warhammer.create.call(hammer); } };
    hammer.getContainer <- function() { return ::WeakTableRef(wielder.Items); };
    hammer.BaseEquips <- 0;
    hammer.WearEvents <- 0;
    hammer.lowerCondition <- function() { ++this.WearEvents; };
    hammer.Attacks <- [];
    hammer.addSkill <- function(attack) { this.Attacks.push(attack); };
    hammer.new <- function(path) {
        check(path == "scripts/skills/actives/hammer", "uses the native Batter constructor");
        local batter = clone ::hammer;
        batter.m = {};
        batter.Const <- ::Const;
        batter.Item <- ::WeakTableRef(hammer);
        batter.getItem <- function() { return this.Item; };
        batter.getID <- function() { return this.m.ID; };
        batter.getDirectDamage <- function() { return this.m.DirectDamageMult; };
        batter.isRanged <- function() { return false; };
        batter.Hit <- null;
        batter.spawnAttackEffect <- function(tile, effect) { check(effect == ::Const.Tactical.AttackEffectBash, "ordinary Batter effect"); };
        batter.attackEntity <- function(user, target) {
            if (this.Hit == null) return false;
            local enemy = target.getItems().Body;
            if (enemy != null && this.Hit.BodyPart == ::Const.BodyPart.Body)
                enemy.m.Condition -= this.Hit.DamageInflictedArmor;
            hammer.onDamageDealt(target, this, this.Hit);
            return true;
        };
        // The native skill inherits populated m fields. Allocate local slots for its create().
        foreach (key in ["ID", "Name", "Description", "KilledString", "Icon", "IconDisabled", "Overlay", "SoundOnUse", "SoundOnHit",
            "Type", "Order", "IsSerialized", "IsActive", "IsTargeted", "IsStacking", "IsAttack", "IsWeaponSkill", "InjuriesOnBody",
            "InjuriesOnHead", "DirectDamageMult", "ActionPointCost", "FatigueCost", "MinRange", "MaxRange", "ChanceDecapitate",
            "ChanceDisembowel", "ChanceSmash"]) batter.m[key] <- null;
        batter.create();
        return batter;
    };
    wielder.Items.Mainhand = hammer;
    hammer.create();
    hammer.onEquip();
    return hammer;
}

function hit(armorDamage = 30, hpDamage = 10, part = 0)
{
    return { BodyPart = part, DamageInflictedHitpoints = hpDamage, DamageInflictedArmor = armorDamage };
}

local user = fighter(true, coat(120.75)), foe = fighter(false, coat(225.25));
local hammer = equipped(user), batter = hammer.Attacks[0];
local tile = { getEntity = function() { return ::WeakTableRef(foe); } };
check(hammer.BaseEquips == 1 && hammer.Attacks.len() == 1 && batter.getID() == "actives.hammer", "one native weapon attack");
check(batter.m.IsWeaponSkill && batter.m.ActionPointCost == 4 && batter.m.FatigueCost == 14 && batter.m.MaxRange == 1, "native Batter costs and range");
check(hammer.m.RegularDamage == 30 && hammer.m.RegularDamageMax == 40 && hammer.m.ArmorDamageMult == 2.25, "warhammer damage profile");
check(hammer.getTooltip().top().text.find("80 each") != null && user.Items.Body.Draws == 0, "tooltip lists the cap with no effect on armor");
check(!batter.onUse(user, tile) && near(user.Items.Body.m.Condition, 120.75) && near(foe.Items.Body.m.Condition, 225.25)
    && hammer.WearEvents == 0, "miss leaves armor and hammer condition alone");

batter.Hit = hit();
check(batter.onUse(user, tile), "native strike landed in fixture");
check(near(user.Items.Body.m.Condition, 40.75) && near(foe.Items.Body.m.Condition, 115.25), "both lose 80 after ordinary damage and keep fractional condition");
check(user.Skills.Updates == 1 && foe.Skills.Updates == 1 && user.Items.Body.Draws == 1 && foe.Items.Body.Draws == 1,
    "both visual and skill property refreshes run once");
check(hammer.WearEvents == 1, "ordinary wear remains exactly once");

foe.Items.Body = coat(45.25);
check(batter.onUse(user, tile), "second native strike landed in fixture");
check(near(user.Items.Body.m.Condition, 25.75) && near(foe.Items.Body.m.Condition, 0.25), "remaining enemy armor caps an equal exchange");
hammer.onDamageDealt(foe, batter, hit(0));
check(user.Skills.Updates == 2 && near(user.Items.Body.m.Condition, 25.75), "less than a whole point cannot charge the wielder");

foe.Items.Body = coat(120.25);
hammer.onDamageDealt(foe, batter, hit(25, 10, ::Const.BodyPart.Head));
check(near(user.Items.Body.m.Condition, 0.75) && near(foe.Items.Body.m.Condition, 95.25), "head strike still exchanges body armor, capped by the wielder's supply");

function unchanged(label, target, skill, info)
{
    local own = user.Items.Body, other = target.getItems().Body;
    local ownBefore = own == null ? null : own.m.Condition, otherBefore = other == null ? null : other.m.Condition;
    local ownUpdates = user.Skills.Updates, otherUpdates = target.Skills.Updates;
    hammer.onDamageDealt(target, skill, info);
    check((own == null || own.m.Condition == ownBefore) && (other == null || other.m.Condition == otherBefore)
        && user.Skills.Updates == ownUpdates && target.Skills.Updates == otherUpdates, label);
}

user.Items.Body = coat(130);
unchanged("fully negated hit", foe, batter, hit(0, 0));
unchanged("allied target", fighter(true, coat(130)), batter, hit());
foe.Alive = false;
unchanged("lethal result", foe, batter, hit());
foe.Alive = true;
foe.Dying = true;
unchanged("dying target", foe, batter, hit());
foe.Dying = false;
user.Dying = true;
unchanged("dying owner", foe, batter, hit());
user.Dying = false;

batter.m.ID = "actives.throw_net";
unchanged("unrelated attack", foe, batter, hit());
batter.m.ID = "actives.hammer";
batter.Item = null;
unchanged("unowned attack", foe, batter, hit());
batter.Item = ::WeakTableRef(hammer);
user.Items.Mainhand = null;
unchanged("unequipped weapon", foe, batter, hit());
user.Items.Mainhand = hammer;

foe.Items.Body = null;
unchanged("unarmored target", foe, batter, hit(0));
foe.Items.Body = coat(160, true);
unchanged("indestructible target armor", foe, batter, hit());
foe.Items.Body = coat(160);
user.Items.Body = null;
unchanged("unarmored wielder", foe, batter, hit());
user.Items.Body = coat(160, true);
unchanged("indestructible wielder armor", foe, batter, hit());

::print("PASS Blacksmith's Hammer " + passed + " checks\n");
