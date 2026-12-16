// Exercise the production Done routing with bounded native/provider fixtures.
// The existing 090 harness remains the full mechanics/placement contract.
local root=vargv[0],passed=0,epoch=1,money=5000,tools=100,placed=[],history=[],placeOK=true,recordHook=null,readyHook=null;
function check(value,label){if(!value)throw label;passed++;}
function rejects(fn){try{fn();return false;}catch(error){return true;}}
function flags(){return {Rows={},function get(key){return key in this.Rows ? this.Rows[key]:false;},function set(key,value){this.Rows[key] <- value;}};}
local brother={function getID(){return 1;},function getNameOnly(){return "Gero";},function isGuest(){return false;},
    function getBackground(){return {function getID(){return "background.farmhand";}};}};
::World <- {Flags=flags(),function getTime(){return {Days=200};},
    State={function getLastLocation(){return null;}},
    function getPlayerRoster(){return {function getAll(){return [brother];}};},
    Assets={function getMoney(){return money;},function addMoney(amount){money+=amount;},
        function getArmorParts(){return tools;},function addArmorParts(amount){tools+=amount;},function getFood(){return 100;}}};
::NarrativeExpansion <- {HasDossier=false,
    SceneSafety={function unwrap(value){return value;},function active(value){return value!=null;},
        function capture(event){event.m.ProseEpoch <- epoch;},
        function checkCampaign(event){if(event.m.ProseEpoch!=epoch)throw "stale campaign";},
        function checkPreparedActor(event,role){if(event.m.NEActors[role]!=brother)throw "stale actor";},
        function checkMoney(before,amount){if(before.Money+amount<0)throw "insufficient money";}},
    OldCraftHistory={function ready(bro,key,title,text){if(readyHook!=null)readyHook();return true;},
        function record(bro,key,title,text,award){history.push(key);if(recordHook!=null)recordHook();}}};
foreach(name in ["core/old_craft_ledger","content/encounters/old_craft","integration/old_craft"])
    dofile(root+"/mod/narrative_expansion_stage1/"+name+".nut");
local N=::NarrativeExpansion,C=N.OldCraft,L=N.OldCraftLedger;
C.place=function(event,site){this.check(event);if(!placeOK)return false;placed.push(site);return true;};
function fresh(delivered=false){::World.Flags=flags();money=5000;tools=100;placed=[];history=[];placeOK=true;recordHook=null;readyHook=null;
    local event={m={Title="",OCMode="enter",OCLocation=null,OCGeneration=0,OCCurrent="",OCAllowed={},NEActors={}}};
    C.prepare(event);C.set("Recognized",true);C.set("DeliveredA",delivered);C.set("HabitatDone",true);C.set("HabitatDay",30);
    event.m.OCGeneration=1;return event;}
function act(event,id,current="Retort"){event.m.OCCurrent=current;event.m.OCAllowed[id] <- true;return C.choose(event,id,event.m.OCGeneration);}
function screen(event,id){local row={ID=id,Text="",Options=[],List=[],Characters=[]};C.start(event,row);return row;}
function generic(event,row){return row.Text=="[img]"+N.OldCraftText.Art[N.OldCraftText.Screens.Done.Art]+"[/img]"+C.render(N.OldCraftText.Screens.Done.Text,event);}

