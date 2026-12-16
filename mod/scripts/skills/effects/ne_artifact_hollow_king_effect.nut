this.ne_artifact_hollow_king_effect <- this.inherit("scripts/skills/skill",{
    m={},function create(){this.m.ID="effects.ne_artifact_hollow_king";this.m.Name="The Hollow King";
        this.m.Description="The buckler broke. Fight on until battle ends.";this.m.Icon="ui/items/shields/ne_hollow_kings_buckler_70x70.png";
        this.m.Type=::Const.SkillType.StatusEffect;this.m.IsActive=false;this.m.IsStacking=false;this.m.IsSerialized=false;this.m.IsRemovedAfterBattle=true;},
    function getTooltip(){return [{id=1,type="title",text=this.m.Name},{id=2,type="description",text=this.m.Description},
        {id=3,type="text",icon="ui/icons/melee_skill.png",text="+15"},
        {id=4,type="text",icon="ui/icons/bravery.png",text="+15"},
        {id=5,type="text",icon="ui/icons/damage_dealt.png",text="+10%"}];},
    function onUpdate(p){p.MeleeSkill+=15;p.Bravery+=15;p.DamageTotalMult*=1.10;}
});
