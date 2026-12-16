// Production scene runner and public-reader contract; foreign/native edges are fixtures.
local root=vargv[0];seterrorhandler(function(error){});
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",TestMode=false,Extension={function isReady(){return true;}}};
::logInfo <- function(text){};
::flags <- function(){return {Values={},function get(k){return k in this.Values ? this.Values[k]:false;},function set(k,v){this.Values[k] <- v;}};};
::Tactical <- {State=null};::World <- {Flags=null,State=null,Assets=null,Clock={Days=40},
    function getTime(){return this.Clock;},function getPlayerRoster(){return {function getAll(){return [];}};}};
foreach(module in ["core/state_store","core/conditions","core/event_runner","integration/battle_brothers",
    "integration/scene_safety","integration/scene_records","integration/scenes","integration/company_lives"])
    dofile(root+"/mod/narrative_expansion_stage1/"+module+".nut");
dofile(root+"/mod/narrative_expansion_stage1/custom/event_hooks.nut");
local N=::NarrativeExpansion,R=N.CompanyLives;N.BB.snapshot=function(phase){};
::F <- {Epoch=8,Visible=true,ContactPerson=51,Person=51,Report=3,ReportDay=35,Status="active",Fate=null,
    History=[],Hook=null,WriteHook=null,Reads=0,Writes=0,Entries=[],Costs=0,Withdrawals=1};
::fresh <- function(){local f=::F;f.Epoch=8;f.Visible=true;f.ContactPerson=51;f.Person=51;f.Report=3;f.ReportDay=35;
    f.Status="active";f.Fate=null;f.History=[];f.Hook=null;f.WriteHook=null;f.Reads=0;f.Writes=0;f.Entries=[];f.Costs=0;f.Withdrawals=1;
    ::World.Flags=::flags();::World.Clock.Days=40;N.SceneSafety.advanceEpoch();::Tactical.State=null;
    ::World.State={function getCombatStartTime(){return 0;},function isPaused(){return true;}};
    ::World.Assets={function getMoney(){return 1000;},function getMedicine(){return 5;}};
    ::CompanyProfile <- {APIVersion=1,
        function hasCapability(key){return true;},
        function edge(method){::F.Reads++;if(::F.Hook!=null)::F.Hook(method);},
        function getObservedContacts(){this.edge("contacts");return {Epoch=::F.Epoch,Day=::World.Clock.Days,
            Contacts=::F.Visible ? [{CompanyUID=10,PersonUID=::F.ContactPerson,CompanyName="The Tests",Name=::F.ContactPerson==51 ? "Albrecht":"Konrad",Focus="caravan_guards"}]:[]};},
        function getCompanies(page,filter){this.edge("companies");return {ReportID=::F.Report,Day=::F.ReportDay,Total=filter==::F.Status ? 1:0,
            Rows=filter==::F.Status ? [{UID=10,Status=::F.Status}]:[]};},
        function getCompanyProfile(uid,report){this.edge("profile");if(report!=::F.Report)return null;
            return {ReportID=report,ReportDay=::F.ReportDay,CompanyUID=uid,Name="The Tests",Focus="caravan_guards",Status=::F.Status,FateDay=::F.Fate,
                Captain={PersonUID=::F.Person,Name=::F.Person==51 ? "Albrecht":"Konrad",Style="cautious",Status=::F.Status=="active" ? "present":"unknown",Day=30,Provenance="reported"},History=clone ::F.History};},
        function getSummary(){this.edge("summary");return {Epoch=::F.Epoch,Name="Our Tests",Counters={withdrawals=::F.Withdrawals}};}};
    N.CrossModPilots <- {ProviderAvailable=true,Provider={function getContext(){return ::F.Epoch;},
        function recordStory(epoch,row){::F.Writes++;::F.Entries.push(row);if(::F.WriteHook!=null)return ::F.WriteHook();return true;}}};
};
::history <- function(kind,day,result,person=null,name=null,previous=null){return {Kind=kind,Day=day,Result=result,Provenance="reported",
    PersonUID=person,Name=name,PreviousPersonUID=previous,PreviousName=previous==null ? null:"Albrecht",Work=null};};
::makeEvent <- function(stage,prepared=true){local key=stage=="Intro" ? "ne013_company_intro":stage=="Change" ? "ne013_company_change":"ne013_company_end";
    local ids=stage=="Intro" ? ["Listen","Share","Part"]:stage=="Change" ? ["Hear","Experience","Leave"]:["Account","Names","Decline"];
    local def={ID="event.ne_013_company_"+stage.tolower(),StatePrefix="NE013.Company."+stage.tolower(),Actors=[],Conditions=[],Scene={Schedule={key=key}},Choices=[],
        function When(ctx){return N.Custom.CompanyLivesWhen(ctx);},function beforeChoice(ctx,choice){N.Custom.CompanyLivesPreflight(ctx,choice);},
        function onChoice(ctx,id){N.Custom.CompanyLivesChoice(ctx,id);},function onResult(ctx,id){N.Custom.CompanyLivesResult(ctx,id);}};
    foreach(id in ids){local effects=[];
        // Simple native food boundary; the shared resource implementation has its own native harness.
        if(id=="Share")effects.push({Name="Food",function preflight(ctx,plan){},function apply(ctx){::F.Costs++;}});
        def.Choices.push({ID=id,Outcome=id,From="A",Next=false,Label=id,Text="Authored result.",Close="Close",Requires=[],Effects=effects,Records=[]});}
    local e={m={ID=def.ID,NEDefinition=def,NEActors={},NEChoiceApplied=null,NESceneNames={},NESceneStep="A"}};
    N.SceneSafety.capture(e);if(prepared){N.Custom.CompanyLivesPrepare(N.BB.context(e));N.Custom.CompanyLivesPrompt(N.BB.context(e),{});}
    return e;};
