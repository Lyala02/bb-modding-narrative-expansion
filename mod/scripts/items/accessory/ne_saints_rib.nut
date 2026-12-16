this.ne_saints_rib <- this.inherit("scripts/items/accessory/accessory",{
    m={},
    function create(){this.accessory.create();this.m.ID="accessory.ne_saints_rib";
        this.m.Description="A short rib, once broken and joined with an iron pin. Supply marks survive beneath the prayers carved into its case.";
        this.m.Value=3600;
        this.m.AddGenericSkill=false;this.m.IsDroppedAsLoot=true;
        ::NarrativeExpansion.Artifacts.configure(this,"saints_rib");
    },
    function onEquip(){this.accessory.onEquip();::NarrativeExpansion.Artifacts.equip(this);},
    function onUnequip(){::NarrativeExpansion.Artifacts.unequip(this);this.accessory.onUnequip();},
    function onCombatStarted(){this.accessory.onCombatStarted();::NarrativeExpansion.Artifacts.begin(this);},
    function onCombatFinished(){this.accessory.onCombatFinished();::NarrativeExpansion.Artifacts.finish(this);},
    function getTooltip(){return ::NarrativeExpansion.Artifacts.tooltip(this,this.accessory.getTooltip());}
});
