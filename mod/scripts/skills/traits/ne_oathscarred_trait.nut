this.ne_oathscarred_trait <- this.inherit("scripts/skills/traits/character_trait", {
    m={},function create(){this.character_trait.create();this.m.ID="trait.ne_oathscarred";this.m.Name="Oathscarred";
        this.m.Icon="ui/traits/ne_oathscarred.png";this.m.Description="The sword would not stir for him. He carries the conviction that he was found wanting.";},
    function getTooltip(){local rows=this.character_trait.getTooltip();rows.push({id=20,type="text",icon="ui/icons/bravery.png",text="[color="+this.Const.UI.Color.NegativeValue+"]-15[/color]"});return rows;},
    function onUpdate(_properties){_properties.Bravery-=15;}
});