::choose <- function(e,id){local choice=null;foreach(row in e.m.NEDefinition.Choices)if(row.ID==id)choice=row;
    local screen={Text=choice.Text,List=[],Characters=[]};N.Runner.enterChoice(e,choice,screen);
    local ctx=N.BB.context(e,screen);ctx.sceneScreen <- screen;N.Custom.CompanyLivesResult(ctx,id);return screen;};
::nextChange <- function(){::World.Clock.Days=48;::F.Report=4;::F.ReportDay=45;::F.History=[history("work",43,"setback")];};
::nextEnd <- function(terminal=false){::World.Clock.Days=60;::F.Report=5;::F.ReportDay=58;
    ::F.History=[history(terminal ? "ended":"recovery",55,terminal ? "destroyed":"returned_to_work")];
    if(terminal){::F.Status="destroyed";::F.Fate=55;::F.Visible=false;}};
local checks=0;function expect(value,label){if(!value)throw "COMPANY013: "+label;checks++;}
function refused(fn){try{fn();return false;}catch(error){return true;}}
function value(stage,key){return ::World.Flags.get(R.Prefix+stage+"."+key);}

foreach(first in ["Listen","Share","Part"]){fresh();local e=makeEvent("Intro");choose(e,first);
    expect(value("Intro","Decision")==first,"intro exact decision");expect(::F.Costs==(first=="Share" ? 1:0),"share costs once");
    expect(::F.Writes==(first=="Part" ? 0:1),"only accepted exchange publishes");
    if(first!="Part")expect(::F.Entries[0].Participants.len()==0 && ::F.Entries[0].Instance=="ne013_company_intro","fixed instance and no NPC as brother");
    local reads=::F.Reads;choose(e,first);expect(::F.Reads==reads && ::F.Costs==(first=="Share" ? 1:0),"repeat result does not observe/cost/publish");
    nextChange();expect(R.when(N.BB.context(makeEvent("Change",false)))==(first!="Part"),"decline closes follow-up");}
foreach(middle in ["Hear","Experience","Leave"])foreach(last in ["Account","Names","Decline"]){fresh();choose(makeEvent("Intro"),"Listen");nextChange();
    local e=makeEvent("Change");choose(e,middle);expect(value("Change","Decision")==middle,"middle decision retained");nextEnd();
    if(middle=="Leave"){expect(!R.when(N.BB.context(makeEvent("End",false))),"leave closes arc");continue;}
    e=makeEvent("End");choose(e,last);expect(value("End","Decision")==last,"recovery finale exact decision");
    expect(::F.Writes==(last=="Decline" ? 2:3),"one publication per accepted stage");}
fresh();choose(makeEvent("Intro"),"Listen");nextEnd(true);local e=makeEvent("End");choose(e,"Names");
expect(!value("Change","Decision") && value("End","Decision")=="Names","terminal finale can skip, never fabricate middle completion");
expect(e.m.NESceneNames.company_final_opening.find("no answer for every man")!=null,"company end does not assert every captain dead");
fresh();choose(makeEvent("Intro"),"Listen");nextChange();::F.Person=52;::F.ContactPerson=52;
::F.History=[history("appointment",43,"succeeded",52,"Konrad",51)];e=makeEvent("Change");
expect(e.m.NESceneNames.foreign_captain=="Konrad" && e.m.NESceneNames.company_change_opening.find("Albrecht")!=null,"successor and original identities separate");
choose(e,"Hear");expect(::World.Flags.get(R.Prefix+"PersonUID")==51,"original captain never overwritten by successor");
fresh();choose(makeEvent("Intro"),"Listen");nextEnd();
expect(!R.when(N.BB.context(makeEvent("End",false))),"living recovery cannot skip middle conversation");
fresh();choose(makeEvent("Intro"),"Listen");nextChange();::F.Person=52;::F.ContactPerson=52;
expect(!R.when(N.BB.context(makeEvent("Change",false))),"successor needs retained positive appointment");
fresh();choose(makeEvent("Intro"),"Listen");nextChange();::F.History=[history("appointment",43,"succeeded",99,"Other",52)];
expect(!R.when(N.BB.context(makeEvent("Change",false))),"unrelated appointment cannot qualify captain conversation");
fresh();choose(makeEvent("Intro"),"Listen");nextChange();choose(makeEvent("Change"),"Hear");nextEnd();::F.Person=52;::F.ContactPerson=52;
expect(!R.when(N.BB.context(makeEvent("End",false))),"recovery successor also needs published appointment");
::F.History=[history("appointment",54,"succeeded",52,"Konrad",51),history("recovery",55,"returned_to_work")];
expect(R.when(N.BB.context(makeEvent("End",false))),"dated appointment plus recovery admits known successor");

