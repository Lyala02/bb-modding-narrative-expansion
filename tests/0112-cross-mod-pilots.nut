// Actual NE choice/effect/safety adapters with production DCP API and Exchange stock/controller.
// Explicit native-world edges are fixtures; this does not certify native scheduling or pixels.
local root=vargv[0],company=vargv[1],exchange=vargv[2],reference=vargv[3];
::ROOT <- exchange;::REFERENCE <- reference;
dofile(exchange+"/tests/stock_fixture_05.nut");
local O=::OldExchangeRuntime,F=::Fixture,S=O.Stock;
::Math.abs <- ::abs;
::OldExchange <- {APIVersion=1,Stock={APIVersion=1}};
foreach(method in ["registerProvider","registerOffer","publishOrder","getOrderStatus","getCapabilities"])
    ::OldExchange.Stock[method] <- S[method].bindenv(S);
::Tactical <- {State=null,isActive=function(){return false;}};
::logInfo <- function(text){};
::DynamicCompanyProfile <- {Version="0.10.0",Ready=false,Loading=false,Data=null,Epoch=1,Started=false,Providers={},Definitions={},Mod={},
    MH={hook=function(path,fn){}}};
// The real current campaign root owns living companies and company character.
// Load its production dependencies; do not replace fresh campaign fields or
// public APIs with a historical smaller-schema surrogate.
foreach(module in ["settings","core","companies","rivals","ventures","living_defs","captains","living","character",
    "benefits","api","runtime","passives","companies_runtime","encounters","rival_content","rivals_runtime",
    "ventures_runtime","living_runtime","captains_runtime"])
    dofile(company+"/mod/dynamic_company_profile/"+module+".nut");
local D=::DynamicCompanyProfile;
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",Version="0.14.0",TestMode=false,PromptTests=false,
    Extension={isReady=function(){return true;}},Registry={active=function(){return [];}}};
foreach(module in ["core/state_store","core/conditions","core/effects","core/event_runner","core/scene_ledger",
    "integration/battle_brothers","integration/scene_safety","integration/scenes","integration/scene_effects","integration/scene_records"])
    dofile(root+"/mod/narrative_expansion_stage1/"+module+".nut");
local N=::NarrativeExpansion;
N.BB.snapshot=function(phase){};
dofile(root+"/mod/narrative_expansion_stage1/integration/cross_mod_pilots.nut");
local P=N.CrossModPilots;
// Register the production lifecycle adapter. A direct observeClaim call alone
// cannot prove that returning from an in-world shop ever reaches the observer.
::PilotWorldHooks <- null;::PilotFrames <- 0;::PilotLoading <- false;::PilotCombat <- 0;
::MSU <- {Serialization={IsLoading=false,IsSaving=false}};
N.MH <- {function hook(path,callback){
    if(path!="scripts/states/world_state")return;
    local q={onShow=null,onUpdate=null,onInit=null,onSerialize=null,onDeserialize=null};callback(q);::PilotWorldHooks=q;
}};
dofile(root+"/mod/narrative_expansion_stage1/integration/hooks.nut");
::pilotWorldUpdate <- ::PilotWorldHooks.onUpdate(function(){::PilotFrames++;return 73;});
::PilotChecks <- 0;
function expect(value,label){if(!value)throw "CROSS-MOD PILOTS0112 FAIL: "+label;::PilotChecks++;}
function refused(fn){try{fn();return false;}catch(error){return true;}}
expect(P.ProviderAvailable && P.OfferAvailable,"actual public startup registries admit the NE provider and finite claim");
local startup=S.listDefinitions(N.ID);
expect(startup.len()==1 && startup[0].Channel=="order" && startup[0].Price==0,"one free finite order; no new rotating stock");
local definition=S.Definitions[P.Offer];
expect(definition.Items[0].Script=="scripts/items/accessory/bandage_item" && definition.Items[0].ID=="accessory.bandage" && definition.Items[0].Count==2,
    "reward is two real native bandages, without a private example class");
