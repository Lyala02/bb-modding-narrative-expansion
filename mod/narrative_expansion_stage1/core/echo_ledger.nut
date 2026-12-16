// Transient plain battle state; footprints retain coordinates, never tile facades.
::NarrativeExpansion.EchoLedger <- {
    newState=function(){return {Spent=0,Active=false,Recording=false,Pending=false,Replaying=false,Records=[],X=-1,Y=-1,Record=0,Strike=0};},
    record=function(state,id,coords){if(!state.Active || !state.Recording || state.Replaying || coords.len()==0)return false;
        local saved=[];foreach(c in coords)saved.push({X=c.X,Y=c.Y});state.Records.push({Skill=id,Coords=saved});return true;},
    breakStance=function(state){state.Active=false;state.Recording=false;state.Pending=false;state.Replaying=false;state.Records=[];},
    endTurn=function(state){state.Recording=false;},
    cleanup=function(state){this.breakStance(state);}
};
