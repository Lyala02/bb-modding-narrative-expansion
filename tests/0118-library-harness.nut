// Execute the ten generated chain definitions through production selectors,
// Runner, Stories, StoryLedger and safety adapters. Native world services and
// Dossier handles are declared fixtures; no game or external provider runs.
local root=vargv[0],passed=0,routes=0,answers=0;
function check(ok,message){if(!ok)throw "LIBRARY0118 FAIL: "+message;passed++;}
function refuses(fn){try{fn();return false;}catch(error){return true;}}
function tags(){return {Values={},Writes=0,AshenWrites=0,
    has=function(k){return k in this.Values;},get=function(k){return k in this.Values ? this.Values[k]:false;},
    set=function(k,v){this.Writes++;if(k.find("NE070.ashen_oath.")==0)this.AshenWrites++;this.Values[k] <- v;}};}
function same(before,flags){if(before.len()!=flags.Values.len())return false;
    foreach(k,v in before)if(flags.get(k)!=v)return false;return true;}
function brother(uid,name){return {UID=uid,Name=name,Alive=true,Flags=tags(),
    isAlive=function(){return this.Alive;},getName=function(){return this.Name;},getNameOnly=function(){return this.Name;},
    getFlags=function(){return this.Flags;},getSkills=function(){return {hasSkill=function(id){return false;}};}};}
::LibraryFixture <- {Day=100,Roster=[],Ready=true,ForeignCalls=0,Logs=[]};
::logInfo <- function(text){::LibraryFixture.Logs.push(text);};
::Tactical <- {State=null};
::World <- {Flags=tags(),State={getCombatStartTime=function(){return 0;},isPaused=function(){return false;},
        getPlayer=function(){return {hasPath=function(){return true;}};}},
    Assets={Money=1000,getMoney=function(){return this.Money;},getMedicine=function(){return 10;},getName=function(){return "The Long Road";},
        getStash=function(){throw "Historical prose must not infer current sword ownership";}},
    getTime=function(){return {Days=::LibraryFixture.Day};},
    getPlayerRoster=function(){return {getAll=function(){return ::LibraryFixture.Roster;},getSize=function(){return ::LibraryFixture.Roster.len();}};}};
::Dossier <- {get=function(bro){return {UID=bro.UID};}};
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",HasDossier=true,TestMode=false,PromptTests=false,
    Extension={hasCapability=function(id){return true;},registerStoryDistinction=function(id,def){},isReady=function(){return ::LibraryFixture.Ready;},
        capture=function(bro){return {UID=bro.UID};},resolve=function(handle){foreach(bro in ::LibraryFixture.Roster)if(bro.Alive && bro.UID==handle.UID)return bro;return null;},
        recordOutcome=function(handle,outcome){::LibraryFixture.ForeignCalls++;throw "New library chains must not write an Ashen outcome";},
        awardStoryDistinction=function(handle,id,proof){::LibraryFixture.ForeignCalls++;throw "No new distinction is due";}}};
foreach(module in ["core/state_store","core/conditions","core/effects","core/story_ledger","core/event_registry",
    "integration/battle_brothers","integration/scene_safety","integration/stories","custom/event_hooks","core/event_runner"])
    dofile(root+"/mod/narrative_expansion_stage1/"+module+".nut");
foreach(name in ["93_01_posted_account_discovery","93_02_posted_account_hearing","93_03_posted_account_company","93_04_posted_account_miller",
    "94_01_waystone_discovery","94_02_waystone_claims","94_03_waystone_pour",
    "95_01_later_oath_discovery","95_02_later_oath_book","95_03_later_oath_master"])
    dofile(root+"/mod/narrative_expansion_stage1/content/events/"+name+".nut");
