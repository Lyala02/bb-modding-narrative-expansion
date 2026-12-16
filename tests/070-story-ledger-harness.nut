local root=vargv[0],passed=0;
function check(value,message){if(!value)throw message;passed++;}
function rejects(fn){try{fn();}catch(e){return true;}return false;}
::NarrativeExpansion <- {};
dofile(root+"/mod/narrative_expansion_stage1/core/story_ledger.nut");
local L=::NarrativeExpansion.StoryLedger,flags={Values={},has=function(key){return key in this.Values;},get=function(key){return this.Values[key];},set=function(key,value){this.Values[key] <- value;}};
local chain={ID="ashen_oath",Stage="discovery",DelayDays=2};
check(!L.eligible(L.read(flags,chain.ID),chain,1),"first rare discovery delay");
check(L.begin(flags,chain,2),"stage committed");
check(!L.begin(flags,chain,2),"executing stage cannot replay");
L.finish(flags,chain,{Stage="trial",Status="waiting"},2);
check(!L.eligible(L.read(flags,chain.ID),chain,3),"completed discovery not replayed");
chain.Stage="trial";check(!L.begin(flags,chain,3) && L.begin(flags,chain,4),"the second scene follows the rumor delay");
L.interrupt(flags,chain.ID);check(!L.begin(flags,chain,40) && L.read(flags,chain.ID).Status=="interrupted","partial outcome never replayed");
local backup=clone flags.Values;flags.Values={};
check(L.postpone(flags,{ID="last_tale",Stage="discovery",DelayDays=0},10),"postpone before commitment");
check(!L.begin(flags,{ID="last_tale",Stage="discovery",DelayDays=0},10),"postpone delays next prompt");
check(L.begin(flags,{ID="last_tale",Stage="discovery",DelayDays=0},11),"postponed story resumes");
L.finish(flags,{ID="last_tale"},{Stage="finale",Status="abandoned"},11);
check(!L.begin(flags,{ID="last_tale",Stage="finale",DelayDays=0},99),"terminal chain cannot restart");
flags.Values=backup;check(L.read(flags,"ashen_oath").Status=="interrupted","rollback restores earlier timeline");
check(rejects(function(){L.read(flags,"other");}),"unregistered chain rejected");
flags.Values={};local epilogue={ID="last_tale",Stage="discovery",DelayDays=0,Repeat=false};
L.begin(flags,epilogue,1);L.finish(flags,epilogue,{Stage="aftermath",Status="failure"},1);
epilogue.Stage="aftermath";epilogue.DelayDays=14;
check(!L.begin(flags,epilogue,14) && L.begin(flags,epilogue,15),"the first aftermath respects the fourteen-day delay");
L.finish(flags,epilogue,{Stage="aftermath",Status="failure"},15);
flags.set("NE070.Event.last_tale.aftermath.Completed",true);
check(!L.begin(flags,epilogue,40) && L.read(flags,"last_tale").Status=="failure","the epilogue closes once and preserves its terminal outcome");
foreach(status in ["success","failure"]) {
    flags.Values={};local rumor={ID="ashen_oath",Stage="discovery",DelayDays=0,Repeat=false},stone={ID="ashen_oath",Stage="trial",DelayDays=1,Repeat=false};
    check(L.begin(flags,rumor,10),"a fresh campaign can hear the historian once");
    L.finish(flags,rumor,{Stage="trial",Status="waiting"},10);
    check(!L.begin(flags,stone,10) && L.begin(flags,stone,11),"the next mountain scene is the resolution, without intermediate stages");
    local row=L.read(flags,"ashen_oath");row.Recipient=17;row.RecipientName="Chosen brother";L.write(flags,"ashen_oath",row);
    L.finish(flags,stone,{Stage="trial",Status=status},11);
    check(!L.begin(flags,stone,100) && !L.begin(flags,rumor,100) && L.read(flags,"ashen_oath").Recipient==17,"either result permanently closes the opportunity and retains the selected UID");
}
print("PASS "+passed+" story070\n");
