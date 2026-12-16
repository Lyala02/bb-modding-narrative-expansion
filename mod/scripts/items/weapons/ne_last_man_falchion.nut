this.ne_last_man_falchion <- this.inherit("scripts/items/weapons/falchion",{
    m={},
    function create(){this.falchion.create();this.m.ID="weapon.ne_last_man_falchion";
        this.m.Description="The grip is polished on one side, where a thumb pressed against it through a long watch on a narrow stair.";
        this.m.RegularDamage=45;
        this.m.RegularDamageMax=55;
        this.m.ArmorDamageMult=0.8;
        this.m.Condition=64;
        this.m.ConditionMax=64;
        this.m.StaminaModifier=-8;
        this.m.Value=2700;
        ::NarrativeExpansion.Artifacts.configure(this,"last_man_falchion");
    },
    function onEquip(){this.falchion.onEquip();::NarrativeExpansion.Artifacts.equip(this);},
    function onUnequip(){::NarrativeExpansion.Artifacts.unequip(this);this.falchion.onUnequip();},
    function onCombatStarted(){this.falchion.onCombatStarted();::NarrativeExpansion.Artifacts.begin(this);},
    function onCombatFinished(){this.falchion.onCombatFinished();::NarrativeExpansion.Artifacts.finish(this);},
    function getTooltip(){return ::NarrativeExpansion.Artifacts.tooltip(this,this.falchion.getTooltip());}
});
