// NE owns only its five ordinary gateways. Vanilla/special event scheduling delegates unchanged.
local N=::NarrativeExpansion;
N.Director <- {
    Index={}, Buckets={}, Vignettes={}, Frequency="default", VignetteFrequency="default", Composition=true, Settings={},Context=null,Diagnostics={},LastFailure=null,
    function flags(){return ::World.Flags;},
    function day(){return ::World.getTime().Days.tointeger();},
    function ready(){return ::NarrativeExpansion.OldCraft.settled() && !::MSU.Serialization.IsLoading && !::MSU.Serialization.IsSaving;},
    function pending(){local id=this.flags().get("NE010.PendingID");return typeof id=="string" && id.len()>0 ? id:null;},
    function option(key,fallback){return key in this.Settings ? this.Settings[key].getValue():fallback;},
    function definition(id){foreach(row in ::NarrativeExpansion.Registry.Definitions)if(row.ID==id)return row;return null;},
    function legacy(manager,id) {
        if(!(id in this.Index) || this.Index[id].provider=="compositional")return null;
        if(this.Index[id].requires_dcd && !::NarrativeExpansion.HasDossier)return null;
        if(this.Index[id].test_only && !::NarrativeExpansion.TestMode)return null;
        if(!("NEDirectorCache" in manager.m))manager.m.NEDirectorCache <- {};
        local cache=manager.m.NEDirectorCache;
        if(id in cache)return cache[id];
        local meta=this.Index[id];
        local event=null;
        if(meta.provider=="old_craft") {event=::new("scripts/events/ne_old_craft_event");event.configure("road");}
        else if(meta.provider=="artifact") {event=::new("scripts/events/ne_artifact_story_event");event.configure(meta.artifact,meta.artifact_stage);}
        else {local def=this.definition(id);if(def==null)return null;event=::new("scripts/events/ne_narrative_event");event.configure(def);}
        cache[id] <- event;return event;
    },
    function chainDay(meta) {
        if("personal_life" in meta)return "PersonalLives" in ::NarrativeExpansion ? ::NarrativeExpansion.PersonalLives.directorDay(meta.personal_life,meta.personal_stage):null;
        if("company_life" in meta)return "CompanyLives" in ::NarrativeExpansion ? ::NarrativeExpansion.CompanyLives.directorDay(meta.company_life):null;
        if(meta.provider=="artifact")return meta.bucket=="continuation" ? ::NarrativeExpansion.ArtifactStories.day(meta.artifact):null;
        if(meta.provider=="old_craft" && meta.bucket=="continuation") {
            local O=::NarrativeExpansion.OldCraft;
            if(meta.old_craft_stage=="Fish")return O.number("HabitatDay");
            local bro=O.apprentice();return bro==null ? null:this.day()-bro.getDaysWithCompany();
        }
        if(meta.bucket!="continuation" || !("StoryLedger" in ::NarrativeExpansion))return null;
        return ::NarrativeExpansion.StoryLedger.read(this.flags(),meta.chain).Day;
    },
    function metadata(meta) {
        if(meta.provider!="old_craft")return meta;
        local stage=::NarrativeExpansion.OldCraft.road();
        if(stage==null || !(stage in ::NarrativeExpansion.DirectorContent.OldCraftFollowups))return meta;
        local row=clone meta;row.bucket="continuation";row.old_craft_stage <- stage;
        foreach(key,value in ::NarrativeExpansion.DirectorContent.OldCraftFollowups[stage])row[key] <- value;
        row.length="chain";return row;
    },
    function urgent(meta) {local day=this.chainDay(meta);return day!=null && this.day()>day+meta.preferred_after_days;},
    function chainReason(meta) {
        if(meta.bucket!="continuation")return "eligible";
        local N=::NarrativeExpansion,day=this.day(),start=this.chainDay(meta);
        if(meta.provider!="old_craft" && meta.provider!="artifact" && !("personal_life" in meta) && !("company_life" in meta)
            && N.StoryLedger.read(this.flags(),meta.chain).Stage!=meta.chain_stage)return "chain_stage";
        if(start==null)return "chain_date";
        if(start>day)return "personal_life" in meta || "company_life" in meta ? "chain_earliest":"chain_date";
        if("earliest_after_days" in meta && day<start+meta.earliest_after_days)return "chain_earliest";
        if("expires_after_days" in meta && day>start+meta.expires_after_days)return "chain_expired";
        if("blocking" in meta)foreach(block in meta.blocking) {
            if(block=="active_contract" && ::World.Contracts.getActiveContract()!=null)return "chain_active_contract";
            if(block=="escorting" && ::World.State.getEscortedEntity()!=null)return "chain_escorting";
            if(block=="recent_battle" && N.StoryContext.recentBattle(this.Context==null ? N.StoryContext.begin():this.Context,1))return "chain_recent_battle";
        }
        return "eligible";
    },
    function penalty(meta,actors=null) {
        local L=::NarrativeExpansion.DirectorRules,flags=this.flags(),day=this.day(),value=L.spaced(flags,"Family."+meta.family,day,7) ? 1:4;
        if("template" in meta && !L.spaced(flags,"Template."+meta.template,day,14))value*=3;
        if("tags" in meta)foreach(tag in meta.tags)if(!L.spaced(flags,"Tag."+tag,day,7)){value*=2;break;}
        if(actors!=null)foreach(role,bro in actors) {
            local last=bro.getFlags().get("NE010.LastStoryDay");
            if(last!=null && !(typeof last=="bool" && !last)) {
                if(typeof last!="integer" || last<0 || last>day)throw "Invalid story participant date";
                if(day-last<7){value*=2;break;}
            }
        }
        return L.cappedPenalty(value);
    },
    function candidate(meta) {
        local N=::NarrativeExpansion,actors=meta.provider=="compositional" ? N.VignetteRuntime.select(this.Vignettes[meta.id]):null;
        local penalty=this.penalty(meta,actors),weight=N.DirectorRules.weight(meta,this.day(),this.chainDay(meta),penalty),fresh=false;
        if(actors!=null && "freshness" in this.Vignettes[meta.id])fresh=N.StoryContext.condition(this.Context==null ? N.StoryContext.begin():this.Context,this.Vignettes[meta.id].freshness,actors);
        return {Meta=meta,Actors=actors,Penalty=penalty,Fresh=fresh,Weight=weight*(fresh ? 2:1)};
    },
    function reason(meta,manager) {
        local N=::NarrativeExpansion,L=N.DirectorRules,day=this.day(),flags=this.flags();
        if(!this.ready())return "world_not_settled";
        if(meta.test_only && !N.TestMode)return "test_only";
        if(meta.requires_dcd && !N.HasDossier)return "dcd_unavailable";
        if(["event.ne_rival_spacing","event.ne_rival_account","event.ne_rival_bandage"].find(meta.id)!=null
            && L.integer(flags,"Count."+meta.id)>=1)return "observed_rival_admission_used";
        if("requires_company" in meta && meta.requires_company) {
            local ctx=this.Context==null ? N.StoryContext.begin():this.Context,company=N.StoryContext.company(ctx);
            N.StoryContext.check(ctx,this.Context==null);if(company==null)return "company_unavailable";
        }
        local chainReason=this.chainReason(meta);if(chainReason!="eligible")return chainReason;
        local pending=this.pending();if(pending!=null && pending!=meta.id)return "another_story_pending";
        if(pending==null) {
            local urgent=L.urgency(meta,day,this.chainDay(meta))>=3,quiet=L.integer(flags,"QuietUntil");
            if(quiet>day+17)throw "Invalid story quiet period";
            if((!L.spaced(flags,"Last",day,urgent ? 1:N.DirectorContent.GlobalGap)) || !urgent && day<quiet)return "global_cooldown";
            if(!L.spaced(flags,"Bucket."+meta.bucket,day,N.DirectorContent.Buckets[meta.bucket].cooldown_days))return "bucket_cooldown";
            local gap="cooldown_days" in meta ? meta.cooldown_days:0;
            if(!L.spaced(flags,"Story."+meta.id,day,gap))return "story_cooldown";
        }
        if(meta.provider=="compositional") {
            if(!this.option("Composition",this.Composition))return "composition_disabled";
            return N.VignetteRuntime.reason(this.Vignettes[meta.id],pending==meta.id);
        }
        local event=this.legacy(manager,meta.id);if(event==null)return "provider_unavailable";
        if(meta.provider=="old_craft")return N.OldCraft.road()==null ? "chapter_unavailable":"eligible";
        if(meta.provider=="artifact")return N.ArtifactStories.reason(meta);
        return N.Runner.blockReason(event);
    },
    function eligible(bucket,manager,firstOnly=false) {
        local rows=[],N=::NarrativeExpansion,L=N.DirectorRules,previous=this.Context,ctx=N.StoryContext.begin(),evaluated=0;
        this.Context=ctx;
        try {
            foreach(sourceMeta in this.Buckets[bucket]) {
                local meta=this.metadata(sourceMeta);if(meta.bucket!=bucket)continue;
                evaluated++;
                if(this.reason(meta,manager)!="eligible")continue;
                local candidate=this.candidate(meta);rows.push({Meta=meta,Weight=candidate.Weight});if(firstOnly)break;
            }
            N.StoryContext.check(ctx,true);this.Context=previous;
            this.Diagnostics={Bucket=bucket,Evaluated=evaluated,Eligible=rows.len(),ProviderQueries=ctx.Queries,SelectorPools=ctx.Pools.len(),EarlyExit=firstOnly};
            return rows;
        }catch(error){this.Context=previous;throw error;}
    },
    function score(bucket,manager) {
        this.reconcile();
        local rows=this.eligible(bucket,manager,bucket!="continuation");if(rows.len()==0)return 0;
        local urgent=0;foreach(row in rows)if(row.Meta.bucket=="continuation") {
            local stage=::NarrativeExpansion.DirectorRules.urgency(row.Meta,this.day(),this.chainDay(row.Meta));if(stage>urgent)urgent=stage;
        }
        return ::NarrativeExpansion.DirectorRules.gateway(bucket,this.option("Frequency",this.Frequency),this.option("VignetteFrequency",this.VignetteFrequency),urgent);
    },
    function reserve(meta) {
        local flags=this.flags(),L=::NarrativeExpansion.DirectorRules,day=this.day();
        if(this.pending()==meta.id)return;
        local count=L.integer(flags,"Count."+meta.id);if(count==L.Maximum)throw "Director occurrence counter exhausted";
        if(meta.provider=="compositional"){
            if("external_revision" in meta)flags.set("NE010.ExternalRevision",meta.external_revision);
            flags.set("NE010.PendingID",meta.id);flags.set("NE010.Prepared",false);
        }
        flags.set("NE010.Last",day);flags.set("NE010.Bucket."+meta.bucket,day);
        flags.set("NE010.Story."+meta.id,day);flags.set("NE010.Family."+meta.family,day);flags.set("NE010.Count."+meta.id,count+1);
        flags.set("NE010.QuietUntil",day+L.quiet("length" in meta ? meta.length:"standard",::NarrativeExpansion.DirectorContent.GlobalGap));
        if("template" in meta)flags.set("NE010.Template."+meta.template,day);
        if("tags" in meta)foreach(tag in meta.tags)flags.set("NE010.Tag."+tag,day);
        local cursor=L.integer(flags,"RecentCursor")%12;
        flags.set("NE010.RecentID."+cursor,meta.id);flags.set("NE010.RecentDay."+cursor,day);flags.set("NE010.RecentCursor",(cursor+1)%12);
    },
    function explicit(id) {
        if(["event.ne_old_craft_enter","event.ne_third_witness_enter"].find(id)==null)throw "Unknown explicit NE story";
        if(!this.ready())return false;
        this.flags().set("NE010.Last",this.day());
        this.flags().set("NE010.QuietUntil",this.day()+::NarrativeExpansion.DirectorRules.quiet("long",::NarrativeExpansion.DirectorContent.GlobalGap));return true;
    },
    function take(bucket,manager) {
        local flags=this.flags(),epoch=::NarrativeExpansion.SceneSafety.Epoch;
        local rows=this.eligible(bucket,manager);if(rows.len()==0)return null;
        local total=0;foreach(row in rows)total+=row.Weight;
        local row=::NarrativeExpansion.DirectorRules.roll(rows,::Math.rand(1,total)),meta=row.Meta;
        if(this.reason(meta,manager)!="eligible" || this.flags()!=flags || ::NarrativeExpansion.SceneSafety.Epoch!=epoch)return null;
        this.reserve(meta);
        if(meta.provider=="compositional") {
            local event=::new("scripts/events/ne_vignette_event");event.configure(this.Vignettes[meta.id]);return event;
        }
        return this.legacy(manager,meta.id);
    },
    function closed(event,flags,epoch) {
        if(this.flags()!=flags || ::NarrativeExpansion.SceneSafety.Epoch!=epoch || this.pending()!=event.getID())return;
        this.flags().set("NE010.PendingID",false);
    },
    function reconcile() {
        if(!this.ready())return;
        if("ArtifactStories" in ::NarrativeExpansion)::NarrativeExpansion.ArtifactStories.reconcile();
        local id=this.pending();if(id==null)return;
        if("StoryPackRegistry" in ::NarrativeExpansion && ::NarrativeExpansion.StoryPackRegistry.externalID(id)
            && (!(id in this.Vignettes) || this.flags().get("NE010.ExternalRevision") != this.Vignettes[id].external_revision)) {
            local flags=this.flags(),status=flags.get("NE010.Status");
            if(flags.get("NE010.Prepared")==id && status=="started")flags.set("NE010.Status","interrupted");
            else if(flags.get("NE010.Prepared")!=id || ["completed","interrupted"].find(status)==null)flags.set("NE010.Status","abandoned");
            flags.set("NE010.PendingID",false);
            return;
        }
        if(!(id in this.Vignettes))throw "Unknown saved director vignette";
        if(this.flags().get("NE010.Prepared")==id)::NarrativeExpansion.VignetteRuntime.validateSaved(this.Vignettes[id]);
        if(this.flags().get("NE010.Prepared")!=id || !this.option("Composition",this.Composition)
            || ::NarrativeExpansion.VignetteRuntime.savedActors(this.Vignettes[id])==null) {
            this.flags().set("NE010.Status","abandoned");this.flags().set("NE010.PendingID",false);
        }
    },
    function explain(id,manager=null) {
        if(!(id in this.Index))throw "Unknown NE story ID";
        if(manager==null)manager=::World.Events;
        local meta=this.metadata(this.Index[id]),reason=this.reason(meta,manager),chainDay=this.chainDay(meta);
        local details=reason=="eligible" ? this.candidate(meta):null,penalty=details!=null ? details.Penalty:this.penalty(meta),actors=details!=null ? details.Actors:null,people=[];
        if(actors!=null)foreach(role,bro in actors)people.push({Role=role,ID=bro.getID(),Name=::NarrativeExpansion.VignetteRuntime.name(bro)});
        return {ID=id,Bucket=meta.bucket,Authority=meta.authority,Provider=meta.provider,Rarity=meta.rarity,Reason=reason,
            Weight=details==null ? 0:details.Weight,Penalty=penalty,Fresh=details!=null && details.Fresh,Pending=this.pending()==id,ChainDay=chainDay,
            Urgent=this.urgent(meta),UrgencyStage=::NarrativeExpansion.DirectorRules.urgency(meta,this.day(),chainDay),Participants=people,Template=meta.template,Length=meta.length,Tags=meta.tags,
            Effects=meta.provider=="compositional" ? this.Vignettes[id].choices:null,Diagnostics=this.Diagnostics};
    },
    function debugCatalogue(bucket,limit=100) {
        if(!(bucket in this.Buckets) || typeof limit!="integer" || limit<1 || limit>500)throw "Invalid catalogue request";
        local rows=[];foreach(meta in this.Buckets[bucket]){rows.push(this.explain(meta.id));if(rows.len()>=limit)break;}return rows;
    },
    function debugChains() {
        local rows=[];foreach(meta in this.Buckets.continuation){local resolved=this.metadata(meta);if(resolved.bucket=="continuation")rows.push(this.explain(meta.id));}return rows;
    },
    function debugContext(id) {
        if(!(id in this.Vignettes))throw "Context inspection requires a vignette ID";
        local C=::NarrativeExpansion.StoryContext,ctx=C.begin(),actors=C.select(ctx,this.Vignettes[id]),rows=[];
        if(actors!=null)foreach(role,bro in actors) {
            local facts=[];foreach(section in this.Vignettes[id].sections)foreach(v in section.variants)if("when" in v)facts.push({Component=section.id+":"+v.id,Matches=C.condition(ctx,v.when,actors)});
            rows.push({Role=role,NativeID=bro.getID(),Name=::NarrativeExpansion.VignetteRuntime.name(bro),Service=bro.getDaysWithCompany(),Variants=facts});
        }
        C.check(ctx,true);return {Day=ctx.Day,Participants=rows,Counters=ctx.Counters,Facts=ctx.Facts,Memories=ctx.Memories,CompanyEpoch=ctx.CompanyEpoch,ProviderQueries=ctx.Queries};
    },
    function debugSimulate(bucket,count=1000) {
        if(!::NarrativeExpansion.TestMode)throw "Simulation requires an explicit Test package";
        if(!(bucket in this.Buckets) || typeof count!="integer" || count<1 || count>10000)throw "Invalid selection simulation";
        local rows=this.eligible(bucket,::World.Events),total=0,counts={};foreach(row in rows)total+=row.Weight;
        if(total>0)for(local i=0;i<count;i++){local id=::NarrativeExpansion.DirectorRules.roll(rows,::Math.rand(1,total)).Meta.id;counts[id] <- (id in counts ? counts[id]:0)+1;}
        return {StaticEligibility=true,ConsumesOccurrences=false,Draws=count,Eligible=rows.len(),Counts=counts,Diagnostics=this.Diagnostics};
    },
    function debugBenchmark(bucket,iterations=20) {
        if(!::NarrativeExpansion.TestMode)throw "Benchmark requires an explicit Test package";
        if(typeof iterations!="integer" || iterations<1 || iterations>200 || !(bucket in this.Buckets))throw "Invalid benchmark";
        local start=::Time.getRealTimeF(),evaluated=0,queries=0,pools=0;
        for(local i=0;i<iterations;i++){this.eligible(bucket,::World.Events);evaluated+=this.Diagnostics.Evaluated;queries+=this.Diagnostics.ProviderQueries;pools+=this.Diagnostics.SelectorPools;}
        return {LibrarySize=this.Buckets[bucket].len(),Iterations=iterations,Seconds=::Time.getRealTimeF()-start,Evaluated=evaluated,ProviderQueries=queries,SelectorPools=pools};
    },
    function inspectPending() {
        local id=this.pending();if(id==null)return null;
        if(!(id in this.Vignettes))throw "Unknown saved vignette";
        if(this.flags().get("NE010.Prepared")!=id)return {ID=id,Status="preparing"};
        ::NarrativeExpansion.VignetteRuntime.validateSaved(this.Vignettes[id]);
        local participants=[];foreach(i,role in this.Vignettes[id].participants)participants.push({Role=role.id,ID=this.flags().get("NE010.Actor."+i),UID=this.flags().get("NE010.ActorUID."+i)});
        return {ID=id,Status=this.flags().get("NE010.Status"),Choice=this.flags().get("NE010.Choice"),
            Composition=this.flags().get("NE010.Composition"),Body=this.flags().get("NE010.Body"),Context=this.flags().get("NE010.Context"),Participants=participants};
    },
    function debugForce(bucket) {
        if(!::NarrativeExpansion.TestMode)throw "Director forcing requires an explicit Test package";
        if(!(bucket in this.Buckets))throw "Unknown NE bucket";
        if(this.score(bucket,::World.Events)<=0)return false;
        return ::World.Events.fire("event.ne_gateway_"+bucket);
    },
    function debugClearCooldowns() {
        if(!::NarrativeExpansion.TestMode)throw "Director reset requires an explicit Test package";
        this.flags().set("NE010.Last",false);this.flags().set("NE010.QuietUntil",false);
        foreach(bucket,rows in this.Buckets)this.flags().set("NE010.Bucket."+bucket,false);
        foreach(id,meta in this.Index){this.flags().set("NE010.Story."+id,false);this.flags().set("NE010.Family."+meta.family,false);
            this.flags().set("NE010.Template."+meta.template,false);foreach(tag in meta.tags)this.flags().set("NE010.Tag."+tag,false);}
    },
    function debugForceStory(id) {
        if(!::NarrativeExpansion.TestMode)throw "Director forcing requires an explicit Test package";
        if(!(id in this.Index))throw "Unknown NE story ID";
        local bucket=this.metadata(this.Index[id]).bucket,original=this.Buckets[bucket];
        this.Buckets[bucket]=[this.Index[id]];
        try{local result=this.debugForce(bucket);this.Buckets[bucket]=original;return result;}
        catch(error){this.Buckets[bucket]=original;throw error;}
    }
};
foreach(bucket,data in N.DirectorContent.Buckets)N.Director.Buckets[bucket] <- [];
foreach(meta in N.DirectorContent.Stories){N.Director.Index[meta.id] <- meta;N.Director.Buckets[meta.bucket].push(meta);}
N.Director.Buckets.continuation.push(N.Director.Index["event.ne_old_craft_road"]);
foreach(row in N.DirectorContent.Vignettes)N.Director.Vignettes[row.id] <- row;
N.MH.hook("scripts/events/event_manager",function(q) {
    q.create=@(__original)function(){
        if("StoryPackRegistry" in ::NarrativeExpansion)::NarrativeExpansion.StoryPackRegistry.Open=false;
        __original();this.m.NEDirectorCache <- {};
        foreach(bucket,data in ::NarrativeExpansion.DirectorContent.Buckets){local event=::new("scripts/events/ne_story_gateway");event.configure(bucket);this.m.Events.push(event);}
    };
    q.getEvent=@(__original)function(id){local event=__original(id);return event!=null ? event : ::NarrativeExpansion.Director.legacy(this,id);};
    q.clear=@(__original)function(){local result=__original();this.m.NEDirectorCache <- {};return result;};
    q.processInput=@(__original)function(option){local previous=this.m.ActiveEvent,flags=::World.Flags,epoch=::NarrativeExpansion.SceneSafety.Epoch;
        local owned=previous!=null && ::NarrativeExpansion.SceneSafety.current(previous),result=__original(option);
        if(owned && this.m.ActiveEvent==null)::NarrativeExpansion.Director.closed(previous,flags,epoch);return result;};
});
if("SettingsMod" in N) {
    local page=N.SettingsMod.ModSettings.addPage("StoryDirector","Story pacing"),settings=N.Director.Settings;
    settings.Frequency <- page.addEnumSetting("Frequency","default",["low","default","high"],"Story frequency","How often new encounters can interrupt travel.");
    settings.VignetteFrequency <- page.addEnumSetting("VignetteFrequency","default",["sparse","default","frequent"],"Camp stories","How often the company shares a brief moment on the road.");
    settings.Composition <- page.addBooleanSetting("Composition",true,"Varied camp stories","Include the larger pool of short camp scenes and conversations.");
}
