this.ne_late_bell <- this.inherit("scripts/items/weapons/winged_mace",{
    m={},
    function create(){this.winged_mace.create();this.m.ID="weapon.ne_late_bell";
        this.m.Description="The mace's flanges were cast from an old bell and reforged around an iron core. A dull note hangs in the head when it strikes stone.";
        this.m.RegularDamage=40;this.m.RegularDamageMax=60;
        this.m.StaminaModifier=-10;
        this.m.Value=3000;
        ::NarrativeExpansion.Artifacts.configure(this,"late_bell");
    },
    function onEquip(){this.winged_mace.onEquip();::NarrativeExpansion.Artifacts.equip(this);},
    function onUnequip(){::NarrativeExpansion.Artifacts.unequip(this);this.winged_mace.onUnequip();},
    function onCombatStarted(){this.winged_mace.onCombatStarted();::NarrativeExpansion.Artifacts.begin(this);},
    function onCombatFinished(){this.winged_mace.onCombatFinished();::NarrativeExpansion.Artifacts.finish(this);},
    function getTooltip(){return ::NarrativeExpansion.Artifacts.tooltip(this,this.winged_mace.getTooltip());},
    function onUpdateProperties(p){this.winged_mace.onUpdateProperties(p);p.Initiative-=8;}
});
