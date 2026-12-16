this.ne_eight_keep_watch_effect <- this.inherit("scripts/skills/skill",{
    m={Candidate=false},
    function create(){this.m.ID="effects.ne_eight_keep_watch";this.m.Name="Eight Keep Watch";this.m.Icon="ui/skills/ne_eight_keep_watch.png";
        this.m.Description="Halves the first hostile hit damaging armour or HP each turn. Misses and shield-only hits preserve it. Waiting does not renew it; ongoing damage and Lend a Heartbeat bypass it.";
        this.m.Type=this.Const.SkillType.StatusEffect;this.m.Order=this.Const.SkillOrder.VeryLast;this.m.IsActive=false;this.m.IsHidden=false;this.m.IsSerialized=false;},
    function flags(){return this.getContainer().getActor().getFlags();},
    function ready(){return this.flags().get("NE075.Ninth.WatchReady")==true;},
    function getTooltip(){local rows=this.skill.getTooltip();rows.push({id=10,type="text",icon="ui/icons/special.png",text=this.ready() ? "The eight are watching.":"Spent until next turn."});return rows;},
    function onCombatStarted(){this.flags().set("NE075.Ninth.WatchReady",true);this.m.Candidate=false;},
    function onTurnStart(){this.flags().set("NE075.Ninth.WatchReady",true);this.m.Candidate=false;},
    function onBeforeDamageReceived(attacker,skill,hit,properties){local actor=this.getContainer().getActor();
        this.m.Candidate=attacker!=null && attacker!=actor && skill!=null && skill.isAttack() && !skill.isType(this.Const.SkillType.DamageOverTime) && !actor.isAlliedWith(attacker);
        // Property previews may visit this callback. Only the native confirmed
        // damage notification below consumes the saved ready flag.
        if(this.ready() && this.m.Candidate)properties.DamageReceivedTotalMult*=0.5;
    },
    function onDamageReceived(attacker,hp,armour){if(this.ready() && this.m.Candidate && hp+armour>0)this.flags().set("NE075.Ninth.WatchReady",false);this.m.Candidate=false;}
});
