// Native baseline retains modest attributes, normal talents and equipment.
this.ne_tollboat_hand_background <- this.inherit("scripts/skills/backgrounds/fisherman_background",{
    m={},
    function create(){
        this.fisherman_background.create();
        this.m.ID="background.ne_tollboat_hand";this.m.Name="Tollboat Hand";
        this.m.Icon="ui/backgrounds/ne_tollboat_hand.png";
        this.m.HiringCost=110;this.m.DailyCost=8;
        this.m.BackgroundDescription="He worked a small toll ferry, handling wet ropes, difficult loads and passengers who disliked paying. A lost boat ended that trade. He can still pull his weight, and would rather earn a wage than argue with another creditor.";
        this.m.GoodEnding="%name% put his savings from the %companyname% into a share of a ferry. He handled the rope and let his partner argue over the toll. The boat was small, but this time part of it belonged to him.";
        this.m.BadEnding="When the company broke up, %name% found another berth on a tollboat. The owner deducted the price of a rope from his first wages. He stayed until the river thawed, then went looking for work ashore.";
    },
    function onBuildDescription(){return this.m.BackgroundDescription;}
});
