// Three finite conversations. Current encounters belong to DCP; NE owns only its answer.
::NarrativeExpansion.ObservedRivals <- {
    IDs=["event.ne_rival_spacing","event.ne_rival_account","event.ne_rival_bandage"],
    LastDay="NE0115.Rival.LastDecisionDay",
    function owns(id){return this.IDs.find(id)!=null;},
    function key(ctx){local id=ctx.nativeEvent.m.NEDefinition.ID;if(!this.owns(id))throw "Unknown observed-rival scene";return id.slice("event.ne_".len());},
    function prefix(key){return "NE0115.Rival."+key+".";},
    function capture(){return {Flags=::World.Flags,Epoch=::NarrativeExpansion.SceneSafety.Epoch,Assets=::World.Assets,
        World=::NarrativeExpansion.SceneSafety.unwrap(::World.State),Day=::World.getTime().Days.tointeger(),
        CompanyAPI="CompanyProfile" in getroottable() ? ::CompanyProfile:null};},
    function current(c){return c.Flags==::World.Flags && c.Epoch==::NarrativeExpansion.SceneSafety.Epoch && c.Assets==::World.Assets
        && c.World==::NarrativeExpansion.SceneSafety.unwrap(::World.State) && c.Day==::World.getTime().Days.tointeger()
        && c.CompanyAPI==("CompanyProfile" in getroottable() ? ::CompanyProfile:null);},
    function check(c){if(!this.current(c))throw "Observed-rival campaign/day changed";},
    function put(c,key,value){this.check(c);c.Flags.set(key,value);this.check(c);},
    function integer(v){return typeof v=="integer" && v>=0 && v<=2147483647;},
    function text(v,limit=96){return typeof v=="string" && v.len()>0 && v.len()<=limit;},
    function absent(v){return v==null || typeof v=="bool" && !v;},
    function gap(c){local day=c.Flags.get(this.LastDay);
        return day==null || day==false || this.integer(day) && day<=c.Day && c.Day-day>=12;},
    function publicReady(){local r=getroottable();return "CompanyProfile" in r && ::CompanyProfile.APIVersion==1
        && "getObservedEncounters" in ::CompanyProfile && typeof ::CompanyProfile.getObservedEncounters=="function"
        && ::CompanyProfile.hasCapability("company_observed_encounters_v1");},
    function observations(c){
        if(!this.publicReady())return null;
        local value=::CompanyProfile.getObservedEncounters();this.check(c);
        if(value==null || !this.integer(value.Epoch) || value.Day!=c.Day || typeof value.Rows!="array" || value.Rows.len()>4)return null;
        local previous=0;
        foreach(row in value.Rows){
            if(!this.integer(row.UID) || row.UID<=previous || !this.text(row.Charter) || !this.text(row.Name)
                || typeof row.Banner!="string" || row.Banner.len()>160 || typeof row.Peaceful!="bool")return null;
            previous=row.UID;
        }
        return value;
    },
    function destroyed(c,living,saved=null){
        if(!::CompanyProfile.hasCapability("regional_companies_v1"))return null;
        local report=null,found=null;
        for(local page=0;page<3;page++){
            local value=::CompanyProfile.getCompanies(page,"destroyed");this.check(c);
            if(value==null || !this.integer(value.ReportID) || value.ReportID<1 || !this.integer(value.Day) || value.Day>c.Day
                || typeof value.Rows!="array" || value.Rows.len()>25 || !this.integer(value.Total) || value.Total>64)return null;
            if(report!=null && report!=value.ReportID)return null;report=value.ReportID;
            foreach(row in value.Rows)if(row.Status=="destroyed" && row.PlayerCredit==true && this.integer(row.UID) && row.UID>1 && row.UID!=living){
                if(!this.text(row.Name) || !this.integer(row.FateDay) || row.FateDay>value.Day || !this.integer(row.Registered)
                    || !this.text(row.Owner,80) || !this.text(row.Kind) || !this.text(row.Source,160))continue;
                local candidate={UID=row.UID,Name=row.Name,ReportID=value.ReportID,ReportDay=value.Day,FateDay=row.FateDay,
                    Registered=row.Registered,Owner=row.Owner,Kind=row.Kind,Source=row.Source};
                if(saved!=null){local equal=true;foreach(k,v in saved)if(!(k in candidate) || candidate[k]!=v)equal=false;
                    if(equal)found=candidate;
                }else if(found==null || candidate.UID<found.UID)found=candidate;
            }
            if((page+1)*25>=value.Total)break;
        }
        return found;
    },
    function savedReport(flags,p){local out={};
        foreach(key in ["UID","Name","ReportID","ReportDay","FateDay","Registered","Owner","Kind","Source"]){
            local value=flags.get(p+"Destroyed."+key);if(value==null || value==false)return null;out[key] <- value;}
        return out;
    },
    function target(c,key){
        local p=this.prefix(key),rows=this.observations(c);if(rows==null)return null;
        local uid=c.Flags.get(p+"LivingUID"),charter=c.Flags.get(p+"LivingCharter"),found=null;
        foreach(row in rows.Rows)if(row.Peaceful && (uid==null || uid==false ? key!="rival_spacing" || row.Charter=="pale_sashes":row.UID==uid && row.Charter==charter)){
            if(found==null || key=="rival_account" && row.Charter=="iron_measure" && found.Charter!="iron_measure")found=row;
        }
        if(found==null)return null;
        local dead=null;if(key=="rival_account"){
            local saved=uid==null || uid==false ? null:this.savedReport(c.Flags,p);if(uid!=null && uid!=false && saved==null)return null;
            dead=this.destroyed(c,found.UID,saved);if(dead==null)return null;
        }
        local summary=::CompanyProfile.getSummary();this.check(c);
        if(summary==null || summary.Epoch!=rows.Epoch || !this.text(summary.Name))return null;
        // The producer reacquires the current native binding after the other public reads.
        local fresh=this.observations(c);if(fresh==null || fresh.Epoch!=rows.Epoch)return null;
        local still=false;foreach(row in fresh.Rows)if(row.UID==found.UID && row.Charter==found.Charter && row.Peaceful)still=true;
        return still ? {Living=found,Destroyed=dead,PlayerName=summary.Name,CompanyEpoch=rows.Epoch}:null;
    },
    function preparedTarget(ctx,c,key){
        local m=ctx.nativeEvent.m;
        if(!("NERivalObservation" in m) || m.NERivalObservation==null)throw "The observed-company scene was not prepared";
        local prepared=m.NERivalObservation;
        if(prepared.Day!=c.Day)throw "The prepared observation day changed";
        local target=this.target(c,key);this.check(c);
        if(target==null || target.CompanyEpoch!=prepared.Epoch || target.Living.UID!=prepared.UID
            || target.Living.Charter!=prepared.Charter)throw "The prepared company observation changed";
        return target;
    },
    function bandage(){
        foreach(item in ::World.Assets.getStash().getItems())if(item!=null && item.getID()=="accessory.bandage")return item;
        return null;
    },
    function when(ctx){
        local c=this.capture(),key=this.key(ctx),p=this.prefix(key);
        if(!this.absent(c.Flags.get(p+"Decision")) || !this.absent(c.Flags.get(p+"NativeAttempt")) || !this.gap(c))return false;
        try{local target=this.target(c,key);if(target==null)return false;
            local item=key=="rival_bandage" ? this.bandage():true;this.check(c);return item!=null;
        }catch(error){return false;}
    },
    function prepare(ctx){
        local N=::NarrativeExpansion;N.SceneSafety.checkCampaign(ctx.nativeEvent);
        local c=this.capture(),key=this.key(ctx),p=this.prefix(key),target=this.target(c,key);
        N.SceneSafety.checkCampaign(ctx.nativeEvent);this.check(c);if(target==null)throw "The exact observed company is unavailable";
        if(c.Flags.get(p+"LivingUID")==null || c.Flags.get(p+"LivingUID")==false){
            foreach(k,v in {LivingUID=target.Living.UID,LivingCharter=target.Living.Charter,LivingName=target.Living.Name,
                ObservationEpoch=target.CompanyEpoch,ObservationDay=c.Day,PlayerName=target.PlayerName})this.put(c,p+k,v);
            if(target.Destroyed!=null)foreach(k,v in target.Destroyed)this.put(c,p+"Destroyed."+k,v);
        }
        ctx.nativeEvent.m.NESceneNames.living_company <- c.Flags.get(p+"LivingName");
        ctx.nativeEvent.m.NESceneNames.player_company <- c.Flags.get(p+"PlayerName");
        if(key=="rival_account")ctx.nativeEvent.m.NESceneNames.destroyed_company <- c.Flags.get(p+"Destroyed.Name");
        // Saved observations are provenance. Only this native opening is bound
        // to the current producer epoch/day; a genuine fresh prepare reacquires it.
        ctx.nativeEvent.m.NERivalObservation <- {Epoch=target.CompanyEpoch,Day=c.Day,UID=target.Living.UID,Charter=target.Living.Charter};
        this.preparedTarget(ctx,c,key);
    },
    function preflight(ctx,choice){
        local N=::NarrativeExpansion,c=this.capture(),key=this.key(ctx),p=this.prefix(key),id=choice.ID;
        N.SceneSafety.checkCampaign(ctx.nativeEvent);
        local allowed=key=="rival_spacing" ? ["Introduce","KeepMoving"]:key=="rival_account" ? ["Confirm","Leave"]:["Give","Keep"];
        if(allowed.find(id)==null || !this.absent(c.Flags.get(p+"Decision")) || !this.absent(c.Flags.get(p+"NativeAttempt"))
            || !this.gap(c))throw "The observed-company answer is no longer available";
        this.preparedTarget(ctx,c,key);
        this.check(c);N.SceneSafety.checkCampaign(ctx.nativeEvent);
        if(key=="rival_bandage" && this.bandage()==null)throw "No ordinary stash bandage remains";this.check(c);
        if(key=="rival_bandage" && id=="Give")ctx.nativeEvent.m.NERivalBandage <- this.itemPlan(ctx,c);
    },
    function authority(ctx,plan){
        local S=::NarrativeExpansion.SceneSafety;this.check(plan.Campaign);S.checkCampaign(ctx.nativeEvent);
        if(::World.Assets.getStash()!=plan.Stash)throw "Bandage stash owner changed";
        this.check(plan.Campaign);
        local owner=S.rosterOwner(::World.getPlayerRoster(),::World.getPlayerRoster);
        if(!S.sameRosterOwner(owner,plan.Roster))throw "Bandage roster owner changed";
        local rows=::World.getPlayerRoster().getAll();this.check(plan.Campaign);
        if(rows.len()!=plan.People.len())throw "Bandage company membership changed";
        foreach(person in plan.People){local found=false;
            foreach(raw in rows)if(S.unwrap(raw)==person.Actor)found=true;
            if(!found || !S.active(person.Actor) || person.Actor.getFlags()!=person.Flags)throw "Bandage company actor changed";
            this.check(plan.Campaign);
        }
        foreach(role,value in ctx.nativeEvent.m.NESceneActors){S.checkPreparedActor(ctx.nativeEvent,role);this.check(plan.Campaign);}
        S.checkCampaign(ctx.nativeEvent);this.check(plan.Campaign);
    },
    function itemRow(item,owner){return {Item=item,Owner=owner,Flags=item.getFlags(),Handle=item.getInstanceID(),ID=item.getID(),Class=item.ClassNameHash};},
    function inventory(ctx,plan){
        this.authority(ctx,plan);local stash=[],all=[];
        foreach(item in plan.Stash.getItems())if(item!=null){local row=this.itemRow(item,plan.Stash);this.authority(ctx,plan);stash.push(row);all.push(row);}
        foreach(person in plan.People)foreach(item in person.Actor.getItems().getAllItems())if(item!=null){
            local row=this.itemRow(item,person.Actor);this.authority(ctx,plan);all.push(row);}
        foreach(item in ::World.Assets.getOverflowItems())if(item!=null){local row=this.itemRow(item,"overflow");this.authority(ctx,plan);all.push(row);}
        this.authority(ctx,plan);return {Stash=stash,All=all};
    },
    function sameItem(a,b){return a.Item==b.Item && a.Owner==b.Owner && a.Flags==b.Flags && a.Handle==b.Handle && a.ID==b.ID && a.Class==b.Class;},
    function sameItems(before,after,removed=null){
        local expected=[],skipped=false;
        foreach(row in before){if(removed!=null && row.Item==removed && !skipped){skipped=true;continue;};expected.push(row);}
        if(removed!=null && !skipped)return false;
        if(expected.len()!=after.len())return false;local used={};
        foreach(row in expected){local found=false;foreach(i,other in after)if(!(i in used) && this.sameItem(row,other)){used[i] <- true;found=true;break;};if(!found)return false;}
        return true;
    },
    function itemPlan(ctx,c){
        local S=::NarrativeExpansion.SceneSafety,plan={Campaign=c,Stash=::World.Assets.getStash(),Roster=S.rosterOwner(::World.getPlayerRoster(),::World.getPlayerRoster),People=[]};
        this.check(c);if(plan.Roster==null)throw "Bandage roster authority unavailable";
        foreach(raw in ::World.getPlayerRoster().getAll()){local actor=S.unwrap(raw);plan.People.push({Actor=actor,Flags=actor.getFlags()});this.check(c);}
        this.authority(ctx,plan);local item=this.bandage();this.authority(ctx,plan);
        if(item==null)throw "No ordinary stash bandage remains";
        plan.Selected <- this.itemRow(item,plan.Stash);this.authority(ctx,plan);
        if(!this.text(plan.Selected.Handle,128))throw "Native bandage handle unavailable";
        plan.Before <- this.inventory(ctx,plan);return plan;
    },
    function settle(ctx,c,key,id){
        local p=this.prefix(key);::NarrativeExpansion.SceneSafety.checkCampaign(ctx.nativeEvent);this.check(c);
        this.put(c,p+"Decision",id);this.put(c,p+"DecisionDay",c.Day);this.put(c,this.LastDay,c.Day);
        this.put(c,p+"Presentation","full");
        this.put(c,ctx.nativeEvent.m.NEDefinition.StatePrefix+".Pending",false);
    },
    function give(ctx,c,key,id){
        local p=this.prefix(key);if(!("NERivalBandage" in ctx.nativeEvent.m))throw "Exact bandage plan unavailable";
        local plan=ctx.nativeEvent.m.NERivalBandage;this.authority(ctx,plan);
        this.preparedTarget(ctx,c,key);this.authority(ctx,plan);
        local before=this.inventory(ctx,plan);
        if(!this.sameItems(plan.Before.Stash,before.Stash) || !this.sameItems(plan.Before.All,before.All))throw "The exact bandage inventory changed";
        local selected=plan.Selected,found=false;foreach(row in before.Stash)if(this.sameItem(row,selected))found=true;
        if(!found)throw "The original ordinary stash bandage changed";
        this.put(c,p+"NativeAttempt","attempted");this.put(c,p+"NativeHandle",selected.Handle);this.put(c,p+"NativeClass",selected.Class);
        this.preparedTarget(ctx,c,key);this.authority(ctx,plan);
        local returned=null,threw=false;
        try{returned=plan.Stash.remove(selected.Item);}catch(error){threw=true;}
        // The callback may already have removed the item, moved it into a bag or loaded a campaign.
        // Read back only with the original authority; never compensate or retry.
        this.authority(ctx,plan);local after=this.inventory(ctx,plan);
        local stillOwned=false;foreach(row in after.All)if(row.Item==selected.Item)stillOwned=true;
        local removed=!stillOwned && this.sameItems(before.Stash,after.Stash,selected.Item) && this.sameItems(before.All,after.All,selected.Item);
        if(removed && (threw || returned==selected.Item)){
            this.put(c,p+"NativeAttempt","verified");this.put(c,p+"GiftVerified",true);
            this.settle(ctx,c,key,id);return;
        }
        local unchanged=this.sameItems(before.Stash,after.Stash) && this.sameItems(before.All,after.All);
        this.put(c,p+"NativeAttempt",unchanged ? "refused":"unknown");
        throw unchanged ? "The bandage handover was refused":"The native bandage handover could not be verified";
    },
    function publish(ctx,c,key){
        local N=::NarrativeExpansion,p=this.prefix(key),provider=N.CrossModPilots.Provider;
        if(!N.CrossModPilots.ProviderAvailable || provider==null){this.put(c,p+"Publication","unavailable");return;}
        this.put(c,p+"Publication","attempted");
        try{
            local target=this.preparedTarget(ctx,c,key);
            local epoch=provider.getContext();this.check(c);if(epoch==null || epoch!=target.CompanyEpoch)throw "Company writer is not current";
            local uid=c.Flags.get(p+"LivingUID"),instance=key+"_"+uid,text="",title="";
            if(key=="rival_spacing"){title="A name across the fire";text="Introduced the company to "+c.Flags.get(p+"LivingName")+".";}
            else if(key=="rival_account"){
                instance+="_"+c.Flags.get(p+"Destroyed.UID")+"_"+c.Flags.get(p+"Destroyed.ReportID");title="Before the news goes round";
                text=c.Flags.get(p+"PlayerName")+" acknowledged the reported defeat of "+c.Flags.get(p+"Destroyed.Name")+", in conversation with "+c.Flags.get(p+"LivingName")+".";
            }else{title="One clean bandage";text="Gave one clean bandage to a member of "+c.Flags.get(p+"LivingName")+".";}
            N.SceneSafety.postflight(ctx);this.check(c);
            this.preparedTarget(ctx,c,key);
            local written=provider.recordStory(epoch,{Instance=instance,Title=title,Text=text,Participants=[]});this.check(c);
            this.put(c,p+"Publication",written==true ? "recorded":"refused");
        }catch(error){
            if(!this.current(c))throw error;
            this.put(c,p+"Publication","unconfirmed");this.put(c,p+"Presentation","receipt");
            N.BB.log("OBSERVED_RIVAL publication unconfirmed="+error);
        }
    },
    function choice(ctx,id){
        local c=this.capture(),key=this.key(ctx),p=this.prefix(key);::NarrativeExpansion.SceneSafety.checkCampaign(ctx.nativeEvent);
        if(!this.absent(c.Flags.get(p+"Decision")))throw "Observed-rival answer already settled";
        if(!this.gap(c))throw "The exact observed-company context changed";
        this.preparedTarget(ctx,c,key);this.check(c);
        if(key=="rival_bandage" && id=="Keep" && this.bandage()==null)throw "No ordinary stash bandage remains";
        ::NarrativeExpansion.SceneSafety.postflight(ctx);this.check(c);
        if(key=="rival_bandage" && id=="Give")this.give(ctx,c,key,id);
        else {this.preparedTarget(ctx,c,key);this.settle(ctx,c,key,id);}
        // Every local irreversible effect/decision is retained before public work.
        local accepted=id=="Introduce" || id=="Confirm" || id=="Give";
        if(accepted)this.publish(ctx,c,key);else this.put(c,p+"Publication","not_selected");
    },
    function result(flags,key,id){
        local p=this.prefix(key);if(flags.get(p+"Decision")!=id || flags.get(p+"Publication")=="not_selected")return "";
        return flags.get(p+"Publication")=="recorded" ? "":"Chronicle entry unconfirmed.";
    },
    function render(ctx,id){
        if(!::NarrativeExpansion.SceneSafety.current(ctx.nativeEvent))return;
        local key=this.key(ctx),flags=::World.Flags,p=this.prefix(key);
        if(flags.get(p+"Decision")==id && flags.get(p+"Presentation")!="full"){
            local end=ctx.sceneScreen.Text.find("[/img]"),image=end==null ? "":ctx.sceneScreen.Text.slice(0,end+6);
            ctx.sceneScreen.Text=image+(flags.get(p+"GiftVerified")==true ? "Bandage delivered. Chronicle entry unconfirmed.":"Conversation ended. Chronicle entry unconfirmed.");
            return;
        }
        local addition=this.result(flags,key,id);
        if(addition!="")ctx.sceneScreen.Text+="\n\n"+addition;
    },
    function failedScreen(event,screen){
        if(!this.owns(event.m.NEDefinition.ID))return false;
        local current=::NarrativeExpansion.SceneSafety.current(event),key=event.m.NEDefinition.Scene.Schedule.key,p=this.prefix(key),text="The old conversation is no longer current.";
        if(current){local flags=::World.Flags,gift=flags.get(p+"GiftVerified")==true,attempt=flags.get(p+"NativeAttempt"),decision=flags.get(p+"Decision");
            if(gift)text="Bandage delivered. Chronicle entry unconfirmed.";
            else if(attempt=="attempted" || attempt=="unknown")text="The handover could not be confirmed. You do not hand over another bandage.";
            else if(typeof decision=="string")text="Conversation ended. Chronicle entry unconfirmed.";
            else text=key=="rival_bandage" ? "The exchange ends before a bandage is handed over. No company entry is made.":"The exchange ends before an answer is settled. No company entry is made.";
        }
        local end=screen.Text.find("[/img]"),image=end==null ? "":screen.Text.slice(0,end+6);
        screen.Text=image+text;screen.Options[0].Text="Back to the road.";return true;
    }
};
