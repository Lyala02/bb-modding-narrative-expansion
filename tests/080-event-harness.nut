local root=vargv[0],dcd=vargv[1],passed=0,roster=[],stash=[],capacity=0,options={},ready=true;
function check(value,label){if(!value)throw label;passed++;}
function rejects(fn){try{fn();return false;}catch(e){return true;}}
function flags(){return {Values={},get=function(k){return k in this.Values ? this.Values[k]:false;},has=function(k){return k in this.Values;},set=function(k,v){this.Values[k] <- v;}};}
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",SceneSafety={capture=function(e){},checkCampaign=function(e){},active=function(bro){return roster.find(bro)!=null;}},Backgrounds={allowed=function(id){return true;}},BB={notice=function(screen,icon,text){screen.List.push(text);}}};
local N=::NarrativeExpansion;
foreach(name in ["core/mirror_ledger","content/encounters/third_witness","integration/mirror_rewards"])dofile(root+"/mod/narrative_expansion_stage1/"+name+".nut");
N.Mirror <- {available=function(){return ready;},aftermath=function(event,screen,won){N.MirrorLedger.finish(::World.Flags,won);}};
::World <- {Flags=flags(),getTime=function(){return {SecondsPerDay=1};},
    getPlayerRoster=function(){return {getAll=function(){return roster;},getSize=function(){return roster.len();}};},
    Assets={getBrothersMax=function(){return 20;},getOverflowItems=function(){return [];},getStash=function(){return {getItems=function(){return stash;},hasEmptySlot=function(){return stash.len()<capacity;},add=function(item){stash.push(item);}};}},
    State={getLastLocation=function(){return null;}}};
::inherit <- function(path,definition){return definition;};
::new <- function(path){return {Flags=flags(),getFlags=function(){return this.Flags;},getID=function(){return "armor.head.ne_third_face";},getIcon=function(){return "helmets/ne_third_face.png";}};};
dofile(root+"/mod/scripts/events/ne_third_witness_enter_event.nut");
local event=clone ::ne_third_witness_enter_event;event.m=clone event.m;event.m.Screens <- [];event.m.ID <- "";event.m.Title <- "";event.m.IsSpecial <- false;event.m.Cooldown <- 0.0;event.create();
event.getScreen <- function(id){foreach(screen in this.m.Screens)if(screen.ID==id)return screen;throw "Missing screen";};
check(event.m.Screens.len()==11,"every authored native screen created");
check(event.onDetermineStartScreen()=="Approach","ready fresh site starts approach");ready=false;check(event.onDetermineStartScreen()=="Blocked","unready site not spent");ready=true;
function show(id){local screen=clone event.getScreen(id);screen.Characters=[];screen.List=[];screen.start(event);return screen;}
foreach(id,definition in N.MirrorText.Screens){
    if(id=="Victory" || id=="Defeat")continue;
    local screen=show(id);check(screen.Text.find("[img]gfx/ui/events/ne_mirror_")==0,"native screen uses real catalogue painting");
    check(screen.Text.find("*If")==null && screen.Text.find("*Native")==null,"authoring instructions never enter prose");
}
local participants=[];for(local i=1;i<=8;i++)participants.push({UID=i,Name="Brother "+i});N.MirrorLedger.freeze(::World.Flags,participants,100);
N.MirrorLedger.finish(::World.Flags,true);check(event.onDetermineStartScreen()=="Rewards","cleared site returns to unresolved rewards");
local reward=show("Rewards");check(reward.Options.len()==3,"unresolved recruit gives hire, decline and later, no stray helm claim");
local R=N.MirrorRewards;check(!R.claimHelm(event,reward) && !::World.Flags.has(R.prefix()+"HelmStarted"),"full stash retains entitlement without delivery receipt");
capacity=1;check(R.claimHelm(event,reward) && stash.len()==1,"single actual helm delivered");
check(R.claimHelm(event,reward) && stash.len()==1,"duplicate helm claim never issues another");
::World.Flags.set(R.prefix()+"Helm",false);check(R.claimHelm(event,reward) && stash.len()==1,"delivery interruption recovered by finding actual owned item");
::World.Flags.set(R.prefix()+"Helm",false);stash=[];check(rejects(function(){R.claimHelm(event,reward);}) && stash.len()==0,"unknown partial delivery cannot mint replacement");
::World.Flags.set(R.prefix()+"Helm",true);R.decline(event,reward);check(!R.pending() && event.onDetermineStartScreen()=="Exhausted","explicit decline and delivered helm exhaust site");
reward=show("Rewards");check(reward.Options.len()==1 && reward.Options[0].ID=="Later","no resolved reward buttons on revisit");
::World.Flags.set(R.prefix()+"Helm",false);::World.Flags.set(R.prefix()+"HelmStarted",false);capacity=1;reward=show("Rewards");
check(reward.Options.len()==2 && reward.Options[0].ID=="ClaimHelm","recruit decline leaves helm-only later claim");
::World.Flags=flags();check(rejects(function(){R.claimHelm(event,reward);}),"reward cannot be claimed before victory");
print("PASS "+passed+" mirror080 event and delivery checks\n");
