// Production NE choice/safety/observer code, with the supplied licensed native stash class.
// World/foreign API edges are bounded fixtures; this is not native-game acceptance.
local root=vargv[0],nativeStash=vargv[1];
seterrorhandler(function(error){}); // deliberate caught callback failures, not ignored assertions
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",Version="0.11.5",TestMode=false,
    Extension={function isReady(){return true;}}};
::logInfo <- function(text){};
::flags <- function(){return {Values={},function get(k){return k in this.Values ? this.Values[k]:false;},function set(k,v){this.Values[k] <- v;}};};
::Tactical <- {State=null};
::World <- {Flags=null,State=null,Assets=null,Clock={Days=40},Roster=null,
    function getTime(){return this.Clock;},function getPlayerRoster(){return this.Roster;}};
foreach(module in ["core/state_store","core/conditions","core/event_runner","integration/battle_brothers",
    "integration/scene_safety","integration/scene_records","integration/scenes","integration/observed_rivals"])
    dofile(root+"/mod/narrative_expansion_stage1/"+module+".nut");
::NarrativeExpansion.BB.snapshot=function(phase){};
dofile(nativeStash);
local N=::NarrativeExpansion,R=N.ObservedRivals;
::RF <- {Remove=0,Reads=0,Publications=0,Entries=[],Day=40,Epoch=8,Visible=true,Peaceful=true,Dead=true,
    NativeHook=null,ForeignHook=null,ReadHook=null,Stash=null,Brother=null,Second=null,Other=null,Serial=0};
::item <- function(id="accessory.bandage",handle=null){
    local f=::flags();::RF.Serial++;
    local value={Flags=f,ID=id,Handle=handle==null ? ::RF.Serial.tostring():handle,ClassNameHash=103,
        function getFlags(){return this.Flags;},function getID(){return this.ID;},function getInstanceID(){return this.Handle;},
        function onRemovedFromStash(stash){if(::RF.NativeHook!=null)::RF.NativeHook(this);}};
    return value;
};
::fresh <- function(){
    local F=::RF;F.Remove=0;F.Reads=0;F.Publications=0;F.Entries=[];F.Day=40;F.Epoch=8;
    F.Visible=true;F.Peaceful=true;F.Dead=true;F.NativeHook=null;F.ForeignHook=null;F.ReadHook=null;
    ::World.Flags=::flags();::World.Clock.Days=40;N.SceneSafety.advanceEpoch();::Tactical.State=null;
    ::World.State={function getCombatStartTime(){return 0;},function isPaused(){return true;}};
    local bro={Flags=::flags(),Items=[],function getFlags(){return this.Flags;},function isAlive(){return true;},
        function getItems(){local a=this.Items;return {function getAllItems(){return clone a;}};}};
    F.Brother=bro;F.Other=::item("weapon.sword");bro.Items=[F.Other];
    F.Second=clone bro;F.Second.Flags=::flags();F.Second.Items=[];
    ::World.Roster={Rows=[bro,F.Second],function getAll(){return clone this.Rows;},function getSize(){return this.Rows.len();}};
    local stash=clone ::stash_container;stash.m=clone stash.m;stash.m.Items=[::item(),::item(),null];stash.m.ID="player";stash.m.IsResizable=false;
    local actualRemove=stash.remove;
    stash.remove=function(value){::RF.Remove++;return actualRemove.call(this,value);};
    F.Stash=stash;
    ::World.Assets={Stash=stash,Overflow=[],function getStash(){return this.Stash;},function getOverflowItems(){return clone this.Overflow;},function getMoney(){return 1000;},function getMedicine(){return 10;}};
    ::CompanyProfile <- {APIVersion=1,
        function hasCapability(key){return ["company_observed_encounters_v1","regional_companies_v1"].find(key)!=null;},
        function getObservedEncounters(){local F=::RF;F.Reads++;if(F.ReadHook!=null)F.ReadHook();return {Epoch=F.Epoch,Day=F.Day,
            Rows=F.Visible ? [{UID=10,Charter="pale_sashes",Name="The Pale Sashes",Banner="",Peaceful=F.Peaceful,Employer=null},
                {UID=11,Charter="iron_measure",Name="The Iron Measure",Banner="",Peaceful=F.Peaceful,Employer=null}]:[]};},
        function getSummary(){return {Epoch=::RF.Epoch,Name="The Tests"};},
        function getCompanies(page,filter){return {ReportID=7,Day=35,Total=::RF.Dead ? 1:0,
            Rows=::RF.Dead ? [{UID=20,Name="The Fallen",Status="destroyed",PlayerCredit=true,FateDay=30,Registered=5,Owner="vanilla",Kind="native",Source="world"}]:[]};}};
    N.CrossModPilots <- {ProviderAvailable=true,Provider={
        function getContext(){return ::RF.Epoch;},
        function recordStory(epoch,entry){::RF.Publications++;::RF.Entries.push(entry);if(::RF.ForeignHook!=null)return ::RF.ForeignHook();return true;}}};
};
::makeEvent <- function(key){
    local choices=key=="rival_spacing" ? ["Introduce","KeepMoving"]:key=="rival_account" ? ["Confirm","Leave"]:["Give","Keep"];
    local def={ID="event.ne_"+key,StatePrefix="NE0115.Rival."+key,Actors=[],Conditions=[],Scene={Schedule={key=key}},Choices=[],
        function When(ctx){return ::NarrativeExpansion.ObservedRivals.when(ctx);},
        function beforeChoice(ctx,choice){::NarrativeExpansion.ObservedRivals.preflight(ctx,choice);},
        function onChoice(ctx,id){::NarrativeExpansion.ObservedRivals.choice(ctx,id);},
        function onResult(ctx,id){::NarrativeExpansion.ObservedRivals.render(ctx,id);}};
    foreach(id in choices)def.Choices.push({ID=id,Outcome=id,From="A",Next=false,Label=id,Text="The authored result.",Close="Leave.",Requires=[],Effects=[],Records=[]});
    local e={m={ID=def.ID,NEDefinition=def,NEActors={witness=::RF.Brother},NEChoiceApplied=null,NESceneNames={},NESceneStep="A"}};
    N.SceneSafety.capture(e);R.prepare(N.BB.context(e));return e;
};
::choose <- function(e,id){local choice=null;foreach(row in e.m.NEDefinition.Choices)if(row.ID==id)choice=row;
    local screen={Text=choice.Text,List=[],Characters=[]};N.Runner.enterChoice(e,choice,screen);
    local ctx=N.BB.context(e,screen);ctx.sceneScreen <- screen;R.render(ctx,id);return screen;};
