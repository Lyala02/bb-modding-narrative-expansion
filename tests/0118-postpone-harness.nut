// Production Runner, BB, SceneSafety, StoryLedger and Stories. Native world
// services are explicit scalar fixtures; this does not certify game/UI timing.
// Optional second argument loads a preserved Runner for the fail-before check.
local root=vargv[0],passed=0;
function check(value,message){if(!value)throw "POSTPONE0118 FAIL: "+message;passed++;}
function refuses(fn){try{fn();return false;}catch(error){return true;}}
function tags(){return {Values={},Writes=0,
    has=function(key){return key in this.Values;},
    get=function(key){return key in this.Values ? this.Values[key]:false;},
    set=function(key,value){this.Writes++;this.Values[key] <- value;}};}
function unchanged(before,flags){if(before.len()!=flags.Values.len())return false;
    foreach(key,value in before)if(flags.get(key)!=value)return false;return true;}
::PostponeFixture <- {Day=10,Calls=0,Fail=false,Load=false,Logs=[],Snapshots=0};
::logInfo <- function(text){::PostponeFixture.Logs.push(text);};
::Tactical <- {State=null};
::World <- {Flags=tags(),
    State={getCombatStartTime=function(){return 0;}},
    Assets={Money=100,Medicine=10,getMoney=function(){return this.Money;},getMedicine=function(){return this.Medicine;}},
    getTime=function(){return {Days=::PostponeFixture.Day};}};
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",TestMode=false,PromptTests=false,
    Extension={hasCapability=function(id){return true;},registerStoryDistinction=function(id,def){},isReady=function(){return true;}}};
foreach(module in ["core/state_store","core/conditions","core/story_ledger","integration/battle_brothers","integration/scene_safety","integration/stories"])
    dofile(root+"/mod/narrative_expansion_stage1/"+module+".nut");
dofile(vargv.len()>1 ? vargv[1]:root+"/mod/narrative_expansion_stage1/core/event_runner.nut");
local N=::NarrativeExpansion,R=N.Runner,L=N.StoryLedger,F=::PostponeFixture;
// Snapshot is observational logging in production. Count that edge here rather
// than supplying unrelated item/roster/portrait services to a postpone test.
N.BB.snapshot=function(phase){::PostponeFixture.Snapshots++;};
local later={ID="Later",Outcome="postpone",Label="Ask another day.",Text="He agrees to ask another day.",Close="Onward.",Requires=[],Effects=[],
    Transition={Stage="discovery",Status="waiting",Postpone=true}};
local take={ID="Take",Outcome="take",Label="Answer now.",Text="The answer is given.",Close="Onward.",Requires=[],
    Effects=[{Name="declared paid fixture",preflight=function(ctx,plan){::NarrativeExpansion.SceneSafety.checkMoney(plan,-20);},
        apply=function(ctx){local F=::PostponeFixture;F.Calls++;::World.Assets.Money-=20;
            if(F.Load){::World.Flags=tags();::NarrativeExpansion.SceneSafety.advanceEpoch();}
            if(F.Fail)throw "Declared failure after payment";}}],
    Transition={Stage="hearing",Status="waiting",Postpone=false}};
local definition={ID="event.ne_postpone_fixture",StatePrefix="NE.PostponeFixture",Title="Postpone fixture",Text="Answer or ask another day.",
    Weight=1,Pack="Stories",Conditions=[],Actors=[],Choices=[later,take],
    Chain={ID="posted_account",Stage="discovery",DelayDays=0,Repeat=false},
    onChoice=function(ctx,id){::NarrativeExpansion.Stories.choice(ctx,id);}};
function fresh(definition){
    local F=::PostponeFixture;F.Day=10;F.Calls=0;F.Fail=false;F.Load=false;F.Logs=[];F.Snapshots=0;
    ::World.Flags=tags();::World.Assets.Money=100;::NarrativeExpansion.SceneSafety.advanceEpoch();
    local event={m={NEDefinition=null,NEActors={},NEChoiceApplied=null,ID="",Title="",Cooldown=0,CooldownUntil=0.0,Screens=[]}};
    ::NarrativeExpansion.Runner.configure(event,definition);::NarrativeExpansion.Runner.prepare(event);return event;
}
function screen(choice){return ::NarrativeExpansion.Runner.resultScreen(choice);}

local event=fresh(definition),result=screen(later);result.start(event);
check(result.Text==later.Text,"first postponement shows the authored successful result");
local row=L.read(::World.Flags,"posted_account"),before=clone ::World.Flags.Values,writes=::World.Flags.Writes;
check(row.Stage=="discovery" && row.Status=="waiting" && row.Day==11,"production ledger postpones the same waiting stage exactly once");
check(event.m.NEChoiceApplied=="Later" && F.Calls==0 && F.Snapshots==0 && ::World.Assets.Money==100,"postponement has no paid action or completion snapshot");
check(!::World.Flags.get(definition.StatePrefix+".Completed") && !::World.Flags.get(definition.StatePrefix+".ChoiceStatus"),"postponement creates no fake completed outcome");
result.start(event);
check(result.Text==later.Text,"same postpone result rerender preserves its authored text");
local rebuilt=screen(later);rebuilt.start(event);
check(rebuilt.Text==later.Text && unchanged(before,::World.Flags) && ::World.Flags.Writes==writes,"a rebuilt duplicate result is also read-only");
local aborted=false;foreach(line in F.Logs)if(line.find("CHOICE_ABORTED")!=null)aborted=true;
check(!aborted,"valid duplicate postponement is not reported as interrupted");
check(refuses(function(){R.enterChoice(event,take,screen(take));}) && F.Calls==0 && unchanged(before,::World.Flags),"a different choice cannot replace an applied postponement");

