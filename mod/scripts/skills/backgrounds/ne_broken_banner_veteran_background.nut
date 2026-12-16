this.ne_broken_banner_veteran_background <- this.inherit("scripts/skills/backgrounds/retired_soldier_background",{
    m={},
    function create(){
        this.retired_soldier_background.create();this.m.ID="background.ne_broken_banner_veteran";this.m.Name="Broken Banner Veteran";
        this.m.Icon="ui/backgrounds/ne_broken_banner_veteran.png";this.m.HiringCost=650;this.m.DailyCost=20;
        this.m.BackgroundDescription="He kept a torn pennon when the Copper Rooks broke, rescuing it from a man who needed to wrap a kettle. He asks who gives orders after the captain falls and dislikes being answered with a speech. On the march he finds a second breath before the others. Once camp is made, he is slower getting up again.";
        this.m.GoodEnding="%name% rented a room after leaving the %companyname%. The landlord complained about visitors arriving with muddy boots. His tenant bought a second mat and kept the larger table. A faded copper bird hung where it could be taken down without disturbing the wall.";
        this.m.BadEnding="When the %companyname% scattered, %name% packed another scrap of cloth beside the old pennon. At the next muster a clerk asked how many companies he had lost. He told the clerk to call the names and leave him to count his own.";
    },
    function onBuildDescription(){return this.m.BackgroundDescription;},
    function onUpdate(p){this.retired_soldier_background.onUpdate(p);p.FatigueRecoveryRate+=2;p.Stamina-=5;},
    function getTooltip(){local rows=this.retired_soldier_background.getTooltip();rows.push({id=21,type="text",icon="ui/icons/fatigue.png",
        text="+2 Fatigue recovery / turn. -5 maximum Fatigue."});return rows;}
});
