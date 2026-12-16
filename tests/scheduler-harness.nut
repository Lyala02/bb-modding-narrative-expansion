// Actual vanilla scheduler and production hooks, with small native-service fixtures.
::NEProject <- vargv[0];
dofile(::NEProject + "/tests/stage1-harness.nut");
dofile("C:/path/to/.../reference/vanilla/scripts/events/event_manager.nut");
local checks = 0;
local assert = function(ok, message) {if (!ok) throw message; checks++;};
::Time.tick <- 20.0;
::Time.getVirtualTimeF = function() {return this.tick;};
::Time.getRealTimeF <- function() {return this.tick;};
::Const.Events <- {GlobalMinDelay=48.0, GlobalBaseChance=5.0, GlobalChancePerSecond=1.05};
::World.clock.SecondsPerHour <- 4.375;
::World.clock.SecondsPerDay = 105.0;
::Math <- {function max(a,b) {return a>b?a:b;}, function rand(a,b) {return a;}};
::Tactical <- {State=null}; ::LoadingScreen <- null;
::World.Statistics <- {function isNewsReady() {return false;}};
::World.getSpeedMult <- function() {return 8.0;};
::World.getAllEntitiesAtPos <- function(p,r) {return [];};
::World.State.player.getPos <- function() {return 0;};
::World.State.getMenuStack <- function() {return {function hasBacksteps() {return false;}};};
::World.State.m <- {EventScreen={function isVisible() {return false;}, function isAnimating() {return false;}}};
::fired <- []; ::schedulerLogs <- [];
::logInfo = function(message) {::schedulerLogs.push(message);};
::logDebug <- function(message) {};
::World.State.showEventScreen <- function(event) {::fired.push(event.getID());return true;};
::hookTarget <- null;
::NarrativeExpansion.MH <- {
    function hook(path, callback) {
        if (path != "scripts/events/event_manager") return;
        local manager = ::hookTarget;
        local q = {m=clone manager.m, create=manager.create, update=manager.update};
        callback(q);
        foreach (method in ["create", "update"])
            if (q[method] != manager[method]) manager[method] = q[method](manager[method]);
        manager.m = q.m;
    }
};
::mods_hookNewObjectOnce <- function(path, callback) {callback(::hookTarget);};
local makeManager = function() {
    ::Time.tick=20.0; ::World.Flags=::makeFlags(); ::World.clock.Days=2;
    ::World.State.paused=false; ::World.State.player.travelling=true;
    ::World.Assets.origin.id="scenario.southern_mercenaries"; ::World.roster.brothers=[::makeBrother()];
    ::fired.clear(); ::schedulerLogs.clear();
    local vanilla = {
        m={}, score=0, function getID() {return "event.vanilla_fixture";}, function isSpecial() {return false;},
        function reset() {this.score=0;}, function clear() {this.score=0;}, function update() {this.score=10;},
        function getScore() {return this.score;}, function fire() {}, function onDeserialize(stream) {stream.readF32();}
    };
    local stranger = clone ::ne_narrative_event; stranger.m=clone stranger.m;
    stranger.buildText <- function(text) {return text;}; stranger.create();
    stranger.configure(::NarrativeExpansion.Registry.Definitions[0]);
    foreach (screen in stranger.m.Screens) screen.setdelegate(getroottable());
    local manager = clone ::event_manager; manager.setdelegate(getroottable()); manager.m=clone manager.m;
    manager.m.Events=[vanilla,stranger]; manager.m.SpecialEvents=[];
    manager.m.LastCheckTime=1400.0;
    local stream={values=[0.0,2,"event.vanilla_fixture",0.0,stranger.getID(),0.0,0.0,false],position=0};
    foreach (method in ["readF32","readU32","readString","readBool"])
        stream[method] <- function() {return this.values[this.position++];};
    manager.onDeserialize(stream);
    ::hookTarget=manager;
    return manager;
};
local run = function(manager) {
    for (::Time.tick=20.0; ::Time.tick<200.0 && ::fired.len()==0; ::Time.tick+=1.0) manager.update();
};
try {
    local N=::NarrativeExpansion;
    N.TestMode=true; N.PromptTests=false;
    local manager=makeManager();
    assert(manager.m.LastCheckTime==1400.0, "Vanilla reload behavior changed: revisit regression fixture");
    run(manager); assert(::fired.len()==0, "Unfixed backward-clock stall not reproduced");
    manager=makeManager(); dofile(::NEProject + "/mod/narrative_expansion_stage1/integration/hooks.nut");
    manager.update();
    assert(manager.m.LastCheckTime==20.0, "Production wrapper did not repair future check timestamp");
    assert(manager.m.LastEventTime==0.0 && manager.m.LastBattleTime==0.0, "Repair changed persisted cadence/battle timers");
    assert(::schedulerLogs[0].find("SCHEDULER_CLOCK_REPAIRED")!=null, "Clock repair not diagnosed");
    run(manager);
    assert(::fired.len()==1 && ::fired[0]=="event.vanilla_fixture", "Test-off handoff did not fire ordinary vanilla event");
    assert(manager.m.Events[1].getScore()==30, "Stranger missing from normal weighted pool");
    assert(manager.m.Thread==null, "Selection generator not cleared on completion");
    assert(!::World.Flags.get("NEStage1.Stranger.Completed"), "Clock repair mutated narrative state");
    manager.m.LastCheckTime=10.0; N.BB.repairCheckClock(manager);
    assert(manager.m.LastCheckTime==10.0, "Valid past check timestamp changed");
    manager.m.LastCheckTime=1400.0; ::Tactical.State={}; N.BB.repairCheckClock(manager);
    assert(manager.m.LastCheckTime==1400.0, "World check timestamp changed in tactical clock domain");
    ::Tactical.State=null;
    N.TestMode=false; manager=makeManager(); dofile(::NEProject + "/mod/narrative_expansion_stage1/integration/hooks.nut");
    run(manager); assert(::fired.len()==1, "Release scheduler still stalled after earlier-save load");
    N.TestMode=true; N.PromptTests=true;
    manager=makeManager(); dofile(::NEProject + "/mod/narrative_expansion_stage1/integration/hooks.nut");
    manager.update();
    assert(::fired.len()==1 && ::fired[0]=="event.ne_stage1_stranger_by_the_road", "Prompt driver regressed");
    // A retained native event can still hold the previous completed learner.
    // The prompt driver must select this attempt's learner before checking completion.
    manager=makeManager();local retained=manager.m.Events[1];
    N.Techniques <- {SpacingDays=3,LastDayKey="NE.Techniques.LastDisplayedDay"};
    local training=clone N.Registry.Definitions[0];training.Training <- true;
    ::NextPromptLearner <- ::makeBrother();local previousLearner=::makeBrother();
    previousLearner.flags.set(training.StatePrefix+".Completed",true);
    training.Actors=[{ID="learner",function select(ctx){return ::NextPromptLearner;}}];
    retained.configure(training);retained.m.NEActors.learner <- previousLearner;
    ::World.roster.brothers=[previousLearner,::NextPromptLearner];N.Registry.Definitions=[training];
    ::Time.tick=100.0;manager.m.LastCheckTime=100.0;
    manager.fire=function(id,forced){::fired.push(id);return true;};
    dofile(::NEProject + "/mod/narrative_expansion_stage1/integration/hooks.nut");manager.update();
    assert(::fired.len()==1 && ::fired[0]==training.ID,"Repeated lesson prompt must not skip a fresh learner because the retained event holds a completed learner");
    assert(retained.m.NEActors.learner==::NextPromptLearner && !::NextPromptLearner.flags.get(training.StatePrefix+".Completed"),"Prompt selects the next learner without editing either learner's saved completion");
    print("PASS " + checks + " scheduler checks (real vanilla manager and production wrappers).\n");
} catch (error) {print("FAIL scheduler: " + error + "\n");exit(1);}
