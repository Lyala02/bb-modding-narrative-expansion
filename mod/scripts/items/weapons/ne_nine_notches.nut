this.ne_nine_notches <- this.inherit("scripts/items/weapons/butchers_cleaver",{
    m={},
    function create(){this.butchers_cleaver.create();this.m.ID="weapon.ne_nine_notches";
        this.m.Description="Nine shallow marks lie above the grip. They have outlasted a score of deeper cuts along the edge.";
        this.m.RegularDamage=45;
        this.m.RegularDamageMax=65;
        this.m.ArmorDamageMult=1.0;
        this.m.DirectDamageMult=0.25;
        this.m.Condition=72;
        this.m.ConditionMax=72;
        this.m.StaminaModifier=-8;
        this.m.Value=3000;
        ::NarrativeExpansion.Artifacts.configure(this,"nine_notches");
    },
    function onEquip(){this.butchers_cleaver.onEquip();::NarrativeExpansion.Artifacts.equip(this);},
    function onUnequip(){::NarrativeExpansion.Artifacts.unequip(this);this.butchers_cleaver.onUnequip();},
    function onCombatStarted(){this.butchers_cleaver.onCombatStarted();::NarrativeExpansion.Artifacts.begin(this);},
    function onCombatFinished(){this.butchers_cleaver.onCombatFinished();::NarrativeExpansion.Artifacts.finish(this);},
    function getTooltip(){return ::NarrativeExpansion.Artifacts.tooltip(this,this.butchers_cleaver.getTooltip());},
    function onUse(skill){this.butchers_cleaver.onUse(skill);::NarrativeExpansion.Artifacts.use(this,skill);}
});
