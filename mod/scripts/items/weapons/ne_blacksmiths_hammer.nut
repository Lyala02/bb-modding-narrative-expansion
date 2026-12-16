this.ne_blacksmiths_hammer <- this.inherit("scripts/items/weapons/warhammer", {
    m = { ExchangeLimit = 80 },

    function create()
    {
        this.warhammer.create();
        this.m.ID = "weapon.ne_blacksmiths_hammer";
        this.m.Name = "The Blacksmith's Hammer";
        this.m.Description = "A smith's hammer with a short grip and a battered face. A loose rivet is wedged in the head.";
        this.m.Icon = "weapons/melee/ne_blacksmiths_hammer_70x70.png";
        this.m.IconLarge = "weapons/melee/ne_blacksmiths_hammer.png";
        this.m.ArmamentIcon = "ne_blacksmiths_hammer_armament";
    },

    function onEquip()
    {
        this.weapon.onEquip();
        this.addSkill(this.new("scripts/skills/actives/hammer"));
    },

    function getTooltip()
    {
        local rows = this.weapon.getTooltip();
        rows.push({ id = 90, type = "text", icon = "ui/icons/special.png",
            text = "After a landed blow against a surviving enemy, both fighters lose the same amount of body armor, up to "
                + this.m.ExchangeLimit + " each. The exchange comes after the normal hit." });
        return rows;
    },

    function onDamageDealt(target, skill, hit)
    {
        this.weapon.onDamageDealt(target, skill, hit);
        local safety = ::NarrativeExpansion.SceneSafety;
        if (skill.getID() != "actives.hammer" || safety.unwrap(skill.getItem()) != this
            || (hit.DamageInflictedHitpoints <= 0 && hit.DamageInflictedArmor <= 0)) return;

        local items = safety.unwrap(this.getContainer());
        local owner = items == null ? null : safety.unwrap(items.getActor());
        target = safety.unwrap(target);
        if (owner == null || target == null || !owner.isAlive() || owner.isDying() || !target.isAlive() || target.isDying()
            || owner.isAlliedWith(target) || items.getItemAtSlot(this.Const.ItemSlot.Mainhand) != this) return;

        local ownArmor = items.getItemAtSlot(this.Const.ItemSlot.Body);
        local enemyArmor = target.getItems().getItemAtSlot(this.Const.ItemSlot.Body);
        if (ownArmor == null || enemyArmor == null || ownArmor.isIndestructible() || enemyArmor.isIndestructible()) return;

        local exchanged = this.Math.min(this.m.ExchangeLimit, this.Math.min(ownArmor.getArmor(), enemyArmor.getArmor()));
        if (exchanged <= 0) return;

        // Keep the native fractional condition while trading whole armor points.
        this.applyExchange(ownArmor, exchanged, target);
        this.applyExchange(enemyArmor, exchanged, owner);
        owner.getSkills().update();
        target.getSkills().update();
    }

    function applyExchange(armor, exchanged, attacker)
    {
        local before = armor.m.Condition;
        armor.setArmor(before - exchanged);
        if (("NEArtifactBattle" in armor.m) && armor.m.NEArtifactBattle && ("NEArtifactLowCondition" in armor.m) && before > armor.getCondition())
            armor.m.NEArtifactLowCondition = this.Math.min(armor.m.NEArtifactLowCondition, armor.getCondition());
        if (armor.m.Condition != 0 || armor.isIndestructible() || !("Tactical" in getroottable())) return;
        local actor = armor.getContainer().getActor();
        this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(actor) + "'s " + armor.getName() + " is hit for [b]" + exchanged + "[/b] damage and has been destroyed!");
        if (attacker != null && attacker.isPlayerControlled() && actor != null && !actor.isAlliedWithPlayer())
            this.Tactical.Entities.addArmorParts(armor.getArmorMax());
    }
});
