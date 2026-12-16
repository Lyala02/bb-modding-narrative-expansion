this.ne_stage1_ruthless_trait <- this.inherit("scripts/skills/traits/character_trait", {
    m = {},
    function create() {
        this.character_trait.create();
        this.m.ID = "trait.ne_stage1_ruthless";
        this.m.Name = "Ruthless";
        this.m.Icon = "ui/traits/trait_icon_42.png";
        this.m.Description = "Hard choices have left this brother cold and certain of himself.";
    },
    function getTooltip(){local rows=this.character_trait.getTooltip();rows.push({id=20,type="text",icon="ui/icons/bravery.png",text="[color="+this.Const.UI.Color.PositiveValue+"]+5[/color]"});return rows;},
    function onUpdate(_properties) {
        _properties.Bravery += 5;
    }
});