local checks=0;
function expect(value,label){if(!value)throw "RIVALS0115: "+label;checks++;}
function refused(fn){try{fn();return false;}catch(error){return true;}}
function value(key,name){return ::World.Flags.get("NE0115.Rival."+key+"."+name);}

foreach(key in ["rival_spacing","rival_account","rival_bandage"]){
    fresh();local e=makeEvent(key),id=e.m.NEDefinition.Choices[0].ID,screen=choose(e,id);
    expect(value(key,"Decision")==id && ::World.Flags.get(R.LastDay)==40,"settled exact answer/date "+key);
    expect(::RF.Publications==1 && ::RF.Entries[0].Participants.len()==0,"one existing writer without foreign participant UID "+key);
    expect(::RF.Remove==(key=="rival_bandage" ? 1:0),"only gift consumes an exact native item "+key);
    choose(e,id);expect(::RF.Publications==1 && ::RF.Remove==(key=="rival_bandage" ? 1:0),"real runner duplicate is read-only "+key);
    local reads=::RF.Reads,result=N.Runner.resultScreen(e.m.NEDefinition.Choices[0]);result.start(e);result.start(e);
    expect(::RF.Reads==reads && result.Text.find("chronicle entry")==null,"repeat results never observe/publish "+key);
}
foreach(key in ["rival_spacing","rival_account","rival_bandage"]){
    fresh();local e=makeEvent(key);choose(e,e.m.NEDefinition.Choices[1].ID);
    expect(::RF.Remove==0 && ::RF.Publications==0 && ::World.Flags.get(R.LastDay)==40,"deliberate decline settles twelve-day date "+key);
}
fresh();local e=makeEvent("rival_spacing");::RF.Visible=false;
expect(refused(function(){choose(e,"Introduce");}) && ::RF.Publications==0 && !value("rival_spacing","Decision"),"lost visibility refuses before decision");
fresh();e=makeEvent("rival_account");::RF.Dead=false;
expect(refused(function(){choose(e,"Confirm");}) && ::RF.Publications==0,"lost public destruction proof refuses");
fresh();e=makeEvent("rival_bandage");::RF.Peaceful=false;
expect(refused(function(){choose(e,"Give");}) && ::RF.Remove==0,"hostility refuses before native cost");
fresh();e=makeEvent("rival_spacing");local facade=::CompanyProfile;delete ::CompanyProfile;
expect(!R.when(N.BB.context(e)),"absent optional provider is ineligible");::CompanyProfile <- facade;
foreach(day in [29,40,41,"bad",40.0]){
    fresh();e=makeEvent("rival_spacing");::World.Flags.set(R.LastDay,day);
    expect(!R.when(N.BB.context(e)),"shared date is strict and fail-closed "+day);
}
fresh();e=makeEvent("rival_spacing");::World.Flags.set(R.LastDay,28);
expect(R.when(N.BB.context(e)),"exact twelve whole-day boundary admits");

