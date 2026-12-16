this.ne_company_cantor_background <- this.inherit("scripts/skills/backgrounds/minstrel_background",{
    m={},function create(){this.minstrel_background.create();this.m.ID="background.ne_company_cantor";this.m.Name="Company Cantor";
        this.m.Icon="ui/backgrounds/ne_company_cantor.png";this.m.DailyCost=12;this.m.HiringCost=0;
        this.m.BackgroundDescription="He has sung for weddings, hangings, and weddings that came close to hangings. He knows when men want their names in a chorus and when they need a song with no names at all. He left a traveling choir to find a company whose stories had not already been bought by a patron.";
        this.m.GoodEnding="After serving the %companyname%, %name% learned to make a living from stories that did not require a lord to be brave. Some of them were even true.";
        this.m.BadEnding="%name% returned to the road with a damaged lute and a song he would not finish. Audiences laughed at the opening. They never heard the end.";},
    function onBuildDescription(){return this.m.BackgroundDescription;},
    function getTooltip(){local rows=this.character_background.getTooltip();rows.push({id=20,type="text",icon="ui/icons/mood_04.png",
        text="A Verse for the Living: surviving company members gain +0.15 mood after victory, +0.10 after defeat or retreat. Works from reserve; does not stack. Excludes arena bouts and the Deserters' waived retreat penalty."});return rows;}
});
