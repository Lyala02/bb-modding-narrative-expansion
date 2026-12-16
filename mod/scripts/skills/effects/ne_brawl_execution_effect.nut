this.ne_brawl_execution_effect <- this.inherit("scripts/skills/skill",{
    m={},
    function create(){this.m.ID="effects.ne_brawl_execution";this.m.Name="The camp watch";this.m.Type=::Const.SkillType.StatusEffect;this.m.IsActive=false;this.m.IsHidden=true;this.m.IsSerialized=false;},
    function getKilledString(){return "Shot on the captain's order after the camp brawl";}
});