expect(S.registerProvider("pilot_test",{Name="Capacity fixture",Version="1"}).OK,"capacity fixture owner registers before first preparation");
for(local i=0;i<8;i++)expect(S.registerOffer("pilot_test:order_"+i,{Channel="order",Limit="company_once",Price=0,Free=true,MinDay=0,
    Items=[{Script="scripts/items/accessory/bandage_item",ID="accessory.bandage",Count=1}]}).OK,"bounded capacity fixture definition");

::pilotFresh <- function() {
    ::Fixture.reset(80);::Fixture.Day=30;
    ::World.getTime <- function(){return {Days=::Fixture.Day};};
    ::PilotLoading=false;::PilotCombat=0;::Tactical.State=null;
    ::MSU.Serialization.IsLoading=false;::MSU.Serialization.IsSaving=false;
    ::World.State <- {getCombatStartTime=function(){return ::PilotCombat;},isInLoadingScreen=function(){return ::PilotLoading;}};
    ::World.getPlayerRoster <- function(){return {getAll=function(){return [];}};};
    local A=::World.Assets;A.Money <- 1000;A.getMoney <- function(){return this.Money;};A.addMoney <- function(n){this.Money+=n;};
    A.getMedicine <- function(){return 10;};
    A.getArmorParts <- function(){return 10;};A.getAmmo <- function(){return 10;};A.getFood <- function(){return 10;};
    A.getBusinessReputation <- function(){return 0;};
    local D=::DynamicCompanyProfile;D.Epoch++;D.Data=D.Core.fresh(1,{Schema=1,Rivals=false,RankPay=false});D.Ready=true;D.Loading=false;
    D.Core.member(D.Data,"Jürgen",true,null,101);D.Core.member(D.Data,"Alwin",true,null,null);
    ::NarrativeExpansion.SceneSafety.advanceEpoch();
};
// These small declared scene definitions isolate publication boundaries. The JSON compiler,
// complete authored scene selection and browser catalogue have their own production gates.
::pilotEvent <- function(key) {
    local N=::NarrativeExpansion;
    local choices=key=="timber_account" ? ["Pay","Refuse"]:key=="name_on_roll" ? ["Keep","Discard"]:key=="defeated_banner" ? ["Record","Leave"]:["Return","Keep"];
    local def={ID="event.ne_pilot_"+key,StatePrefix="NE.Pilot."+key,Title="Pilot",Text="The surveyor asks for his book.",Conditions=[],Actors=[],
        Scene={Schedule={key=key}},Choices=[],
        When=function(ctx){return ::NarrativeExpansion.CrossModPilots.when(ctx);},
        beforeChoice=function(ctx,choice){::NarrativeExpansion.CrossModPilots.preflight(ctx,choice);},
        onChoice=function(ctx,id){::NarrativeExpansion.CrossModPilots.choice(ctx,id);},
        onPrompt=function(ctx,screen){::NarrativeExpansion.CrossModPilots.prompt(ctx,screen);},
        onResult=function(ctx,id){::NarrativeExpansion.CrossModPilots.render(ctx,id);}};
    foreach(id in choices)def.Choices.push({ID=id,Outcome=id,From="A",Next=false,Text="Accepted story result.",Label=id,Close="Back to the road.",Requires=[],Effects=key=="timber_account" && id=="Pay" ?
        [N.SceneEffects.make({type="Resource",resource="crowns",amount=-40})]:[],Records=[]});
    local event={m={NEDefinition=def,NEActors={},NEChoiceApplied=null,NESceneNames={},NESceneStep="A"}};
    N.SceneSafety.capture(event);::World.Flags.set(def.StatePrefix+".Count",1);
    N.CrossModPilots.prepare(N.BB.context(event));return event;
};
::pilotChoose <- function(event,id) {
    local choice=null;foreach(row in event.m.NEDefinition.Choices)if(row.ID==id)choice=row;
    local screen={Text="Accepted story result.",List=[],Characters=[]};
    local N=::NarrativeExpansion;N.Runner.enterChoice(event,choice,screen);
    local ctx=N.BB.context(event,screen);ctx.sceneScreen <- screen;N.CrossModPilots.render(ctx,id);return screen;
};
::pilotStatus <- function(key){return ::World.Flags.get(::NarrativeExpansion.CrossModPilots.prefix(key)+"Publication");};

