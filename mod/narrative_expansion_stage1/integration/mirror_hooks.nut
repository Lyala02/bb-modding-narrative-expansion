local N=::NarrativeExpansion,mod=N.MH;
mod.hook("scripts/events/event_manager",function(q){q.create=@(__original) function(){__original();this.m.Events.push(::new("scripts/events/ne_third_witness_enter_event"));};});
mod.hook("scripts/factions/actions/build_unique_locations_action",function(q){q.onExecute=@(__original) function(faction){local result=__original(faction);
    local flags=::World.Flags,p=::NarrativeExpansion.MirrorLedger.Prefix;
    if(!this.m.IsRunOnNewCampaign && ::World.getTime().Days<=1 && !flags.has(p+"PlacementTried")){
        flags.set(p+"PlacementTried",true);
        foreach(location in ::World.EntityManager.getLocations())if(location.getTypeID()=="location.ne_third_witness")return result;
        local disallowed=[];for(local i=0;i<::Const.World.TerrainType.COUNT;i++)if(i!=::Const.World.TerrainType.Hills)disallowed.push(i);
        local tile=this.getTileToSpawnLocation(::Const.Factions.BuildCampTries*100,disallowed,10,1000,1000,8,8);
        if(tile!=null){local location=::World.spawnLocation("scripts/entity/world/locations/ne_third_witness_location",tile.Coords);location.onSpawned();}
    }
    return result;
};});
mod.hook("scripts/states/world_state",function(q){q.onDeserialize=@(__original) function(input){::NarrativeExpansion.Mirror.reset();return __original(input);};});
mod.hook("scripts/states/tactical_state",function(q){q.gatherLoot=@(__original) function(){local result=__original();
    if(this.m.StrategicProperties!=null && this.m.StrategicProperties.CombatID==::NarrativeExpansion.Mirror.ID){
        local out=[];foreach(item in this.m.CombatResultLoot.getItems())if(item!=null && item.getFlags().get(::NarrativeExpansion.Reflections.Marker)!=true)out.push(item);
        this.m.CombatResultLoot.assign(out);
    }
    return result;
};});
// Native pet creation finishes after setEntity, including armour and faction.
foreach(script in ["scripts/items/accessory/wardog_item","scripts/items/accessory/warhound_item"]){
    mod.hook(script,function(q){q.onActorDied=@(__original) function(tile){local result=__original(tile);::NarrativeExpansion.Reflections.pet(this);return result;};});
}
mod.hook("scripts/skills/actives/unleash_wardog",function(q){q.onUse=@(__original) function(user,tile){local result=__original(user,tile);::NarrativeExpansion.Reflections.pet(this.m.Item);return result;};});
// Armoured variants inherit these native corpse methods. Keep their visuals,
// but a reflected animal must not feed ghouls or retain copied possessions.
foreach(script in ["scripts/entity/tactical/wardog","scripts/entity/tactical/warhound"]){
    mod.hook(script,function(q){q.generateCorpse=@(__original) function(tile,fatality,killer){local corpse=__original(tile,fatality,killer);
        if(this.getFlags().get("NE080.ReflectedAnimal")==true){corpse.Items=null;corpse.IsConsumable=false;corpse.IsResurrectable=false;corpse.Value=0.0;corpse.Hitpoints=0.0;}
        return corpse;
    };});
}
