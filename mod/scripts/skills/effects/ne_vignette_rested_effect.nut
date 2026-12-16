// One fixed, nonstacking day of light rest. Expiry belongs to the native actor's flags.
this.ne_vignette_rested_effect <- this.inherit("scripts/skills/skill",{
    function create() {
        this.m.ID="effects.ne_vignette_rested";this.m.Name="A Quiet Rest";
        this.m.Description="A quiet halt has helped this brother recover. +1 Fatigue Recovery until the next day.";
        this.m.Icon="ui/icons/fatigue.png";this.m.Type=::Const.SkillType.StatusEffect;
        this.m.Order=::Const.SkillOrder.VeryLast;this.m.IsActive=false;this.m.IsStacking=false;
    },
    function current() {
        if(::MSU.Serialization.IsLoading)return false;
        local until=this.getContainer().getActor().getFlags().get("NE010.RestedUntil"),day=::World.getTime().Days.tointeger();
        if(typeof until!="integer" || until<0 || until>day+1)throw "Invalid vignette rest expiry";
        return day<until;
    },
    function getTooltip(){return [{id=1,type="title",text=this.getName()},{id=2,type="description",text=this.getDescription()}];},
    function onUpdate(p){if(this.current())p.FatigueRecoveryRate+=1;},
    function onNewDay(){if(!::MSU.Serialization.IsLoading && !this.current())this.removeSelf();}
});
