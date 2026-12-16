this.ne_remembered_cut <- this.inherit("scripts/skills/skill", {
    m={},
    function create(){this.m.ID="actives.ne_remembered_cut";this.m.Name="The Remembered Cut";
        this.m.Description="Repeat your sword attacks against the same hexes next turn, with fresh hit rolls. Until the repeated attacks finish: cannot move, rotate, be displaced or stunned. Requires the bound Ashen Oath.";
        this.m.Icon="ui/skills/ne_remembered_cut.png";this.m.IconDisabled="ui/skills/ne_remembered_cut.png";this.m.Overlay="";this.m.Type=this.Const.SkillType.Active;
        this.m.Order=this.Const.SkillOrder.NonTargeted;this.m.IsActive=true;this.m.IsTargeted=false;this.m.ActionPointCost=0;this.m.FatigueCost=15;this.m.IsSerialized=false;},
    function effect(){return ::NarrativeExpansion.Echoes.effect(this.getContainer().getActor());},
    function getFatigueCost(){local effect=this.effect();return effect==null || !effect.m.InBattle ? ::NarrativeExpansion.SwordBalance.snapshot().ActivationFatigue : effect.m.Config.ActivationFatigue;},
    function isUsable(){local actor=this.getContainer().getActor(),effect=this.effect();return effect!=null && effect.m.InBattle && effect.m.Config.Enabled && !effect.m.State.Active
        && effect.m.State.Spent<effect.m.Config.Activations && ::NarrativeExpansion.Echoes.entitled(actor,this.m.Item) && this.skill.isUsable();},
    function getTooltip(){local rows=this.getDefaultUtilityTooltip(),effect=this.effect(),config=effect!=null && effect.m.InBattle ? effect.m.Config : ::NarrativeExpansion.SwordBalance.snapshot();
        rows.push({id=10,type="text",icon="ui/icons/damage_dealt.png",text=config.EchoDamage+"% Echo damage"});
        rows.push({id=11,type="text",icon="ui/icons/melee_skill.png",text=config.EchoAccuracy==100 ? "Normal hit chance":config.EchoAccuracy+"% of normal Melee Skill"});
        local recorded=effect==null ? 0 : effect.m.State.Records.len();
        rows.push({id=12,type="text",icon="ui/icons/special.png",text=config.Activations+(config.Activations==1 ? " use":" uses")+" / battle; "+recorded+(recorded==1 ? " attack recorded":" attacks recorded")});
        if(config.SuppressZoneOfControl)rows.push({id=13,type="text",icon="ui/icons/special.png",text="No zone of control while anchored."});return rows;},
    function onUse(user,tile){local effect=this.effect(),state=effect.m.State,origin=user.getTile();state.Spent++;state.Active=true;state.Recording=true;
        state.X=origin.SquareCoords.X;state.Y=origin.SquareCoords.Y;state.Record=0;state.Strike=0;state.Records=[];
        if(effect.m.Config.SuppressZoneOfControl)user.setZoneOfControl(origin,false);user.getSkills().update();user.setDirty(true);return true;}
});