// Bind the real native clear-before-callback removal, not a copied implementation.
foreach(mode in ["after_clear","bag","overflow","other_owner","replacement","other_item","epoch","stash","flags"]){
    fresh();e=makeEvent("rival_bandage");local original=::RF.Stash.m.Items[0];
    ::RF.NativeHook=function(removed){
        if(mode=="after_clear")throw "native callback threw after clearing its slot";
        if(mode=="bag")::RF.Brother.Items.push(removed);
        if(mode=="overflow")::World.Assets.Overflow.push(removed);
        if(mode=="other_owner"){::RF.Brother.Items=[];::RF.Second.Items=[::RF.Other];}
        if(mode=="replacement")::RF.Stash.m.Items[0]=::item("accessory.bandage",removed.Handle);
        if(mode=="other_item")::RF.Brother.Items=[];
        if(mode=="epoch")N.SceneSafety.advanceEpoch();
        if(mode=="stash")::World.Assets.Stash={function getItems(){return [];}};
        if(mode=="flags")::World.Flags=::flags();
    };
    local failed=refused(function(){choose(e,"Give");});
    if(mode=="after_clear")expect(!failed && value("rival_bandage","GiftVerified")==true && ::RF.Publications==1,"authoritative native throw-after-clear is a real gift");
    else expect(failed && ::RF.Publications==0 && value("rival_bandage","GiftVerified")!=true,"partial/foreign ownership cannot certify gift "+mode);
    expect(::RF.Remove==1,"native removal attempted once "+mode);
    local replayFailed=refused(function(){choose(e,"Give");});
    expect(replayFailed==(mode!="after_clear") && ::RF.Remove==1,"native saved barrier blocks repeated cost "+mode);
    local screen={Text="[img]art[/img]success",Options=[{Text="Close"}]};R.failedScreen(e,screen);
    expect(screen.Text.find("success")==null,"interrupted result does not retain dressing success "+mode);
}
foreach(mode in ["refuse","before_throw","wrong_return"]){
    fresh();e=makeEvent("rival_bandage");local actual=::RF.Stash.remove;
    ::RF.Stash.remove=function(selected){::RF.Remove++;if(mode=="before_throw")throw "before native mutation";if(mode=="wrong_return"){this.m.Items[0]=null;return ::item();};return null;};
    expect(refused(function(){choose(e,"Give");}) && ::RF.Remove==1 && ::RF.Publications==0,"non-original/native refusal does not publish "+mode);
    expect(value("rival_bandage","NativeAttempt")== (mode=="wrong_return" ? "unknown":"refused"),"precise native readback disposition "+mode);
    expect(refused(function(){choose(e,"Give");}) && ::RF.Remove==1,"refused/unknown never removes a second item "+mode);
}
foreach(mode in ["false","throw","epoch","target"]){
    fresh();e=makeEvent("rival_bandage");
    ::RF.ForeignHook=function(){if(mode=="false")return false;if(mode=="throw")throw "after foreign admission";if(mode=="epoch")N.SceneSafety.advanceEpoch();if(mode=="target")::RF.Visible=false;return true;};
    local failed=refused(function(){choose(e,"Give");});
    expect(value("rival_bandage","GiftVerified")==true && value("rival_bandage","Decision")=="Give" && ::World.Flags.get(R.LastDay)==40,"gift/decision retained before foreign work "+mode);
    expect(::RF.Publications==1 && ::RF.Remove==1,"one foreign call and native cost "+mode);
    expect(refused(function(){choose(e,"Keep");}) && ::RF.Remove==1 && ::RF.Publications==1,"changed/replayed answer cannot repeat foreign work "+mode);
}
fresh();e=makeEvent("rival_bandage");::RF.NativeHook=function(item){::RF.Visible=false;};
local short=choose(e,"Give");
expect(value("rival_bandage","GiftVerified")==true && value("rival_bandage","Decision")=="Give" && ::World.Flags.get(R.LastDay)==40 && value("rival_bandage","Publication")=="unconfirmed" && ::RF.Publications==0,"lost target after verified native handover preserves settled gift without writer");
expect(short.Text=="Bandage delivered. Chronicle entry unconfirmed.","uncertain context uses exact short gift receipt instead of full dressing story");
local reads=::RF.Reads,repeat=N.Runner.resultScreen(e.m.NEDefinition.Choices[0]);repeat.start(e);repeat.start(e);
expect(repeat.Text==short.Text && ::RF.Reads==reads && ::RF.Remove==1,"short saved result rerenders without observations or cost");
foreach(mode in ["day","epoch"]){
    fresh();e=makeEvent("rival_bandage");
    if(mode=="day"){::World.Clock.Days=41;::RF.Day=41;}else ::RF.Epoch=9;
    expect(refused(function(){choose(e,"Give");}) && ::RF.Remove==0 && !value("rival_bandage","Decision") && !::World.Flags.get(R.LastDay),"original prepared opening refuses changed producer "+mode+" before cost/decision");
}
fresh();e=makeEvent("rival_bandage");::RF.Epoch=9;::World.Clock.Days=41;::RF.Day=41;N.SceneSafety.advanceEpoch();
e=makeEvent("rival_bandage");choose(e,"Give");
expect(e.m.NERivalObservation.Epoch==9 && e.m.NERivalObservation.Day==41 && value("rival_bandage","ObservationEpoch")==8
    && value("rival_bandage","ObservationDay")==40 && ::RF.Remove==1 && value("rival_bandage","Decision")=="Give","fresh same-build prepare reacquires current binding while saved provenance remains original");
