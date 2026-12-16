this.ne_watchmans_token <- this.inherit("scripts/items/accessory/accessory",{
    m={},
    function create(){this.accessory.create();this.m.ID="accessory.ne_watchmans_token";
        this.m.Description="A brass duty token with a hole worn oval by its cord. A row of little cuts marks nights that ended quietly enough to count.";
        this.m.Value=2600;
        this.m.AddGenericSkill=false;this.m.IsDroppedAsLoot=true;
        ::NarrativeExpansion.Artifacts.configure(this,"watchmans_token");
    },
    function onEquip(){this.accessory.onEquip();::NarrativeExpansion.Artifacts.equip(this);},
    function onUnequip(){::NarrativeExpansion.Artifacts.unequip(this);this.accessory.onUnequip();},
    function onCombatStarted(){this.accessory.onCombatStarted();::NarrativeExpansion.Artifacts.begin(this);},
    function onCombatFinished(){this.accessory.onCombatFinished();::NarrativeExpansion.Artifacts.finish(this);},
    function getTooltip(){return ::NarrativeExpansion.Artifacts.tooltip(this,this.accessory.getTooltip());}
});
