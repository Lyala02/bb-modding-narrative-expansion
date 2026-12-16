// Production vignette writer plus actual retained native player mood methods.
// Engine/world/skills are explicit fixtures; no game or live actor is operated.
local root=vargv[0],nativePlayer=vargv[1],checks=0;
loadfile(root+"/tests/011-result-icons-harness.nut").call(getroottable(),root);
if(vargv.len()>2)dofile(vargv[2]); // Optional private exact installed mood strings/icons.
function expect(v,label){if(!v)throw label;checks++;}
::inherit <- function(path,definition){return definition;};
::Const.FatalityType <- {None=0};::Const.MoraleCheckType <- {Default=0}; // Unused native method default arguments.
dofile(nativePlayer);
::Math.floor <- function(v){return ::floor(v).tointeger();};::Math.maxf <- function(a,b){return a>b ? a:b;};
::Const.MoodState <- array(::Const.MoodStateIcon.len(),0);
::World.State <- {getCombatStartTime=function(){return 0;}};
local N=::NarrativeExpansion;
foreach(row in [
    {ID="up-cross",Start=3.9,Effect="mood_small_up",Final=4.15,State=4,Positive=true},
    {ID="down-cross",Start=4.1,Effect="mood_small_down",Final=3.85,State=3,Positive=false},
    {ID="up-same",Start=3.1,Effect="mood_small_up",Final=3.35,State=3,Positive=true},
    {ID="down-same",Start=3.6,Effect="mood_small_down",Final=3.35,State=3,Positive=false},
    {ID="upper-cap",Start=6.9,Effect="mood_small_up",Final=6.95,State=6,Positive=true},
    {ID="lower-cap",Start=0.1,Effect="mood_small_down",Final=0.0,State=0,Positive=false}
]){
    local bro=clone ::player;bro.m=clone bro.m;bro.m.Mood=row.Start;bro.m.MoodChanges=[];
    bro.Math <- ::Math;bro.Const <- ::Const;bro.World <- ::World;bro.Time <- {getVirtualTimeF=function(){return 123.0;}};
    bro.Updates <- 0;bro.getSkills <- function(){return {update=function(){bro.Updates++;}};};
    bro.getNameOnly <- function(){return "Name %companyname% [b]literal[/b] & <bro>";};
    local event={m={NEActors={brother=bro}}},screen={List=[]};N.VignetteRuntime.apply(event,{id=row.Effect,actor="brother"},screen);
    expect(::Math.abs(bro.m.Mood-row.Final)<0.0001,row.ID+" preserves exact native gain/loss/cap");
    expect(bro.getMoodState()==row.State,row.ID+" native floor determines resulting state");
    expect(screen.List.len()==1 && screen.List[0].icon==::Const.MoodStateIcon[row.State],row.ID+" uses resulting state icon");
    expect(screen.List[0].text==N.VignetteRuntime.name(bro)+::Const.MoodStateEvent[row.State],row.ID+" uses resulting native state words");
    expect(screen.List[0].text.find("&#91;b&#93;literal&#91;/b&#93; &amp; &lt;bro&gt;")!=null,row.ID+" keeps literal name safety");
    expect(bro.m.MoodChanges.len()==1 && bro.m.MoodChanges[0].Text=="A moment on the road" && bro.m.MoodChanges[0].Positive==row.Positive,row.ID+" keeps native mood reason/direction");
    expect(bro.Updates==1,row.ID+" native skill refresh occurs once");
    print("MOOD_RESULT\t"+row.ID+"\t"+screen.List[0].icon+"\t"+screen.List[0].text+"\n");
}
print("PASS "+checks+" vignette native mood0152 checks\n");