::inherit <- function(path,definition){if(path!="scripts/events/event")throw "Unexpected fixture base";return definition;};
dofile(root+"/mod/scripts/events/ne_narrative_event.nut");
local N=::NarrativeExpansion,R=N.Runner,L=N.StoryLedger,F=::LibraryFixture;
N.BB.snapshot=function(phase){}; // Observational logging edge, no game inventory fixture.
local nativeBase={buildText=function(text){return text;}},definitions={},reports={},facts={};
foreach(def in N.Registry.Definitions)definitions[def.Chain.ID+":"+def.Chain.Stage] <- def;
check(definitions.len()==10,"all ten actual generated stages loaded");
local expected={
    posted_account={
        discovery={Sit=["hearing","waiting","case_opened"],WalkOff=["discovery","abandoned","reply_refused"]},
        hearing={CompanyRoll=["post_company","waiting","weights_checked"],MillerCount=["post_miller","waiting","carrier_questioned"],Later=["hearing","abandoned","inquiry_closed"]},
        post_company={NameTheMen=["post_company","success","public_evidence"],LeaveBoard=["post_company","success","limited_reply"],PullBoard=["post_company","abandoned","notice_declined"]},
        post_miller={NameTheMen=["post_miller","success","public_evidence"],LeaveBoard=["post_miller","success","limited_reply"],DropName=["post_miller","abandoned","reply_withdrawn"]}},
    waystone_mark={
        discovery={Hear=["claims","waiting","runnel_opened"],Pass=["discovery","abandoned","left_blocked"]},
        claims={LongWay=["pour","waiting","upper_run"],Pebble=["pour","waiting","flow_stopped"],Pour=["pour","waiting","survey_requested"]},
        pour={BookDry=["pour","success","shared_water"],HaltUp=["pour","success","pasture_moved"],ShutBook=["pour","abandoned","withdrew_judgement"]}},
    later_oath={
        discovery={Correct=["book","waiting","collection_stopped"],WalkOff=["discovery","abandoned","uncle_sent_home"]},
        book={WriteShort=["book","success","public_correction"],AskMaster=["master","waiting","recipient_consulted"],Withdraw=["book","abandoned","uncle_restitution"]},
        master={LetSpeak=["master","success","supervised_work"],StopHim=["master","success","public_apology"],LeaveFact=["master","success","captain_restitution"]}}
};
local expectedFacts={awakened="The old company account records that the blade was drawn from the mountain stone.",
    oathscarred="The old company account records a failed attempt: the blade stayed in the mountain stone."};
function fresh(outcome="awakened"){
    local F=::LibraryFixture,N=::NarrativeExpansion;F.Day=100;F.Ready=true;F.ForeignCalls=0;F.Logs=[];
    F.Roster=[brother(11,"Albrecht of the Old Crossing"),brother(29,"Bertram of the Narrow Road")];
    ::World.Flags=tags();::World.Assets.Money=1000;N.SceneSafety.advanceEpoch();
    N.StoryLedger.write(::World.Flags,"ashen_oath",{Stage="trial",Status=outcome=="awakened" ? "success":"failure",Day=50,
        Recipient=29,RecipientName="Bertram of the Narrow Road",Variation=outcome});
}
function seeded(chain,stage,variation="unknown"){
    ::NarrativeExpansion.StoryLedger.write(::World.Flags,chain,{Stage=stage,Status="waiting",Day=80,Recipient=0,RecipientName="",Variation=variation});
}
function eventFor(def){local event=clone ::ne_narrative_event;
    event.m={NEDefinition=null,NEActors={},NEChoiceApplied=null,ID="",Title="",Cooldown=0,CooldownUntil=0.0,Screens=[]};
    event.event <- nativeBase;R.configure(event,def);return event;}
