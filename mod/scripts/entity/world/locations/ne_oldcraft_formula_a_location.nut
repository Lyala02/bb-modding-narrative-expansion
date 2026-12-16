this.ne_oldcraft_formula_a_location <- this.inherit("scripts/entity/world/location",{
    m={},function create(){this.location.create();this.m.TypeID="location.ne_oldcraft_formula_a";this.m.LocationType=::Const.World.LocationType.Unique;
        this.m.IsShowingDefenders=false;this.m.IsShowingBanner=false;this.m.IsAttackable=true;this.m.IsAttackableByAI=false;this.m.IsDestructible=false;this.m.Resources=0;this.m.OnEnter="event.ne_old_craft_enter";},
    function getDescription(){return "A place marked in the company's account of the Old Craft.";},
    function onSpawned(){this.m.Name="The Roofless Workroom";this.location.onSpawned();},
    function onInit(){this.location.onInit();this.addSprite("body").setBrush("world_ruins_01");},
    function onDeserialize(input){this.location.onDeserialize(input);this.setVisited(false);}
});
