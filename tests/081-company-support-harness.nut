local root=vargv[0],passed=0;
function check(v,label){if(!v)throw label;passed++;}
function rejects(fn){try{fn();return false;}catch(e){return true;}}
function flags(){return {Rows={},function get(k){return k in this.Rows ? this.Rows[k]:false;},function getAsInt(k){local v=this.get(k);return typeof v=="integer" ? v:0;},function set(k,v){this.Rows[k] <- v;}};}
::Math <- {ceil=::ceil,min=function(a,b){return a<b ? a:b;},max=function(a,b){return a>b ? a:b;}};
local members=[],casualties=0,origin="scenario.militia",hooks={};
::NarrativeExpansion <- {SceneSafety={Epoch=1,function unwrap(b){return b;},function active(b){return members.find(b)!=null && b.Alive;}},
    MH={function hook(path,callback){hooks[path] <- callback;}}};
dofile(root+"/mod/narrative_expansion_stage1/core/company_ledger.nut");
local L=::NarrativeExpansion.CompanyLedger;
foreach(wage in [1,5,12,30,36.3,100])foreach(rate in [0,10,20,30])check(L.increment(wage,rate)==::ceil(wage*rate/100.0).tointeger(),"native whole-crown increment");
check(L.bonus([12,30,18])==300,"five-day quote");check(L.bonus([12.1,30.2])==212,"bonus rounds total once");
check(rejects(function(){L.bonus([500000000]);}),"bonus overflow refused");check(rejects(function(){L.increment(12,-10);}),"unknown settlement refused");
foreach(rate in [0,10,20,30]){local wins=0;for(local roll=0;roll<100;roll++)if(L.negotiation(rate,roll))wins++;
    check(wins==({[0]=15,[10]=45,[20]=80,[30]=100})[rate],"advertised chance matches every possible roll");}
local rows=[{UID=1,Pay=100,Level=5,Days=20},{UID=2,Pay=49,Level=5,Days=15},{UID=3,Pay=10,Level=1,Days=30}];
check(L.comparison(rows).Low.UID==2,"same-level lower-paid peer");rows[1].Pay=50;check(L.comparison(rows)==null,"exactly double not sufficient");
rows[1].Pay=49;rows[1].Level=4;check(L.comparison(rows)==null,"different levels do not qualify");
rows[1].Level=5;rows.push({UID=4,Pay=150,Level=11,Days=30});check(L.comparison(rows)==null,"unrelated highest-paid actor cannot be ignored");
check(L.songChance(true,false,false)==90 && L.songChance(false,true,true)==55,"explicit personality modifiers");
function bro(id,background,mood=3.0){return {ID=id,Background=background,Alive=true,Mood=mood,Flags=flags(),
    function getID(){return this.ID;},function isGuest(){return false;},function getFlags(){return this.Flags;},
    function getBackground(){local id=this.Background;return {function getID(){return id;}};},
    function improveMood(v,reason){this.Mood+=v;}};}
::World <- {Flags=flags(),Statistics={Flags=flags(),function getFlags(){return this.Flags;}},
    Assets={function getOrigin(){return {function getID(){return origin;}};}},
    function getTime(){return {Days=100};},function getPlayerRoster(){return {function getAll(){return clone members;}};}};
::Tactical <- {function getCasualtyRoster(){return {function getSize(){return casualties;}};}};
dofile(root+"/mod/narrative_expansion_stage1/integration/company_support.nut");
local S=::NarrativeExpansion.CompanySupport,cantor=bro(1,S.Cantor),fighter=bro(2,"background.militia"),reserve=bro(3,"background.farmhand");
members=[cantor,fighter,reserve];
local state={m={IsExitingToMenu=false},Arena=false,Scenario=false,function getStrategicProperties(){return {IsArenaMode=this.Arena};},function isScenarioMode(){return this.Scenario;}};
::World.Statistics.Flags.set("LastCombatResult",1);S.finish(state,1,true);
check(fighter.Mood==3.15 && reserve.Mood==3.15,"victory cheers all surviving roster including reserve");
S.finish(state,1,true);check(fighter.Mood==3.15,"result replay cannot pay twice");
local extra=bro(4,S.Cantor);members.push(extra);S.finish(state,1,true);
check(fighter.Mood==3.15,"multiple providers do not stack");
::World.Statistics.Flags.set("LastCombatResult",2);S.finish(state,2,true);check(fighter.Mood==3.25,"retreat consolation");
origin="scenario.deserters";S.finish(state,3,true);check(fighter.Mood==3.25,"waived Deserters retreat cannot become a gain");
casualties=1;S.finish(state,4,true);check(fighter.Mood==3.35,"casualty loss still receives small consolation");
check(::World.Flags.get("NE081.LastLossCombat")==4,"recent actual loss recorded without a new event");
state.Arena=true;S.finish(state,5,true);check(fighter.Mood==3.35,"arena excluded");state.Arena=false;
cantor.Alive=false;extra.Alive=false;S.finish(state,6,true);check(fighter.Mood==3.35,"dead providers cannot sing");
cantor.Alive=true;S.finish(state,7,false);check(fighter.Mood==3.35,"no retroactive provider payout");
local walker=bro(5,S.Ropewalker),other=bro(6,S.Ropewalker);members.push(walker);members.push(other);
local q={function getMovementSpeedMult(){return 1.2;}};hooks["scripts/entity/tactical/player"](q);local speed=q.getMovementSpeedMult(function(){return 1.2;});
check(::abs(speed.call(walker)-1.236)<0.000001,"MSU multiplier composes with native factors");
check(speed.call(other)==1.2,"second Ropewalker does not stack");walker.Alive=false;
check(::abs(speed.call(other)-1.236)<0.000001,"remaining provider takes over after death");
members.remove(members.find(other));check(speed.call(fighter)==1.2,"departure removes travel bonus");
print("PASS "+passed+" company support081 checks\n");
