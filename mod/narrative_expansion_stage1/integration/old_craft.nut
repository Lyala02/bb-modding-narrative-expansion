// One chapter: native services and unusual effects stay out of the JSON compiler.
::NarrativeExpansion.OldCraft <- {
    Sites={toll="Toll",retort="Retort",formula_a="FormulaA",formula_b="FormulaB",stillwater="Basin"},
    SiteScripts={toll="scripts/entity/world/locations/ne_oldcraft_toll_location",retort="scripts/entity/world/locations/ne_oldcraft_retort_location",formula_a="scripts/entity/world/locations/ne_oldcraft_formula_a_location",formula_b="scripts/entity/world/locations/ne_oldcraft_formula_b_location",stillwater="scripts/entity/world/locations/ne_oldcraft_stillwater_location"},
    function ledger(){return ::NarrativeExpansion.OldCraftLedger;},
    function flags(){return ::World.Flags;},function day(){return ::World.getTime().Days.tointeger();},
    function has(key){return this.ledger().has(this.flags(),key);},
    function number(key,max=2147483647){return this.ledger().number(this.flags(),key,max);},
    function set(key,value){this.ledger().set(this.flags(),key,value);},
    function settled(){return "World" in getroottable() && "State" in ::World && ::World.State!=null
        && ::World.State.getCombatStartTime()==0 && (!("State" in ::Tactical) || ::Tactical.State==null);},
    function brothers(){local out=[];foreach(raw in ::World.getPlayerRoster().getAll()){
        local bro=::NarrativeExpansion.SceneSafety.unwrap(raw);if(::NarrativeExpansion.SceneSafety.active(bro) && !bro.isGuest())out.push(bro);}
        out.sort(@(a,b) a.getID()<b.getID() ? -1:a.getID()>b.getID() ? 1:0);return out;},
    function apprentice(){foreach(b in this.brothers())if(b.getBackground().getID()=="background.ne_restored_apprentice")return b;return null;},
    function road(){if(!this.settled() || ::World.Contracts.getActiveContract()!=null || ::World.State.getEscortedEntity()!=null || this.brothers().len()<6)return null;
        if(this.day()>=25 && !this.has("Source.toll") && !this.has("TollOffered"))return "Toll";
        if(this.day()>=35 && !this.has("Recognized") && this.day()-this.number("LastAlchemist")>=30)return "Alchemist";
        if(this.has("HabitatDone") && this.day()>=this.number("HabitatDay")+30 && !this.has("Source.letter"))return "Fish";
        local b=this.apprentice();if(b!=null && b.getDaysWithCompany()>=7 && !this.has("Personal"))return "Personal";
        return null;},
    function check(event){local S=::NarrativeExpansion.SceneSafety;S.checkCampaign(event);
        foreach(key,bro in event.m.NEActors)if(bro!=null)S.checkPreparedActor(event,key);
        if(event.m.OCLocation!=null && ::World.State.getLastLocation()!=event.m.OCLocation)throw "Old Craft location changed";},
    function prepare(event){local N=::NarrativeExpansion,brothers=this.brothers();event.m.NEActors={};event.m.OCLocation=null;
        if(brothers.len()>0)event.m.NEActors.brother <- brothers[0];
        local apprentice=this.apprentice();if(apprentice!=null)event.m.NEActors.apprentice <- apprentice;
        if(event.m.OCMode=="enter")event.m.OCLocation=::World.State.getLastLocation();
        N.SceneSafety.capture(event);event.m.OCGeneration=0;event.m.OCCurrent="";event.m.OCAllowed={};event.m.OCDoneReceipt <- null;},
    function starting(event){if(event.m.OCMode=="road")return this.road()==null ? "Blocked":this.road();
        local location=event.m.OCLocation;if(location==null)return "Blocked";
        foreach(site,screen in this.Sites)if(location.getTypeID()=="location.ne_oldcraft_"+site)return screen;
        return "Blocked";},
    function displayValues(event){local vars={staters=""+this.ledger().balance(this.flags()),brother="a brother",subject="no eligible brother",mutations="none",hollowed=""};
        if("brother" in event.m.NEActors)vars.brother=event.m.NEActors.brother.getNameOnly();
        if("subject" in event.m.NEActors){local bro=event.m.NEActors.subject;vars.subject=bro.getNameOnly();local names=[];
            if(bro.getSkills().hasSkill("trait.ne_hollowed"))vars.hollowed="Hollowed will be removed.\n";
            foreach(row in ::NarrativeExpansion.OldCraftTreatments.mutations(bro))names.push(bro.getSkills().getSkillByID(row.ID).getName());
            if(names.len()>0){vars.mutations="";foreach(i,name in names)vars.mutations+=(i>0 ? ", ":"")+name;}}
        return vars;
    },
    function render(text,event){local vars=this.displayValues(event);
        // Scan authored text once. A player's name is literal text, even if it
        // contains another token; never recursively substitute inserted names.
        local result="",cursor=0;
        while(cursor<text.len()){
            local start=text.find("%",cursor);if(start==null){result+=text.slice(cursor);break;}
            local end=text.find("%",start+1);if(end==null){result+=text.slice(cursor);break;}
            result+=text.slice(cursor,start);local key=text.slice(start+1,end);
            result+=key in vars ? vars[key]:text.slice(start,end+1);cursor=end+1;
        }
        return result;},
    function captureSubject(event,next=false){local list=this.brothers(),current="subject" in event.m.NEActors ? event.m.NEActors.subject:null,index=list.find(current);
        if(list.len()==0)return;index=index==null ? 0:next ? (index+1)%list.len():index;
        event.m.NEActors.subject <- list[index];::NarrativeExpansion.SceneSafety.capture(event);},
    function start(event,screen){this.check(event);local N=::NarrativeExpansion;
        if(screen.ID=="Alchemist")this.set("LastAlchemist",this.day());
        if(screen.ID=="Apex"){this.captureSubject(event);event.m.OCSubjectPlan <- "subject" in event.m.NEActors ? N.OldCraftTreatments.plan(event.m.NEActors.subject,"apex"):null;}
        if(screen.ID=="Retort" && !this.has("RetortSeen") && this.ordinaryReady(event,"retort","The White Retort","Visited the White Retort, where a scholar and his apprentice kept fragments of the Old Craft alive.")){
            this.remember(event,"retort","The White Retort","Visited the White Retort, where a scholar and his apprentice kept fragments of the Old Craft alive.");this.set("RetortSeen",true);
        }
        if(screen.ID=="Basin" && !this.has("BasinSeen") && this.ordinaryReady(event,"basin_discovery","Something Beneath the Silt","Found living Great Pearlshells in a hidden freshwater basin. What had looked like empty shell was still alive.")){
            this.remember(event,"basin_discovery","Something Beneath the Silt","Found living Great Pearlshells in a hidden freshwater basin. What had looked like empty shell was still alive.");this.set("BasinSeen",true);
        }
        // A successful action may explain its own Done result. The receipt is
        // presentation only, belongs to one button generation and is consumed
        // before any other screen can accidentally reuse it.
        local receipt="OCDoneReceipt" in event.m ? event.m.OCDoneReceipt:null;event.m.OCDoneReceipt <- null;
        if(screen.ID!="Done" || receipt==null || receipt.Generation!=event.m.OCGeneration)receipt=null;
        event.m.OCGeneration++;event.m.OCCurrent=screen.ID;event.m.OCAllowed={};
        local row=N.OldCraftText.Screens[screen.ID];event.m.Title=row.Title;screen.List=[];screen.Characters=[];screen.Options=[];
        if(receipt!=null)event.m.Title=receipt.Title;
        screen.Text="[img]"+N.OldCraftText.Art[receipt==null ? row.Art:receipt.Art]+"[/img]"+(receipt==null ? row.Text:receipt.Text);
        if(N.HasDossier && !N.Extension.isReady())screen.Text+="\n\nThe scholar waits until the company can travel.";
        if(screen.ID=="Store")screen.Text+="\n\nAntidote: "+this.stockItem("BuyAntidote").getValue()+" crowns. Bandages: "+this.stockItem("BuyBandage").getValue()+" crowns.";
        foreach(option in row.Options)if(this.allowed(event,option.ID)){
            event.m.OCAllowed[option.ID] <- true;
            screen.Options.push({ID=option.ID,Text=option.Label,Generation=event.m.OCGeneration,
                function getResult(event){return ::NarrativeExpansion.OldCraft.choose(event,this.ID,this.Generation);}});
        }
        if(screen.Options.len()==0)throw "Old Craft screen lost its exit";
    },
    function ordinaryReady(event,key,title,text,actor="brother"){return actor in event.m.NEActors && ::NarrativeExpansion.OldCraftHistory.ready(event.m.NEActors[actor],key,title,text);},
    function remember(event,key,title,text,award=null,actor="brother"){this.check(event);::NarrativeExpansion.OldCraftHistory.record(event.m.NEActors[actor],key,title,text,award);},
    function done(event,generation,title,text,art){this.check(event);
        if(event.m.OCGeneration==generation+1)event.m.OCDoneReceipt <- {Generation=event.m.OCGeneration,Title=title,Text=text,Art=art};
        return "Done";},
    function money(){return ::World.Assets.getMoney();},
    function canPay(crowns,tools=0,food=0){
        if(this.money()<crowns || ::World.Assets.getArmorParts()<tools || ::World.Assets.getFood()<food)return false;
        if(crowns!=0)try{::NarrativeExpansion.SceneSafety.checkMoney({Money=this.money()},-crowns);}catch(e){return false;}
        return true;
    },
    function pay(event,crowns,tools=0,food=0){this.check(event);if(!this.canPay(crowns,tools,food))throw "Old Craft supplies changed";
        local money=this.money();::World.Assets.addMoney(-crowns);this.check(event);
        if(this.money()!=money-crowns)throw "Old Craft payment did not complete exactly";
        if(tools>0){::World.Assets.addArmorParts(-tools);this.check(event);}
        if(food>0){local left=food;foreach(item in clone ::World.Assets.getFoodItems()){this.check(event);local used=::Math.minf(left,item.getAmount());item.setAmount(item.getAmount()-used);left-=used;
                if(item.getAmount()<=0)::World.Assets.getStash().remove(item);if(left<=0)break;}
            ::World.Assets.updateFood();if(left>0)throw "Foundation provisions changed during payment";}
    },
    function place(event,site){this.check(event);if(!(site in this.Sites))throw "Unknown Old Craft site";
        foreach(l in ::World.EntityManager.getLocations())if(l.getTypeID()=="location.ne_oldcraft_"+site){l.setDiscovered(true);l.setVisited(false);return true;}
        local placer=::new("scripts/factions/actions/build_unique_locations_action"),blocked=[];
        // The native search reads its owning faction even for neutral locations.
        local owner=::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits);
        if(owner==null)return false;placer.setFaction(owner);
        for(local i=0;i<::Const.World.TerrainType.COUNT;i++)if([::Const.World.TerrainType.Hills,::Const.World.TerrainType.Forest,::Const.World.TerrainType.Plains].find(i)==null)blocked.push(i);
        local tile=placer.getTileToSpawnLocation(1000,blocked,6,1000,1000,4,4);
        if(tile==null)tile=placer.getTileToSpawnLocation(1000,blocked,1,1000,1000,1,1);
        this.check(event);if(tile==null)return false;
        local location=::World.spawnLocation(this.SiteScripts[site],tile.Coords);location.onSpawned();
        this.check(event);location.setDiscovered(true);location.setVisibleInFogOfWar(true);return true;
    },
    function stockItem(action){return ::new(action=="BuyAntidote" ? "scripts/items/accessory/antidote_item":"scripts/items/accessory/bandage_item");},
    function stockCount(){return this.day()-this.number("StockDay")>=20 ? 0:this.number("StockCount",2);},
    function canRecruit(){if(!this.has("Recognized") || this.has("RecruitStarted") || this.has("RecruitDeclined") || this.ledger().trust(this.flags())<2 || this.day()<this.number("RecognitionDay")+20)return false;
        if(!this.canPay(600) || ::World.getTemporaryRoster().getAll().len()>0 || ::World.getPlayerRoster().getSize()>=::World.Assets.getBrothersMax())return false;
        local candidates=["apprentice_background"];::World.Assets.getOrigin().onUpdateDraftList(candidates);return candidates.find("apprentice_background")!=null;},
    function recipe(action){if(action=="Experiment")return "experiment";if(action=="Wholeness")return "wholeness";if(action=="Spring")return "spring";if(action=="Renewal")return "renewal";return null;},
    function canCommission(kind){if(!this.has("Recognized") || this.has("CommissionPending") || this.number("CommissionCount",4)>=4)return false;
        if(kind=="experiment" && this.has("Experiment"))return false;
        if(kind=="wholeness" && !this.has("DeliveredA"))return false;if(["spring","renewal"].find(kind)!=null && !this.has("DeliveredB"))return false;
        local cost=this.ledger().Recipes[kind];return this.ledger().balance(this.flags())>=cost.Staters && this.canPay(cost.Crowns);},
    Actions={
        Close={function guard(craft,event,atRetort){return true;}},
        BackDebate={function guard(craft,event,atRetort){return true;}},
        StopDebate={function guard(craft,event,atRetort){return true;}},
        Back={function guard(craft,event,atRetort){return atRetort;}},
        Retort={function guard(craft,event,atRetort){return atRetort;}},
        Work={function guard(craft,event,atRetort){return atRetort;}},
        Speak={function guard(craft,event,atRetort){return atRetort;}},
        Store={function guard(craft,event,atRetort){return atRetort || event.m.OCCurrent=="Alchemist" || event.m.OCCurrent=="Store";}},
        TakeToll={key="toll",title="An Unspent Toll",text="Found a pale stater among the broken weights of an abandoned tollhouse.",
            function guard(craft,event,atRetort){local row=craft.Actions.TakeToll;return !craft.has("Source.toll") && craft.ordinaryReady(event,row.key,row.title,row.text);}},
        Recognize={key="recognition",title="The White Retort",text="A traveling scholar recognized the ancient pearl and gave him directions to the White Retort.",
            function guard(craft,event,atRetort){local row=craft.Actions.Recognize;return !craft.has("Recognized") && craft.ledger().balance(craft.flags())>0 && craft.ordinaryReady(event,row.key,row.title,row.text);}},
        LeadA={titleA="Directions to the Roofless Workroom",textA="The scholar copies the route to an old workroom onto your map. He marks the fallen furnace, then asks you to bring back any sealed writing you find beside it. %brother% lets the ink dry before folding the map.",titleB="Directions to the Walled Cellar",textB="The scholar marks a cellar beside an old shepherd's pen. The first text lacks a measure which may still be there. He tells %brother% to look for a lead-lined box and bring the contents back to the Retort.",
            function guard(craft,event,atRetort){return craft.has("Recognized") && !craft.has("DeliveredB") && craft.day()>=(craft.has("DeliveredA") ? 85:60);},function receipt(craft,event,generation,site){local row=craft.Actions.LeadA;return craft.done(event,generation,site=="formula_a" ? row.titleA:row.titleB,site=="formula_a" ? row.textA:row.textB,site);}},
        LeadB={titleA="Directions to the Roofless Workroom",textA="The scholar copies the route to an old workroom onto your map. He marks the fallen furnace, then asks you to bring back any sealed writing you find beside it. %brother% lets the ink dry before folding the map.",titleB="Directions to the Walled Cellar",textB="The scholar marks a cellar beside an old shepherd's pen. The first text lacks a measure which may still be there. He tells %brother% to look for a lead-lined box and bring the contents back to the Retort.",
            function guard(craft,event,atRetort){return craft.has("Recognized") && !craft.has("DeliveredB") && craft.day()>=(craft.has("DeliveredA") ? 85:60);},function receipt(craft,event,generation,site){local row=craft.Actions.LeadB;return craft.done(event,generation,site=="formula_a" ? row.titleA:row.titleB,site=="formula_a" ? row.textA:row.textB,site);}},
        TakeA={key="formula_a",title="A Recipe Without Its Measure",text="Recovered a sealed Foundation formula and two Staters from an ancient workroom.",doneTitle="The Sealed Text",doneText="%brother% wraps the waxed leaves and the two Staters separately. The stone box stays beside the furnace. You have the writing; the scholar at the White Retort will have to make sense of it.",doneArt="formula_a",
            function guard(craft,event,atRetort){local row=craft.Actions.TakeA;return !craft.has("Source.formula_a") && craft.day()>=60 && craft.has("Recognized") && craft.ordinaryReady(event,row.key,row.title,row.text);},function receipt(craft,event,generation){local row=craft.Actions.TakeA;return craft.done(event,generation,row.doneTitle,row.doneText,row.doneArt);}},
        PayB={key="formula_b",title="The Weight in the Cellar",text="Recovered the comparative weight and second formula needed to restore a body toward its natural prime.",crowns=750,tools=0,doneTitle="The Cellar Opened",doneLead="The shepherd counts the 750 crowns before showing your men where to lift the fallen lintel.",doneTail=" %brother% packs the comparative weight, the second text and two Staters. The shepherd begins pointing out which stones must go back before his sheep return.",doneArt="formula_b",
            function guard(craft,event,atRetort){local row=craft.Actions.PayB;return !craft.has("CacheBStarted") && !craft.has("Source.formula_b") && craft.has("DeliveredA") && craft.day()>=85 && craft.canPay(row.crowns,row.tools) && craft.ordinaryReady(event,row.key,row.title,row.text);},function charge(craft,event){local row=craft.Actions.PayB;craft.pay(event,row.crowns,row.tools);},function receipt(craft,event,generation){local row=craft.Actions.PayB;return craft.done(event,generation,row.doneTitle,row.doneLead+row.doneTail,row.doneArt);}},
        ToolsB={key="formula_b",title="The Weight in the Cellar",text="Recovered the comparative weight and second formula needed to restore a body toward its natural prime.",crowns=0,tools=15,doneTitle="The Cellar Opened",doneLead="You leave the shepherd fifteen tools. He sets them clear of the rubble while your men lift the fallen lintel.",doneTail=" %brother% packs the comparative weight, the second text and two Staters. The shepherd begins pointing out which stones must go back before his sheep return.",doneArt="formula_b",
            function guard(craft,event,atRetort){local row=craft.Actions.ToolsB;return !craft.has("CacheBStarted") && !craft.has("Source.formula_b") && craft.has("DeliveredA") && craft.day()>=85 && craft.canPay(row.crowns,row.tools) && craft.ordinaryReady(event,row.key,row.title,row.text);},function charge(craft,event){local row=craft.Actions.ToolsB;craft.pay(event,row.crowns,row.tools);},function receipt(craft,event,generation){local row=craft.Actions.ToolsB;return craft.done(event,generation,row.doneTitle,row.doneLead+row.doneTail,row.doneArt);}},
        DeliverA={function guard(craft,event,atRetort){return craft.has("Source.formula_a") && !craft.has("DeliveredA");}},
        DeliverB={function guard(craft,event,atRetort){return craft.has("Source.formula_b") && !craft.has("DeliveredB");}},
        Schools={function guard(craft,event,atRetort){return ::World.Assets.getOrigin().getID()=="scenario.anatomists" && !craft.has("Debate") && craft.has("Recognized");}},
        LeadBasin={doneTitle="The Basin on the Map",doneText="The scholar copies the marginal directions onto your map. He puts a small square where the ruined wall should stand and traces the old channel beyond it. %brother% checks the route while the old man returns to his notes.",doneArt="formula_a",
            function guard(craft,event,atRetort){return craft.has("DeliveredA");},function receipt(craft,event,generation){local row=craft.Actions.LeadBasin;return craft.done(event,generation,row.doneTitle,row.doneText,row.doneArt);}},
        TakePearls={key="basin",title="Something Beneath the Silt",text="Found living Great Pearlshells in a hidden freshwater basin. Only loose pearls were taken from the sediment.",
            function guard(craft,event,atRetort){local row=craft.Actions.TakePearls;return !craft.has("Source.stillwater") && craft.ordinaryReady(event,row.key,row.title,row.text);}},
        Secret={doneTitle="Kept Between the Men",doneText="You tell the men to keep the basin out of their tavern stories. %brother% folds the directions and puts them inside his coat. Nobody adds the place to the maps kept with the common baggage.",doneArt="basin",
            function guard(craft,event,atRetort){return true;},function receipt(craft,event,generation){local row=craft.Actions.Secret;return craft.done(event,generation,row.doneTitle,row.doneText,row.doneArt);}},
        InspectChannel={function guard(craft,event,atRetort){return true;}},
        AskSage={function guard(craft,event,atRetort){return craft.has("Recognized") && !craft.has("SageSeen");}},
        StartHabitat={crowns=1000,tools=35,food=50,function guard(craft,event,atRetort){local row=craft.Actions.StartHabitat;return !craft.has("HabitatStarted") && craft.canPay(row.crowns,row.tools,row.food);},function charge(craft,event){local row=craft.Actions.StartHabitat;craft.pay(event,row.crowns,row.tools,row.food);}},
        StartAssisted={crowns=500,tools=20,food=30,function guard(craft,event,atRetort){local row=craft.Actions.StartAssisted;return !craft.has("HabitatStarted") && craft.has("SageSeen") && craft.canPay(row.crowns,row.tools,row.food);},function charge(craft,event){local row=craft.Actions.StartAssisted;craft.pay(event,row.crowns,row.tools,row.food);}},
        CompleteHabitat={key="habitat",title="The Water's Old Road",text="Helped open the blocked channel at Stillwater so the host fish could return. The old shells might yet have another generation.",award="stillwater_keeper",
            function guard(craft,event,atRetort){local row=craft.Actions.CompleteHabitat;return craft.has("HabitatStarted") && craft.has("HabitatPaid") && !craft.has("HabitatDone") && craft.day()>=craft.number("HabitatStartDay")+1 && craft.ordinaryReady(event,row.key,row.title,row.text);}},
        Fish={function guard(craft,event,atRetort){local row=craft.Actions.TakeLetter;return craft.has("HabitatDone") && !craft.has("Source.letter") && craft.day()>=craft.number("HabitatDay")+30 && craft.ordinaryReady(event,row.key,row.title,row.text);}},
        TakeLetter={key="fish_returned",title="Fish in the Channel",text="Learned that host fish and signs of new shell larvae had returned to Stillwater. The colony might yet outlive its oldest shells.",doneTitle="The Note and the Stater",doneText="%brother% packs the note with the old Stater found during the channel work. He reads the underlined word once more before folding it: signs. The writer has promised no more than he has seen.",doneArt="fish",
            function guard(craft,event,atRetort){local row=craft.Actions.TakeLetter;return craft.has("HabitatDone") && !craft.has("Source.letter") && craft.day()>=craft.number("HabitatDay")+30 && craft.ordinaryReady(event,row.key,row.title,row.text);},function receipt(craft,event,generation){local row=craft.Actions.TakeLetter;return craft.done(event,generation,row.doneTitle,row.doneText,row.doneArt);}},
        Plates={function guard(craft,event,atRetort){return craft.has("DeadShell") && !craft.has("PlatesStarted");}},
        MakePlates={key="plates",title="Plates from an Empty Shell",text="Commissioned Pearlshell Plates from an ancient naturally dead shell. No living Great Pearlshell was harmed.",crowns=2500,
            function guard(craft,event,atRetort){local row=craft.Actions.MakePlates;return craft.has("DeadShell") && !craft.has("PlatesStarted") && craft.canPay(row.crowns) && ::World.Assets.getStash().hasEmptySlot() && craft.ordinaryReady(event,row.key,row.title,row.text);},function charge(craft,event){local row=craft.Actions.MakePlates;craft.pay(event,row.crowns);}},
        Apprentice={function guard(craft,event,atRetort){return craft.has("Recognized") && !craft.has("RecruitStarted") && !craft.has("RecruitDeclined") && craft.ledger().trust(craft.flags())>=2 && craft.day()>=craft.number("RecognitionDay")+20;}},
        Hire={function guard(craft,event,atRetort){return craft.canRecruit();}},
        DeclineRecruit={function guard(craft,event,atRetort){return !craft.has("RecruitStarted") && !craft.has("RecruitDeclined");}},
        Respect={key="personal",title="The Least Interesting Man in the Room",text="Learned how readily men discussed his restored body as if he were not sitting among them.",actor="apprentice",
            function guard(craft,event,atRetort){local row=craft.Actions.Respect;return !craft.has("Personal") && "apprentice" in event.m.NEActors && craft.ordinaryReady(event,row.key,row.title,row.text,row.actor);}},
        Mock={key="personal",title="The Least Interesting Man in the Room",text="Learned how readily men discussed his restored body as if he were not sitting among them.",actor="apprentice",
            function guard(craft,event,atRetort){local row=craft.Actions.Mock;return !craft.has("Personal") && "apprentice" in event.m.NEActors && craft.ordinaryReady(event,row.key,row.title,row.text,row.actor);}},
        Collect={function guard(craft,event,atRetort){return craft.has("CommissionPending") && craft.has("CommissionPaid") && craft.day()>=craft.number("CommissionDue") && ::World.Assets.getStash().hasEmptySlot();}},
        Apex={function guard(craft,event,atRetort){return craft.has("DeliveredA") && craft.has("DeliveredB") && !craft.has("ApexStarted") && craft.day()>=120;}},
        CycleSubject={function guard(craft,event,atRetort){return craft.has("DeliveredA") && craft.has("DeliveredB") && !craft.has("ApexStarted") && craft.day()>=120;}},
        RestoreApex={key="treatment_apex",title="The Old Craft",actor="subject",crowns=6000,
            function guard(craft,event,atRetort){local row=craft.Actions.RestoreApex;if(!craft.allowed(event,"Apex") || !("subject" in event.m.NEActors) || !craft.canPay(row.crowns) || craft.ledger().balance(craft.flags())<4)return false;
                local plan=::NarrativeExpansion.OldCraftTreatments.plan(event.m.NEActors.subject,"apex");return plan!=null && "OCSubjectPlan" in event.m && event.m.OCSubjectPlan!=null && plan.Signature==event.m.OCSubjectPlan.Signature && craft.ordinaryReady(event,row.key,row.title,::NarrativeExpansion.OldCraftTreatments.memory("apex",plan),row.actor);},function charge(craft,event){local row=craft.Actions.RestoreApex;craft.pay(event,row.crowns);}},
        BuyAntidote={function guard(craft,event,atRetort){return craft.stockCount()<2 && ::World.Assets.getStash().hasEmptySlot() && craft.canPay(craft.stockItem("BuyAntidote").getValue());}},
        BuyBandage={function guard(craft,event,atRetort){return craft.stockCount()<2 && ::World.Assets.getStash().hasEmptySlot() && craft.canPay(craft.stockItem("BuyBandage").getValue());}}
    },
    function allowed(event,id){local kind=this.recipe(id);if(kind!=null)return this.canCommission(kind);
        local atRetort=event.m.OCLocation!=null && event.m.OCLocation.getTypeID()=="location.ne_oldcraft_retort";
        if(id in this.Actions)return this.Actions[id].guard(this,event,atRetort);
        return id in ::NarrativeExpansion.OldCraftText.Screens;
    },
    function commission(event,kind){local L=this.ledger(),ordinal=this.number("CommissionCount",4)+1,source="c"+ordinal;
        if(!this.canCommission(kind))return "Blocked";
        // Freeze the hidden outcome before payment. A partial native callback
        // leaves an owned pending commission rather than admitting another charge.
        local result=kind=="experiment" ? ["wholeness","spring","renewal"][::Math.rand(0,2)]:kind;
        this.set("CommissionCount",ordinal);this.set("CommissionResult",result);this.set("CommissionHidden",kind=="experiment");this.set("CommissionDue",this.day()+1);this.set("CommissionPending",true);this.set("CommissionPaid",false);
        if(kind=="experiment")this.set("Experiment",true);
        if(!L.spend(this.flags(),kind,source))throw "Foundation payment was not admitted";
        this.pay(event,L.Recipes[kind].Crowns);this.set("CommissionPaid",true);return "Commissioned";
    },
    function recruit(event){if(!this.canRecruit())return "Blocked";local N=::NarrativeExpansion,S=N.SceneSafety,temporary=::World.getTemporaryRoster(),bro=null,world=::World.Flags,epoch=S.Epoch,owner=S.rosterOwner(temporary,::World.getTemporaryRoster);
        try{bro=temporary.create("scripts/entity/tactical/player");this.check(event);bro.setStartValuesEx(["ne_restored_apprentice_background"],false);this.check(event);
            bro.setName("Otmar");bro.setTitle("");bro.m.Talents=[3,1,0,0,2,0,0,0];bro.m.Attributes=[];bro.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints-1);
            bro.getBackground().buildDescription(true);::World.Assets.getOrigin().onUpdateHiringRoster(temporary);this.check(event);
            if(temporary.getAll().find(bro)==null){N.BB.releaseTemporaryRecruit(temporary,bro,world,epoch,owner);return "Blocked";}
            this.set("RecruitStarted",true);bro.getFlags().set("NE090.Apprentice",true);this.pay(event,600);
            ::World.getPlayerRoster().add(bro);N.BB.releaseTemporaryRecruit(temporary,bro,world,epoch,owner);this.check(event);bro.onHired();this.check(event);
            if(N.HasDossier){local h=N.Extension.capture(bro);if(h==null || !N.Extension.completeRecruitmentSource(h,{Event=N.ID+":old_craft_recruit",Title="A Trade with Moving Men",Text="Left his apprenticeship at the White Retort by his own choice to join the company."}))throw "Apprentice origin was not observed";}
            this.set("Recruited",true);return "Joined";
        }catch(error){N.BB.releaseTemporaryRecruit(temporary,bro,world,epoch,owner);throw error;}
    },
    function choose(event,id,generation){event.m.OCDoneReceipt <- null;if(generation!=event.m.OCGeneration || !(id in event.m.OCAllowed))return "Blocked";this.check(event);
        if(!this.allowed(event,id))return "Blocked";
        // History admission is an external callback and may load a campaign.
        this.check(event);if(generation!=event.m.OCGeneration)return "Blocked";
        // Invalidate the original native button before calling another provider.
        event.m.OCGeneration++;
        local kind=this.recipe(id),L=this.ledger();if(kind!=null)return this.commission(event,kind);
        if(id=="Close"){if(event.m.OCCurrent=="Toll" && !this.has("Source.toll")){if(!this.place(event,"toll"))return "Blocked";this.set("TollOffered",true);}
        if(event.m.OCCurrent=="Alchemist")this.set("LastAlchemist",this.day());
            if(event.m.OCLocation!=null)event.m.OCLocation.setVisited(false);return 0;}
        if(id=="Back")return "Retort";
        if(id=="TakeToll"){local row=this.Actions.TakeToll;L.grant(this.flags(),"toll");this.remember(event,row.key,row.title,row.text);return "TollTaken";}
        if(id=="Recognize"){if(!this.place(event,"retort"))return "Blocked";this.set("Recognized",true);this.set("RecognitionDay",this.day());this.set("LastAlchemist",this.day());
            local row=this.Actions.Recognize;this.remember(event,row.key,row.title,row.text);return "Recognized";}
        if(id=="LeadA" || id=="LeadB"){local site=this.has("DeliveredA") ? "formula_b":"formula_a";if(!this.place(event,site))return "Blocked";
            local row=this.Actions[id];return row.receipt(this,event,generation,site);}
        if(id=="TakeA"){local row=this.Actions.TakeA;L.grant(this.flags(),"formula_a");this.remember(event,row.key,row.title,row.text);
            return row.receipt(this,event,generation);}
        if(id=="PayB" || id=="ToolsB"){local row=this.Actions[id];this.set("CacheBStarted",true);row.charge(this,event);L.grant(this.flags(),"formula_b");this.remember(event,row.key,row.title,row.text);
            return row.receipt(this,event,generation);}
        if(id=="DeliverA" || id=="DeliverB"){this.set(id=="DeliverA" ? "DeliveredA":"DeliveredB",true);return id=="DeliverA" ? "DeliveredA":"DeliveredB";}
        if(id=="BackDebate" || id=="StopDebate"){this.set("Debate",true);return "Debate";}
        if(id=="LeadBasin"){if(event.m.OCCurrent!="BasinLead")return "BasinLead";if(!this.place(event,"stillwater"))return "Blocked";
            local row=this.Actions.LeadBasin;return row.receipt(this,event,generation);}
        if(id=="TakePearls"){local row=this.Actions.TakePearls;L.grant(this.flags(),"stillwater");this.remember(event,row.key,row.title,row.text);return "Basin";}
        if(id=="Secret"){local row=this.Actions.Secret;this.set("SecretKept",true);return row.receipt(this,event,generation);}
        if(id=="InspectChannel")return "Channel";
        if(id=="AskSage"){this.set("SageSeen",true);return "Sage";}
        if(id=="StartHabitat" || id=="StartAssisted"){local row=this.Actions[id];this.set("HabitatStarted",true);this.set("HabitatStartDay",this.day());this.set("HabitatAssisted",id=="StartAssisted");
            row.charge(this,event);this.set("HabitatPaid",true);return "HabitatStarted";}
        if(id=="CompleteHabitat"){local row=this.Actions.CompleteHabitat;this.set("HabitatDone",true);this.set("HabitatDay",this.day());this.set("DeadShell",true);if(this.has("HabitatAssisted"))this.set("AssistedHabitat",true);
            this.remember(event,row.key,row.title,row.text,row.award);return "HabitatFinished";}
        if(id=="TakeLetter"){local row=this.Actions.TakeLetter;L.grant(this.flags(),"letter");this.remember(event,row.key,row.title,row.text);
            return row.receipt(this,event,generation);}
        if(id=="MakePlates"){local row=this.Actions.MakePlates;this.set("PlatesStarted",true);row.charge(this,event);local item=::new("scripts/items/armor_upgrades/ne_pearlshell_plates_upgrade");this.check(event);
            if(!::World.Assets.getStash().hasEmptySlot())throw "No room for the prepared plates";::World.Assets.getStash().add(item);this.set("Plates",true);this.remember(event,row.key,row.title,row.text);return "PlateMade";}
        if(id=="Hire")return this.recruit(event);if(id=="DeclineRecruit"){this.set("RecruitDeclined",true);return "Declined";}
        if(id=="Respect" || id=="Mock"){local row=this.Actions[id];this.set("Personal",true);local bro=event.m.NEActors.apprentice;
            if(id=="Respect")bro.improveMood(0.25,"Was treated as a man rather than a specimen");else bro.worsenMood(0.25,"Was discussed as a specimen over supper");this.remember(event,row.key,row.title,row.text,null,row.actor);return "PersonalResult";}
        if(id=="CycleSubject"){this.captureSubject(event,true);return "Apex";}
        if(id=="RestoreApex"){local row=this.Actions.RestoreApex;this.set("ApexStarted",true);if(!L.spend(this.flags(),"apex","apex"))throw "Apex payment was not admitted";
            row.charge(this,event);if(!::NarrativeExpansion.OldCraftTreatments.apply(event.m.NEActors.subject,"apex","apex",event,event.m.OCSubjectPlan.Signature))throw "The confirmed restoration became unavailable";this.set("Apex",true);return "Restored";}
        if(id=="Collect"){local item=::new("scripts/items/misc/ne_foundation_preparation_item");item.configure(this.flags().get(L.Prefix+"CommissionResult"),"c"+this.number("CommissionCount",4),this.has("CommissionHidden"));
            this.check(event);if(!::World.Assets.getStash().hasEmptySlot())return "Blocked";this.set("CommissionPending",false);::World.Assets.getStash().add(item);return "Collect";}
        if(id=="BuyAntidote" || id=="BuyBandage"){local item=this.stockItem(id),count=this.stockCount();if(count==0)this.set("StockDay",this.day());this.set("StockCount",count+1);this.pay(event,item.getValue());
            if(!::World.Assets.getStash().hasEmptySlot())throw "Preparation space changed";::World.Assets.getStash().add(item);return "Store";}
        return id;
    }
};
