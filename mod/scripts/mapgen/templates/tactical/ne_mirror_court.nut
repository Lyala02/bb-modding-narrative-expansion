this.ne_mirror_court <- this.inherit("scripts/mapgen/tactical_template",{
    m={},
    function init(){this.m.Name="tactical.ne_mirror_court";this.m.MinX=32;this.m.MinY=32;this.m.MaxX=32;this.m.MaxY=32;},
    function fill(rect,properties,pass=1){
        if(pass!=1)return;
        // Flat, connected court. The open west/south edges remain retreat routes.
        for(local x=rect.X;x<rect.X+rect.W;x++)for(local y=rect.Y;y<rect.Y+rect.H;y++){
            local tile=::Tactical.getTileSquare(x,y);if(!tile.IsEmpty)tile.removeObject();tile.Level=0;tile.Type=::Const.Tactical.TerrainType.FlatGround;
            tile.Subtype=::Const.Tactical.TerrainSubtype.FlatStone;tile.IsBadTerrain=false;tile.setBrush("tile_autumn_04");
        }
        foreach(point in [{X=3,Y=4},{X=28,Y=4},{X=28,Y=27},{X=3,Y=27}])
            ::Tactical.getTileSquare(point.X,point.Y).spawnObject("entity/tactical/objects/graveyard_ruins");
    }
});
