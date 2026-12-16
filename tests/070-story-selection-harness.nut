local root=vargv[0],passed=0,roster=[],reads=0;
function check(value,message){if(!value)throw message;passed++;}
local roll=0;
::Math <- {floor=function(value){return value.tointeger();},rand=function(low,high){roll++;return low+roll%(high-low+1);}};
::Const <- {SkillType={Trait=1,PermanentInjury=2},World={TerrainType={Mountains=2,Forest=3,Marsh=4}}};
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",Custom={},Extension={hasCapability=function(id){return true;},
    registerStoryDistinction=function(id,def){},isReady=function(){return true;},capture=function(actor){return {UID=actor.UID};},getLastTaleOpportunity=function(handle){return {Status="available",Eligible=handle.UID!=3};}}};
::Dossier <- {get=function(actor){return {UID=actor.UID};}};
::World <- {getPlayerRoster=function(){return {getAll=function(){reads++;return roster;}};}};
dofile(root+"/mod/narrative_expansion_stage1/core/story_ledger.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/stories.nut");
function bro(uid,melee,resolve,mods=[]){return {UID=uid,Melee=melee,Resolve=resolve,Mods=mods,
    isAlive=function(){return true;},getCurrentProperties=function(){return {MeleeSkill=999,Bravery=999};},
    getBaseProperties=function(){local me=this;return {getClone=function(){return {MeleeSkill=me.Melee,Bravery=me.Resolve,MeleeSkillMult=1.0,BraveryMult=1.0};}};},
    getSkills=function(){local me=this;return {getAllSkillsOfType=function(mask){check(mask==3,"only innate traits/lasting injuries queried");return me.Mods;}};}};}