function show(chain){local row=L.read(::World.Flags,chain),def=definitions[chain+":"+row.Stage],event=eventFor(def);
    check(R.blockReason(event)=="eligible","production admission for "+def.ID);
    R.prepare(event);local writes=::World.Flags.Writes,prompt=event.m.Screens[0];prompt.start(event);
    local text=event.buildText(prompt.Text);
    check(::World.Flags.Writes==writes && ::World.Flags.AshenWrites==6,"actual prompt/formatting does not write story history");
    if(chain=="later_oath"){
        local outcome=L.read(::World.Flags,"ashen_oath").Variation,fact=event.m.NELiteralNames.oath_fact;
        check(fact==expectedFacts[outcome] && text.find(fact)!=null,"Later Oath displays only the actual historical result");
        if(outcome in facts)check(facts[outcome]==fact,"historical fact is independent of stage and current recipient");else facts[outcome] <- fact;
    }
    if(chain=="waystone_mark" && row.Stage=="pour"){
        local report=event.m.NELiteralNames.waystone_report;check(report.len()>0 && text.find(report)!=null,"report renders the saved interim plan");
        if(row.Variation in reports)check(reports[row.Variation]==report,"same interim plan has stable read-only report");else reports[row.Variation] <- report;
    }
    return event;
}
function visible(event,id){foreach(option in event.m.Screens[0].Options)if(option.getResult(event)==id)return true;return false;}
function choice(event,id){foreach(c in event.m.NEDefinition.Choices)if(c.ID==id)return c;throw "Missing generated choice "+id;}
function answer(event,id){local def=event.m.NEDefinition,chain=def.Chain.ID,c=choice(event,id),want=expected[chain][def.Chain.Stage][id];
    check(visible(event,id),"choice is actually offered: "+id);local screen=R.resultScreen(c);screen.start(event);answers++;
    local row=L.read(::World.Flags,chain),prefix=def.StatePrefix+".";
    check(row.Stage==want[0] && row.Status==want[1] && row.Day==F.Day && row.Variation==want[2] && row.Recipient==0 && row.RecipientName=="",
        "sequential production stage/status/day/variation for "+def.ID+" / "+id);
    check(::World.Flags.get(prefix+"Completed")==true && ::World.Flags.get(prefix+"ChoiceStatus")=="completed"
        && ::World.Flags.get(prefix+"ChoiceID")==id && ::World.Flags.get(prefix+"Outcome")==c.Outcome,"actual completed answer receipt");
    check(::World.Flags.AshenWrites==6 && F.ForeignCalls==0 && ::World.Assets.Money==1000,"no Ashen rewrite, foreign outcome, reward or payment");
    local before=clone ::World.Flags.Values,writes=::World.Flags.Writes,text=screen.Text;screen.start(event);
    check(screen.Text==text && same(before,::World.Flags) && ::World.Flags.Writes==writes,"actual duplicate result rendering is read-only");
    foreach(other in def.Choices)if(other.ID!=id){check(refuses(function(){R.enterChoice(event,other,R.resultScreen(other));}) && same(before,::World.Flags),"different answer cannot overwrite the settlement");break;}
    if(row.Status=="waiting"){
        local next=definitions[chain+":"+row.Stage].Chain;
        if(next.DelayDays>0){F.Day=row.Day+next.DelayDays-1;check(!N.Stories.eligible(next),"next stage remains unavailable before its actual delay");}
        F.Day=row.Day+next.DelayDays;check(N.Stories.eligible(next),"next stage becomes available after its actual delay");
    }else{
        local savedDay=F.Day;F.Day+=100;
        foreach(key,nextDef in definitions)if(nextDef.Chain.ID==chain)check(!N.Stories.eligible(nextDef.Chain),"terminal chain cannot reopen "+nextDef.ID);
        F.Day=savedDay;
    }
}
local paths={posted_account=[["WalkOff"],["Sit","Later"]],waystone_mark=[["Pass"]],
    later_oath=[["WalkOff"],["Correct","WriteShort"],["Correct","Withdraw"]]};
foreach(branch in ["CompanyRoll","MillerCount"])foreach(last in branch=="CompanyRoll" ? ["NameTheMen","LeaveBoard","PullBoard"]:["NameTheMen","LeaveBoard","DropName"])
    paths.posted_account.push(["Sit",branch,last]);
