this.ne_artifact_effect <- this.inherit("scripts/skills/skill",{
    m={Key="",Watchful=false,CachedAlone=false},
    function create() {
        this.m.ID="effects.ne_artifact";this.m.Name="Remembered Craft";
        this.m.Icon="ui/skills/ne_made_whole.png";this.m.Type=::Const.SkillType.StatusEffect;
        this.m.IsActive=false;this.m.IsStacking=false;this.m.IsSerialized=false;
        this.m.IsRemovedAfterBattle=false;
    },
    function configure(key) {this.m.Key=key;this.m.ID="effects.ne_artifact_"+key;this.m.Name=::NarrativeExpansion.Artifacts.Items[key].Name;this.m.Icon="ui/items/"+::NarrativeExpansion.Artifacts.Items[key].Icon+"_70x70.png";},
    function current() {local item=::NarrativeExpansion.SceneSafety.unwrap(this.getItem());return item!=null && ::NarrativeExpansion.Artifacts.equipped(item) ? item : null;},
    function getTooltip() {return ::NarrativeExpansion.Artifacts.ruleTooltip(this.m.Key,[{id=1,type="title",text=this.m.Name}]);},
    function isHidden() {return this.current()==null || !this.current().m.NEArtifactBattle;},
    function onUpdate(p) {
        local item=this.current();if(item==null || !item.m.NEArtifactBattle)return;
        local A=::NarrativeExpansion.Artifacts,actor=this.getContainer().getActor();
        switch(this.m.Key) {
            case "mournmail":local n=A.mournSteps(item);p.MeleeSkill+=n*3;p.Bravery+=n*3;break;
            case "pilgrims_coat":local n=::Math.min(3,actor.getSkills().query(::Const.SkillType.PermanentInjury,true).len());p.Bravery+=n*5;p.MeleeDefense+=n*3;break;
            case "last_man_falchion":this.m.CachedAlone=A.adjacent(actor,true)==0;if(this.m.CachedAlone)p.MeleeDefense+=8;break;
            case "bridgekeeper_spear":p.MeleeDefense+=item.m.NEArtifactBridge*3;break;
            case "watchmans_token":if(this.m.Watchful){p.MeleeDefense+=10;p.RangedDefense+=10;}
break;
        }
    },
    function onAnySkillUsed(skill,target,p) {
        local item=this.current(),A=::NarrativeExpansion.Artifacts;
        if(item==null || !A.ownsAttack(item,skill))return;
        local actor=this.getContainer().getActor();
        switch(this.m.Key) {
            case "nine_notches":p.DamageTotalMult*=1.0+::Math.min(10,::Math.floor(actor.getFatigue()/10.0))*0.02;break;
            case "last_man_falchion":if(A.adjacent(actor,true)==0)p.MeleeSkill+=8;break;
            case "bridgekeeper_spear":p.MeleeSkill+=item.m.NEArtifactBridge*5;break;
            case "ashglass_crossbow":if(skill.getID()=="actives.shoot_bolt"){
                local shot=item.m.NEArtifactShot,n=item.m.NEArtifactCorrection;
                if(A.paid(item,skill) && shot!=null && shot.Skill==skill){n=shot.Initial;p.NEArtifactShotCounter <- shot.Counter;}
                p.RangedSkill+=n*8;p.DamageDirectAdd+=n*0.05;}
break;
            case "late_bell":if(A.hostile(actor,target) && A.completed(target)){p.MeleeSkill+=10;p.DamageTotalMult*=1.15;}
break;
        }
    },
    function onBeingAttacked(attacker,skill,p) {
        if(this.m.Key!="last_man_falchion" || this.current()==null || !this.current().m.NEArtifactBattle)return;
        // Native defense starts from cached current properties. Correct it using
        // present tiles even if another actor moved or died since that refresh.
        local alone=::NarrativeExpansion.Artifacts.adjacent(this.getContainer().getActor(),true)==0;
        if(alone!=this.m.CachedAlone)p.MeleeDefense+=alone ? 8 : -8;
    },
    function onTurnStart() {
        this.m.Watchful=false;
        local item=this.current();
        if(item!=null && item.m.NEArtifactBattle && this.m.Key=="bridgekeeper_spear")
            item.m.NEArtifactBridge=::Math.min(3,::NarrativeExpansion.Artifacts.adjacent(this.getContainer().getActor(),false));
    },
    function onTurnEnd() {
        if(this.m.Key!="watchmans_token")return;
        local actor=this.getContainer().getActor(),item=this.current();
        this.m.Watchful=item!=null && item.m.NEArtifactBattle && actor.m.NEArtifactActivationEligible
            && !actor.getCurrentProperties().IsStunned && actor.getMoraleState()!=::Const.MoraleState.Fleeing && actor.getActionPoints()>=4;
    },
    function onTargetMissed(skill,target) {local item=this.current();if(item!=null && this.m.Key=="ashglass_crossbow")::NarrativeExpansion.Artifacts.shot(item,skill,target,false);},
    function onTargetHit(skill,target,body,hp,armour) {local item=this.current();if(item!=null && this.m.Key=="ashglass_crossbow")::NarrativeExpansion.Artifacts.shot(item,skill,target,true);},
    function onCombatFinished() {this.m.Watchful=false;this.m.CachedAlone=false;},
    function onRemoved() {this.m.Watchful=false;}
});
