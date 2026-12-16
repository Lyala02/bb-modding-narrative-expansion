this.ne_unquiet_sleep_trait <- this.inherit("scripts/skills/traits/character_trait", {
    m={},
    function create(){this.character_trait.create();this.m.ID="trait.ne_unquiet_sleep";this.m.Name="Unquiet Sleep";
        this.m.Description="After the Court of Nine, familiar voices answer from empty places when this man tries to sleep.";
        this.m.Icon="ui/traits/ne_unquiet_sleep.png";this.m.Titles=[];},
    function getTooltip(){local rows=this.character_trait.getTooltip();
        rows.push({id=10,type="text",icon="ui/icons/bravery.png",text="[color="+this.Const.UI.Color.NegativeValue+"]-5[/color] Resolve"});
        rows.push({id=11,type="text",icon="ui/icons/fatigue.png",text="[color="+this.Const.UI.Color.NegativeValue+"]-5[/color] maximum Fatigue"});return rows;},
    function onUpdate(p){p.Bravery-=5;p.Stamina-=5;}
});