// Reprepare clears only the transient display identity and captures the current
// campaign again. A newly eligible postponement may legitimately move its day.
F.Day=11;R.prepare(event);check(event.m.NEChoiceApplied==null,"fresh preparation clears prior display identity");
result=screen(later);result.start(event);check(L.read(::World.Flags,"posted_account").Day==12 && result.Text==later.Text,"fresh eligible preparation can postpone again");
before=clone ::World.Flags.Values;writes=::World.Flags.Writes;result.start(event);
check(unchanged(before,::World.Flags) && ::World.Flags.Writes==writes,"second legitimate postponement also cannot extend on rerender");
F.Day=12;R.prepare(event);result=screen(take);result.start(event);
check(F.Calls==1 && ::World.Assets.Money==80 && L.read(::World.Flags,"posted_account").Stage=="hearing","fresh preparation can commit the alternate choice once");
before=clone ::World.Flags.Values;writes=::World.Flags.Writes;result.start(event);
check(F.Calls==1 && result.Text==take.Text && unchanged(before,::World.Flags) && ::World.Flags.Writes==writes,"normal completed-choice duplicate behavior remains unchanged");

// Both new Flags and a same-Flags load epoch must reject the old display before
// consulting its replay identity, without writing to either owner.
event=fresh(definition);screen(later).start(event);local oldFlags=::World.Flags;
before=clone oldFlags.Values;::World.Flags=tags();local loaded=::World.Flags;
check(refuses(function(){R.enterChoice(event,later,screen(later));}) && loaded.Writes==0 && unchanged(before,oldFlags),"new-owner stale postponement cannot write either campaign");
event=fresh(definition);screen(later).start(event);before=clone ::World.Flags.Values;writes=::World.Flags.Writes;N.SceneSafety.advanceEpoch();
check(refuses(function(){R.enterChoice(event,later,screen(later));}) && unchanged(before,::World.Flags) && ::World.Flags.Writes==writes,"same-owner stale epoch is rejected before duplicate admission");

event=fresh(definition);local changed=L.read(::World.Flags,"posted_account");changed.Stage="hearing";L.write(::World.Flags,"posted_account",changed);
before=clone ::World.Flags.Values;writes=::World.Flags.Writes;result=screen(later);result.start(event);
check(event.m.NEChoiceApplied==null && result.Text!=later.Text && L.read(::World.Flags,"posted_account").Stage=="hearing"
    && L.read(::World.Flags,"posted_account").Status=="waiting" && !::World.Flags.get(definition.StatePrefix+".Completed"),
    "failed ledger postponement preserves the stage and creates no successful display identity");

// A partially paid action remains terminal. No postpone callback can recast it
// as a completed free choice or reopen the admitted payment.
event=fresh(definition);F.Fail=true;result=screen(take);result.start(event);
check(F.Calls==1 && ::World.Assets.Money==80 && L.read(::World.Flags,"posted_account").Status=="interrupted","partial payment retains the interrupted story and paid effect");
check(::World.Flags.get(definition.StatePrefix+".ChoiceStatus")=="interrupted","partial completion receipt stays honest");
before=clone ::World.Flags.Values;writes=::World.Flags.Writes;
check(refuses(function(){R.enterChoice(event,later,screen(later));}) && F.Calls==1 && unchanged(before,::World.Flags),"postpone cannot replace a partially applied different choice");
result.start(event);check(F.Calls==1 && unchanged(before,::World.Flags) && ::World.Flags.Writes==writes,"partial result rerender cannot repeat the paid effect");

// Synchronous loading after a declared irreversible payment must not mark the
// newly loaded campaign interrupted or successful via captured flag closures.
event=fresh(definition);F.Load=true;oldFlags=::World.Flags;result=screen(take);result.start(event);loaded=::World.Flags;
check(F.Calls==1 && ::World.Assets.Money==80 && loaded.Writes==0 && loaded.Values.len()==0,"concurrent load receives no old-choice receipts");
check(oldFlags.get(definition.StatePrefix+".ChoiceStatus")=="started" && L.read(oldFlags,"posted_account").Status=="executing","old ambiguous partial state is preserved without a fabricated completion");
check(refuses(function(){R.enterChoice(event,later,screen(later));}) && loaded.Writes==0 && F.Calls==1,"stale postpone cannot replay after synchronous load");
print("PASS "+passed+" postpone0118 production Runner checks\n");
