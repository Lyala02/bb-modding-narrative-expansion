// Execute installed CombatInfo, Unit/presets and unchanged native spawn,
// formation/setup methods against explicit engine-map/actor stand-ins.
// This is a constructor contract, not a claim of live map/combat acceptance.
::ArtifactHarnessArgs <- [vargv[0],vargv[1]];
dofile(vargv[0]+"/tests/012-artifact-stories-harness.nut");
dofile(vargv[2]);
local A=::NarrativeExpansion.ArtifactStories,native=::NativeArtifactManager;
::Const.ItemSlot <- {Bag=1};::Const.Faction.Player <- 1;
::Const.FactionType.Barbarians <- 2;::Const.FactionType.OrientalBandits <- 3;
::Const.World.TerrainTypeLineBattle <- [true,true,true,true,true,true];
::NC <- {Spawns=0,Equipped=0,Players=0,Seen=[],Tiles=[]};
native.setdelegate(getroottable());::Const.Tactical.CombatInfo.setdelegate(getroottable());
native.m <- {IsLineVSLine=false,Strategies=[],Instances={[1]=[]}};
native.placePlayersInFormation <- function(players,x=0,y=0){::NC.Players=players.len();};
native.assignBases <- function(){};native.makeEnemiesKnownToAI <- function(already){};
native.isTileIsolated <- function(tile){return false;};
::Math <- {seedRandom=function(n){},rand=function(low,high){return low;}};
::Time <- {setRound=function(n){},getRealTime=function(){return 12.0;}};
::World.getTime=function(){return {Days=::AF.Day,IsDaytime=true};};
::Tactical.isValidTileSquare <- function(x,y){return x>=0 && y>=0 && x<64 && y<64;};
::Tactical.getTileSquare <- function(x,y){local t={IsEmpty=true,Coords={X=x,Y=y}};::NC.Tiles.push(t);return t;};
::Tactical.spawnEntity <- function(script,x,y){::NC.Spawns++;return {
    m={IsGeneratingKillName=true},setWorldTroop=function(row){::NC.Seen.push(row);},
    setFaction=function(faction){check(faction==3,"native setup receives hostile faction");},
    setName=function(name){},makeMiniboss=function(){throw "Artifact fixture unexpectedly became miniboss";},
    assignRandomEquipment=function(){::NC.Equipped++;},getBaseProperties=function(){return {IsAffectedByNight=true};}
};};
foreach(key in ["mournmail","nine_notches","last_man_falchion","pilgrims_coat","bridgekeeper_spear","ashglass_crossbow","hollow_kings_buckler","late_bell","watchmans_token","saints_rib","last_yew"]){
    reset();::AF.FreshTileWrappers=true;::NC.Spawns=0;::NC.Equipped=0;::NC.Players=0;::NC.Seen=[];
    ::World.Assets.getBanner <- function(){return "banner_01";};
    ::World.Assets.getOrigin <- function(){return {getID=function(){return "scenario.militia";}};};
    ::World.State.getCombatSeed <- function(){return 0;};::World.State.isUsingGuests <- function(){return false;};
    ::World.FactionManager.isAlliedWithPlayer <- function(faction){return faction==1;};
    ::World.FactionManager.isAllied <- function(a,b){return a==b;};
    ::World.FactionManager.getFactionOfType=function(type){return type==1 ? {}:null;};
    local e=toSite(key);::AF.DeferDeployment=true;A.combat(e,key);
    check(A.read(key).Status=="site" && A.read(key).Count==0,"actual CombatInfo request remains pre-deployment: "+key);
    check(::AF.LastProps.Tile!=::SiteTile && ::AF.LastProps.Tile.ID==::SiteTile.ID
        && ::AF.LastProps.Tile.SquareCoords.X==::SiteTile.SquareCoords.X && ::AF.LastProps.Tile.SquareCoords.Y==::SiteTile.SquareCoords.Y
        && ::AF.LastProps.BeforeDeploymentCallback!=null,"actual native defaults receive stable tile identity through fresh wrapper and callback: "+key);
    ::Tactical.State.isScenarioMode <- function(){return false;};
    // Real native spawn invokes the local callback after selecting p.Players;
    // ordinary Auto -> Line then consumes actual preset rows in formation.
    native.spawn(::AF.LastProps);
    check(A.PendingBattle.Started && A.read(key).Status=="combat" && A.read(key).Count==6,"installed native callback commits only actual selected identities: "+key);
    check(::NC.Spawns==::AF.LastProps.Entities.len() && ::NC.Equipped==::NC.Spawns && ::NC.Players==6,"installed formation/setup dispatches every finite actor: "+key);
    foreach(row in ::NC.Seen)check(row.ID>0 && "Row" in row && row.Party==null && row.Variant==0,"native troop envelope retains required fields: "+key);
}
// These are the exact two deficiencies in the first live candidate. The
// current installed methods must reject each deliberately malformed control.
reset();::World.Assets.getBanner <- function(){return "banner_01";};
::World.Assets.getOrigin <- function(){return {getID=function(){return "scenario.militia";}};};
::World.State.getCombatSeed <- function(){return 0;};::World.State.isUsingGuests <- function(){return false;};
::Tactical.State={isScenarioMode=function(){return false;}};
local broken=::Const.Tactical.CombatInfo.getClone();broken.Entities=A.enemyRows("brigands");
rejects(function(){native.spawn(broken);},"native ordinary Auto deployment detects missing world Tile");
local badRows=[{Script="scripts/entity/tactical/enemies/bandit_raider",Faction=3,Variant=0}];
rejects(function(){native.spawnEntitiesInFormation(badRows,1);},"native ordinary formation detects missing troop Row");
check(::Const.World.Spawn.Troops.BanditLeader.Variant==1 && ::Const.World.Spawn.Unit.Faction==null,"encounter cloning preserves shared native presets");
print("ARTIFACT NATIVE CONSTRUCTION PASS "+::Checks+" checks; installed defaults/spawn/formation/setup; engine edges remain explicit fakes\n");
