this.ne_coffin_knife <- this.inherit("scripts/items/weapons/dagger", {
    m = {},

    function create()
    {
        this.dagger.create();
        this.m.ID = "weapon.ne_coffin_knife";
        this.m.Name = "Coffin Knife";
        this.m.Description = "A short knife with a blackened edge. The gravedigger who carried it used to say he never had to dig the same grave twice.";
        this.m.IconLarge = "weapons/melee/ne_coffin_knife.png";
        this.m.Icon = "weapons/melee/ne_coffin_knife_70x70.png";
        this.m.ArmamentIcon = "ne_coffin_knife_armament";
    },

    function getTooltip()
    {
        local rows = this.dagger.getTooltip();
        rows.push({id = 90, type = "text", icon = "ui/icons/special.png",
            text = "Prevents enemies killed with this knife from rising as ordinary Wiedergangers."});
        return rows;
    }
});
