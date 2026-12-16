this.ne_artifact_site_location <- this.inherit("scripts/entity/world/location",{
    m={},
    function create(){this.location.create();this.m.TypeID="location.ne_artifact_site";this.m.LocationType=::Const.World.LocationType.Unique;
        this.m.IsShowingDefenders=false;this.m.IsShowingBanner=false;this.m.IsSpawningDefenders=false;this.m.IsDespawningDefenders=false;this.m.IsScalingDefenders=false;
        this.m.IsAttackable=true;this.m.IsAttackableByAI=false;this.m.IsDestructible=false;this.m.Resources=0;this.m.VisibilityMult=0.8;this.m.OnEnter="event.ne_artifact_site_enter";},
    function configure(key){local A=::NarrativeExpansion.ArtifactStories;this.m.Name=A.definition(key).site_name;this.getFlags().set(A.SiteOwner,key);},
    function getDescription(){local A=::NarrativeExpansion.ArtifactStories,key=this.getFlags().get(A.SiteOwner);
        if(typeof key!="string")return "An old site whose recovery has not yet been established.";
        local status=A.read(key).Status;
        if(status=="site")return "A place marked in the company's account of an old relic. Its occupied approach must be faced before the recovery can be completed.";
        if(status=="victory")return "The company defeated this site's occupiers. Its recovered relic awaits a decision.";
        return "A place recorded in the company's closed or interrupted account of an old relic.";
    },
    function onSpawned(){this.location.onSpawned();},
    function onInit(){this.location.onInit();this.addSprite("body").setBrush("world_ruins_01");},
    function onDeserialize(input){this.location.onDeserialize(input);this.setVisited(false);}
});
