this.ne_reflection <- this.inherit("scripts/entity/tactical/human",{
    m={ReflectionMoodState=::Const.MoodState.Neutral,ReflectionLevel=1},
    // Native Determined/Dastard/Oath of Honor and Student/injury tooltips read
    // this bounded context. A reflection remains an NPC, never a player actor.
    function getMoodState(){return this.m.ReflectionMoodState;},
    function getLevel(){return this.m.ReflectionLevel;},
    function create(){this.human.create();this.m.Type=::Const.EntityType.Mercenary;this.m.XP=350;this.m.IsGeneratingKillName=false;this.m.Bodies=::Const.Bodies.AllMale;
        this.m.AIAgent=::new("scripts/ai/tactical/agents/bounty_hunter_melee_agent");this.m.AIAgent.setActor(this);},
    function onInit(){this.human.onInit();this.getFlags().set("NE080.Reflection",true);},
    function assignRandomEquipment(){},
    function generateCorpse(tile,fatality,killer){
        // Calling human.generateCorpse would already schedule crisis revival.
        local corpse=clone ::Const.Corpse;corpse.Tile=tile;corpse.Faction=this.getFaction();corpse.CorpseName=this.getName();corpse.Name=this.getName();
        corpse.Type="scripts/entity/tactical/ne_reflection";corpse.Value=0.0;corpse.Hitpoints=0.0;corpse.Items=null;corpse.IsResurrectable=false;corpse.IsConsumable=false;corpse.IsHeadAttached=fatality!=::Const.FatalityType.Decapitated;
        return corpse;
    }
});
