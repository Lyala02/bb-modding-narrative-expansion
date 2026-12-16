this.ne_bladebound_trait <- this.inherit("scripts/skills/traits/character_trait", {
    m={},
    function create(){this.character_trait.create();this.m.ID="trait.ne_bladebound";this.m.Name="Bladebound";
        this.m.Icon="ui/traits/ne_bladebound.png";this.m.Description="The Ashen Oath remembers him. Its gifts awaken only while he wields the original sword.";},
    function isAwake(){local actor=this.getContainer().getActor();if(actor==null)return false;local sword=::NarrativeExpansion.Echoes.sword(actor);
        return ::NarrativeExpansion.Echoes.entitled(actor,sword) && sword.balance().Enabled;},
    function getTooltip(){local awake=this.isAwake();local rows=[{id=1,type="title",text=this.getName()},{id=2,type="description",text=this.getDescription()},
        {id=10,type="text",icon="ui/icons/special.png",text=awake ? "Bound sword equipped." : "Dormant: equip the bound sword with Stories enabled."}];
        if(awake){rows.push({id=11,type="text",icon="ui/icons/bravery.png",text="+3 Resolve"});
            rows.push({id=12,type="text",icon="ui/icons/melee_skill.png",text="+2 Melee Skill"});}
        return rows;},
    function onUpdate(properties){if(!this.isAwake())return;properties.Bravery+=3;properties.MeleeSkill+=2;}
});
