local N=::NarrativeExpansion;
// Native service adapters share event-manager registration with ordinary scenes.
N.Registry.NativeDefinitions <- [{ID="event.ne_old_craft_road",Chapter="old_craft",Mode="road"},{ID="event.ne_old_craft_enter",Chapter="old_craft",Mode="enter"}];
N.MH.hook("scripts/events/event_manager",function(q){q.create=@(__original) function(){__original();
    foreach(def in ::NarrativeExpansion.Registry.NativeDefinitions){if(def.Mode=="road" && "Director" in ::NarrativeExpansion)continue;if(this.getEvent(def.ID)!=null)throw "Duplicate Old Craft event";
        local event=::new("scripts/events/ne_old_craft_event");event.configure(def.Mode);this.m.Events.push(event);}
};});
if(!N.HasDossier)N.MH.hook("scripts/states/world_state",function(q){
    q.onInit=@(__original) function(){::NarrativeExpansion.SceneSafety.advanceEpoch();return __original();};
    q.onDeserialize=@(__original) function(input){::NarrativeExpansion.SceneSafety.advanceEpoch();return __original(input);};
});
