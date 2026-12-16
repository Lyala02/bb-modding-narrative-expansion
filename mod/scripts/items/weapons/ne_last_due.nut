this.ne_last_due <- this.inherit("scripts/items/weapons/greatsword", {
    m = {},

    function create()
    {
        this.greatsword.create();
        this.m.ID = "weapon.ne_last_due";
        this.m.Name = "The Last Due";
        this.m.Description = "Someone wrapped this sword in a blanket and buried it under a hearth. There is still soot on the grip.";
        this.m.IsAgainstShields = false;
        this.m.IsAoE = false;
        this.m.Condition = 1;
        this.m.ConditionMax = 1;
        this.m.RegularDamage = 220;
        this.m.RegularDamageMax = 260;
        this.m.ArmorDamageMult = 0.0;
        this.m.DirectDamageMult = 1.0;
        this.m.ShieldDamage = 0;
    },

    function isSpent()
    {
        return this.getFlags().get(::NarrativeExpansion.LastDue.SpentFlag) == true;
    },

    function onEquip()
    {
        this.weapon.onEquip();
        if (!this.isSpent())
        {
            local swing = this.new("scripts/skills/actives/ne_last_due_swing");
            swing.m.DirectDamageMult = this.m.DirectDamageMult;
            this.addSkill(swing);
        }
    },

    function isDroppedAsLoot()
    {
        return !this.isSpent() && this.weapon.isDroppedAsLoot();
    },

    function getTooltip()
    {
        local rows = this.greatsword.getTooltip();
        rows.push({id = 90, type = "text", icon = "ui/icons/special.png",
            text = this.isSpent() ? "The blade has been spent." : ::NarrativeExpansion.LastDue.costText()});
        return rows;
    }
});
