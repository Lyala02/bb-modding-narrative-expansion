// Trusted developer probe. Establish a real location with no nearby hostiles;
// retain the installed selector's safety check rather than replacing it.
local player=::World.State.getPlayer(),before=0,checked=0;
foreach(party in ::World.getAllEntitiesAtPos(player.getPos(),400.0))if(!party.isAlliedWithPlayer())before++;
local size=::World.getMapSize(),position=null;
for(local x=3;x<size.X-3 && position==null;x++)for(local y=3;y<size.Y-3;y++){
    local tile=::World.getTileSquare(x,y);if(tile.Type==::Const.World.TerrainType.Ocean)continue;
    checked++;local hostile=false;
    foreach(party in ::World.getAllEntitiesAtPos(tile.Pos,400.0))if(!party.isAlliedWithPlayer()){hostile=true;break;}
    if(hostile)continue;
    player.setPath(null);player.setPos(tile.Pos);position={X=x,Y=y};break;
}
if(position==null)throw "No clear native scheduling site found";
local after=0;foreach(party in ::World.getAllEntitiesAtPos(player.getPos(),400.0))if(!party.isAlliedWithPlayer())after++;
return {HostilesBefore=before,HostilesAfter=after,Position=position,TilesChecked=checked,NativeClock=::Time.getVirtualTimeF()};