pilotFresh();local event=pilotEvent("timber_account"),screen=pilotChoose(event,"Pay");
expect(::World.Assets.Money==960 && D.Data.History.len()==1 && pilotStatus("timber_account")=="recorded","real exact debit finishes before one DCP admission");
expect(D.Data.History[0].Owner==N.ID && D.Data.History[0].Participants[0].Name=="Jürgen" && D.Data.History[0].Participants[0].DossierUID==101,
    "company snapshots retain observed Unicode names and separate optional Dossier identities");
expect(screen.Text=="Accepted story result.","successful history is quiet; the story carries the result");
pilotChoose(event,"Pay");expect(::World.Assets.Money==960 && D.Data.History.len()==1,"duplicate displayed callback neither pays nor publishes twice");
expect(refused(function(){pilotChoose(event,"Refuse");}),"different callback cannot overwrite an accepted choice");
local resultScreen=N.Runner.resultScreen(event.m.NEDefinition.Choices[0]);resultScreen.start(event);
expect(resultScreen.Text.find("chronicle entry")==null && ::World.Assets.Money==960 && D.Data.History.len()==1,
    "actual duplicate result-screen start preserves its confirmed publication text without replay");
local displayed=resultScreen.Text;resultScreen.start(event);
expect(resultScreen.Text==displayed && D.Data.History.len()==1,"repeated native result display rebuilds one status paragraph");

pilotFresh();event=pilotEvent("timber_account");pilotChoose(event,"Refuse");
expect(::World.Assets.Money==1000 && D.Data.History.len()==0 && pilotStatus("timber_account")=="not_selected","refusing timber publishes no collective success");
pilotFresh();event=pilotEvent("timber_account");local add=::World.Assets.addMoney;
::World.Assets.addMoney=function(n){this.Money+=n+1;};
expect(refused(function(){pilotChoose(event,"Pay");}),"partial debit is an interrupted NE effect");::World.Assets.addMoney=add;
expect(D.Data.History.len()==0 && typeof ::World.Flags.get(P.prefix("timber_account")+"Decision")!="string","partial debit never publishes or marks a paid decision");
expect(refused(function(){pilotChoose(event,"Pay");}) && ::World.Assets.Money==961,"unknown partial native effect cannot replay payment");

pilotFresh();event=pilotEvent("name_on_roll");pilotChoose(event,"Keep");
expect(D.Data.History.len()==1 && ::World.Flags.get(P.prefix("name_on_roll")+"Decision")=="Keep","NE company-roll decision is committed before its DCP record");
pilotFresh();event=pilotEvent("name_on_roll");pilotChoose(event,"Discard");
expect(D.Data.History.len()==0,"discarding the account publishes nothing");
pilotFresh();local facade=::CompanyProfile;delete ::CompanyProfile;event=pilotEvent("name_on_roll");screen=pilotChoose(event,"Keep");
expect(pilotStatus("name_on_roll")=="absent" && screen.Text=="Accepted story result.","absent DCP preserves the complete ordinary NE result");::CompanyProfile <- facade;

pilotFresh();local provider=P.Provider,context=provider.getContext();
for(local i=0;i<128;i++)expect(provider.recordStory(context,{Instance="fixture_"+i,Title="Prior outcome",Text="A previously accepted distinct company outcome.",Participants=[]}),"fill actual provider outcome capacity");
event=pilotEvent("name_on_roll");screen=pilotChoose(event,"Keep");
expect(pilotStatus("name_on_roll")=="refused" && D.Data.History.len()==128 && screen.Text.find("No new Chronicle entry was added.")!=null,"capacity refusal neither lies nor invents a second outcome ID");
pilotChoose(event,"Keep");expect(D.Data.History.len()==128,"capacity refusal does not acquire an alternate retry ID");