local cases=[
    {Action="LeadA",Delivered=false,Current="Retort",Title="Directions to the Roofless Workroom",Art="formula_a",Find="copies the route",Staters=0,Cost=0,Tools=0,History=0,Site="formula_a"},
    {Action="LeadB",Delivered=true,Current="Retort",Title="Directions to the Walled Cellar",Art="formula_b",Find="marks a cellar",Staters=0,Cost=0,Tools=0,History=0,Site="formula_b"},
    {Action="LeadA",Delivered=true,Current="Retort",Title="Directions to the Walled Cellar",Art="formula_b",Find="marks a cellar",Staters=0,Cost=0,Tools=0,History=0,Site="formula_b"},
    {Action="TakeA",Delivered=false,Current="FormulaA",Title="The Sealed Text",Art="formula_a",Find="two Staters",Staters=2,Cost=0,Tools=0,History=1,Site=null},
    {Action="PayB",Delivered=true,Current="FormulaB",Title="The Cellar Opened",Art="formula_b",Find="750 crowns",Staters=2,Cost=750,Tools=0,History=1,Site=null},
    {Action="ToolsB",Delivered=true,Current="FormulaB",Title="The Cellar Opened",Art="formula_b",Find="fifteen tools",Staters=2,Cost=0,Tools=15,History=1,Site=null},
    {Action="LeadBasin",Delivered=true,Current="BasinLead",Title="The Basin on the Map",Art="formula_a",Find="marginal directions",Staters=0,Cost=0,Tools=0,History=0,Site="stillwater"},
    {Action="Secret",Delivered=false,Current="Basin",Title="Kept Between the Men",Art="basin",Find="tavern stories",Staters=0,Cost=0,Tools=0,History=0,Site=null},
    {Action="TakeLetter",Delivered=false,Current="Fish",Title="The Note and the Stater",Art="fish",Find="underlined word",Staters=1,Cost=0,Tools=0,History=1,Site=null}
];
foreach(row in cases){local event=fresh(row.Delivered);
    check(act(event,row.Action,row.Current)=="Done",row.Action+" preserves Done route");
    check(money==5000-row.Cost && tools==100-row.Tools && L.balance(::World.Flags)==row.Staters,row.Action+" preserves price and finite grant");
    check(history.len()==row.History && (row.Site==null ? placed.len()==0:placed.len()==1 && placed[0]==row.Site),row.Action+" preserves history and destination");
    local saved=clone ::World.Flags.Rows,result=screen(event,"Done");
    check(event.m.Title==row.Title && result.Text.find(row.Find)!=null,row.Action+" has its own truthful receipt");
    check(result.Text.find("[img]"+N.OldCraftText.Art[row.Art]+"[/img]")==0,row.Action+" uses matching existing art");
    check(event.m.OCDoneReceipt==null && ::World.Flags.Rows.len()==saved.len(),row.Action+" receipt is consumed without new saved state");
    foreach(key,value in saved)check(::World.Flags.get(key)==value,row.Action+" does not rewrite "+key);
    check(generic(event,screen(event,"Done")),row.Action+" receipt cannot be reused on a later screen start");
}
local event=fresh();check(act(event,"TakeA","FormulaA")=="Done","set receipt for interrupted presentation");
screen(event,"Blocked");check(generic(event,screen(event,"Done")),"another screen consumes unused receipt");
event=fresh();act(event,"TakeA","FormulaA");event.m.OCGeneration++;
check(generic(event,screen(event,"Done")),"different generation cannot display old action receipt");
event=fresh();local generation=event.m.OCGeneration;act(event,"TakeA","FormulaA");
check(C.choose(event,"TakeA",generation)=="Blocked" && event.m.OCDoneReceipt==null,"stale button clears earlier presentation without replay");
check(generic(event,screen(event,"Done")),"stale callback cannot leave a receipt for another Done");
event=fresh();act(event,"TakeA","FormulaA");event.m.OCAllowed.Close <- true;
check(C.choose(event,"Close",event.m.OCGeneration)==0 && event.m.OCDoneReceipt==null,"another valid action clears pending receipt");
event=fresh();act(event,"TakeA","FormulaA");C.prepare(event);
check(event.m.OCDoneReceipt==null,"fresh preparation clears pending presentation");
event=fresh();placeOK=false;check(act(event,"LeadA")=="Blocked" && event.m.OCDoneReceipt==null,"failed placement has no success receipt");
event=fresh(true);check(act(event,"LeadBasin")=="BasinLead" && event.m.OCDoneReceipt==null,"opening directions keeps its original intermediate route");
event=fresh();recordHook=function(){epoch++;};
check(rejects(function(){act(event,"TakeA","FormulaA");}),"post-history epoch change refuses a success presentation");
check(event.m.OCDoneReceipt==null && L.balance(::World.Flags)==2,"interrupted paid/granted effect remains spent without invented receipt");
event=fresh();recordHook=function(){event.m.OCGeneration++;};
check(act(event,"TakeA","FormulaA")=="Done" && event.m.OCDoneReceipt==null,"reentrant generation cannot bind a stale receipt");
event=fresh();readyHook=function(){epoch++;};
check(rejects(function(){act(event,"TakeA","FormulaA");}) && L.balance(::World.Flags)==0,"original post-preflight epoch guard remains before effects");
print("PASS "+passed+" Old Craft action receipt checks\n");