e=makeEvent("rival_bandage");choose(e,"Give");expect(::RF.Remove==1 && ::RF.Publications==1 && value("rival_bandage","Decision")=="Give","fresh prepare never resets settled native cost or decision");
fresh();e=makeEvent("rival_bandage");local inventoryReads=0;
::RF.Other.getID=function(){inventoryReads++;if(inventoryReads==2)::RF.Epoch=9;return this.ID;};
expect(refused(function(){choose(e,"Give");}) && inventoryReads==2 && ::RF.Remove==0 && !value("rival_bandage","Decision"),"inventory getter changing producer epoch refuses immediately before native removal");
// The C++ roster wrapper may be fresh, but its exact read/write owner is stable.
fresh();local rows=::World.Roster;::World.getPlayerRoster=function(){return {__getTable=rows,__setTable=rows,function getAll(){return rows.getAll();},function getSize(){return rows.getSize();}};};
e=makeEvent("rival_bandage");choose(e,"Give");expect(::RF.Remove==1 && value("rival_bandage","GiftVerified"),"fresh native wrapper preserves actual roster ownership");
::inherit <- function(path,body){return body;};dofile(root+"/mod/scripts/events/ne_narrative_event.nut");
local nativeEvent=clone ::ne_narrative_event;nativeEvent.m=e.m;nativeEvent.onClear();
expect(nativeEvent.m.NERivalBandage==null && nativeEvent.m.NERivalObservation==null && nativeEvent.m.NESceneActors.len()==0 && nativeEvent.m.NESceneWorld==null,"actual native clear releases transient item plan and prepared observation");
print("PASS "+checks+" observed rivals0115 production/native-stash checks\n");