pilotFresh();event=pilotEvent("name_on_roll");local summary=provider.getSummary;
provider.getSummary=function(){local s=::CompanyProfile.getSummary();::DynamicCompanyProfile.Epoch++;return s;};
pilotChoose(event,"Keep");provider.getSummary=summary;
expect(pilotStatus("name_on_roll")=="refused" && D.Data.History.len()==0,"actual DCP writer refuses epoch made stale after its snapshot");
pilotFresh();event=pilotEvent("name_on_roll");local record=provider.recordStory;
provider.recordStory=function(context,entry){local accepted=record(context,entry);throw "fixture threw after foreign admission";};
screen=pilotChoose(event,"Keep");provider.recordStory=record;
expect(pilotStatus("name_on_roll")=="unconfirmed" && D.Data.History.len()==1 && screen.Text.find("The Chronicle entry could not be confirmed.")!=null,"unknown post-admission error is retained honestly without replay");
pilotChoose(event,"Keep");expect(D.Data.History.len()==1,"unknown foreign result blocks replay");
pilotFresh();event=pilotEvent("name_on_roll");provider.recordStory=function(context,entry){throw "fixture threw before foreign admission";};
pilotChoose(event,"Keep");provider.recordStory=record;
expect(pilotStatus("name_on_roll")=="unconfirmed" && D.Data.History.len()==0,"unknown pre-admission error is not guessed to be successful");
pilotChoose(event,"Keep");expect(D.Data.History.len()==0,"unknown failed attempt is not retried from result display");

pilotFresh();local ctx={nativeEvent={m={NEDefinition={Scene={Schedule={key="defeated_banner"}}}}}};
expect(!P.when(ctx),"banner scene has no invented victory when no public report exists");
local capabilities=::CompanyProfile.hasCapability;
::CompanyProfile.hasCapability=function(id){return id=="company_history_v1";};
expect(!P.when(ctx),"history-only older public facade cannot be mistaken for regional-company capability");
::CompanyProfile.hasCapability=capabilities;
local K=D.Companies,state=D.Data.Companies;
K.register(state,"native","native",42,"The Ash Sashes","",30,200);
local uid=state.NextUID;K.close(state,uid,30,true,false);K.publish(state,30,0);
expect(!P.when(ctx),"destroyed company without PlayerCredit cannot qualify");
state.Records[uid.tostring()].PlayerCredit=true;state.Defeated=1;K.publish(state,31,0,true,[uid]);::Fixture.Day=31;
event=pilotEvent("defeated_banner");
expect(event.m.NESceneNames.rival_company=="The Ash Sashes" && ::World.Flags.get(P.prefix("defeated_banner")+"CompanyUID")==uid,"prepared scene freezes exact published rival identity");
pilotChoose(event,"Record");
expect(pilotStatus("defeated_banner")=="recorded" && ("defeated_banner_"+uid) in D.Data.ProviderKeys[N.ID],"stable company UID distinguishes the victory publication");
expect(D.Data.History.top().Text.find("The Ash Sashes")!=null,"collective consequence names only the actual published defeated company");
pilotFresh();state=D.Data.Companies;
local first=K.register(state,"native","native",42,"The Same Name","",30,200),second=K.register(state,"native","native",43,"The Same Name","",30,200);
K.close(state,first,30,true,true);K.close(state,second,30,true,true);K.publish(state,30,0);
::World.Flags.set(P.prefix("defeated_banner")+"CompanyUID",first);event=pilotEvent("defeated_banner");
local publicRows=state.Current.Rows;for(local i=publicRows.len()-1;i>=0;i--)if(publicRows[i].UID==first)publicRows.remove(i);
expect(refused(function(){pilotChoose(event,"Record");}) && D.Data.History.len()==0,
    "another destroyed credited company with the same name cannot replace the captured target UID");

pilotFresh();event=pilotEvent("survey_book");local rawBefore=O.Store.capture().Raw,slots=F.slots();
local offerScreen={ID="A",Text="",List=[],Characters=[],Options=[]};
N.Scenes.prompt(event,offerScreen);
expect(offerScreen.Text.find("two bandages")!=null && offerScreen.Text.find("if confirmed")!=null,
    "ordinary prompt discloses the conditional collection reward before the return choice");
