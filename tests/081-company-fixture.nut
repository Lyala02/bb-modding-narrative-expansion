local root=vargv[0],reference=vargv[1],dcd=vargv[2];
loadfile(root+"/tests/076-road-fixture.nut").call(getroottable(),root,reference,dcd);
local N=::NarrativeExpansion,D=::DynamicCharacterDossier;
::Math.maxf <- ::Math.max;
::Road.Paymaster <- false;::Road.Origin <- "scenario.southern_mercenaries";::Road.Deaths <- [];
N.MH <- {function hook(path,callback){},function hookTree(path,callback){}};
D.MH <- N.MH;D.CampaignEpoch <- N.SceneSafety.Epoch;
foreach(name in ["recruitment","memorial_archive","former_archive"])dofile(dcd+"/mod/dynamic_character_dossier/core/"+name+".nut");
::Road.Former <- D.FormerArchive.newData();::Road.DeadArchive <- D.MemorialArchive.newData();
D.FormerBrothers <- {function current(){return ::Road.Former;}};D.Memorials <- {function current(){return ::Road.DeadArchive;}};
D.Characters <- {function unwrap(b){return b;},function active(b){return ::Road.Roster.find(b)!=null;},function alive(b){return b.isAlive();},
    function day(){return ::Road.Day;},function get(b,recruited=false){return b.m.DCDData;},function rosterOwner(r){return ::World.Roster;},function sameRosterOwner(a,b){return a==b;},
    function capture(b,internal=true){local data=::DynamicCharacterDossier.Store.copy(b.m.DCDData);data.Name <- b.getNameOnly();data.Title <- "";data.Background <- b.getBackground().getID();
        data.DaysWithCompany <- b.getDaysWithCompany();data.Level <- b.getLevel();data.CurrentPermanentInjuries <- [];return data;}};
D.ExtensionRuntime <- {function isReady(){return true;},
    function writable(owner,h){return h!=null && h.Epoch==::NarrativeExpansion.SceneSafety.Epoch && ::Road.Roster.find(h.Actor)!=null ? h.Actor:null;},
    function facade(owner,version){return ::NarrativeExpansion.Extension;}};
dofile(dcd+"/mod/dynamic_character_dossier/integration/company_history.nut");N.Extension=D.ExtensionRuntime.facade(N.ID,1);
N.Extension.canRecordOutcomes <- function(h,rows){return ::DynamicCharacterDossier.Narrative.canRecordOutcomes(::NarrativeExpansion.ID,h.Actor.m.DCDData,rows,::Road.Day);};
N.Extension.getArchive <- function(kind,page=0,size=50){return {Count=::Road.Deaths.len(),Rows=::Road.Deaths};};
::Dossier.get=function(b){return {UID=b.UID,Recruitment=b.m.DCDData.Recruitment};};
::Dossier.getMilestones=function(b){return ::DynamicCharacterDossier.Milestones.list(b.m.DCDData);};
::World.Retinue <- {function hasFollower(id){return ::Road.Paymaster;}};
::World.Statistics.getFallen <- function(){return ::Road.Fallen;};
::World.Assets.getOrigin=function(){return {function getID(){return ::Road.Origin;},function onUpdateHiringRoster(r){},function onUpdateLevel(b){}};};
::World.EntityManager.getSettlements=function(){return [{function getTile(){return {};}}];};
::World.State.getPlayer=function(){return {function hasPath(){return true;},function getTile(){return {Type=::Road.Terrain,HasRoad=true,Coords={X=10,Y=-5},SquareCoords={X=10,Y=20},
    function getDistanceTo(tile){return 3;},function hasNextTile(i){return true;},function getNextTile(i){return {Type=::Const.World.TerrainType.Ocean};}};}};};
::World.State.getTileRegion <- function(tile){return {Name="The Black Fens"};};
local oldBrother=::roadBrother;
::roadBrother=function(uid){local b=oldBrother(uid);b.Days <- 40;b.Cost <- 20;b.Mood=3.0;b.Base.DailyWage <- 0;
    b.getDaysWithCompany=function(){return this.Days;};b.getID <- function(){return this.UID;};b.getMood <- function(){return this.Mood;};
    b.getCurrentProperties <- function(){return {DailyWage=this.Cost+this.Base.DailyWage};};b.getDailyCost <- function(){return this.Cost+this.Base.DailyWage;};
    b.Background.isLowborn <- function(){return true;};b.Background.isNoble <- function(){return false;};b.Background.getName <- function(){return this.ID;};
    b.setStartValuesEx=function(names){this.Background.ID="background."+names[0].slice(0,names[0].len()-11);};
    b.onHired=function(){::DynamicCharacterDossier.CompanyHistory.hired(this);};return b;
};
foreach(name in ["core/company_ledger","core/ninth_ledger","integration/company_support","integration/company_scenes","integration/company_pay"])
    dofile(root+"/mod/narrative_expansion_stage1/"+name+".nut");
local oldFresh=::roadFresh;
::roadFresh=function(def,random=0){oldFresh(def,random);::Road.Day=300;::Road.Paymaster=false;::Road.Origin="scenario.southern_mercenaries";
    ::Road.Former=::DynamicCharacterDossier.FormerArchive.newData();::Road.DeadArchive=::DynamicCharacterDossier.MemorialArchive.newData();
    ::World.Assets.Money=10000;
    ::DynamicCharacterDossier.CampaignEpoch=::NarrativeExpansion.SceneSafety.Epoch;::DynamicCharacterDossier.CompanyHistory.reset();
    ::Road.Deaths=[{UID=777,Day=::Road.Day,Name="A departed companion"}];
    ::World.Flags.set("NE081.LastLossDay",::Road.Day);::World.Flags.set("NE081.LastLossCombat",8);
    ::World.Flags.set(::NarrativeExpansion.NinthLedger.Prefix+"Day",::Road.Day-10);
    foreach(i,b in ::Road.Roster){b.m.Level=4;b.Days=40;b.Cost=20;}
    ::Road.Roster[1].Cost=100;::Road.Roster[2].Cost=10;
    local key=def.Scene.Schedule.key;
    local bg={watchman_dawn="ne_last_watchman",carter_room="ne_corpse_carter",dry_crossing="ne_tollboat_hand",muster_name="ne_disbanded_levy",kept_bandage="ne_stage1_roadside_stranger",ninth_place="ne_ninth",extra_spoon="ne_uncounted"};
    if(key in bg)::Road.Roster[0].Background.ID="background."+bg[key];
    ::Road.Roster[7].Background.ID="background.ne_company_cantor";
    ::Road.Roster[8].Background.ID="background.ne_caravan_ropewalker";
    if(key=="name_rings" || key=="old_name")::DynamicCharacterDossier.Milestones.award(::Road.Roster[0].m.DCDData,"champions_bane",::Road.Day,"observed",{});
    if(key=="no_refrain")::DynamicCharacterDossier.Milestones.award(::Road.Roster[0].m.DCDData,"twice_born",::Road.Day,"observed",{});
    if(key=="new_banner"){::Road.Roster[0].Days=250;::DynamicCharacterDossier.Milestones.award(::Road.Roster[0].m.DCDData,"company_relic",::Road.Day,"observed",{});}
    if(key=="hundred_days"){
        ::World.Flags.set("NE081.Pay.Active",true);::World.Flags.set("NE081.Pay.DueDay",::Road.Day);::World.Flags.set("NE081.Pay.BonusSerial",1);
        foreach(b in ::Road.Roster)b.Flags.set("NE081.Pay.BonusCohort",1);
    }
};
