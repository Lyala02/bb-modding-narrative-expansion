this.ne_caravan_ropewalker_background <- this.inherit("scripts/skills/backgrounds/juggler_background",{
    m={},function create(){this.juggler_background.create();this.m.ID="background.ne_caravan_ropewalker";this.m.Name="Caravan Ropewalker";
        this.m.Icon="ui/backgrounds/ne_caravan_ropewalker.png";this.m.DailyCost=10;this.m.HiringCost=0;
        this.m.BackgroundDescription="The man upon the rope also tied it, packed it and mended the wagon that carried it. He learned to get a wet camp moving before the master could find another unpaid job for him. He has traded the high rope for a place beneath the company's banner.";
        this.m.GoodEnding="%name% bought a wagon after leaving the %companyname%. He continued performing, although the rope was lower and he always counted the takings himself.";
        this.m.BadEnding="The last report of %name% placed him above a market square on an old rope. His balancing pole had been repaired with the shaft of a company spear.";},
    function onBuildDescription(){return this.m.BackgroundDescription;},
    function getTooltip(){local rows=this.character_background.getTooltip();rows.push({id=20,type="text",icon="ui/icons/initiative.png",text="+3% world-map speed. Works from reserve; does not stack."});return rows;}
});
