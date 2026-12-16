this.ne_mournmail <- this.inherit("scripts/items/armor/mail_shirt",{
    m={},
    function create(){this.mail_shirt.create();this.m.ID="armor.body.ne_mournmail";
        this.m.Description="Blackened mail whose links have been opened and closed by several generations of mourners. Its weight is familiar long before its history is.";
        this.m.Condition=250;
        this.m.ConditionMax=250;
        this.m.StaminaModifier=-24;
        this.m.Value=3300;
        ::NarrativeExpansion.Artifacts.configure(this,"mournmail");
    },
    function onEquip(){this.mail_shirt.onEquip();::NarrativeExpansion.Artifacts.equip(this);},
    function onUnequip(){::NarrativeExpansion.Artifacts.unequip(this);this.mail_shirt.onUnequip();},
    function onCombatStarted(){this.mail_shirt.onCombatStarted();::NarrativeExpansion.Artifacts.begin(this);},
    function onCombatFinished(){this.mail_shirt.onCombatFinished();::NarrativeExpansion.Artifacts.finish(this);},
    function getTooltip(){return ::NarrativeExpansion.Artifacts.tooltip(this,this.mail_shirt.getTooltip());},
    function onDamageReceived(damage,fatality,attacker){local before=this.getCondition();this.mail_shirt.onDamageReceived(damage,fatality,attacker);
        if(this.m.NEArtifactBattle && damage>0 && before>this.getCondition())this.m.NEArtifactLowCondition=::Math.min(this.m.NEArtifactLowCondition,this.getCondition());},
    function updateVariant(){this.mail_shirt.updateVariant();this.m.IconLarge=::NarrativeExpansion.Artifacts.Items["mournmail"].Icon+".png";this.m.Icon=::NarrativeExpansion.Artifacts.Items["mournmail"].Icon+"_70x70.png";}
});