local N=::NarrativeExpansion,a=bro(2,101,71),b=bro(1,101,71),c=bro(3,100,70);
roster=[a,c,b];local stats=N.Stories.permanent(c);
check(stats.Melee==100 && stats.Resolve==70,"equipment/morale/derived rewards do not qualify boundary stats");
local wounded=bro(4,101,71,[{onUpdate=function(p){p.MeleeSkill-=5;}}]);stats=N.Stories.permanent(wounded);
check(stats.Melee==96 && stats.Resolve==71,"lasting injury belongs to permanent qualification");
local brave=bro(5,101,68,[{onUpdate=function(p){p.Bravery+=5;}}]);stats=N.Stories.permanent(brave);
check(stats.Melee==101 && stats.Resolve==73,"innate Resolve belongs to permanent qualification");
local ctx={};reads=0;
local first=N.Stories.candidate(ctx,"SwordCandidate",0);
a.Melee=200;
N.Stories.candidate(ctx,"SwordCandidate",1);N.Stories.candidate(ctx,"SwordCandidate",2);
local offered=ctx.StoryCandidates.SwordCandidate,seen={};foreach(row in offered)seen[row.UID] <- true;
check(offered.len()==3 && seen.len()==3 && 1 in seen && 2 in seen && 3 in seen && reads==1,"three distinct displayed candidates come from one captured roster");
check(N.Stories.candidate(ctx,"SwordCandidate",0)==first,"later native stat reads never substitute a displayed candidate");
check(N.Stories.candidate({},"TaleCandidate",2)==null,"three-deed/split-deed recipient absent from eligible candidates");
local d=bro(6,45,30),e=bro(7,50,35);roster=[a,c,d,e];local randomOthers={};
for(local i=0;i<20;i++) {
    local offered={};local offer={};for(local j=0;j<3;j++){local candidate=N.Stories.candidate(offer,"SwordCandidate",j);offered[candidate.UID] <- true;if(candidate!=a)randomOthers[candidate.UID] <- true;}
    check(offered.len()==3 && a.UID in offered,"every offer has one guaranteed qualified brother and two distinct company brothers");
}
check(randomOthers.len()==3,"the two other choices include random weaker brothers rather than a top-three ranking");
roster=[a,c];check(N.Stories.candidate({},"SwordCandidate",0)==null,"fewer than three living brothers cannot offer the stone event");
roster=[c,d,e];check(N.Stories.candidate({},"SwordCandidate",0)==null,"exact boundary stats never supply the guaranteed qualified candidate");
local flags={Values={},has=function(key){return key in this.Values;},get=function(key){return this.Values[key];},set=function(key,value){this.Values[key] <- value;}},day=30;
::World.Flags <- flags;::World.getTime <- function(){return {Days=day};};
local terrain=::Const.World.TerrainType.Mountains,room=true;
::World.State <- {getPlayer=function(){return {getTile=function(){return {Type=terrain};}};}};
::World.Assets <- {getStash=function(){return {hasEmptySlot=function(){return room;}};}};
local trial={ID="ashen_oath",Stage="trial",DelayDays=1,Repeat=false};
N.StoryLedger.write(flags,"ashen_oath",{Stage="trial",Status="waiting",Day=2,Recipient=0,RecipientName="",Variation="unknown"});
roster=[a,c,d];check(N.Stories.eligible(trial),"a mountain party with one suitable and three total brothers can find the stone");
foreach(other in [::Const.World.TerrainType.Forest,::Const.World.TerrainType.Marsh]){terrain=other;check(!N.Stories.eligible(trial),"forest and marsh never present the mountain sword");}
terrain=::Const.World.TerrainType.Mountains;room=false;check(!N.Stories.eligible(trial),"full stash cannot begin a sword reward scene");room=true;
roster=[a,c];check(!N.Stories.eligible(trial),"a two-brother company does not get incomplete choices");
roster=[c,d,e];check(!N.Stories.eligible(trial),"the stone event waits until somebody meets both permanent thresholds");
roster=[a,c,d];
N.SceneSafety <- {postflight=function(ctx){},checkCampaign=function(event){}};
foreach(id in ["last_tale"]){
    N.StoryLedger.write(flags,id,{Stage=id=="ashen_oath" ? "trial" : "finale",Status="waiting",Day=2,Recipient=999,RecipientName="Departed",Variation="unknown"});
    local pending={ID=id,Stage=id=="ashen_oath" ? "trial" : "finale",DelayDays=1,Repeat=false};
    check(!N.Stories.eligible(pending),"absent committed UID cannot receive a finale or be replaced");
    local row=N.Stories.read(id);
    check(row.Stage=="aftermath" && row.Status=="lost" && row.Day==30 && row.Recipient==999,"loss closes progression and dates the actual observation, preserving committed identity");
    local aftermath={ID=id,Stage="aftermath",DelayDays=14,Repeat=true};
    check(!N.Stories.eligible(aftermath),"loss aftermath waits from the observed loss date");day=44;
    check(N.Stories.eligible(aftermath) && N.Stories.begin(aftermath),"loss has a reachable delayed aftermath");
    N.Stories.finish(aftermath,{Stage="aftermath",Status="success"});
    check(N.Stories.read(id).Status=="lost","recurring aftermath preserves terminal loss rather than turning it into success");day=30;
}
N.StoryLedger.write(flags,"last_tale",{Stage="investigation",Status="executing",Day=2,Recipient=0,RecipientName="",Variation="unknown"});
local ctx={actors={},sceneEvent={m={NEDefinition={Chain={ID="last_tale"}},NEStoryHandles={}}}};
N.Stories.choice(ctx,"Leave");N.Stories.finish({ID="last_tale"},{Stage="aftermath",Status="abandoned"});
check(N.Stories.read("last_tale").Variation=="abandoned","early Leave preserves abandonment before any recipient is committed");
roster=[];day=44;local aftermath={ID="last_tale",Stage="aftermath",DelayDays=14,Repeat=true};
check(N.Stories.eligible(aftermath) && N.Stories.begin(aftermath),"early abandonment aftermath does not require another eligible candidate");
N.Stories.finish(aftermath,{Stage="aftermath",Status="success"});
check(N.Stories.read("last_tale").Status=="abandoned","repeated early-abandonment aftermath never becomes success");
print("PASS "+passed+" story selection070\n");
