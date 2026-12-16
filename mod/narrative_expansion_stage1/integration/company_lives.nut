// One bounded company arc. DCP owns captains and reported fortunes; NE owns answers.
::NarrativeExpansion.CompanyLives <- {
    Prefix="NE013.Lives.",
    Focus={undead_hunters="hunting the undead",beast_slayers="hunting beasts",greenskin_fighters="fighting greenskins",
        caravan_guards="guarding caravans",border_wardens="work along the borders",siege_veterans="siege work",
        pathfinders="finding safe routes",disciplined_generalists="ordinary mercenary work"},
    function key(ctx){local key=ctx.nativeEvent.m.NEDefinition.Scene.Schedule.key;
        if(key=="ne013_company_intro")return "Intro";
        if(key=="ne013_company_change")return "Change";
        if(key=="ne013_company_end")return "End";
        throw "Unknown company-life scene";},
    function integer(v,minimum=0){return typeof v=="integer" && v>=minimum && v<=2147483647;},
    function text(v,maximum=96){if(typeof v!="string" || v.len()==0 || v.len()>maximum)return false;
        foreach(c in v)if(c<32 || c==37 || c==60 || c==62 || c==91 || c==93)return false;return true;},
    function field(t,k){return typeof t=="table" && k in t ? t[k]:null;},
    function capture(){local S=::NarrativeExpansion.SceneSafety;return {Flags=::World.Flags,Epoch=S.Epoch,
        World=S.unwrap(::World.State),Assets=::World.Assets,Day=::World.getTime().Days.tointeger(),
        API="CompanyProfile" in getroottable() ? ::CompanyProfile:null};},
    function current(c){local S=::NarrativeExpansion.SceneSafety;return c.Flags==::World.Flags && c.Epoch==S.Epoch
        && c.World==S.unwrap(::World.State) && c.Assets==::World.Assets && c.Day==::World.getTime().Days.tointeger()
        && c.API==("CompanyProfile" in getroottable() ? ::CompanyProfile:null);},
    function check(c){if(!this.current(c))throw "Company-life campaign or day changed";},
    function put(c,k,v){this.check(c);c.Flags.set(this.Prefix+k,v);this.check(c);},
    function ready(c){local a=c.API;if(typeof a!="table" || this.field(a,"APIVersion")!=1)return false;
        foreach(k in ["hasCapability","getCompanyProfile","getObservedContacts","getCompanies","getSummary"])
            if(!(k in a) || typeof a[k]!="function")return false;
        foreach(k in ["company_profile_history_v1","company_observed_contacts_v1","regional_companies_v1"]){
            local yes=a.hasCapability(k);this.check(c);if(yes!=true)return false;}
        return true;},
    function copy(value){if(typeof value=="table"){local out={};foreach(k,v in value)out[k] <- this.copy(v);return out;}
        if(typeof value=="array"){local out=[];foreach(v in value)out.push(this.copy(v));return out;}
        return value;},
    function equal(a,b){if(typeof a!=typeof b)return false;
        if(typeof a=="table"){if(a.len()!=b.len())return false;foreach(k,v in a)if(!(k in b) || !this.equal(v,b[k]))return false;return true;}
        if(typeof a=="array"){if(a.len()!=b.len())return false;foreach(i,v in a)if(!this.equal(v,b[i]))return false;return true;}
        return a==b;},
    function contacts(c){local x=c.API.getObservedContacts();this.check(c);
        if(typeof x!="table" || !this.integer(this.field(x,"Epoch"),1) || this.field(x,"Day")!=c.Day
            || typeof this.field(x,"Contacts")!="array" || x.Contacts.len()>3)return null;
        local out={Epoch=x.Epoch,Day=x.Day,Contacts=[]},seen={};
        foreach(r in x.Contacts){if(!this.integer(this.field(r,"CompanyUID"),2) || !this.integer(this.field(r,"PersonUID"),1)
            || !this.text(this.field(r,"CompanyName")) || !this.text(this.field(r,"Name"))
            || !(this.field(r,"Focus") in this.Focus) || r.CompanyUID.tostring() in seen)return null;
            seen[r.CompanyUID.tostring()] <- true;
            out.Contacts.push({CompanyUID=r.CompanyUID,PersonUID=r.PersonUID,CompanyName=r.CompanyName,Name=r.Name,Focus=r.Focus});}
        return out;},
    function report(c,uid,status){local report=null,day=null,found=false;
        for(local page=0;page<3;page++){
            local x=c.API.getCompanies(page,status);this.check(c);
            if(typeof x!="table" || !this.integer(this.field(x,"ReportID"),1) || !this.integer(this.field(x,"Day"),1)
                || x.Day>c.Day || !this.integer(this.field(x,"Total")) || x.Total>64
                || typeof this.field(x,"Rows")!="array" || x.Rows.len()>25)return null;
            if(report!=null && (report!=x.ReportID || day!=x.Day))return null;report=x.ReportID;day=x.Day;
            foreach(r in x.Rows)if(this.field(r,"UID")==uid && this.field(r,"Status")==status)found=true;
            if((page+1)*25>=x.Total)break;
        }
        return found ? {ID=report,Day=day}:null;},
    function profile(c,uid,report,status){local x=c.API.getCompanyProfile(uid,report.ID);this.check(c);
        if(typeof x!="table" || this.field(x,"ReportID")!=report.ID || this.field(x,"ReportDay")!=report.Day
            || this.field(x,"CompanyUID")!=uid || this.field(x,"Status")!=status || !this.text(this.field(x,"Name"))
            || !(this.field(x,"Focus") in this.Focus) || typeof this.field(x,"History")!="array" || x.History.len()>6)return null;
        local fate=this.field(x,"FateDay");if(status=="active" ? fate!=null:!this.integer(fate,1) || fate>report.Day)return null;
        local captain=this.field(x,"Captain"),out={ReportID=report.ID,ReportDay=report.Day,CompanyUID=uid,
            Name=x.Name,Focus=x.Focus,Status=status,FateDay=fate,Captain=null,History=[]};
        if(captain!=null){if(typeof captain!="table" || !this.integer(this.field(captain,"PersonUID"),1)
            || !this.text(this.field(captain,"Name")) || !this.text(this.field(captain,"Style"),40)
            || ["present","dead","escaped","unknown","departed"].find(this.field(captain,"Status"))==null
            || !this.integer(this.field(captain,"Day"),1) || captain.Day>report.Day
            || ["authored","observed","reported"].find(this.field(captain,"Provenance"))==null)return null;
            out.Captain={PersonUID=captain.PersonUID,Name=captain.Name,Style=captain.Style,Status=captain.Status,Day=captain.Day,Provenance=captain.Provenance};}
        local last=0;
        foreach(r in x.History){local kind=this.field(r,"Kind"),result=this.field(r,"Result"),results={
                appointment=["appointed","succeeded"],work=["success","setback"],loss=["dead","escaped","unknown"],
                rebuilding=["started"],recovery=["returned_to_work"],ended=["destroyed","disbanded"]};
            if(!(kind in results) || results[kind].find(result)==null || !this.integer(this.field(r,"Day"),1)
                || r.Day<last || r.Day>report.Day || ["authored","observed","reported"].find(this.field(r,"Provenance"))==null)return null;
            local row={Kind=kind,Day=r.Day,Provenance=r.Provenance,Result=result};last=r.Day;
            foreach(k in ["PersonUID","PreviousPersonUID"]){local v=this.field(r,k);if(v!=null && !this.integer(v,1))return null;row[k] <- v;}
            foreach(k in ["Name","PreviousName","Work"]){local v=this.field(r,k);if(v!=null && !this.text(v))return null;row[k] <- v;}
            out.History.push(row);}
        return out;},
    function summary(c,epoch){local x=c.API.getSummary();this.check(c);
        if(typeof x!="table" || this.field(x,"Epoch")!=epoch)return null;
        local counters=this.field(x,"Counters"),withdrawals=this.field(counters,"withdrawals");
        return {Withdrawals=this.integer(withdrawals) ? withdrawals:0};},
    function directorDay(stage){local f=::World.Flags,p=this.Prefix;
        if(f.get(p+"Intro.Decision")!="Listen" && f.get(p+"Intro.Decision")!="Share")return null;
        if(stage=="Change" && !f.get(p+"Change.Decision")){local day=f.get(p+"Intro.Day");return this.integer(day,1) ? day+7:null;}
        if(stage=="End" && f.get(p+"Change.Decision")!="Leave"){
            local day=f.get(p+(f.get(p+"Change.Decision") ? "Change.Day":"Intro.Day"));return this.integer(day,1) ? day+7:null;}
        return null;},
    function evidence(profile,kind,after){local found=null;
        foreach(r in profile.History)if(r.Day>after && (kind=="Change" ? r.Kind=="loss" || r.Kind=="work" && r.Result=="setback"
            || r.Kind=="appointment" && profile.Captain!=null && r.PersonUID==profile.Captain.PersonUID
                && r.PreviousPersonUID!=null && r.PreviousPersonUID!=r.PersonUID
            :kind=="Recovery" ? r.Kind=="recovery":r.Kind=="ended" && r.Result==profile.Status && r.Day==profile.FateDay))found=r;
        return found;},
    function target(c,stage){if(!this.ready(c))return null;
        local p=this.Prefix,f=c.Flags,decision=f.get(p+stage+".Decision");if(decision!=null && decision!=false)return null;
        local first=stage=="Intro",earliest=first ? 1:this.directorDay(stage);if(earliest==null || c.Day<earliest)return null;
        local observed=this.contacts(c);if(observed==null)return null;
        local uid=f.get(p+"CompanyUID"),selected=null;
        if(first){foreach(r in observed.Contacts)if(selected==null || r.CompanyUID<selected.CompanyUID)selected=r;if(selected==null)return null;uid=selected.CompanyUID;}
        else if(!this.integer(uid,2))return null;
        if(selected==null)foreach(r in observed.Contacts)if(r.CompanyUID==uid)selected=r;
        local row=null,report=null,evidence=null,mode="living",baseline=first ? 0:f.get(p+(stage=="End" && f.get(p+"Change.Decision") ? "Change.ReportDay":"Intro.ReportDay"));
        if(!this.integer(baseline))return null;
        // Terminal news can bypass an unvisited middle scene without inventing a meeting.
        if(stage=="End")foreach(status in ["destroyed","disbanded"]){local candidate=this.report(c,uid,status);
            if(candidate==null)continue;local profile=this.profile(c,uid,candidate,status);if(profile==null)continue;
            local proof=this.evidence(profile,"Ended",baseline);if(proof!=null){report=candidate;row=profile;evidence=proof;mode="terminal";break;}}
        if(row==null){if(selected==null || stage=="End" && ["Hear","Experience"].find(f.get(p+"Change.Decision"))==null)return null;
            report=this.report(c,uid,"active");if(report==null)return null;
            row=this.profile(c,uid,report,"active");if(row==null || row.Captain==null || row.Captain.Status!="present"
                || row.Captain.PersonUID!=selected.PersonUID || row.Captain.Name!=selected.Name || row.Name!=selected.CompanyName || row.Focus!=selected.Focus)return null;
            if(!first){
                local known=f.get(p+(stage=="End" ? "Change.PersonUID":"PersonUID"));
                if(row.Captain.PersonUID!=known){local appointment=false;
                    foreach(r in row.History)if(r.Kind=="appointment" && r.PersonUID==row.Captain.PersonUID
                        && r.Name==row.Captain.Name && r.Day>baseline)appointment=true;
                    if(!appointment)return null;}
                evidence=this.evidence(row,stage=="Change" ? "Change":"Recovery",baseline);if(evidence==null)return null;
            }
        }
        local summary=this.summary(c,observed.Epoch);if(summary==null)return null;
        local fresh=this.contacts(c);if(fresh==null || fresh.Epoch!=observed.Epoch)return null;
        if(mode!="terminal"){local same=false;foreach(r in fresh.Contacts)if(this.equal(r,selected))same=true;if(!same)return null;}
        return {Epoch=observed.Epoch,Day=c.Day,Profile=row,Contact=mode=="terminal" ? null:this.copy(selected),Evidence=evidence,
            Mode=mode,Summary=summary,Stage=stage};},
    function when(ctx){try{local c=this.capture();return this.target(c,this.key(ctx))!=null;}catch(error){return false;}},
    function prepared(ctx,c){local m=ctx.nativeEvent.m;if(!("NECompanyLife" in m))throw "Company-life scene was not prepared";
        local target=this.target(c,this.key(ctx));this.check(c);
        if(target==null || !this.equal(m.NECompanyLife,target))throw "The prepared company contact or published account changed";return target;},
    function changeText(t){local r=t.Evidence,c=t.Profile.Captain,origin=::World.Flags.get(this.Prefix+"CaptainName"),original=::World.Flags.get(this.Prefix+"PersonUID");
        local lead="The account from day "+t.Profile.ReportDay+" ";
        if(r.Kind=="appointment")return lead+"names "+c.Name+" as captain. \"You can use it,\" he says when you hesitate over the title. At the mention of "+origin+", he shifts the harness to his other shoulder.";
        if(c.PersonUID!=original)lead+="carries "+c.Name+" above the roll where it once had "+origin+". Beneath the appointment, it ";
        if(r.Kind=="work")return lead+"reports the work going badly. The captain waits until you finish asking, then says, \"We have read that part too.\"";
        if(r.Result=="dead" && r.Name!=null)return lead+"records "+r.Name+" as dead. The captain says the name before you can ask how it is spelled.";
        if(r.Result=="escaped" && r.Name!=null)return lead+"records that "+r.Name+" escaped. \"Anything else?\" the captain asks. You shake your head. He has the harness over his shoulder before you can ask a question of your own.";
        return lead+"records a loss without explaining it. \"Did yours say more?\" the captain asks. You tell him it did not.";},
    function tokens(ctx,t){local names=ctx.nativeEvent.m.NESceneNames,row=t.Profile,original=::World.Flags.get(this.Prefix+"CaptainName");
        names.foreign_company <- row.Name;names.foreign_captain <- t.Contact==null ? original:t.Contact.Name;names.foreign_focus <- this.Focus[row.Focus];
        names.company_experience <- "You admit that your own company has had to withdraw "+t.Summary.Withdrawals+" time"+(t.Summary.Withdrawals==1 ? "":"s")+". \"Always sound simple afterwards, do they?\" he asks. You take longer giving the answer than the number.";
        if(t.Stage=="Change")names.company_change_opening <- this.changeText(t);
        if(t.Stage=="End"){
            local fate=t.Mode=="terminal" ? "The report marks the company "+row.Status+" on day "+row.FateDay+". Your man runs a finger down the names, turns the page and comes back. \"And the others?\" There is no answer for every man in the report.":
                "The company mustered again on day "+t.Evidence.Day+". Someone points out their captain, "+row.Captain.Name+", nearby. Your brother lifts the bowl in a half-greeting and hesitates. The earlier losses are still before him on the page.";
            names.company_final_opening <- fate;
            names.company_final_account <- "You choose the notice published on day "+row.ReportDay+". Your brother asks you to pin it flat while he copies the "+(t.Mode=="terminal" ? "news of the company's end":"news that they have mustered again")+". His first attempt runs into the margin. He starts beneath the company name instead.";
            names.company_final_names <- "Your brother writes "+original+" and asks you to read it back."+
                (row.Captain!=null && row.Captain.PersonUID!=::World.Flags.get(this.Prefix+"PersonUID") ? " He puts "+row.Captain.Name+" on a second line.":" He looks through the report for the remaining names.");}
    },
    function prepare(ctx){local S=::NarrativeExpansion.SceneSafety;S.checkCampaign(ctx.nativeEvent);local c=this.capture(),t=this.target(c,this.key(ctx));
        this.check(c);S.checkCampaign(ctx.nativeEvent);if(t==null)throw "No eligible current company account";
        ctx.nativeEvent.m.NECompanyLife <- t;this.tokens(ctx,t);this.prepared(ctx,c);},
    function prompt(ctx,screen=null){local c=this.capture();this.prepared(ctx,c);},
    function experience(ctx){return "NECompanyLife" in ctx.nativeEvent.m && ctx.nativeEvent.m.NECompanyLife.Summary.Withdrawals>0;},
    function preflight(ctx,choice){local c=this.capture(),t=this.prepared(ctx,c),allowed=t.Stage=="Intro" ? ["Listen","Share","Part"]:
        t.Stage=="Change" ? ["Hear","Experience","Leave"]:["Account","Names","Decline"];
        if(allowed.find(choice.ID)==null || choice.ID=="Experience" && !this.experience(ctx))throw "Company-life answer is unavailable";
        ::NarrativeExpansion.SceneSafety.checkCampaign(ctx.nativeEvent);this.check(c);},
    function publish(ctx,c,t,id){local N=::NarrativeExpansion,p=t.Stage+".",provider=N.CrossModPilots.Provider;
        if(!N.CrossModPilots.ProviderAvailable || provider==null){this.put(c,p+"Publication","unavailable");return;}
        this.put(c,p+"Publication","attempted");
        try{local epoch=provider.getContext();this.check(c);if(epoch!=t.Epoch)throw "Company writer changed";
            // Decision is already committed, so revalidate the fixed snapshot directly rather than reopening its eligibility.
            local contacts=this.contacts(c);if(contacts==null || contacts.Epoch!=t.Epoch)throw "Company observation epoch changed";
            if(t.Contact!=null){local same=false;foreach(r in contacts.Contacts)if(this.equal(r,t.Contact))same=true;if(!same)throw "Captain is no longer observed";}
            local row=this.profile(c,t.Profile.CompanyUID,{ID=t.Profile.ReportID,Day=t.Profile.ReportDay},t.Profile.Status);
            if(row==null || !this.equal(row,t.Profile))throw "Published company account is no longer retained";
            local title=t.Stage=="Intro" ? "Names under the banner":t.Stage=="Change" ? "The empty place":"What remains of the company";
            local text=t.Stage=="Intro" ? (id=="Share" ? "Shared six food with ":"Spoke with ")+t.Contact.Name+" of "+row.Name+".":
                t.Stage=="Change" ? "Discussed the report of "+row.Name+" with its current captain, "+t.Contact.Name+".":
                "Kept the report of "+row.Name+" (published day "+row.ReportDay+").";
            if(t.Stage=="End" && id=="Names") {
                local original=c.Flags.get(this.Prefix+"CaptainName"),originalUID=c.Flags.get(this.Prefix+"PersonUID");
                text="Kept the name of "+original;
                if(row.Captain!=null && row.Captain.PersonUID!=originalUID)text+=" and the name of "+row.Captain.Name;
                text+=" in the account of "+row.Name+" (published day "+row.ReportDay+").";
            }
            N.SceneSafety.postflight(ctx);this.check(c);
            local written=provider.recordStory(epoch,{Instance="ne013_company_"+t.Stage.tolower(),Title=title,Text=text,Participants=[]});this.check(c);
            this.put(c,p+"Publication",written==true ? "recorded":"refused");
        }catch(error){if(!this.current(c))throw error;this.put(c,p+"Publication","unconfirmed");}
    },
    function choice(ctx,id){local N=::NarrativeExpansion,c=this.capture(),t=this.prepared(ctx,c),p=t.Stage+".";
        N.SceneSafety.postflight(ctx);this.check(c);
        this.put(c,p+"Decision",id);this.put(c,p+"Day",c.Day);this.put(c,p+"ReportDay",t.Profile.ReportDay);
        if(t.Contact!=null){this.put(c,p+"PersonUID",t.Contact.PersonUID);this.put(c,p+"CaptainName",t.Contact.Name);}
        if(t.Stage=="Intro")foreach(k,v in {CompanyUID=t.Profile.CompanyUID,CompanyName=t.Profile.Name,PersonUID=t.Contact.PersonUID,CaptainName=t.Contact.Name})this.put(c,k,v);
        local accepted=id!="Part" && id!="Leave" && id!="Decline";
        if(accepted)this.publish(ctx,c,t,id);else this.put(c,p+"Publication","not_selected");
    },
    function result(ctx,id){if(!::NarrativeExpansion.SceneSafety.current(ctx.nativeEvent))return;
        local p=this.Prefix+this.key(ctx)+".",f=::World.Flags;
        if(f.get(p+"Decision")!=id || f.get(p+"Publication")=="not_selected")return;
        if(f.get(p+"Publication")!="recorded")ctx.sceneScreen.Text+="\n\nChronicle entry unconfirmed.";}
};
