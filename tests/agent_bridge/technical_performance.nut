// Trusted developer function body, frozen by the cold host scenario and compiled
// offline in its complete dev.eval wrapper. Not included in normal packages.
local size=__SIZE__,mode="__MODE__",N=::NarrativeExpansion,D=N.Director,F=::World.Flags;
if([50,500,5000].find(size)==null || ["provider","ineligible"].find(mode)==null)throw "Declared performance workload required";
local originalRows=D.Buckets.vignette,originalMap=D.Vignettes,diagnostics=D.Diagnostics,test=N.TestMode;
local keys=["NE010.Last","NE010.QuietUntil","NE010.Bucket.vignette"],values=[];
foreach(key in keys){if(!F.has(key))throw "Warm benchmark prerequisite absent";values.push(F.get(key));}
local before=::AgentBridge.snapshotFlags(F),result=null;
try{
    foreach(key in keys)F.set(key,false);N.TestMode=true;
    local rows=[],map=clone originalMap,meta=D.Index["event.ne_vignette_quiet_work"],definition=originalMap[meta.id];
    for(local i=0;i<size;i++){
        local m=clone meta;m.id="fixture_native_perf_"+i;rows.push(m);
        local v=clone definition;v.id=m.id;
        v.participants=[{id="brother",query="most_battles",minimum_battles=mode=="provider" ? 0:2147483647}];
        v.selector_keys={brother="native_perf_"+mode};v.selection_key="native_perf_"+mode;
        map[m.id] <- v;
    }
    D.Buckets.vignette=rows;D.Vignettes=map;
    local score=D.score("vignette",::World.Events),measurement=D.debugBenchmark("vignette",3);
    result={Size=size,Mode=mode,GatewayScore=score,Measurement=measurement,Roster=::World.getPlayerRoster().getSize()};
    D.Buckets.vignette=originalRows;D.Vignettes=originalMap;D.Diagnostics=diagnostics;N.TestMode=test;
    foreach(i,key in keys)F.set(key,values[i]);
}catch(e){
    D.Buckets.vignette=originalRows;D.Vignettes=originalMap;D.Diagnostics=diagnostics;N.TestMode=test;
    foreach(i,key in keys)F.set(key,values[i]);throw e;
}
local after=::AgentBridge.snapshotFlags(F),same=before.len()==after.len();
foreach(key,value in before)if(!(key in after) || after[key]!=value)same=false;
result.FlagsBefore <- before.len();result.FlagsAfter <- after.len();result.PersistentFlagsUnchanged <- same;
return result;
