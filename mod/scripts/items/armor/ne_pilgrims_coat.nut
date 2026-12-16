this.ne_pilgrims_coat <- this.inherit("scripts/items/armor/mail_shirt",{
    m={},
    function create(){this.mail_shirt.create();this.m.ID="armor.body.ne_pilgrims_coat";
        this.m.Description="Old mail hangs under a pilgrim's patched coat. The lining has been altered around a shoulder that would never sit straight again.";
        this.m.Condition=120;
        this.m.ConditionMax=120;
        this.m.StaminaModifier=-10;
        this.m.Value=2600;
        ::NarrativeExpansion.Artifacts.configure(this,"pilgrims_coat");
    },
    function onEquip(){this.mail_shirt.onEquip();::NarrativeExpansion.Artifacts.equip(this);},
    function onUnequip(){::NarrativeExpansion.Artifacts.unequip(this);this.mail_shirt.onUnequip();},
    function onCombatStarted(){this.mail_shirt.onCombatStarted();::NarrativeExpansion.Artifacts.begin(this);},
    function onCombatFinished(){this.mail_shirt.onCombatFinished();::NarrativeExpansion.Artifacts.finish(this);},
    function getTooltip(){return ::NarrativeExpansion.Artifacts.tooltip(this,this.mail_shirt.getTooltip());},
    function updateVariant(){this.mail_shirt.updateVariant();this.m.IconLarge=::NarrativeExpansion.Artifacts.Items["pilgrims_coat"].Icon+".png";this.m.Icon=::NarrativeExpansion.Artifacts.Items["pilgrims_coat"].Icon+"_70x70.png";}
});
