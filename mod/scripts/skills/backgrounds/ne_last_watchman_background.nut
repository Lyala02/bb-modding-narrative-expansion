// Event-only recruitment uses the native lowborn gravedigger origin filter.
this.ne_last_watchman_background <- this.inherit("scripts/skills/backgrounds/gravedigger_background",{
    m={},
    function create(){this.gravedigger_background.create();this.m.ID="background.ne_last_watchman";this.m.Name="Last Watchman";
        this.m.Icon="ui/backgrounds/ne_last_watchman.png";this.m.HiringCost=200;this.m.DailyCost=11;this.m.IsScenarioOnly=false;
        this.m.BackgroundDescription="The company broke open an old grave and found its occupant asking to be relieved. He remembers the watchhouse, the bread brought at dawn, and a hinge which squealed in the cold. He gives several answers when asked the year. His hands are warm. His stone bears the oldest answer.";
        this.m.GoodEnding="After leaving the %companyname%, %name% took work tending a little burial ground. Travellers remembered a clean gate, a lantern burning until dawn, and a watchman who always asked whether anyone else was still expected.";
        this.m.BadEnding="The last man to recognise %name% saw him standing beside a roadside grave with a borrowed spade. By the time help arrived, the earth was level and there was nobody left to relieve.";},
    function onBuildDescription(){return this.m.BackgroundDescription;},
    function onChangeAttributes(){local c=this.character_background.onChangeAttributes();
        c.Hitpoints=[5,5];c.Bravery=[20,20];c.Stamina=[0,0];c.MeleeSkill=[5,1];c.RangedSkill=[-2,-4];c.MeleeDefense=[0,-1];c.RangedDefense=[0,-2];c.Initiative=[-10,-10];return c;}
});
