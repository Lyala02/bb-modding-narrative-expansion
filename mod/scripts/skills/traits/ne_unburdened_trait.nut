this.ne_unburdened_trait <- this.inherit("scripts/skills/traits/character_trait",{
    m={},
    function create(){this.character_trait.create();this.m.ID="trait.ne_unburdened";this.m.Name="Unburdened";this.m.Icon="ui/traits/ne_unburdened.png";
        this.m.Description="He left a stone beside the road and a few words with a stranger. He will not say what either weighed.";},
    function getTooltip(){local rows=this.character_trait.getTooltip();rows.push({id=10,type="text",icon="ui/icons/bravery.png",text="+3 Resolve"});return rows;},
    function onUpdate(properties){properties.Bravery+=3;}
});