foreach(branch in ["LongWay","Pebble","Pour"])foreach(last in ["BookDry","HaltUp","ShutBook"])paths.waystone_mark.push(["Hear",branch,last]);
foreach(last in ["LetSpeak","StopHim","LeaveFact"])paths.later_oath.push(["Correct","AskMaster",last]);
foreach(chain,chainPaths in paths)foreach(outcome in chain=="later_oath" ? ["awakened","oathscarred"]:["awakened"])
    foreach(path in chainPaths){fresh(outcome);foreach(id in path)answer(show(chain),id);routes++;}
check(reports.len()==3 && reports.upper_run!=reports.flow_stopped && reports.flow_stopped!=reports.survey_requested
    && reports.upper_run!=reports.survey_requested,"all three actual interim reports are distinct");
check(facts.awakened!=facts.oathscarred,"success and failure do not collapse into one historical fact");

// A deceased or departed original recipient hides only optional speaking choices.
foreach(outcome in ["awakened","oathscarred"])foreach(kind in ["dead","absent"]){
    fresh(outcome);answer(show("later_oath"),"Correct");
    if(kind=="dead")F.Roster[1].Alive=false;else F.Roster.remove(1);
    local event=show("later_oath");check(event.m.NEActors.master==null && !visible(event,"AskMaster")
        && visible(event,"WriteShort") && visible(event,"Withdraw"),"missing recipient hides only the talking book choice");
    answer(event,"WriteShort");routes++;
    fresh(outcome);answer(show("later_oath"),"Correct");event=show("later_oath");
    check(event.m.NEActors.master==F.Roster[1],"actual AshenRecipient selector resolves the original UID");answer(event,"AskMaster");
    if(kind=="dead")F.Roster[1].Alive=false;else F.Roster.remove(1);
    event=show("later_oath");check(!visible(event,"LetSpeak") && !visible(event,"StopHim") && visible(event,"LeaveFact"),"missing recipient does not strand final captain decision");
    answer(event,"LeaveFact");routes++;
}
// Invalid or unfinished historical tuples never admit the follow-up.
foreach(tuple in [["waiting","unknown"],["success","oathscarred"],["failure","awakened"],["abandoned","unknown"]]){
    fresh();local oath=L.read(::World.Flags,"ashen_oath");oath.Status=tuple[0];oath.Variation=tuple[1];L.write(::World.Flags,"ashen_oath",oath);
    local before=clone ::World.Flags.Values;check(!N.Stories.eligible(definitions["later_oath:discovery"].Chain) && same(before,::World.Flags),"invalid historical tuple is refused without rewriting it");
}
foreach(variation in ["unknown","cup_poured","awakened"]){
    fresh();seeded("waystone_mark","pour",variation);local def=definitions["waystone_mark:pour"],event=eventFor(def);
    event.m.NELiteralNames <- {};local before=clone ::World.Flags.Values;
    check(!N.Stories.eligible(def.Chain) && refuses(function(){N.Stories.prompt(event,{});}) && same(before,::World.Flags),"unrelated interim variation cannot display an invented report");
}
fresh();F.Ready=false;check(!N.Stories.eligible(definitions["posted_account:discovery"].Chain),"curated chains refuse an unavailable DCD extension");
fresh();local event=show("posted_account"),before=clone ::World.Flags.Values;N.SceneSafety.advanceEpoch();
check(refuses(function(){R.enterChoice(event,choice(event,"Sit"),R.resultScreen(choice(event,"Sit")));}) && same(before,::World.Flags),"stale generated prompt cannot commit into a new epoch");
check(F.ForeignCalls==0,"no fixture path published a foreign narrative or distinction");
// The new stories deliberately removed postponement. The separate production
// Runner postpone harness covers that existing capability and its rerender fix.
foreach(def in N.Registry.Definitions)foreach(c in def.Choices)check(!c.Transition.Postpone,"new chapter Later choices are terminal decisions, not endless postponed scenes");
print("PASS "+passed+" library0118 production chain checks, "+routes+" complete routes, "+answers+" settled answers\n");
