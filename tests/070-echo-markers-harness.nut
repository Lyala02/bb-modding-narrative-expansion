local root=vargv[0],passed=0,hooks={};
function check(value,message){if(!value)throw message;passed++;}
::Math <- {abs=function(n){return n<0 ? -n : n;},max=function(a,b){return a>b ? a : b;},min=function(a,b){return a<b ? a : b;}};
::Hooks <- {registerJS=function(path){},registerCSS=function(path){}};
::Const <- {Tactical={TerrainType={Impassable=0}}};
local mode={Width=1920,Height=1080};
::Settings <- {getVideoMode=function(){return mode;}};
local tiles=[
    {SquareCoords={X=0,Y=0},Pos={X=100,Y=150},Level=0,Type=1,IsEmpty=false,IsOccupiedByActor=true,IsVisibleForPlayer=true,IsDiscovered=true},
    {SquareCoords={X=1,Y=0},Pos={X=200,Y=150},Level=0,Type=1,IsEmpty=true,IsOccupiedByActor=false,IsVisibleForPlayer=true,IsDiscovered=true},
    {SquareCoords={X=2,Y=0},Pos={X=300,Y=150},Level=0,Type=1,IsEmpty=false,IsOccupiedByActor=false,IsVisibleForPlayer=true,IsDiscovered=true},
    {SquareCoords={X=3,Y=0},Pos={X=400,Y=150},Level=2,Type=1,IsEmpty=true,IsOccupiedByActor=false,IsVisibleForPlayer=true,IsDiscovered=true}
];
local camera={Offset=0,Calls=0,worldToScreen=function(pos){this.Calls++;return {X=pos.X+this.Offset,Y=pos.Y};}};
::Tactical <- {getCamera=function(){return camera;},getMapSize=function(){return {X=4,Y=1};},getTileSquare=function(x,y){return tiles[x];}};
::NarrativeExpansion <- {MH={hook=function(path,callback){local q={onUpdate=null,onFinish=null};callback(q);hooks[path] <- q;}},Echoes={
    effect=function(actor){return actor.Effect;},valid=function(actor,effect){return actor.Valid;},
    legalTile=function(origin,tile){return ::Math.abs(tile.Level-origin.Level)<=1 && tile.Type!=0 && (tile.IsEmpty || tile.IsOccupiedByActor);}
}};
dofile(root+"/mod/narrative_expansion_stage1/integration/echo_markers.nut");
local M=::NarrativeExpansion.EchoMarkers,state={Active=true,Pending=false,Record=0,Strike=0,Records=[
    {Coords=[{X=0,Y=0},{X=1,Y=0},{X=2,Y=0},{X=3,Y=0}]},{Coords=[{X=0,Y=0}]}]};
local actor={Valid=true,Effect={m={State=state,Config={VisualIntensity=70}}},getID=function(){return 7;},getTile=function(){return {Level=0};}};
M.remember(actor);local rows=M.collect();
check(rows.len()==2 && rows[0].ID=="0_0" && rows[0].Count==2 && rows[1].ID=="1_0","actor/empty tiles have stable symbols and overlaps; obstacles/height omitted");
check(rows[0].XRatio==100.0/1920 && rows[0].YRatio==150.0/1080 && rows[0].Opacity==0.7 && camera.Calls==2,
    "camera projects each legal hex once and normalizes it by the native video mode");
state.Pending=true;state.Strike=1;rows=M.collect();check(rows[0].Count==1 && rows.len()==2,"only outstanding replay coordinates contribute to overlap count");
state.Record=1;state.Strike=0;rows=M.collect();check(rows.len()==1 && rows[0].Count==1,"completed replay actions no longer mark tiles");
state.Pending=false;tiles[1].IsVisibleForPlayer=false;rows=M.collect();check(rows.len()==2 && rows[1].ID=="1_0","known empty ground remains marked when current entity visibility changes");tiles[1].IsDiscovered=false;rows=M.collect();check(rows.len()==1,"undiscovered tiles do not leak markers");tiles[1].IsDiscovered=true;tiles[1].IsVisibleForPlayer=true;
tiles[1].IsEmpty=false;rows=M.collect();check(rows.len()==1,"a new natural obstacle removes an existing marker");tiles[1].IsEmpty=true;
local calls=[],screen={Visible=true,m={JSHandle={asyncCall=function(name,data){calls.push({Name=name,Rows=data});}}},isVisible=function(){return this.Visible;}};
M.update(screen);check(calls.len()==1 && calls[0].Name=="neUpdateEchoMarkers" && calls[0].Rows.len()==2,"UI receives actual legal projected rows");
M.update(screen);check(calls.len()==1,"unchanged frames do not flood UI bridge");
for(local frame=0;frame<180;frame++){
    tiles[0].IsOccupiedByActor=false;tiles[0].IsEmpty=true;
    tiles[0].IsVisibleForPlayer=frame%2==0;tiles[1].IsVisibleForPlayer=frame%3==0;
    M.update(screen);
    check(M.collect().len()==2 && calls.len()==1,"empty discovered footprints persist through ordinary frames without a new payload");
}
tiles[0].IsOccupiedByActor=true;tiles[0].IsEmpty=false;tiles[0].IsVisibleForPlayer=true;tiles[1].IsVisibleForPlayer=true;
camera.Offset=15;M.update(screen);check(calls.len()==2 && calls[1].Rows[0].XRatio==115.0/1920,"camera motion reprojects persistent markers");
screen.Visible=false;M.update(screen);check(calls.len()==3 && calls[2].Rows.len()==0,"hidden tactical screen clears marker payload");
screen.Visible=true;M.update(screen);check(calls.len()==4 && calls[3].Rows.len()==2,"markers return after closing a tactical panel");
local nativeUpdates=0,tacticalState={m={TacticalScreen=screen},
    onUpdate=hooks["scripts/states/tactical_state"].onUpdate(function(){nativeUpdates++;return "native-update";})};
camera.Offset=30;
check(tacticalState.onUpdate()=="native-update" && nativeUpdates==1 && calls.len()==5 && calls.top().Rows[0].XRatio==130.0/1920,
    "ordinary tactical updates automatically publish projected markers after native updates");
mode.Width=1600;mode.Height=900;M.update(screen);
check(calls.len()==6 && calls.top().Rows[0].XRatio==130.0/1600 && calls.top().Rows[0].YRatio==150.0/900,
    "native video mode changes refresh both fractions even if raw camera pixels do not change");
mode.Width=0;M.update(screen);check(calls.len()==7 && calls.top().Rows.len()==0,"no division or stale markers while the native viewport is invalid");
mode.Width=1600;camera.Offset=-110;M.update(screen);
check(calls.len()==8 && calls.top().Rows[0].XRatio==-10.0/1600,"markers resume after the mode change and leave offscreen points unclamped");
actor.Effect.m.Config.VisualIntensity=0;check(M.collect().len()==0,"disabled visuals produce no marker");actor.Effect.m.Config.VisualIntensity=200;check(M.collect()[0].Opacity==1,"visual intensity is bounded in UI");
actor.Valid=false;check(M.collect().len()==0 && M.Actors.len()==0,"displacement/disarm/death invalidate markers outside the owner's turn");
actor.Valid=true;M.remember(actor);M.forget(actor);check(M.collect().len()==0,"owned cleanup removes only this actor");
M.remember(actor);M.reset();check(M.Actors.len()==0 && M.LastScreen==null && M.LastPayload==null,"battle teardown releases actor and screen references");
print("PASS "+passed+" echo marker070\n");