local offerText=offerScreen.Text;N.Scenes.prompt(event,offerScreen);
expect(offerScreen.Text==offerText && O.Store.capture().Raw==rawBefore,"repeat prompt adds one disclosure and reserves nothing");
// Before contact is an actual production account state, not an availability stub.
O.Ready=false;::World.Flags.remove(O.Store.Key);
// An explicit synthetic new-account token is separate from the fixture seed.
O.Store.initialize("uncontacted pilot campaign","c3-"+O.Epoch);
screen=pilotChoose(event,"Return");
expect(pilotStatus("survey_book")=="reserved" && S.getOrderStatus(P.Offer).Status=="waiting_for_contact","accepted NE return reserves actual free claim before contact");
expect(F.slots()==slots && O.Store.capture().State.Balance==0,"publication delivers no item and changes no currency");
expect(screen.Text.find("Two bandages reserved")!=null && screen.Text.find("later Exchange meeting")!=null,"accepted result explains collection without promising immediate delivery");
local savedFlags=D.Core.copy(::World.Flags.m),savedDCP=D.Core.copy(D.Data),savedAccount=O.Store.capture().Raw;
pilotChoose(event,"Return");expect(S.orders(O.Store.capture().State).len()==1,"duplicate NE callback leaves one reservation");
local c=O.Store.capture();O.Core.intro(c.State,10,true);O.Core.open(c.State,30,7,"Feld",100,8,"Hohen");O.Store.save(c,c.State);
F.Near=false;local request=F.request();request.Channel <- "order";request.Index=P.Offer;
expect(!O.Service.purchase(request).OK,"remote account cannot collect the story reward");
F.Near=true;F.Stash=F.stash(1);request=F.request();request.Channel <- "order";request.Index=P.Offer;
expect(!O.Service.purchase(request).OK && S.getOrderStatus(P.Offer).Status=="available","two-item bundle remains reserved when stash has only one slot");
F.Stash=F.stash(80);request=F.request();request.Channel <- "order";request.Index=P.Offer;
local balance=O.Store.capture().State.Balance,receipts=O.Store.capture().State.ReceiptCount;
local insert=F.insert,deliveryFrames=0;
F.insert=function(delivery,item){
    local result=insert.call(this,delivery,item);deliveryFrames++;
    expect(O.Busy>0 && S.getOrderStatus(P.Offer).Status=="interrupted" && pilotWorldUpdate()==73 && pilotStatus("survey_book")=="reserved",
        "even a reentrant frame during actual busy native delivery cannot observe an unfinished claim as collected");return result;
};
expect(O.Service.purchase(request).OK && S.getOrderStatus(P.Offer).Status=="purchased" && F.slots()==78,"actual Exchange service delivers two exact native bandages");
F.insert=insert;expect(deliveryFrames==2,"both real item insert callbacks exercised the busy payment boundary");
foreach(item in F.Stash.m.Items)if(item!=null)expect(item.getID()=="accessory.bandage","delivered item has expected native identity");
expect(O.Store.capture().State.Balance==balance && O.Store.capture().State.ReceiptCount==receipts,"free story claim neither charges Tallies nor creates a zero-amount financial receipt");
expect(pilotStatus("survey_book")=="reserved","Exchange purchase does not directly mutate NE's story receipt");
local waitingFlags=O.Codec.pack(::World.Flags.m),waitingRaw=O.Store.capture().Raw,statusReads=0,statusRead=::OldExchange.Stock.getOrderStatus;
::OldExchange.Stock.getOrderStatus=function(id){statusReads++;return statusRead(id);};
foreach(boundary in ["native_loading","msu_loading","msu_saving","combat_start","tactical"]){
    ::PilotLoading=boundary=="native_loading";::MSU.Serialization.IsLoading=boundary=="msu_loading";
    ::MSU.Serialization.IsSaving=boundary=="msu_saving";::PilotCombat=boundary=="combat_start" ? 1:0;
    ::Tactical.State=boundary=="tactical" ? {}:null;
    expect(pilotWorldUpdate()==73 && statusReads==0 && O.Codec.pack(::World.Flags.m)==waitingFlags && O.Store.capture().Raw==waitingRaw,
        "registered world frame defers before public reads during "+boundary);
}
::PilotLoading=false;::PilotCombat=0;::Tactical.State=null;::MSU.Serialization.IsLoading=false;::MSU.Serialization.IsSaving=false;
local optionalExchange=::OldExchange;delete ::OldExchange;
expect(pilotWorldUpdate()==73 && O.Codec.pack(::World.Flags.m)==waitingFlags,"optional absent provider leaves a paid but unobserved receipt pending");
::OldExchange <- optionalExchange;
foreach(boundary in ["busy_reply","throw","replacement","world_replacement","loading_during_read"]){
    local oldStock=::OldExchange.Stock,oldWorld=::World.State;
    ::OldExchange.Stock.getOrderStatus=function(id){
        if(boundary=="busy_reply")return {OK=false,Code="busy"};
        if(boundary=="throw")throw "fixture public reader unavailable";
        if(boundary=="replacement")::OldExchange.Stock={APIVersion=1,getOrderStatus=statusRead};
        if(boundary=="world_replacement")::World.State=clone oldWorld;
        if(boundary=="loading_during_read")::PilotLoading=true;
        return {OK=true,Status="purchased"};
    };
    expect(pilotWorldUpdate()==73 && O.Codec.pack(::World.Flags.m)==waitingFlags && O.Store.capture().Raw==waitingRaw && F.slots()==78,
        "registered world observer preserves exact owner/account/items during "+boundary);
    ::OldExchange.Stock=oldStock;::World.State=oldWorld;::PilotLoading=false;
}
::OldExchange.Stock.getOrderStatus=statusRead;
// The native original may finish hiding the loading screen on this same frame.
::PilotLoading=true;local settleFrame=::PilotWorldHooks.onUpdate(function(){::PilotLoading=false;return 73;});
expect(settleFrame()==73 && pilotStatus("survey_book")=="collected","first native-settled frame observes the saved purchase after the original update");
expect(pilotWorldUpdate()==73 && pilotStatus("survey_book")=="collected" && ::World.Flags.get(P.prefix("survey_book")+"Collected")==true,
    "registered ordinary world update observes the persisted purchase without world onShow or a manual observer call");
