this.ne_hollow_kings_buckler <- this.inherit("scripts/items/shields/buckler_shield",{
    m={},
    function create(){this.buckler_shield.create();this.m.ID="shield.ne_hollow_kings_buckler";
        this.m.Description="The bronze boss encloses folded repair strips and rivets. Every keeper seems to have expected the next keeper to need them.";
        this.m.MeleeDefense=12;this.m.RangedDefense=8;
        this.m.Condition=28;
        this.m.ConditionMax=28;
        this.m.StaminaModifier=-5;
        this.m.Value=2400;
        ::NarrativeExpansion.Artifacts.configure(this,"hollow_kings_buckler");
    },
    function onEquip(){this.buckler_shield.onEquip();::NarrativeExpansion.Artifacts.equip(this);},
    function onUnequip(){::NarrativeExpansion.Artifacts.unequip(this);this.buckler_shield.onUnequip();},
    function onCombatStarted(){this.buckler_shield.onCombatStarted();::NarrativeExpansion.Artifacts.begin(this);},
    function onCombatFinished(){this.buckler_shield.onCombatFinished();::NarrativeExpansion.Artifacts.finish(this);},
    function getTooltip(){return ::NarrativeExpansion.Artifacts.tooltip(this,this.buckler_shield.getTooltip());},
    function applyShieldDamage(damage,sound=true){local A=::NarrativeExpansion.Artifacts,actor=A.owner(this),before=this.getCondition(),wasEquipped=A.equipped(this);
        this.buckler_shield.applyShieldDamage(damage,sound);A.shieldBroken(this,actor,before,wasEquipped);},
    function updateVariant(){this.buckler_shield.updateVariant();this.m.IconLarge=::NarrativeExpansion.Artifacts.Items["hollow_kings_buckler"].Icon+".png";this.m.Icon=::NarrativeExpansion.Artifacts.Items["hollow_kings_buckler"].Icon+"_70x70.png";}
});
