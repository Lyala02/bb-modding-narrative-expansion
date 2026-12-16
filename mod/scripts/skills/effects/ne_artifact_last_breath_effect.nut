this.ne_artifact_last_breath_effect <- this.inherit("scripts/skills/skill",{
    m={Pending=true,Active=false},
    function create(){this.m.ID="effects.ne_artifact_last_breath";this.m.Name="Last Breath";this.m.Icon="ui/items/accessory/ne_saints_rib_70x70.png";
        this.m.Description="One last turn. Then +30 Fatigue, even if the relic is removed. No further protection.";
        this.m.Type=::Const.SkillType.StatusEffect;this.m.IsActive=false;this.m.IsStacking=false;this.m.IsSerialized=false;this.m.IsRemovedAfterBattle=true;},
    function getTooltip(){local when=this.m.Active ? " this turn":" next turn";return [{id=1,type="title",text=this.m.Name},{id=2,type="description",text=this.m.Description},
        {id=3,type="text",icon="ui/icons/action_points.png",text="+4"+when},
        {id=4,type="text",icon="ui/icons/bravery.png",text="+20"+when},
        {id=5,type="text",icon="ui/icons/damage_dealt.png",text="+15%"+when}];},
    function onTurnStart(){if(!this.m.Pending)return;this.m.Pending=false;this.m.Active=true;
        local actor=this.getContainer().getActor();actor.setActionPoints(actor.getActionPoints()+4);},
    function onUpdate(p){if(this.m.Active){p.ActionPoints+=4;p.Bravery+=20;p.DamageTotalMult*=1.15;}},
    function onTurnEnd(){if(!this.m.Active)return;this.m.Active=false;
        local actor=this.getContainer().getActor();actor.setFatigue(::Math.min(actor.getFatigueMax(),actor.getFatigue()+30));this.removeSelf();}
});
