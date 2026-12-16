this.ne_bridgekeeper_spear <- this.inherit("scripts/items/weapons/fighting_spear",{
    m={},
    function create(){this.fighting_spear.create();this.m.ID="weapon.ne_bridgekeeper_spear";
        this.m.Description="A short crosspiece keeps a wounded enemy from sliding down the shaft. Someone replaced its leather binding with a strip cut from a bridge tollbook.";
        this.m.RegularDamage=40;this.m.RegularDamageMax=50;
        this.m.StaminaModifier=-11;
        this.m.Value=3200;
        ::NarrativeExpansion.Artifacts.configure(this,"bridgekeeper_spear");
    },
    function onEquip(){this.fighting_spear.onEquip();::NarrativeExpansion.Artifacts.equip(this);},
    function onUnequip(){::NarrativeExpansion.Artifacts.unequip(this);this.fighting_spear.onUnequip();},
    function onCombatStarted(){this.fighting_spear.onCombatStarted();::NarrativeExpansion.Artifacts.begin(this);},
    function onCombatFinished(){this.fighting_spear.onCombatFinished();::NarrativeExpansion.Artifacts.finish(this);},
    function getTooltip(){return ::NarrativeExpansion.Artifacts.tooltip(this,this.fighting_spear.getTooltip());}
});
