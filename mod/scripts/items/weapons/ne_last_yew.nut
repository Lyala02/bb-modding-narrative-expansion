this.ne_last_yew <- this.inherit("scripts/items/weapons/war_bow",{
    m={},
    function create(){this.war_bow.create();this.m.ID="weapon.ne_last_yew";
        this.m.Description="An old yew bow, dark with oil and worn smooth above the grip. A small antler has been cut into the horn nock. No maker put his name to it.";
        this.m.RegularDamage=65;this.m.RegularDamageMax=91;
        this.m.RangeMax=8;this.m.RangeIdeal=8;this.m.Value=10000;
        ::NarrativeExpansion.Artifacts.configure(this,"last_yew");
    },
    function onEquip(){
        // Native skill IDs and costs remain intact. Only this exact bow adds
        // the derived Aimed Shot; every other bow keeps the native active.
        this.weapon.onEquip();
        this.addSkill(this.new("scripts/skills/actives/quick_shot"));
        this.addSkill(this.new("scripts/skills/actives/ne_last_yew_aimed_shot"));
        ::NarrativeExpansion.Artifacts.equip(this);
    },
    function onUnequip(){::NarrativeExpansion.Artifacts.unequip(this);this.war_bow.onUnequip();},
    function onCombatStarted(){this.war_bow.onCombatStarted();::NarrativeExpansion.Artifacts.begin(this);},
    function onCombatFinished(){this.war_bow.onCombatFinished();::NarrativeExpansion.Artifacts.finish(this);},
    function getTooltip(){return ::NarrativeExpansion.Artifacts.tooltip(this,this.war_bow.getTooltip());}
});
