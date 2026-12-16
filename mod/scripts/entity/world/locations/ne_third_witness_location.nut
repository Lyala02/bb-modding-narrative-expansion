this.ne_third_witness_location <- this.inherit("scripts/entity/world/location",{
    m={},
    function create(){this.location.create();this.m.TypeID="location.ne_third_witness";this.m.LocationType=::Const.World.LocationType.Unique;
        this.m.IsShowingDefenders=false;this.m.IsShowingBanner=false;this.m.IsAttackable=true;this.m.VisibilityMult=0.8;this.m.Resources=0;this.m.OnEnter="event.ne_third_witness_enter";},
    function getDescription(){return "Two polished walls stand in a roofless court. A smaller frame faces away from the road.";},
    function onSpawned(){this.m.Name="House of the Third Witness";this.location.onSpawned();},
    function onInit(){this.location.onInit();this.addSprite("body").setBrush("ne_third_witness_world");},
    function onDeserialize(input){this.location.onDeserialize(input);this.setVisited(false);}
});
