local root=vargv[0],passed=0;
function check(value,label){if(!value)throw label;passed++;}
function rejects(fn){try{fn();return false;}catch(e){return true;}}
::NarrativeExpansion <- {};
dofile(root+"/mod/narrative_expansion_stage1/core/scene_ledger.nut");
local L=::NarrativeExpansion.SceneLedger;
local flags={Values={},get=function(k){return k in this.Values ? this.Values[k]:null;},set=function(k,v){this.Values[k] <- v;}};
local schedule={minimum_day=10,maximum_occurrences=3,cooldown_days=30,family="company",competition=true},p="test.";
check(!L.available(flags,p,schedule,9) && L.available(flags,p,schedule,10),"minimum day is inclusive");
flags.set(p+"Count",1);flags.set(p+"ShownDay",10);flags.set("NE.Scenes.Last",10);flags.set("NE.Scenes.company",10);flags.set("NE.Scenes.Competition",10);
check(!L.available(flags,p,schedule,39) && L.available(flags,p,schedule,40),"per-story cooldown inclusive boundary");
flags.set("NE.Scenes.Last",40);check(!L.available(flags,p,schedule,42),"shared three-day gap");flags.set("NE.Scenes.Last",0);
flags.set("NE.Scenes.company",40);check(!L.available(flags,p,schedule,45) && L.available(flags,p,schedule,46),"six-day company gap");flags.set("NE.Scenes.company",0);
flags.set("NE.Scenes.Competition",40);check(!L.available(flags,p,schedule,59) && L.available(flags,p,schedule,60),"competition gap");
flags.set(p+"Count",3);check(!L.available(flags,p,schedule,1000),"campaign occurrence cap");
flags.set(p+"Pending",true);check(L.available(flags,p,schedule,10),"a prepared final occurrence can finish");
flags.set(p+"Pending",false);local saved=clone flags.Values;flags.set(p+"Count",-1);check(rejects(function(){L.available(flags,p,schedule,1000);}),"corrupted negative count refused");flags.Values=saved;
local low={},high={},middle={};foreach(key,bounds in L.Bounds){low[key] <- bounds[0]-100;high[key] <- bounds[1]+100;middle[key] <- (bounds[0]+bounds[1])/2.0;}
local weights={Stamina=65,Hitpoints=35};
check(L.score(low,weights)==0 && L.score(high,weights)==100,"stat normalisation saturates");
check(L.score(middle,weights)>49.9 && L.score(middle,weights)<50.1,"weighted stat midpoint");
check(L.contest(high,weights,0)>69.99 && L.contest(high,weights,0)<70.01 && L.contest(low,weights,100)>29.99 && L.contest(low,weights,100)<30.01,"70 percent stats and 30 percent luck");
for(local roll=0;roll<100;roll++){
    check(L.succeeds(high,weights,10,roll)==(roll<85),"strong checks retain a failure chance");
    check(L.succeeds(low,weights,90,roll)==(roll<15),"weak checks retain a success chance");
}
check(L.succeeds(middle,weights,50,49) && !L.succeeds(middle,weights,50,50),"check boundary has no off-by-one");
print("PASS "+passed+" road076 scene ledger checks\n");
