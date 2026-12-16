// Tactical UI renders after world sprites. Markers never share the native
// targeting highlighter, occupy a map hex, or intercept mouse input.
::NarrativeExpansion.EchoMarkers <- {
    Actors={},LastScreen=null,LastPayload=null,
    remember=function(actor){this.Actors[actor.getID()] <- actor;},
    forget=function(actor){local id=actor.getID();if(id in this.Actors)delete this.Actors[id];},
    reset=function(){this.Actors={};this.LastScreen=null;this.LastPayload=null;},
    collect=function(){local merged={},expired=[],E=::NarrativeExpansion.Echoes;
        foreach(id,actor in this.Actors){local effect=E.effect(actor);
            if(effect==null || !effect.m.State.Active || !E.valid(actor,effect)){expired.push(id);continue;}
            local state=effect.m.State,intensity=effect.m.Config.VisualIntensity;
            if(intensity==0)continue;
            for(local r=state.Pending ? state.Record : 0;r<state.Records.len();r++){
                local row=state.Records[r];
                for(local s=state.Pending && r==state.Record ? state.Strike : 0;s<row.Coords.len();s++){
                    local c=row.Coords[s],size=::Tactical.getMapSize();
                    if(c.X<0 || c.Y<0 || c.X>=size.X || c.Y>=size.Y)continue;
                    local tile=::Tactical.getTileSquare(c.X,c.Y);
                    // A recorded footprint is known ground, independent of
                    // the current visibility of an actor on that ground.
                    if(!E.legalTile(actor.getTile(),tile) || !tile.IsDiscovered)continue;
                    local key=c.X+"_"+c.Y;
                    if(!(key in merged))merged[key] <- {Tile=tile,Count=0,Intensity=0};
                    merged[key].Count++;merged[key].Intensity=::Math.max(merged[key].Intensity,intensity);
                }
            }
        }
        foreach(id in expired)delete this.Actors[id];
        if(merged.len()==0)return [];
        // Camera pixels belong to the native video mode. Coherent may lay out
        // the overlay at a different scale, so send positions as fractions.
        local mode=::Settings.getVideoMode();
        if(mode.Width<=0 || mode.Height<=0)return [];
        local width=mode.Width.tofloat(),height=mode.Height.tofloat(),camera=::Tactical.getCamera();
        local keys=[];foreach(key,row in merged)keys.push(key);keys.sort();local rows=[];
        foreach(key in keys){local row=merged[key],pos=camera.worldToScreen(row.Tile.Pos);
            rows.push({ID=key,XRatio=pos.X/width,YRatio=pos.Y/height,Count=row.Count,Opacity=row.Intensity>=100 ? 1.0 : row.Intensity/100.0});}
        return rows;
    },
    update=function(screen){if(screen==null || screen.m.JSHandle==null)return;
        local rows=screen.isVisible() ? this.collect() : [],key="";
        foreach(row in rows)key+=row.ID+":"+row.XRatio+":"+row.YRatio+":"+row.Count+":"+row.Opacity+";";
        if(this.LastScreen==screen && this.LastPayload==key)return;
        this.LastScreen=screen;this.LastPayload=key;screen.m.JSHandle.asyncCall("neUpdateEchoMarkers",rows);
    }
};
::NarrativeExpansion.MH.hook("scripts/states/tactical_state",function(q){
    q.onUpdate=@(__original)function(){local result=__original();::NarrativeExpansion.EchoMarkers.update(this.m.TacticalScreen);return result;};
    q.onFinish=@(__original)function(){::NarrativeExpansion.EchoMarkers.reset();return __original();};
});
::Hooks.registerJS("ui/mods/narrative_expansion_stage1/echo_markers.js");
::Hooks.registerCSS("ui/mods/narrative_expansion_stage1/echo_markers.css");
