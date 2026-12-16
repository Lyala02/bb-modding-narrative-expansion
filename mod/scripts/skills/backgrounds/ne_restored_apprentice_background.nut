this.ne_restored_apprentice_background <- this.inherit("scripts/skills/backgrounds/apprentice_background",{
    m={},function create(){this.apprentice_background.create();this.m.ID="background.ne_restored_apprentice";this.m.Name="Restored Apprentice";this.m.Icon="ui/backgrounds/ne_restored_apprentice.png";this.m.DailyCost=14;this.m.HiringCost=0;
        this.m.BackgroundDescription="He arrived at the White Retort unable to earn a meal with his hands. The scholar rebuilt what he could, then taught him to wash glass and question the labels. He knows the common preparations, not the Old Craft. Now he would learn what ordinary men do with an ordinary morning.";
        this.m.GoodEnding="%name% carried the %companyname%'s stories into a modest workshop. He never promised a miracle. Customers often returned anyway.";
        this.m.BadEnding="%name% returned to the White Retort with more scars than answers. The old man found him a stool and asked him to wash the glass.";},
    function onBuildDescription(){return this.m.BackgroundDescription;},
    function onChangeAttributes(){local c=this.apprentice_background.onChangeAttributes();c.Hitpoints[0]+=18;c.Hitpoints[1]+=18;c.Stamina[0]-=5;c.Stamina[1]-=5;c.Initiative[0]-=5;c.Initiative[1]-=5;return c;},
    function onUpdate(p){this.apprentice_background.onUpdate(p);p.ThresholdToReceiveInjuryMult*=1.25;},
    function getTooltip(){local rows=this.apprentice_background.getTooltip();rows.push({id=21,type="text",icon="ui/icons/health.png",text="+25% injury threshold"});return rows;}
});
