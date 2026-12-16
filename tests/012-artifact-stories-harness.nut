// Production ledger, safety, site binding, effect order and screens. All World,
// DCD facade, navigation, native spawn/battle and stash edges are explicit fakes.
local args="ArtifactHarnessArgs" in getroottable() ? ::ArtifactHarnessArgs:vargv;
local root=args[0],catalog=args[1];::Checks <- 0;
if(args.len()>2)dofile(args[2]);
function check(v,label){if(!v)throw "ARTIFACT STORIES FAIL "+label;::Checks++;}
function rejects(fn,label){local refused=false;try{fn();}catch(e){refused=true;}check(refused,label);}
function listed(screen,text){foreach(row in screen.List)if(row.text.find(text)!=null)return true;return false;}
function tags(){return {Values={},Writes=0,has=function(k){return k in this.Values;},get=function(k){return k in this.Values ? this.Values[k]:false;},set=function(k,v){this.Writes++;this.Values[k] <- v;}};}
::AF <- {Day=100,Roster=[],Items=[],Full=false,Capacity=true,CapacityBlocked=[],CaptureUnknown=false,ResolveUnknown=false,RecordFault="",InsertFault="",Spawns=0,Starts=0,Records=0,Preflights=0,Registers=0,CanPlace=true,Route=true,Visible=false,Registry={},Locations=[],NextSite=100,Result=1,LastProps=null,LastOutcome=null,PlacedIntent=false,DeferDeployment=false,StartFault="",PrebattleSnapshot=null,FreshTileWrappers=false};
function actor(uid,place=0){return {UID=uid,Alive=true,Guest=false,Place=place,Name="Brother "+uid,Flags=tags(),isAlive=function(){return this.Alive;},isGuest=function(){return this.Guest;},getNameOnly=function(){return this.Name;},getFlags=function(){return this.Flags;},getPlaceInFormation=function(){return this.Place;},getItems=function(){return {getAllItems=function(){return [];},getAllItemsAtSlot=function(slot){return [];}};}};}
::Const <- {World={LocationType={Unique=1},TerrainType={Hills=1,Forest=2,Plains=3,Ocean=4,Mountains=5,COUNT=6},TerrainTypeNavCost=[],MovementSettings={RoadMult=1.0},TerrainTacticalTemplate=["plains","hills","forest","plains"]},FactionType={Bandits=1},Faction={Enemy=3},Tactical={CombatResult={EnemyDestroyed=1,EnemyRetreated=2,PlayerRetreated=3},CombatInfo={getClone=function(){return {CombatID="",TerrainTemplate="",Tile=null,BeforeDeploymentCallback=null,Entities=[],Players=[],IsUsingSetPlayers=false,IsFleeingProhibited=false,IsLootingProhibited=false};}}}};
// Ordinary native envelope/preset stand-ins. The installed-source contract
// test replaces these with actual decoded Unit/preset/CombatInfo tables.
::Const.World.Spawn <- {Unit={ID=0,Variant=0,Strength=0.0,Row=0,Party=null,Faction=null,Tag=null,Script="",Name=""},Troops={}};
local presets={BanditRaider="bandit_raider",BanditMarksman="bandit_marksman",BanditLeader="bandit_leader",SkeletonMedium="skeleton_medium",SkeletonHeavy="skeleton_heavy",Zombie="zombie",ZombieKnight="zombie_knight",GoblinSkirmisher="goblin_fighter",GoblinAmbusher="goblin_ambusher"};
foreach(k,v in presets)::Const.World.Spawn.Troops[k] <- {ID=::Const.World.Spawn.Troops.len()+1,Variant=0,Strength=10,Cost=10,Row=1,Script="scripts/entity/tactical/enemies/"+v};
::MSU <- {Serialization={IsLoading=false,IsSaving=false}};::Tactical <- {State=null,Entities={getCombatResult=function(){return ::AF.Result;}}};
::Dossier <- {get=function(b){return {UID=b.UID};}};
::ArtifactHooks <- {};
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",HasDossier=true,TestMode=false,MH={hook=function(path,fn){if(!(path in ::ArtifactHooks))::ArtifactHooks[path] <- [];::ArtifactHooks[path].push(fn);}},BB={log=function(text){},snapshot=function(label){}},Packs={enabled=function(id){return true;}},OldCraft={settled=function(){return ::Tactical.State==null;}},Artifacts={Items={}}};
function applyArtifactHooks(path,obj){
    if(path=="scripts/states/tactical_state" && !("onQuitToMainMenu" in obj)){
        obj.m.IsBattleEnded <- false;obj.m.IsAIPaused <- false;obj.m.IsExitingToMenu <- false;
        obj.LoadingScreen <- {Shows=0,show=function(){this.Shows++;}};
        obj.onQuitToMainMenu <- "NativeArtifactQuitToMainMenu" in getroottable() ? ::NativeArtifactQuitToMainMenu:function(){this.m.IsBattleEnded=true;this.m.IsAIPaused=true;this.m.IsExitingToMenu=true;this.LoadingScreen.show();};
    }
    foreach(callback in ::ArtifactHooks[path]){local q=clone obj;callback(q);foreach(k,v in q)if(k!="m" && v!=obj[k])obj[k]=v(obj[k].bindenv(obj));}return obj;
}
local N=::NarrativeExpansion;
N.Extension <- {isReady=function(){return true;},capture=function(b){return !::AF.CaptureUnknown && b.Alive && ::AF.Roster.find(b)!=null ? {UID=b.UID,Epoch=::NarrativeExpansion.SceneSafety.Epoch,Actor=b}:null;},resolve=function(h){return !::AF.ResolveUnknown && h.Epoch==::NarrativeExpansion.SceneSafety.Epoch && h.Actor.Alive && ::AF.Roster.find(h.Actor)!=null ? h.Actor:null;},canRecordOutcomes=function(h,rows){::AF.Preflights++;return ::AF.Capacity && ::AF.CapacityBlocked.find(h.UID)==null && this.resolve(h)!=null;},recordOutcome=function(h,outcome){
    check(::AF.Items.len()==1,"personal memory follows actual admitted item");::AF.LastOutcome=outcome;::AF.Records++;if(::AF.RecordFault=="false")return false;if(::AF.RecordFault=="throw")throw "foreign outcome unknown";return true;
}};
::World <- {Flags=tags(),Assets=null,State=null,EntityManager={getLocations=function(){return ::AF.Locations;}},FactionManager={getFactionOfType=function(t){return {};}}};
::World.getTime <- function(){return {Days=::AF.Day};};
::World.Contracts <- {getActiveContract=function(){return ::AF.ContractActive ? {}:null;}};
::World.getPlayerRoster <- function(){return {getAll=function(){return ::AF.Roster;}};};
::World.getGuestRoster <- function(){return {getSize=function(){return 0;}};};
::World.getTemporaryRoster <- function(){return {getAll=function(){return [];}};};
::World.getEntityByID <- function(id){return id in ::AF.Registry ? ::AF.Registry[id]:null;};
::OriginTile <- {ID=1,SquareCoords={X=1,Y=1},Pos={X=0.0,Y=0.0},getDistanceTo=function(t){return t.ID==this.ID ? 0:9;}};
::SiteTile <- {ID=2,SquareCoords={X=10,Y=1},Coords={X=10,Y=1},Pos={X=1000.0,Y=1000.0},IsOccupied=false,HasRoad=false,HasRiver=false,Type=1,TacticalType=1,getDistanceTo=function(t){return t.ID==this.ID ? 0:9;}};
::World.getTile <- function(coords){return ::SiteTile;};
::World.getNavigator <- function(){return {createSettings=function(){return {ActionPointCosts=[],RoadMult=1.0};},findPath=function(a,b,c,d){return {Empty=!::AF.Route,isEmpty=function(){return this.Empty;},getCurrent=function(){return 2;},pop=function(){this.Empty=true;}};}};};
::Player <- {getTile=function(){return ::OriginTile;},getPos=function(){return ::OriginTile.Pos;},getVisionRadius=function(){return 100.0;},isAbleToSee=function(p){return ::AF.Visible;}};
::inherit <- function(path,definition){return definition;};
dofile(root+"/mod/narrative_expansion_stage1/integration/scene_safety.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/hooks.nut");
dofile(catalog);
dofile(root+"/mod/narrative_expansion_stage1/integration/artifact_stories.nut");
dofile(root+"/mod/scripts/entity/world/locations/ne_artifact_site_location.nut");
local A=N.ArtifactStories;
foreach(def in N.ArtifactStoryContent.Rows)N.Artifacts.Items[def.key] <- {Script="artifact/"+def.key,Rule="A measured item-specific combat rule.",Stats=[]};
::new <- function(script){
    if(script=="scripts/factions/actions/build_unique_locations_action")return {setFaction=function(f){},getTileToSpawnLocation=function(tries,blocked,a,b,c,d,e,near){check(tries==64,"each placement search has finite tries");return ::AF.CanPlace ? ::SiteTile:null;}};
    return {Script=script,Flags=tags(),getFlags=function(){return this.Flags;},getID=function(){return this.Script;}};
};
::World.spawnLocation <- function(script,coords){
    check(script=="scripts/entity/world/locations/ne_artifact_site_location","only the owned unique site spawns");::AF.Spawns++;
    local found=false;foreach(def in ::NarrativeExpansion.ArtifactStoryContent.Rows)if(::NarrativeExpansion.ArtifactStories.read(def.key).Status=="placing")found=true;
    check(found,"native spawn sees persisted nonpaying placement intent");::AF.PlacedIntent=true;
    local p=clone ::ne_artifact_site_location;p.m={TypeID="",LocationType=0,IsShowingDefenders=true,IsShowingBanner=true,IsSpawningDefenders=true,IsDespawningDefenders=true,IsScalingDefenders=true,IsAttackable=false,IsAttackableByAI=true,IsDestructible=true,Resources=0,VisibilityMult=1.0,OnEnter=null,Name=""};p.Flags <- tags();p.ID <- ::AF.NextSite++;p.Alive <- true;
    p.location <- {create=function(){},onSpawned=function(){}};p.getFlags <- function(){return this.Flags;};p.getID <- function(){return this.ID;};p.isAlive <- function(){return this.Alive;};p.getTypeID <- function(){return this.m.TypeID;};p.getName <- function(){return this.m.Name;};
    p.getTile <- function(){
        if(::AF.FreshTileWrappers){local tile=clone ::SiteTile;tile.SquareCoords=clone ::SiteTile.SquareCoords;return tile;}
        return ::SiteTile;
    };
    p.setDiscovered <- function(v){};p.setVisibleInFogOfWar <- function(v){};p.setVisited <- function(v){};
    p.create();::AF.Registry[p.ID] <- p;::AF.Locations.push(p);return p;
};
function reset(){
    ::AF.ContractActive <- false;
    ::AF.Day=100;::AF.RegisterFault <- "";::AF.FreshTileWrappers=false;::AF.Roster=[];for(local i=1;i<=6;i++)::AF.Roster.push(actor(i,i-1));::AF.Roster.push(actor(20,20));
    ::AF.Items=[];::AF.Full=false;::AF.Capacity=true;::AF.CapacityBlocked=[];::AF.CaptureUnknown=false;::AF.ResolveUnknown=false;::AF.RecordFault="";::AF.InsertFault="";::AF.Spawns=0;::AF.Starts=0;::AF.Records=0;::AF.Preflights=0;::AF.Registers=0;::AF.CanPlace=true;::AF.Route=true;::AF.Visible=false;::AF.Registry={};::AF.Locations=[];::AF.Result=1;::AF.LastProps=null;::AF.LastOutcome=null;::AF.PlacedIntent=false;::AF.DeferDeployment=false;::AF.StartFault="";::AF.PrebattleSnapshot=null;::Tactical.State=null;
    ::World.Flags=tags();
    ::World.Assets={Money=1000,getMoney=function(){return this.Money;},addMoney=function(n){this.Money+=n;},updateFormation=function(){},getBrothersMaxInCombat=function(){return 18;},getOverflowItems=function(){return [];},getStash=function(){return ::Stash;}};
    ::World.State={Last=null,getCombatStartTime=function(){return 0;},getEscortedEntity=function(){return null;},getPlayer=function(){return ::Player;},getLastLocation=function(){return this.Last;},startScriptedCombat=function(p,a,b,c){check(!a && !b && !c,"native fight cannot be canceled from an unrecorded formation dialog");::AF.Starts++;::AF.LastProps=p;
        ::AF.PrebattleSnapshot=clone ::World.Flags.Values;
        if(::AF.StartFault=="false")return false;if(::AF.StartFault=="throw")throw "native dispatch rejected";
        if(::AF.StartFault=="replace_throw"){reset();local next=toSite("nine_notches");::NarrativeExpansion.ArtifactStories.combat(next,"nine_notches");throw "old dispatch rejected after campaign replacement";}
        ::Tactical.State={m={StrategicProperties=p}};
        if(!::AF.DeferDeployment)p.BeforeDeploymentCallback();return true;},
        onInit=function(){check(::NarrativeExpansion.ArtifactStories.PendingBattle==null,"production new-game hook clears abandoned battle before native init");},
        onDeserialize=function(input){check(::NarrativeExpansion.ArtifactStories.PendingBattle==null,"production load hook clears previous battle before native deserialize");},
        onShow=function(){},onUpdate=function(){},onSerialize=function(output){}
    };
    applyArtifactHooks("scripts/states/world_state",::World.State);::World.State.onInit();
    ::Stash <- {hasEmptySlot=function(){return !::AF.Full;},getItems=function(){return ::AF.Items;},add=function(item){
        if(::AF.InsertFault=="before")throw "stash before mutation";
        ::AF.Items.push(item);if(::AF.InsertFault=="after")throw "stash after mutation";
        if(::AF.InsertFault=="load"){::World.Flags=tags();::NarrativeExpansion.SceneSafety.advanceEpoch();}
        return item;
    }};
}
function event(key="mournmail",stage="rumor",enter=false){local e={m={NEActors={},NEAKey=key,NEAStage=stage,NEAAllowed={},NEAGeneration=0,NEAReceipt=null,NEALocation=null},registerToShowAfterCombat=function(a,b){check(a=="Victory" && b=="Defeat","native postcombat alternatives fixed");::AF.Registers++;
    if(::AF.RegisterFault=="replace_throw"){reset();local next=toSite("nine_notches");::NarrativeExpansion.ArtifactStories.combat(next,"nine_notches");throw "old registration rejected after campaign replacement";}
}};::NarrativeExpansion.ArtifactStories.prepare(e,enter);return e;}
function meta(key="mournmail",stage="rumor"){return {artifact=key,artifact_stage=stage};}
function toSite(key="mournmail"){
    local A=::NarrativeExpansion.ArtifactStories,c=A.capture();A.put(c,A.Prefix+"LastStarted",::AF.Day);A.change(c,key,"rumor");::AF.Day++;
    local e=event(key,"investigation");check(A.place(e,key),"real production placement adapter completes");::World.State.Last=A.site(key);return event(key,"",true);
}
function toVictory(key="mournmail"){
    local e=toSite(key);check(::NarrativeExpansion.ArtifactStories.combat(e,key)==0,"exact visit starts one native battle");
    ::NarrativeExpansion.ArtifactStories.nativeBattleEnded(::Tactical.State);::Tactical.State=null;::AF.Day++;return event(key,"reward");
}
reset();check(N.ArtifactStoryContent.Rows.len()==11,"exact full artifact set compiled");
check(A.reason(meta())=="eligible" && A.active()==null,"fresh company has no invented expedition");
local e=event(),screen={ID="Rumor",Text="",List=[],Characters=[],Options=[]},before=::World.Flags.Writes;
A.render(e,screen);check(::World.Flags.Writes==before && screen.Options.len()==2,"real prompt rendering is read-only");
local generation=e.m.NEAGeneration;check(A.choose(e,"AcceptRumor",generation)=="Done" && A.read("mournmail").Status=="rumor","acceptance persists one finite chain");
rejects(function(){A.choose(e,"DeclineRumor",generation);},"stale choice cannot overwrite accepted recovery");
check(A.reason(meta("nine_notches"))=="artifact_another_active","one active chain covers all eleven identities");
check(A.reason(meta("mournmail","investigation"))!="eligible","continuation needs one actual day");
::AF.Day++;e=event("mournmail","investigation");::AF.CanPlace=false;check(!A.place(e,"mournmail") && ::AF.Spawns==0 && A.read("mournmail").Status=="rumor","failed bounded search creates no site or paying commitment");
::AF.CanPlace=true;::AF.Route=false;check(!A.place(e,"mournmail") && ::AF.Spawns==0,"unreachable site never spawns");::AF.Route=true;
::SiteTile.Pos={X=100.0,Y=0.0};check(!A.place(e,"mournmail") && ::AF.Spawns==0,"native-position vision radius excludes visible candidates before spawn");::SiteTile.Pos={X=1000.0,Y=1000.0};
check(A.place(e,"mournmail") && ::AF.Spawns==1 && ::AF.PlacedIntent && A.read("mournmail").Status=="site","one exact site after accepted investigation");
rejects(function(){A.place(e,"mournmail");},"repeated investigation cannot duplicate site");
local site=A.site("mournmail");site.Flags.set(A.SiteOwner,"nine_notches");check(A.site("mournmail")==null,"foreign site key refuses identity binding");site.Flags.set(A.SiteOwner,"mournmail");
::World.State.Last=site;e=event("mournmail","",true);N.SceneSafety.advanceEpoch();rejects(function(){A.combat(e,"mournmail");},"stale epoch cannot start combat");
e=event("mournmail","",true);A.combat(e,"mournmail");local committed=A.read("mournmail");check(committed.Count==6 && committed.Participants[5].UID==6 && ::AF.Starts==1,"only genuine deployed public DCD identities captured");
check(!A.canClaim("mournmail") && ::AF.Items.len()==0,"battle commitment is not victory proof");
A.nativeBattleEnded({m={StrategicProperties={CombatID="UnrelatedBattle"}}});check(A.read("mournmail").Status=="combat","unrelated native combat cannot certify recovery");
A.nativeBattleEnded(::Tactical.State);check(A.read("mournmail").Status=="victory" && ::AF.Items.len()==0,"actual native result records victory before any reward");
A.nativeBattleEnded(::Tactical.State);check(A.read("mournmail").Status=="victory","duplicate native result is idempotent");
::Tactical.State=null;check(A.reason(meta("mournmail","reward"))!="eligible","aftermath settlement cannot occur before its one-day continuation");::AF.Day++;
e=event("mournmail","reward");::AF.Full=true;before=::World.Flags.Writes;check(!A.claim(e,"mournmail") && ::AF.Items.len()==0 && ::World.Flags.Writes==before && A.read("mournmail").Status=="victory","full stash preserves exact recovery without partial grant");
::AF.Full=false;::AF.Capacity=false;check(!A.claim(e,"mournmail") && ::AF.Items.len()==0,"living participant capacity refusal precedes item effects");::AF.Capacity=true;
check(A.claim(e,"mournmail") && ::AF.Items.len()==1 && ::AF.Records==1 && A.read("mournmail").Status=="kept","one item followed by one exact meaningful personal memory");
local out=::AF.LastOutcome;check(out.Event==N.ID+":artifact_mournmail" && out.Choice==N.ID+":keep" && out.Instance==N.ID+":artifact.mournmail" && out.Item=="ne_mournmail" && out.Participants[0].Role=="recipient" && out.Participants[0].UID==1,"public DCD proof exactly matches accepted contract");
check(A.claim(e,"mournmail") && ::AF.Items.len()==1 && ::AF.Records==1,"claimed item cannot be replayed");
foreach(mode in ["before","after","load"]){reset();e=toVictory();::AF.InsertFault=mode;
    rejects(function(){A.claim(e,"mournmail");},"native stash interruption retained: "+mode);
    if(mode=="load")check(::World.Flags.Values.len()==0,"load callback receives no old-campaign receipt writes");
    else {check(A.read("mournmail").Status=="blocked" && ::AF.Records==0,"unknown stash effect quarantines without personal claim: "+mode);check(!A.claim(e,"mournmail") && ::AF.Items.len()==(mode=="after" ? 1:0),"unknown stash effect never replays: "+mode);}
}
foreach(mode in ["false","throw"]){
    reset();e=toVictory();::AF.RecordFault=mode;
    local screen={ID="Reward",Text="",List=[],Characters=[],Options=[]};
    A.render(e,screen);
    check(A.choose(e,"Keep",e.m.NEAGeneration)=="Done" && e.m.NEAReceipt==A.definition("mournmail").text.keep,"keep the settled item and original prose: "+mode);
    screen.ID="Done";A.render(e,screen);
    check(listed(screen,"Chronicle entry could not be confirmed") && screen.Text.find("Chronicle entry could not be confirmed")==null,"show unconfirmed record only as a warning: "+mode);
    check(::AF.Items.len()==1 && A.read("mournmail").Status=="kept","the verified item remains settled: "+mode);
    ::World.State.onDeserialize(null);A.reconcile();
    e=event("mournmail","reward");
    check(!e.m.NEARecordUnconfirmed && A.claim(e,"mournmail") && ::AF.Items.len()==1,"reloaded claim cannot redeliver or reuse the warning: "+mode);
    ::AF.Day+=::NarrativeExpansion.ArtifactStoryContent.Gap+365;
    check(A.reason(meta("nine_notches"))=="eligible","failed personal record cannot hold the next recovery: "+mode);
}
reset();e=toVictory();foreach(b in ::AF.Roster)b.Alive=false;::AF.Roster=[actor(99)];e=event("mournmail","reward");check(A.claim(e,"mournmail") && ::AF.Items.len()==1 && ::AF.Records==0,"company recovery survives lost original participants without invented newcomer memory");
reset();e=toVictory();::AF.Roster[0].Alive=false;check(A.claim(e,"mournmail") && ::AF.LastOutcome.Participants[0].UID==2,"actual surviving participant replaces a dead candidate");
reset();e=toVictory();::AF.CapacityBlocked=[1];check(A.canClaim("mournmail") && A.claim(e,"mournmail") && ::AF.LastOutcome.Participants[0].UID==2,"full first Chronicle cannot hide an admitted original participant");
// A completed site can be revisited while another contract is active. Its
// reward screen must not blame healthy participant records for world readiness.
reset();e=toVictory();::AF.ContractActive=true;e=event("mournmail","",true);
check(A.starting(e,true)=="Reward" && A.recipient("mournmail").Status=="ready" && ::Stash.hasEmptySlot(),"owned victory site reaches reward with healthy records and free stash during another contract");
screen={ID=A.starting(e,true),Text="",List=[],Characters=[],Options=[]};before=::World.Flags.Writes;A.render(e,screen);
check(listed(screen,"Return when the company is ready") && !listed(screen,"records are unavailable") && screen.Text.find("Return when the company is ready")==null,"not-ready reward explains company preparation in the list without falsely blaming records or changing prose");
check(!("Keep" in e.m.NEAAllowed) && ::World.Flags.Writes==before && ::AF.Items.len()==0 && ::AF.Records==0 && A.read("mournmail").Status=="victory","not-ready reward rendering neither admits a claim nor changes the reserved recovery");
::AF.ContractActive=false;A.render(e,screen);
check("Keep" in e.m.NEAAllowed && !listed(screen,"Return when the company is ready") && ::World.Flags.Writes==before,"settling the contract restores the claim without presentation writes");
::AF.Full=true;A.render(e,screen);
check(listed(screen,"Free one slot to collect") && !listed(screen,"records are unavailable") && screen.Text.find("Free one slot to collect")==null,"ready full-stash reward retains its specific useful next step outside narrative prose");
::AF.Full=false;::AF.Capacity=false;A.render(e,screen);
check(listed(screen,"surviving participants' records are unavailable") && screen.Text.find("records are unavailable")==null && ::World.Flags.Writes==before && ::AF.Items.len()==0 && ::AF.Records==0,"ready record-capacity refusal remains specific, separate from narrative and read-only");
foreach(mode in ["capture","resolve"]){reset();e=toVictory();if(mode=="capture")::AF.CaptureUnknown=true;else ::AF.ResolveUnknown=true;
    before=::World.Flags.Writes;check(A.recipient("mournmail").Status=="unavailable" && !A.canClaim("mournmail") && !A.claim(e,"mournmail") && ::AF.Items.len()==0 && ::AF.Records==0 && ::World.Flags.Writes==before,"unknown living UID authority is not proof that all originals are gone: "+mode);
}
reset();e=toSite();A.combat(e,"mournmail");::AF.Result=3;A.nativeBattleEnded(::Tactical.State);::Tactical.State=null;::AF.Day++;check(A.read("mournmail").Status=="defeat" && !A.canClaim("mournmail"),"real withdrawal defeats the once-only recovery");
reset();e=toVictory();check(A.alternate(e,"mournmail") && ::World.Assets.Money==1600 && ::AF.Items.len()==0 && A.read("mournmail").Status=="left","explicit surrender pays 600 crowns instead of an item");rejects(function(){A.alternate(e,"mournmail");},"alternate payment cannot replay");
reset();e=toSite();A.combat(e,"mournmail");::World.State.onDeserialize(null);::Tactical.State=null;A.reconcile();check(A.read("mournmail").Status=="blocked","production load boundary quarantines missing combat lineage instead of refighting");
reset();local c=A.capture();A.change(c,"mournmail","rumor");::AF.Day++;e=event("mournmail","investigation");::AF.Visible=true;
rejects(function(){A.place(e,"mournmail");},"actual native sight after spawn is a hard admission failure");check(::AF.Spawns==1 && A.read("mournmail").Status=="blocked","uncertain visible site is retained/quarantined instead of respawned");
reset();e=event();N.SceneSafety.advanceEpoch();rejects(function(){A.render(e,{ID="Rumor",Text="",List=[],Characters=[],Options=[]});},"stale presentation does not read replacement company as an active scene");
// Native pre-battle serialization precedes actual deployment. A same-build
// reload of that normal save must retain the site without inventing combat.
reset();e=toSite();::AF.DeferDeployment=true;A.combat(e,"mournmail");
check(A.read("mournmail").Status=="site" && A.read("mournmail").Count==0 && !A.PendingBattle.Started,"loading request does not certify deployment");
check(::AF.PrebattleSnapshot[A.prefix("mournmail")+"Status"]=="site" && !(A.prefix("mournmail")+"Count" in ::AF.PrebattleSnapshot),"native pre-battle snapshot preserves retryable site and no participant claim");
rejects(function(){A.nativeBattleEnded(::Tactical.State);},"native result without confirmed deployment cannot certify victory");
rejects(function(){A.combat(e,"mournmail");},"pending dispatch cannot be issued twice");
::World.Flags.Values=clone ::AF.PrebattleSnapshot;::World.State.onDeserialize(null);::Tactical.State=null;A.reconcile();
check(A.read("mournmail").Status=="site" && A.read("mournmail").Count==0,"same-build pre-battle reload retains visitable expedition");
::AF.DeferDeployment=false;e=event("mournmail","",true);A.combat(e,"mournmail");check(A.PendingBattle.Started && A.read("mournmail").Status=="combat","actual deployment after reload commits combat once");
reset();e=toSite();::AF.FreshTileWrappers=true;A.combat(e,"mournmail");
check(::AF.LastProps.Tile!=A.site("mournmail").getTile() && ::AF.LastProps.Tile.ID==A.site("mournmail").getTile().ID,"distinct native-style tile wrappers retain the same stable ID");
check(A.PendingBattle.Started && A.read("mournmail").Status=="combat","fresh native-style tile wrappers admit exact owned deployment");
foreach(fault in ["props","site","epoch","day","selection","uid","capture","resolve","replay","tile_id","tile_x","tile_y","tile_null"]){
    reset();e=toSite();::AF.DeferDeployment=true;A.combat(e,"mournmail");local p=::AF.LastProps,oldFlags=::World.Flags;
    if(fault=="props")::Tactical.State.m.StrategicProperties=clone p;
    if(fault=="site")A.site("mournmail").Alive=false;
    if(fault=="epoch")N.SceneSafety.advanceEpoch();
    if(fault=="day")::AF.Day++;
    if(fault=="selection")p.Players[0]=actor(90);
    if(fault=="uid")::AF.Roster[0].UID=90;
    if(fault=="capture")::AF.CaptureUnknown=true;
    if(fault=="resolve")::AF.ResolveUnknown=true;
    if(fault=="tile_null")p.Tile=null;
    if(fault=="tile_id" || fault=="tile_x" || fault=="tile_y"){
        local changed=clone p.Tile;changed.SquareCoords=clone p.Tile.SquareCoords;
        if(fault=="tile_id")changed.ID++;
        if(fault=="tile_x")changed.SquareCoords.X++;
        if(fault=="tile_y")changed.SquareCoords.Y++;
        p.Tile=changed;
    }
    if(fault=="replay")p.BeforeDeploymentCallback();
    rejects(function(){p.BeforeDeploymentCallback();},"deployment refuses stale or changed lineage: "+fault);
    if(fault=="epoch" || fault=="day")check(A.read("mournmail").Status=="site","stale deployment cannot write receipt: "+fault);
    else check(A.read("mournmail").Status=="blocked","unknown deployment is quarantined: "+fault);
    check(::AF.Items.len()==0 && ::AF.Records==0,"invalid deployment cannot award: "+fault);
}
foreach(fault in ["false","throw"]){reset();e=toSite();::AF.StartFault=fault;rejects(function(){A.combat(e,"mournmail");},"unconfirmed native dispatch: "+fault);check(A.read("mournmail").Status=="blocked" && A.PendingBattle==null,"unconfirmed request remains quarantined: "+fault);}
foreach(fault in ["register","dispatch"]){reset();e=toSite();if(fault=="register")::AF.RegisterFault="replace_throw";else ::AF.StartFault="replace_throw";
    rejects(function(){A.combat(e,"mournmail");},"old native request failure after reentrant new campaign: "+fault);
    check(A.PendingBattle!=null && A.PendingBattle.Key=="nine_notches" && A.PendingBattle.Started && A.read("nine_notches").Status=="combat","old request exception cannot erase or quarantine newer pending token: "+fault);
}
reset();e=toSite();A.combat(e,"mournmail");local actualState=::Tactical.State;
rejects(function(){A.nativeBattleEnded({m={StrategicProperties=clone ::AF.LastProps}});},"lookalike combat properties cannot certify victory");
check(A.read("mournmail").Status=="combat" && A.PendingBattle.Started,"refused lookalike cannot establish outcome");
A.nativeBattleEnded(actualState);check(A.read("mournmail").Status=="victory","exact deployed state certifies outcome");
// Execute registered production lifecycle/result wrappers. No fixture reset
// calls ArtifactStories.reset or substitutes for the world-init boundary.
reset();e=toSite();A.combat(e,"mournmail");local abandoned=::Tactical.State;
abandoned.onBattleEnded <- function(){return "native-menu-ended";};applyArtifactHooks("scripts/states/tactical_state",abandoned);
before=::World.Flags.Writes;
check(abandoned.onQuitToMainMenu()==null && A.PendingBattle==null,"native quit request clears token before any result callback");
check(abandoned.m.IsBattleEnded && abandoned.m.IsAIPaused && abandoned.m.IsExitingToMenu && abandoned.LoadingScreen.Shows==1,"native quit flags and loading-screen route remain intact");
check(abandoned.onBattleEnded()=="native-menu-ended" && A.PendingBattle==null,"owned menu exit clears transient token and forwards native result");
check(A.read("mournmail").Status=="combat" && ::World.Flags.Writes==before && ::AF.Items.len()==0 && ::AF.Records==0,"menu exit does not invent victory, defeat or a durable reward");
reset();e=toSite();A.combat(e,"mournmail");local replacement=A.PendingBattle;before=::World.Flags.Writes;
abandoned.onBattleEnded();check(A.PendingBattle==replacement && ::World.Flags.Writes==before,"old menu callback cannot clear another campaign's current battle");
abandoned.onQuitToMainMenu();check(A.PendingBattle==replacement && ::World.Flags.Writes==before,"old native quit request cannot clear another campaign's current battle");
abandoned.m.IsExitingToMenu=false;abandoned.onBattleEnded();
check(A.PendingBattle==replacement && ::World.Flags.Writes==before && A.read("mournmail").Status=="combat","old non-menu result cannot quarantine another campaign's current battle");
local live=::Tactical.State;live.onBattleEnded <- function(){return "native-victory-ended";};applyArtifactHooks("scripts/states/tactical_state",live);
check(live.onBattleEnded()=="native-victory-ended" && A.PendingBattle==null && A.read("mournmail").Status=="victory","new campaign after abandoned fight admits a genuine result");
before=::World.Flags.Writes;live.onBattleEnded();check(::World.Flags.Writes==before,"duplicate native wrapper cannot repeat victory receipt");
reset();e=toSite();A.combat(e,"mournmail");reset();check(A.PendingBattle==null,"new game clears an abandoned token even if no menu-result callback arrived");
e=toSite("nine_notches");A.combat(e,"nine_notches");check(A.PendingBattle.Started && A.read("nine_notches").Status=="combat","new-game reset does not disable the next recovery");
local staleResult=::Tactical.State;staleResult.onBattleEnded <- function(){return "native-stale-ended";};applyArtifactHooks("scripts/states/tactical_state",staleResult);
local getResult=::Tactical.Entities.getCombatResult;
::Tactical.Entities.getCombatResult=function(){reset();local next=toSite("mournmail");::NarrativeExpansion.ArtifactStories.combat(next,"mournmail");return 1;};
check(staleResult.onBattleEnded()=="native-stale-ended" && A.PendingBattle!=null && A.PendingBattle.Started && A.read("mournmail").Status=="combat","reentrant old result cannot quarantine a newer campaign's pending battle");
::Tactical.Entities.getCombatResult=getResult;
// All native encounter definitions remain small and use only explicit scripts.
foreach(group in ["brigands","deserters","ancient_dead","undead","goblins"]){local rows=A.enemyRows(group);check(rows.len()>=10 && rows.len()<=12,"finite actual native encounter: "+group);foreach(row in rows)check(row.Script.find("scripts/entity/tactical/enemies/")==0 && row.Faction==3 && row.Variant==0 && row.ID>0 && typeof row.Row=="integer" && "Party" in row && "Name" in row,"plain existing actor definition: "+group);}
print("ARTIFACT STORIES PASS "+::Checks+" checks; production adapters with explicit native/DCD/stash/navigation edges\n");
