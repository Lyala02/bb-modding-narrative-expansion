this.ne_ashglass_crossbow <- this.inherit("scripts/items/weapons/crossbow",{
    m={},
    function create(){this.crossbow.create();this.m.ID="weapon.ne_ashglass_crossbow";
        this.m.Description="A black glass sight sits inside a brass hood. Its maker scratched out the first set of alignment marks and began again.";
        this.m.RegularDamage=50;
        this.m.RegularDamageMax=70;
        this.m.ArmorDamageMult=0.85;
        this.m.Condition=64;
        this.m.ConditionMax=64;
        this.m.StaminaModifier=-10;
        this.m.Value=3400;
        ::NarrativeExpansion.Artifacts.configure(this,"ashglass_crossbow");
    },
    function onEquip(){this.crossbow.onEquip();::NarrativeExpansion.Artifacts.equip(this);},
    function onUnequip(){::NarrativeExpansion.Artifacts.unequip(this);this.crossbow.onUnequip();},
    function onCombatStarted(){this.crossbow.onCombatStarted();::NarrativeExpansion.Artifacts.begin(this);},
    function onCombatFinished(){this.crossbow.onCombatFinished();::NarrativeExpansion.Artifacts.finish(this);},
    function getTooltip(){return ::NarrativeExpansion.Artifacts.tooltip(this,this.crossbow.getTooltip());},
    function onUse(skill){this.crossbow.onUse(skill);::NarrativeExpansion.Artifacts.use(this,skill);}
});
