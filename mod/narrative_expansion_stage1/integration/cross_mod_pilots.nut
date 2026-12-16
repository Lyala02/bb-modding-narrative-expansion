// Four finite NE decisions. Optional public writers do not own NE effects or progress.
::NarrativeExpansion.CrossModPilots <- {
    Provider=null,ProviderAvailable=false,OfferAvailable=false,Initialized=false,
    Offer="mod_narrative_expansion_stage1:survey_book_bandages",
    Keys=["timber_account","name_on_roll","defeated_banner","survey_book"],
    function init() {
        if(this.Initialized)return;this.Initialized=true;
        local N=::NarrativeExpansion;
        if("CompanyProfile" in getroottable() && ::CompanyProfile.APIVersion==1
            && ::CompanyProfile.hasCapability("company_provider_v1")) {
            try{this.Provider=::CompanyProfile.registerProvider(N.ID);this.ProviderAvailable=this.Provider!=null;}
            catch(error){N.BB.log("COMPANY_PILOT registration unavailable="+error);}
        }
        local stock=this.stock();if(stock==null)return;
        try {
            local owner=stock.registerProvider(N.ID,{Name="Narrative Expansion",Version=N.Version});
            if(!owner.OK)return;
            local offer=stock.registerOffer(this.Offer,{Revision=1,Channel="order",Limit="company_once",Category="special",Price=0,Free=true,MinDay=0,
                Items=[{Script="scripts/items/accessory/bandage_item",ID="accessory.bandage",Count=2}]});
            this.OfferAvailable=offer.OK;
        }catch(error){N.BB.log("CLAIM_PILOT registration unavailable="+error);}
    },
    function stock() {
        return "OldExchange" in getroottable() && "Stock" in ::OldExchange && ::OldExchange.Stock.APIVersion==1 ? ::OldExchange.Stock:null;
    },
    function key(ctx) {
        local key=ctx.nativeEvent.m.NEDefinition.Scene.Schedule.key;
        if(this.Keys.find(key)==null)throw "Unknown cross-mod pilot";return key;
    },
    function prefix(key){return "NE0112.Pilot."+key+".";},
    function current(flags,epoch){return flags==::World.Flags && epoch==::NarrativeExpansion.SceneSafety.Epoch;},
    function check(ctx){::NarrativeExpansion.SceneSafety.checkCampaign(ctx.nativeEvent);},
    function company() {
        if(!("CompanyProfile" in getroottable()) || ::CompanyProfile.APIVersion!=1
            || !::CompanyProfile.hasCapability("company_history_v1"))return null;
        return ::CompanyProfile.getSummary();
    },
    function banner(ctx,uid=null) {
        if(!("CompanyProfile" in getroottable()) || ::CompanyProfile.APIVersion!=1 || !::CompanyProfile.hasCapability("regional_companies_v1"))return null;
        local flags=::World.Flags,epoch=::NarrativeExpansion.SceneSafety.Epoch,summary=this.company();
        if(!this.current(flags,epoch) || summary==null)return null;
        local found=null,report=null;
        // The public destroyed catalogue retains at most 64 rows, 25 per page.
        for(local page=0;page<3;page++) {
            local result=::CompanyProfile.getCompanies(page,"destroyed");
            if(!this.current(flags,epoch) || result==null || result.ReportID<1 || result.Day==null || result.Day>::World.getTime().Days)return null;
            if(report!=null && report!=result.ReportID)return null;report=result.ReportID;
            foreach(row in result.Rows)if(row.Status=="destroyed" && row.PlayerCredit==true && row.UID>1 && (uid==null || row.UID==uid)) {
                if(found==null)found={UID=row.UID,Name=row.Name,Report=result.ReportID,Day=result.Day};
            }
            if((page+1)*25>=result.Total)break;
        }
        local fresh=this.company();
        return this.current(flags,epoch) && fresh!=null && fresh.Epoch==summary.Epoch ? found:null;
    },
    function when(ctx) {
        local key=this.key(ctx),p=this.prefix(key),flags=::World.Flags;
        if(typeof flags.get(p+"Decision")=="string")return false;
        if(key!="defeated_banner")return true;
        local uid=flags.get(p+"CompanyUID");
        return this.banner(ctx,typeof uid=="integer" ? uid:null)!=null;
    },
    function prepare(ctx) {
        this.check(ctx);local key=this.key(ctx),p=this.prefix(key),flags=::World.Flags;
        if(key=="defeated_banner") {
            local uid=flags.get(p+"CompanyUID"),row=this.banner(ctx,typeof uid=="integer" ? uid:null);this.check(ctx);
            if(row==null)throw "The published defeated company is unavailable";
            if(typeof uid!="integer") {
                flags.set(p+"CompanyUID",row.UID);flags.set(p+"CompanyName",row.Name);flags.set(p+"ReportID",row.Report);flags.set(p+"ReportDay",row.Day);
            }
            // DCP public names are plain text; use the existing one-pass native name renderer.
            ctx.nativeEvent.m.NESceneNames.rival_company <- flags.get(p+"CompanyName");
        }
        this.observeClaim();this.check(ctx);
    },
    function preflight(ctx,choice) {
        this.check(ctx);local key=this.key(ctx),p=this.prefix(key),id=choice.ID;
        local allowed=key=="timber_account" ? ["Pay","Refuse"]:key=="name_on_roll" ? ["Keep","Discard"]:key=="defeated_banner" ? ["Record","Leave"]:["Return","Keep"];
        if(allowed.find(id)==null || typeof ::World.Flags.get(p+"Decision")=="string")throw "The cross-mod decision was already settled or is unavailable";
        if(key=="timber_account" && id=="Pay") {
            local before=::World.Assets.getMoney(),plan={Money=before};::NarrativeExpansion.SceneSafety.checkMoney(plan,-40);this.check(ctx);
            ctx.nativeEvent.m.NEPilotPayment <- {Before=before,After=plan.Money};
        }
        if(key=="defeated_banner") {
            local uid=::World.Flags.get(p+"CompanyUID");
            if(typeof uid!="integer" || this.banner(ctx,uid)==null)throw "The exact published victory no longer qualifies";
            this.check(ctx);
        }
    },
    function participants(summary) {
        local out=[];
        foreach(row in summary.Members) {
            if(out.len()==24)break;
            out.push({UID=row.UID,Name=row.Name,DossierUID=row.DossierUID});
        }
        return out;
    },
    function publishCompany(ctx,key) {
        local N=::NarrativeExpansion,p=this.prefix(key),flags=::World.Flags;
        if(!this.ProviderAvailable || this.Provider==null || !("CompanyProfile" in getroottable())) {flags.set(p+"Publication","absent");return;}
        // A plain attempt guard precedes the foreign writer. An unknown result is never replayed.
        flags.set(p+"Publication","attempted");
        try {
            local context=this.Provider.getContext();this.check(ctx);
            local summary=this.Provider.getSummary();this.check(ctx);
            if(context==null || summary==null || summary.Epoch!=context) {flags.set(p+"Publication","unavailable");return;}
            local instance=key,title="",text="";
            if(key=="timber_account") {title="The timber account";text="Paid forty crowns for the carpenter's missing timber.";}
            else if(key=="name_on_roll") {title="A name on the roll";text="Kept the names of the dead on the company roll.";}
            else {
                local uid=flags.get(p+"CompanyUID");
                if(this.banner(ctx,uid)==null)throw "The exact published victory changed";this.check(ctx);
                instance+="_"+uid;title="The defeated banner";
                text="Kept the reported victory over "+flags.get(p+"CompanyName")+" on the company roll.";
            }
            local entry={Instance=instance,Title=title,Text=text,Participants=this.participants(summary)};
            this.check(ctx);local admitted=this.Provider.recordStory(context,entry);this.check(ctx);
            flags.set(p+"Publication",admitted==true ? "recorded":"refused");
        }catch(error) {
            if(!N.SceneSafety.current(ctx.nativeEvent))throw error;
            flags.set(p+"Publication","unconfirmed");N.BB.log("COMPANY_PILOT unconfirmed="+error);
        }
    },
    function publishClaim(ctx) {
        local N=::NarrativeExpansion,p=this.prefix("survey_book"),flags=::World.Flags,stock=this.stock();
        if(stock==null) {flags.set(p+"Publication","absent");return;}
        if(!this.OfferAvailable) {flags.set(p+"Publication","unavailable");return;}
        flags.set(p+"Publication","attempted");
        try {
            local result=stock.publishOrder(this.Offer,"returned_survey_book",{Story="survey_book",Decision="returned"});this.check(ctx);
            local state=result.OK ? (result.Code=="purchased" ? "collected":"reserved"):"refused";
            flags.set(p+"Publication",state);
            if(state=="collected")flags.set(p+"Collected",true);
        }catch(error) {
            if(!N.SceneSafety.current(ctx.nativeEvent))throw error;
            flags.set(p+"Publication","unconfirmed");N.BB.log("CLAIM_PILOT unconfirmed="+error);
        }
    },
    function claimWorld() {
        if(!("World" in getroottable()) || !("State" in ::World) || !("Flags" in ::World))return null;
        if("MSU" in getroottable() && "Serialization" in ::MSU && (::MSU.Serialization.IsLoading || ::MSU.Serialization.IsSaving))return null;
        if("Tactical" in getroottable() && "State" in ::Tactical && ::Tactical.State!=null)return null;
        local state=::NarrativeExpansion.SceneSafety.unwrap(::World.State);
        return state!=null && !state.isInLoadingScreen() && state.getCombatStartTime()==0 ? state:null;
    },
    function observeClaim() {
        try {
            local N=::NarrativeExpansion,state=this.claimWorld();if(state==null)return false;
            local p=this.prefix("survey_book"),flags=::World.Flags,epoch=N.SceneSafety.Epoch,publication=flags.get(p+"Publication");
            if(flags.get(p+"Decision")!="Return" || ["reserved","unconfirmed","attempted"].find(publication)==null)return false;
            local stock=this.stock();if(stock==null)return false;
            local result=stock.getOrderStatus(this.Offer);
            if(!this.current(flags,epoch) || state!=this.claimWorld() || stock!=this.stock()
                || flags.get(p+"Decision")!="Return" || flags.get(p+"Publication")!=publication || !result.OK || result.Status!="purchased")return false;
            flags.set(p+"Publication","collected");flags.set(p+"Collected",true);return true;
        }catch(error){return false;}
    },
    function result(key) {
        local status=::World.Flags.get(this.prefix(key)+"Publication");
        if(status=="not_selected" || status=="absent")return "";
        if(key=="survey_book") {
            if(status=="reserved")return "Two bandages reserved. Collect them at a later Exchange meeting.";
            if(status=="collected")return "Two bandages collected.";
            return "Book returned. The bandages remain unconfirmed; none received.";
        }
        return status=="recorded" ? "":status=="refused" ? "Your decision stands. No new Chronicle entry was added.":"Your decision stands. The Chronicle entry could not be confirmed.";
    },
    function prompt(ctx,screen){
        this.check(ctx);this.observeClaim();this.check(ctx);
        local stock=this.key(ctx)=="survey_book" ? this.stock():null;this.check(ctx);
        if(stock!=null && screen.ID=="A")screen.Text+="\n\nReturn the book: he will request two bandages. Collect them at a later Exchange meeting, if confirmed.";
    },
    function render(ctx,id) {
        this.check(ctx);local key=this.key(ctx);
        if(::World.Flags.get(this.prefix(key)+"Decision")!=id)return;
        local text=this.result(key);this.check(ctx);
        if(text!="")ctx.sceneScreen.Text+="\n\n"+text;
    },
    function choice(ctx,id) {
        this.check(ctx);local key=this.key(ctx),p=this.prefix(key),flags=::World.Flags;
        if(typeof flags.get(p+"Decision")=="string") {
            if(flags.get(p+"Decision")!=id)throw "The cross-mod answer changed after settlement";
            return;
        }
        if(key=="timber_account" && id=="Pay") {
            if(!("NEPilotPayment" in ctx.nativeEvent.m) || ::World.Assets.getMoney()!=ctx.nativeEvent.m.NEPilotPayment.After)
                throw "The full timber payment was not completed";
            this.check(ctx);
        }
        if(key=="defeated_banner" && this.banner(ctx,flags.get(p+"CompanyUID"))==null)throw "The exact published victory no longer qualifies";
        this.check(ctx);
        // NE owns this finite decision independently of foreign admission.
        flags.set(p+"Decision",id);flags.set(p+"Publication","not_selected");
        if(key=="survey_book" && id=="Return")this.publishClaim(ctx);
        else if(key=="timber_account" && id=="Pay" || key=="name_on_roll" && id=="Keep" || key=="defeated_banner" && id=="Record")this.publishCompany(ctx,key);
        this.check(ctx);
    }
};
::NarrativeExpansion.CrossModPilots.init();
