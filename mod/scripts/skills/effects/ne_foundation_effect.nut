this.ne_foundation_effect <- this.inherit("scripts/skills/skill",{
    m={},function create(){this.m.ID="effects.ne_foundation";this.m.Name="Foundation Restored";this.m.Description="The Old Craft returned strength to this body. Its history remains its own.";
        this.m.Icon="ui/skills/ne_made_whole.png";this.m.Type=::Const.SkillType.StatusEffect;this.m.IsActive=false;this.m.IsStacking=false;this.m.IsRemovedAfterBattle=false;},
    function onUpdate(p){local b=::NarrativeExpansion.OldCraftTreatments.current(this.getContainer().getActor());p.Hitpoints+=b[0];p.Stamina+=b[1];p.Initiative+=b[2];},
    function getTooltip(){local b=::NarrativeExpansion.OldCraftTreatments.current(this.getContainer().getActor());return [{id=1,type="title",text=this.getName()},{id=2,type="description",text=this.m.Description},
        {id=3,type="text",icon="ui/icons/health.png",text="+"+b[0]},
        {id=4,type="text",icon="ui/icons/fatigue.png",text="+"+b[1]+" maximum"},
        {id=5,type="text",icon="ui/icons/initiative.png",text="+"+b[2]}];}
});
