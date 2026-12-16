// Native obituary cause only; never attached to a living actor.
this.ne_ninth_offering_effect <- this.inherit("scripts/skills/skill",{
    m={},
    function create(){this.m.ID="effects.ne_ninth_offering";this.m.Name="The Court of Nine";this.m.Type=this.Const.SkillType.StatusEffect;this.m.IsActive=false;this.m.IsHidden=true;this.m.IsSerialized=false;},
    function getKilledString(){return "Sacrificed at the Court of Nine";}
});