foreach(mode in ["missing","old","no_contact","person","report","pruned","future","duplicate","wrong_epoch","markup"]){fresh();
    if(mode=="missing")delete ::CompanyProfile;
    if(mode=="old")::CompanyProfile.hasCapability=function(k){return false;};
    if(mode=="no_contact")::F.Visible=false;
    if(mode=="person")::F.ContactPerson=52;
    if(mode=="report")::CompanyProfile.getCompanyProfile=function(uid,report){return null;};
    if(mode=="pruned")::CompanyProfile.getCompanyProfile=function(uid,report){return {ReportID=report-1};};
    if(mode=="future")::F.ReportDay=41;
    if(mode=="duplicate")::CompanyProfile.getObservedContacts=function(){return {Epoch=8,Day=40,Contacts=[{CompanyUID=10,PersonUID=51,CompanyName="The Tests",Name="Albrecht",Focus="caravan_guards"},{CompanyUID=10,PersonUID=51,CompanyName="The Tests",Name="Albrecht",Focus="caravan_guards"}]};};
    if(mode=="wrong_epoch")::CompanyProfile.getSummary=function(){return {Epoch=9,Name="Other"};};
    if(mode=="markup")::CompanyProfile.getObservedContacts=function(){return {Epoch=8,Day=40,Contacts=[{CompanyUID=10,PersonUID=51,CompanyName="[img]bad[/img]",Name="Albrecht",Focus="caravan_guards"}]};};
    expect(!R.when(N.BB.context(makeEvent("Intro",false))),"unavailable/malformed public state refuses "+mode);}
foreach(method in ["contacts","companies","profile","summary"])foreach(mode in ["epoch","flags","assets","facade","day"]){fresh();local fired=false;
    ::F.Hook=function(read){if(read!=method || fired)return;fired=true;
        if(mode=="epoch")N.SceneSafety.advanceEpoch();if(mode=="flags")::World.Flags=::flags();
        if(mode=="assets")::World.Assets=clone ::World.Assets;if(mode=="facade")::CompanyProfile=clone ::CompanyProfile;
        if(mode=="day")::World.Clock.Days++;};
    expect(!R.when(N.BB.context(makeEvent("Intro",false))),"public read load/owner fencing "+method+"/"+mode);
    expect(::F.Writes==0 && ::F.Costs==0,"qualification never writes or costs");}
foreach(mode in ["contact","person","report","summary","day","epoch"]){fresh();e=makeEvent("Intro");
    if(mode=="contact")::F.Visible=false;if(mode=="person")::F.ContactPerson=52;if(mode=="report")::F.Report++;
    if(mode=="summary")::F.Withdrawals++;if(mode=="day")::World.Clock.Days++;if(mode=="epoch")N.SceneSafety.advanceEpoch();
    expect(refused(function(){choose(e,"Share");}) && ::F.Costs==0 && ::F.Writes==0,"stale prepared choice before cost "+mode);}
foreach(mode in ["false","throw","load"]){fresh();e=makeEvent("Intro");::F.WriteHook=function(){if(mode=="false")return false;if(mode=="throw")throw "after admission";N.SceneSafety.advanceEpoch();return true;};
    local failed=refused(function(){choose(e,"Share");});
    expect(value("Intro","Decision")=="Share" && ::F.Costs==1 && ::F.Writes==1,"local decision precedes uncertain external publication "+mode);
    if(mode!="load"){local reads=::F.Reads;choose(e,"Share");expect(::F.Reads==reads && ::F.Costs==1 && ::F.Writes==1,"no ambiguous publication retry "+mode);}
    else expect(failed,"loaded campaign rejects stale completion");}
fresh();choose(makeEvent("Intro"),"Listen");nextChange();::F.History=[history("work",35,"setback")];
expect(!R.when(N.BB.context(makeEvent("Change",false))),"older report event cannot advance arc");
fresh();choose(makeEvent("Intro"),"Listen");nextChange();::F.History=[];
expect(!R.when(N.BB.context(makeEvent("Change",false))),"pruned required history cannot be invented");
fresh();e=makeEvent("Intro");choose(e,"Listen");nextChange();::F.Withdrawals=0;e=makeEvent("Change");
expect(!R.experience(N.BB.context(e)) && refused(function(){choose(e,"Experience");}),"no invented player withdrawal experience");
fresh();::CompanyProfile.getSummary=function(){return {Epoch=8,Name="50% Profit",Counters={withdrawals=1}};};
expect(R.when(N.BB.context(makeEvent("Intro",false))),"unused player company name cannot suppress arc");
print("PASS company013 "+checks+" checks\n");
