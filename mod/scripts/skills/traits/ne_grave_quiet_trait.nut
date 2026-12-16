this.ne_grave_quiet_trait <- this.inherit("scripts/skills/traits/character_trait",{
    m={},
    function create(){this.character_trait.create();this.m.ID="trait.ne_grave_quiet";this.m.Name="Grave Quiet";this.m.Icon="ui/traits/ne_grave_quiet.png";
        this.m.Description="A long watch has taught him to hold his ground and take his time. Some orders seem to reach him from a considerable distance.";},
    function getTooltip(){local rows=this.character_trait.getTooltip();rows.push({id=10,type="text",icon="ui/icons/bravery.png",text="+5 Resolve"});rows.push({id=11,type="text",icon="ui/icons/initiative.png",text="-5 Initiative"});return rows;},
    function onUpdate(properties){properties.Bravery+=5;properties.Initiative-=5;}
});