local observedFlags=O.Codec.pack(::World.Flags.m),observedRaw=O.Store.capture().Raw;
expect(pilotWorldUpdate()==73 && !P.observeClaim() && O.Codec.pack(::World.Flags.m)==observedFlags && O.Store.capture().Raw==observedRaw && F.slots()==78,
    "later normal frames leave completed story/account/items byte-exact");
expect(!O.Service.purchase(request).OK && !P.observeClaim(),"late collection and observation callbacks award nothing twice");
// Restore the complete precontact checkpoint, including NE's own accepted receipt.
O.Epoch++;N.SceneSafety.advanceEpoch();::World.Flags.m=D.Core.copy(savedFlags);D.Data=D.Core.copy(savedDCP);D.Epoch++;F.Stash=F.stash(80);O.Store.load();
expect(pilotWorldUpdate()==73 && O.Store.capture().Raw==savedAccount && pilotStatus("survey_book")=="reserved" && !P.observeClaim() && F.slots()==80,"same-build rollback restores NE reservation and Exchange account without phantom collected progress");

pilotFresh();event=pilotEvent("survey_book");local exchangeFacade=::OldExchange;delete ::OldExchange;
offerScreen={ID="A",Text="",List=[],Characters=[],Options=[]};N.Scenes.prompt(event,offerScreen);
expect(offerScreen.Text==event.m.NEDefinition.Text,"absent Exchange adds no reward promise to the original prompt");
screen=pilotChoose(event,"Return");
expect(pilotStatus("survey_book")=="absent" && screen.Text=="Accepted story result.","absent Exchange has a satisfying completed book-return route");::OldExchange <- exchangeFacade;
pilotFresh();event=pilotEvent("survey_book");pilotChoose(event,"Keep");
expect(S.orders(O.Store.capture().State).len()==0 && pilotStatus("survey_book")=="not_selected","unaccepted return cannot reserve a reward");
pilotFresh();for(local i=0;i<8;i++)expect(S.publishOrder("pilot_test:order_"+i,"fixture",{}).OK,"fill real pending order capacity");
event=pilotEvent("survey_book");screen=pilotChoose(event,"Return");
expect(pilotStatus("survey_book")=="refused" && S.orders(O.Store.capture().State).len()==8 && screen.Text.find("none received")!=null,"full Exchange capacity preserves completed NE route with no invented parcel");

