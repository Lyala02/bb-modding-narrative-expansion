this.ne_hollowed_trait <- this.inherit("scripts/skills/traits/character_trait", {
    m = {},

    function create()
    {
        this.character_trait.create();
        this.m.ID = ::NarrativeExpansion.LastDue.ScarID;
        this.m.Name = "Hollowed";
        this.m.Description = "His hands shake when he draws his sword. The blade he swung took some of his strength with it.";
        this.m.Icon = "ui/traits/ne_oathscarred.png";
    },

    function onAfterUpdate(properties)
    {
        local due = ::NarrativeExpansion.LastDue;
        properties.Hitpoints -= this.Math.min(due.HealthLoss, this.Math.max(0, properties.Hitpoints - 5));
        properties.Stamina -= this.Math.min(due.FatigueLoss, this.Math.max(0, properties.Stamina - 1));
        properties.Bravery -= this.Math.min(due.ResolveLoss, this.Math.max(0, properties.Bravery - 1));
    },

    function getTooltip()
    {
        local rows = this.character_trait.getTooltip();
        rows.push({id = 10, type = "text", icon = "ui/icons/special.png",
            text = ::NarrativeExpansion.LastDue.penalties() + ". The Great Restoration can lift the curse."});
        return rows;
    }
});
