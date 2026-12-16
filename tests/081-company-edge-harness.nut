loadfile(vargv[0]+"/tests/081-company-fixture.nut").call(getroottable(),vargv[0],vargv[1],vargv[2]);
for(local i=3;i<vargv.len();i++)dofile(vargv[i]);
::DynamicCharacterDossier.Extensions.Frozen=true;
local N=::NarrativeExpansion,D=::DynamicCharacterDossier;
function definition(key){foreach(d in N.Registry.Definitions)if(d.Scene.Schedule.key==key)return d;throw key;}
function choose(e,id){for(local i=0;i<e.m.ActiveScreen.Options.len();i++)if(e.m.ActiveScreen.Options[i].getResult(e)==id){check(e.processInput(i),"native input "+id);return;}
    throw "Missing "+id;}
function hasOption(e,id){foreach(o in e.m.ActiveScreen.Options)if(o.getResult(e)==id)return true;return false;}
function shown(key,random=0){local d=definition(key);roadFresh(d,random);local e=roadEvent(d);e.fire();return e;}
local pay=definition("different_pay"),follow=definition("hundred_days");
roadFresh(pay);::Road.Paymaster=true;local e=roadEvent(pay);e.onUpdateScore();check(e.getScore()==0,"Paymaster prevents collective wage demand");
roadFresh(follow);::Road.Paymaster=true;e=roadEvent(follow);e.onUpdateScore();check(e.getScore()==0,"Paymaster also prevents bonus demand");
roadFresh(pay);::Road.Origin="scenario.manhunters";e=roadEvent(pay);e.onUpdateScore();check(e.getScore()==0,"unproven removal bookkeeping excluded");
roadFresh(pay);::Road.Roster[1].m.Level=11;e=roadEvent(pay);e.onUpdateScore();check(e.getScore()==0,"highest-paid man needs a same-level peer");
e=shown("different_pay");local high=::Road.Roster[1],low=::Road.Roster[2];choose(e,"Twenty");choose(e,"SettleTwenty");
check(high.getDailyCost()==100 && low.getDailyCost()==12,"twenty-percent flat raise excludes comparator");
check(::World.Flags.get("NE081.Pay.Closed")==true && ::World.Flags.get("NE081.Pay.Active")==false,"negotiation is terminal");
e=shown("different_pay",1);high=::Road.Roster[1];low=::Road.Roster[2];choose(e,"Ten");
check(e.m.ActiveScreen.Options.len()==1 && e.m.ActiveScreen.Options[0].Text=="Then thirty percent.","failed negotiation has exactly one honest continuation");
choose(e,"SettleTen");check(low.getDailyCost()==13 && high.getDailyCost()==100 && low.Mood==2.5,"failed ten-percent offer costs thirty percent and mood");
e=shown("different_pay");low=::Road.Roster[2];choose(e,"Zero");choose(e,"SettleZero");check(low.getDailyCost()==10 && low.Mood==2.9,"successful zero-percent negotiation remains a bitter agreement");
e=shown("different_pay");high=::Road.Roster[1];choose(e,"Refuse");
check(::Road.Roster.len()==8 && high.Mood<=0.5,"refusal includes comparator in surviving company anger");
check(::Road.Fallen.len()==0 && D.FormerArchive.count(::Road.Former)==2,"departure is not death or UI dismissal");
e=shown("different_pay");local bonus=::World.Flags.get(pay.StatePrefix+".Quote.Bonus"),money=::World.Assets.Money;choose(e,"Bonus");
check(::World.Assets.Money==money-bonus,"single exact five-day bill");
check(::World.Flags.get("NE081.Pay.DueDay")==400,"bonus defers next eligibility by one hundred days");
::Road.Day=399;local later=roadEvent(follow);later.onUpdateScore();check(later.getScore()==0,"day 99 not due");
::Road.Day=400;later.onUpdateScore();check(later.getScore()>0,"day 100 eligible under ordinary scheduler");
::Road.Roster=[::Road.Roster[1],::Road.Roster[2],::Road.Roster[3],roadBrother(80)];later.onUpdateScore();check(later.getScore()==0,"replacement roster cannot inherit an unremembered grievance");
e=shown("hundred_days");choose(e,"Permanent");check(::World.Flags.get("NE081.Pay.Active")==false,"ten-percent permanent settlement ends bonus chain");
e=shown("hundred_days");local first=::Road.Roster[0];choose(e,"Refuse");check(first.Mood==2.0 && ::World.Flags.get("NE081.Pay.Active")==false,"later refusal has mood cost without scripted departures");
roadFresh(pay);::World.Assets.Money=0;e=roadEvent(pay);e.fire();check(!hasOption(e,"Bonus") && hasOption(e,"Thirty"),"cash-poor company has no false bonus button and retains guaranteed wage settlement");
e=shown("different_pay");low=::Road.Roster[2];low.m.Level++;money=::World.Assets.Money;choose(e,"Thirty");
check(low.Base.DailyWage==0 && ::World.Assets.Money==money && ::Road.Errors.len()==1,"changed level refuses quoted effects");
roadFresh(definition("kept_bandage"));foreach(b in ::Road.Roster)b.HP=100;e=roadEvent(definition("kept_bandage"));e.fire();
choose(e,"Paid");check(::Road.Errors.len()==0,"optional wounded companion does not gate ordinary forgiveness");
e=shown("name_rings");local subject=e.m.NEActors.subject,ctx=N.Runner.context(e,e.m.ActiveScreen);ctx.sceneEvent <- e;ctx.sceneScreen <- e.m.ActiveScreen;
local bravery=subject.Base.Bravery;
check(N.CompanyScenes.song(ctx,1) && N.CompanyScenes.song(ctx,1) && !N.CompanyScenes.song(ctx,1),"lasting encouragement capped at two per brother");
check(subject.Base.Bravery==bravery+2,"cap prevents repeat stat farming");
check(N.CompanyScenes.song(ctx,-1) && !N.CompanyScenes.song(ctx,-1),"lasting song harm capped at one per brother");
local other=::Road.Roster[3];ctx.actors.subject=other;check(N.CompanyScenes.song(ctx,-1),"second recipient may suffer one lasting harm");
ctx.actors.subject=::Road.Roster[4];check(!N.CompanyScenes.song(ctx,-1),"third lasting harm blocked by campaign budget");
e=shown("no_refrain");subject=e.m.NEActors.subject;bravery=subject.Base.Bravery;local mood=subject.Mood;
for(local i=0;i<64;i++)D.Narrative.record(N.ID,subject.m.DCDData,{Event=N.ID+":full",Choice=N.ID+":old",Instance=N.ID+":full"+i,Title="Earlier memory",Text="An earlier fact.",Participants=[],Item=""},::Road.Day);
choose(e,"Hero");check(subject.Base.Bravery==bravery && subject.Mood==mood && ::Road.Errors.len()==1,"risky song preflights Chronicle capacity before mood or lasting harm");
e=shown("boots_chorus");choose(e,"Sing");local repeat=roadEvent(definition("boots_chorus"));::Road.Day+=39;repeat.onUpdateScore();check(repeat.getScore()==0,"performance personal cooldown");
::Road.Day++;repeat.onUpdateScore();check(repeat.getScore()>0,"performance can recur after forty days");repeat.fire();check(repeat.m.ActiveScreen.Text!=e.getScreen("A").Text,"next performance uses another authored passage");
local archiveRead=N.Extension.getArchive;
N.Extension.getArchive=function(kind,page=0,size=50){return page==0 ? {Count=60,Rows=[{UID=400,Day=::Road.Day,Name="Recent"}]}:{Count=60,Rows=[{UID=1,Day=1,Name="Long ago"}]};};
check(N.CompanyScenes.recentDeath().UID==400,"recent loss reads newest-first public archive page even beyond fifty deaths");
N.Extension.getArchive=archiveRead;
print("PASS "+::Road.Passed+" company081 edge checks\n");
