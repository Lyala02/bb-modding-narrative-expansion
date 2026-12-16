// Real installed event-manager selection with explicit world/event fixtures.
local root=vargv[0];::loadfile(root+"/tests/010-director-harness.nut").call(getroottable(),root);
local N=::NarrativeExpansion,D=N.Director,manager=::World.Events,checks=0,news=false,now=500.0;
local check=function(ok,label){if(!ok)throw label;checks++;};
::Time.getVirtualTimeF=function(){return now;};
::World.Statistics.isNewsReady=function(){return news;};
local fixture=function(id,score){return {ID=id,Points=score,m={Score=0},Fired=false,
    function getID(){return this.ID;},function getScore(){return this.m.Score;},function isSpecial(){return false;},
    function update(){this.m.Score=this.Points;},function clear(){this.m.Score=0;},function fire(){this.Fired=true;}};};
local originalRows=manager.m.Events;
local select=function(events,pick){
    ::World.Flags=::makeFlags();N.SceneSafety.advanceEpoch();
    manager.m.Events=events;manager.m.ActiveEvent=null;manager.m.LastEventID="";manager.m.IsEventShown=false;
    ::Math.rand=function(lo,hi){return pick<=hi ? pick:hi;};
    local gen=manager.selectEvent(),steps=0;
    while(resume gen==false){if(++steps>1000)throw "Native generator did not finish";}
    return manager.m.ActiveEvent;
};
local ordinary=fixture("fixture.ordinary",100),priority=fixture("fixture.priority",500),bulletin=fixture("fixture.news",2000);
manager.m.LastBattleTime=0;
check(select([ordinary],1)==ordinary && ordinary.Fired,"ordinary vanilla path remains selectable");
news=true;manager.m.LastEventTime=41.0;
check(select([ordinary,bulletin],1)==bulletin,"native news readiness excludes ordinary scores");
check(manager.m.LastEventTime==41.0,"native news does not consume the ordinary event timestamp");news=false;
manager.m.LastBattleTime=499.0;
check(select([ordinary,priority],1)==priority,"actual native post-battle filter excludes sub-500 scores");
manager.m.LastBattleTime=0;
local gateway=::new("scripts/events/ne_story_gateway");gateway.configure("vignette");
// This fixture supplies the two brothers needed by the native scheduling
// contract, not every equipment/background service used by a growing library.
// Keep the real role-free road vignette behind the real gateway; fresh world
// flags also cannot reuse the prior test's participant IDs. Full-catalogue and
// actor admission are covered by the director/context harnesses.
local fullVignettes=D.Buckets.vignette;
D.Buckets.vignette=[D.Index["event.ne_vignette_road_interval"]];
try {
check(select([ordinary,gateway],1)==ordinary,"NE leaves a competing ordinary vanilla opportunity intact");
check(select([ordinary,gateway],106).getID().find("event.ne_vignette_")==0,"actual scheduler can select NE through its gateway");
check(manager.m.LastEventTime==now,"ordinary gateway consumes the native ordinary timestamp");
news=true;check(select([gateway,bulletin],1)==bulletin,"NE ordinary gateway cannot take a news opportunity");news=false;
manager.m.LastBattleTime=499.0;check(select([gateway,priority],1)==priority,"NE ordinary gateway cannot take an immediate post-battle opportunity");
manager.m.LastBattleTime=0;
// Revalidate after the generator's yield: changing eligibility must not show an empty popup.
::World.Flags=::makeFlags();N.SceneSafety.advanceEpoch();manager.m.Events=[gateway];manager.m.ActiveEvent=null;manager.m.LastEventID="";
local gen=manager.selectEvent();resume gen;D.Composition=false;while(resume gen==false){}
check(manager.m.ActiveEvent==null,"disabled content during native selection refuses before presentation");D.Composition=true;
}catch(error){D.Buckets.vignette=fullVignettes;throw error;}
D.Buckets.vignette=fullVignettes;
check(D.Buckets.vignette==fullVignettes,"scheduler coexistence fixture restores the full vignette catalogue");
manager.m.Events=originalRows;manager.m.ActiveEvent=null;
print("PASS "+checks+" director014 native scheduler coexistence checks\n");
