// Native baseline retains modest attributes, normal talents and equipment.
this.ne_disbanded_levy_background <- this.inherit("scripts/skills/backgrounds/militia_background",{
    m={},
    function create(){
        this.militia_background.create();
        this.m.ID="background.ne_disbanded_levy";this.m.Name="Disbanded Levy";
        this.m.Icon="ui/backgrounds/ne_disbanded_levy.png";
        this.m.HiringCost=140;this.m.DailyCost=11;
        this.m.BackgroundDescription="He learned enough soldiering to stand in a levy line, then watched the levy dissolve when its pay stopped. His faded colours prove little about the lords who claimed him. He offers practiced hands and asks what this company actually pays.";
        this.m.GoodEnding="%name% left the %companyname% for a place in a town watch. He checked the pay chest before swearing in. The watchmen soon learned to ask him about wages before asking him about the lord he had once served.";
        this.m.BadEnding="After the company broke apart, %name% sold the last of his old colours for food. He joined another muster outside a different town, keeping his place near the road until the first wages were counted.";
    },
    function onBuildDescription(){return this.m.BackgroundDescription;}
});
