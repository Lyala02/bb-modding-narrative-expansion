this.ne_ninth_background <- this.inherit("scripts/skills/backgrounds/character_background",{
    m={},
    function create(){this.character_background.create();this.m.ID="background.ne_ninth";this.m.Name="The Ninth";this.m.Icon="ui/backgrounds/ne_ninth.png";
        this.m.IsScenarioOnly=false;this.m.IsNew=false;this.m.IsLowborn=false;this.m.IsNoble=false;
        this.m.BackgroundDescription="At a mountain court, eight companions sat around him and never rose. He came down at dawn wearing the same face. Some evenings he reaches for a tool he never learned to use. Sometimes he answers to a name that belongs on a grave. The company calls him the Ninth. He remembers all nine.";
        this.m.GoodEnding="Years after leaving the %companyname%, %name% kept a house with a table laid for nine. Travellers found work, food and a chair there. No guest was ever asked to sit in the eight places nearest the fire.";
        this.m.BadEnding="The last trace of %name% was a weathered journal beneath a cairn. Its final page held no prayer, no account of the end: only eight signatures, each in a different hand.";},
    function restoreCost(){local flags=this.getContainer().getActor().getFlags(),cost=flags.get("NE075.Ninth.FormerDailyCost"),mult=flags.get("NE075.Ninth.FormerDailyCostMult");
        if(typeof cost=="integer" && cost>=0)this.m.DailyCost=cost;
        if((typeof mult=="float" || typeof mult=="integer") && mult>0)this.m.DailyCostMult=mult;
        foreach(field in ["IsLowborn","IsNoble","IsCombatBackground","IsOffendedByViolence","Ethnicity"])
            if(flags.has("NE075.Ninth.Former"+field))this.m[field]=flags.get("NE075.Ninth.Former"+field);
    },
    function isLowborn(){this.restoreCost();return this.m.IsLowborn;},
    function isNoble(){this.restoreCost();return this.m.IsNoble;},
    function isCombatBackground(){this.restoreCost();return this.m.IsCombatBackground;},
    function isOffendedByViolence(){this.restoreCost();return this.m.IsOffendedByViolence;},
    function getEthnicity(){this.restoreCost();return this.m.Ethnicity;},
    function getTooltip(){local rows=this.character_background.getTooltip();rows.push({id=20,type="text",icon="ui/icons/bravery.png",text="Inherited trades awaken at levels 4 and 8."});return rows;},
    // IsNew=false avoids a second recruitment wage increment. ScenarioOnly
    // would also hide the background icon; event-only is controlled by pools.
    function onUpdate(properties){this.restoreCost();this.character_background.onUpdate(properties);},
    function buildDescription(final=false){this.m.RawDescription=this.onBuildDescription();this.m.Description=this.m.RawDescription;},
    function onBuildDescription(){this.restoreCost();local flags=this.getContainer().getActor().getFlags();
        local former=flags.get("NE075.Ninth.FormerProfession");return (former==null ? "":"Before the Court he was a "+former+".\n\n")+this.m.BackgroundDescription;}
});
