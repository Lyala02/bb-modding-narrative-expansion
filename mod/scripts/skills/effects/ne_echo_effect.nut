this.ne_echo_effect <- this.inherit("scripts/skills/skill", {
    m={State=null,Config=null,InBattle=false,NextAt=0.0},
    function create(){this.m.ID="effects.ne_echo";this.m.Name="The Remembered Cut";this.m.Description="Anchored until all Echoes resolve next turn: cannot move, rotate, be displaced or stunned. Echo kills trigger ordinary perks; AP refunds can exceed the maximum.";
        this.m.Icon="ui/skills/ne_remembered_cut.png";this.m.Type=this.Const.SkillType.StatusEffect;this.m.Order=this.Const.SkillOrder.VeryLast;
        this.m.IsActive=false;this.m.IsStacking=false;this.m.IsSerialized=false;this.m.State=::NarrativeExpansion.EchoLedger.newState();this.m.Config=::NarrativeExpansion.SwordBalance.snapshot();},
    function isHidden(){return !this.m.State.Active;},
    function getTooltip(){return [{id=1,type="title",text=this.getName()},{id=2,type="description",text=this.getDescription()},
        {id=10,type="text",icon="ui/icons/special.png",text="Recorded attacks: "+this.m.State.Records.len()+"."}];},
    function onUpdate(p){if(!this.m.State.Active)return;
        p.IsRooted=true;p.IsMovable=false;p.IsImmuneToRotation=true;p.IsImmuneToKnockBackAndGrab=true;p.IsImmuneToStun=true;},
    function onTurnEnd(){::NarrativeExpansion.EchoLedger.endTurn(this.m.State);},
    function onMovementFinished(){::NarrativeExpansion.Echoes.breakStance(this.getContainer().getActor());},
    function onDeath(fatality){::NarrativeExpansion.EchoMarkers.forget(this.getContainer().getActor());::NarrativeExpansion.EchoLedger.cleanup(this.m.State);},
    function onCombatStarted(){this.m.State=::NarrativeExpansion.EchoLedger.newState();this.m.Config=::NarrativeExpansion.SwordBalance.snapshot();this.m.InBattle=true;this.m.NextAt=0.0;},
    function onCombatFinished(){::NarrativeExpansion.EchoMarkers.forget(this.getContainer().getActor());::NarrativeExpansion.EchoLedger.cleanup(this.m.State);this.m.InBattle=false;}
});
