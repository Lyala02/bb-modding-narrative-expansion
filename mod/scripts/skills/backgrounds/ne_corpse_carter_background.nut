// Native baseline retains modest attributes, normal talents and equipment.
this.ne_corpse_carter_background <- this.inherit("scripts/skills/backgrounds/gravedigger_background",{
    m={},
    function create(){
        this.gravedigger_background.create();
        this.m.ID="background.ne_corpse_carter";this.m.Name="Corpse Carter";
        this.m.Icon="ui/backgrounds/ne_corpse_carter.png";
        this.m.HiringCost=90;this.m.DailyCost=7;
        this.m.BackgroundDescription="He drove burial carts when other men would not touch the reins. Shovels and shrouds earned him a living, until too many graves refused to stay quiet. He asks for ordinary wages and work among the living.";
        this.m.GoodEnding="After leaving the %companyname%, %name% bought a sound cart and took work carrying the dead to a town burial ground. He kept the wheels greased and made the sexton pay him before the digging began.";
        this.m.BadEnding="%name% sold his share of the company's baggage and went back to hauling the dead. The cart was borrowed, the roads were worse, and the men who hired him still preferred to discuss payment afterward.";
    },
    function onBuildDescription(){return this.m.BackgroundDescription;}
});