pilotFresh();event=pilotEvent("survey_book");local publish=::OldExchange.Stock.publishOrder,calls=0;
::OldExchange.Stock.publishOrder=function(id,source,data){calls++;throw "fixture threw before order write";};
screen=pilotChoose(event,"Return");::OldExchange.Stock.publishOrder=publish;
expect(pilotStatus("survey_book")=="unconfirmed" && S.orders(O.Store.capture().State).len()==0 && screen.Text.find("none received")!=null,
    "unknown pre-write claim error completes return without inventing a parcel");
pilotChoose(event,"Return");expect(calls==1 && !P.observeClaim(),"unknown no-order claim does not replay publication");
pilotFresh();event=pilotEvent("survey_book");calls=0;
::OldExchange.Stock.publishOrder=function(id,source,data){calls++;local result=publish(id,source,data);throw "fixture threw after order write";};
screen=pilotChoose(event,"Return");::OldExchange.Stock.publishOrder=publish;
expect(pilotStatus("survey_book")=="unconfirmed" && S.orders(O.Store.capture().State).len()==1 && screen.Text.find("waiting with") == null,
    "unknown post-write claim error does not promise the unconfirmed parcel");
pilotChoose(event,"Return");expect(calls==1,"unknown actually reserved claim never republishes");
c=O.Store.capture();F.Day=31;expect(O.Core.open(c.State,31,7,"Feld",100,8,"Hohen"),"later actual contact meets the saved revisit date");O.Store.save(c,c.State);
request=F.request();request.Channel <- "order";request.Index=P.Offer;
local purchased=O.Service.purchase(request);
expect(purchased.OK && P.observeClaim() && !P.observeClaim() && pilotStatus("survey_book")=="collected",
    "a genuine later purchased status settles an ambiguous post-write NE receipt once without republishing");

pilotFresh();event=pilotEvent("survey_book");pilotChoose(event,"Return");local orderStatus=::OldExchange.Stock.getOrderStatus;
::OldExchange.Stock.getOrderStatus=function(id){
    ::NarrativeExpansion.SceneSafety.advanceEpoch();::World.Flags.m={};::World.Flags.set("loaded_marker",true);return {OK=true,Status="purchased"};
};
expect(pilotWorldUpdate()==73 && ::World.Flags.m.len()==1 && ::World.Flags.get("loaded_marker")==true,
    "read-only foreign collection observer cannot mark a synchronously loaded campaign");
::OldExchange.Stock.getOrderStatus=orderStatus;

pilotFresh();event=pilotEvent("survey_book");
::OldExchange.Stock.publishOrder=function(id,source,data){
    local result=publish(id,source,data);
    ::NarrativeExpansion.SceneSafety.advanceEpoch();::World.Flags.m={};::World.Flags.set("loaded_marker",true);
    ::OldExchangeRuntime.Epoch++;::OldExchangeRuntime.Ready=false;return result;
};
expect(refused(function(){pilotChoose(event,"Return");}),"same-holder load invalidates claim publication continuation");
::OldExchange.Stock.publishOrder=publish;
expect(::World.Flags.m.len()==1 && ::World.Flags.get("loaded_marker")==true,"old claim closures never mark a loaded company as reserved");

// A synchronous same-holder load during a foreign callback must not write the loaded campaign.
pilotFresh();event=pilotEvent("name_on_roll");provider.recordStory=function(context,entry){
    ::NarrativeExpansion.SceneSafety.advanceEpoch();::World.Flags.m={};::World.Flags.set("loaded_marker",true);
    local D=::DynamicCompanyProfile;D.Epoch++;D.Data=D.Core.fresh(1,{Schema=1,Rivals=false,RankPay=false});return false;
};
expect(refused(function(){pilotChoose(event,"Keep");}),"same-holder load invalidates foreign publication continuation");provider.recordStory=record;
expect(::World.Flags.m.len()==1 && ::World.Flags.get("loaded_marker")==true && D.Data.History.len()==0,"old closures never publish a receipt into loaded campaign flags");
print("PASS "+::PilotChecks+" cross-mod pilot production-adapter checks; native-world fixture scope only\n");
