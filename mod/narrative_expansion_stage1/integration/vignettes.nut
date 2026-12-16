// Reviewed finite text components and fixed low-authority effects; works without DCD.
::NarrativeExpansion.VignetteRuntime <- {
    RestSweepDay=null,RestSweepEpoch=null,
    Effects={no_effect=["none",0],mood_small_up=["mood",0.25],mood_small_down=["mood",-0.25],gain_xp_small=["xp",15],
        gain_crowns_small=["crowns",20],lose_crowns_small=["crowns",-20],gain_provisions_small=["provisions",2],lose_provisions_small=["provisions",-2],
        gain_tools_small=["tools",1],lose_tools_small=["tools",-1],gain_medicine_small=["medicine",1],lose_medicine_small=["medicine",-1],gain_ammo_small=["ammo",2],lose_ammo_small=["ammo",-2],rested_one_day=["temporary",1]},
    function flags(){return ::World.Flags;},
    function replace(text,token,value){local out="",at=0;while(true){local next=text.find(token,at);if(next==null)return out+text.slice(at);out+=text.slice(at,next)+value;at=next+token.len();}},
    function name(bro) {
        // Encode display markup while retaining the visible spelling. Composed
        // vignettes never send these values through the native template expander.
        local name=bro.getNameOnly();
        name=this.replace(name,"&","&amp;");name=this.replace(name,"<","&lt;");name=this.replace(name,">","&gt;");
        name=this.replace(name,"[","&#91;");return this.replace(name,"]","&#93;");
    },
    function render(text,names) {
        // One pass: inserted names never become new placeholders or native variables.
        local out="",at=0;
        while(at<text.len()){local start=text.find("{",at);if(start==null)return out+text.slice(at);
            local end=text.find("}",start);if(end==null)throw "Unclosed vignette role";
            local key=text.slice(start+1,end);if(!(key in names))throw "Unknown vignette role";
            out+=text.slice(at,start)+names[key];at=end+1;}
        return out;
    },
    function brothers(){local rows=[];foreach(raw in ::World.getPlayerRoster().getAll()){
        local bro=::NarrativeExpansion.SceneSafety.unwrap(raw);
        if(::NarrativeExpansion.SceneSafety.active(bro) && !bro.isGuest())rows.push(bro);}
        return rows;
    },
    function expireRest() {
        local N=::NarrativeExpansion;
        if(!N.Director.ready())return;
        local day=::World.getTime().Days.tointeger(),epoch=N.SceneSafety.Epoch,flags=this.flags();
        if(this.RestSweepDay==day && this.RestSweepEpoch==epoch)return;
        foreach(bro in this.brothers()) {
            local skills=bro.getSkills();
            if(skills.hasSkill("effects.ne_vignette_rested")) {
                if(!skills.getSkillByID("effects.ne_vignette_rested").current())skills.removeByID("effects.ne_vignette_rested");
                else skills.update();
            }
            if(epoch!=N.SceneSafety.Epoch || flags!=this.flags())return;
        }
        this.RestSweepDay=day;this.RestSweepEpoch=epoch;
    },
    function counter(bro,key){if(!::NarrativeExpansion.HasDossier)return null;return ::Dossier.getCounter(bro,key);},
    function participantUID(bro,create=false) {
        local flags=this.flags(),L=::NarrativeExpansion.DirectorRules,next=L.integer(flags,"NextParticipantUID"),uid=bro.getFlags().get("NE010.ParticipantUID");
        if(uid==null || typeof uid=="bool" && uid==false) {
            if(!create)return null;
            if(next==L.Maximum)throw "Vignette participant identity space exhausted";
            uid=next+1;flags.set("NE010.NextParticipantUID",uid);bro.getFlags().set("NE010.ParticipantUID",uid);return uid;
        }
        if(typeof uid!="integer" || uid<1 || uid>next)throw "Invalid vignette participant identity";
        return uid;
    },
    function context(){local D=::NarrativeExpansion.Director;return D.Context!=null ? D.Context : ::NarrativeExpansion.StoryContext.begin();},
    function select(def) {return ::NarrativeExpansion.StoryContext.select(this.context(),def,::NarrativeExpansion.Director.Context==null);},
    function terrain(kind){return ::NarrativeExpansion.StoryContext.terrain(kind);},
    function savedActors(def) {
        local result={},rows=this.brothers();
        foreach(i,selector in def.participants){local id=this.flags().get("NE010.Actor."+i),uid=this.flags().get("NE010.ActorUID."+i),found=null;
            if(typeof id!="integer" || typeof uid!="integer" || uid<1)return null;
            foreach(bro in rows)if(bro.getID()==id && this.participantUID(bro)==uid)found=bro;
            if(found==null)return null;result[selector.id] <- found;}
        return result;
    },
    function validateSaved(def) {
        local f=this.flags(),status=f.get("NE010.Status"),choice=f.get("NE010.Choice");
        if(f.get("NE010.Prepared")!=def.id || ["prepared","started","completed","interrupted"].find(status)==null)throw "Invalid saved vignette status";
        foreach(key,maximum in {Body=8192,Composition=600,Context=4096}) {
            local value=f.get("NE010."+key);if(typeof value!="string" || value.len()>maximum)throw "Invalid saved vignette "+key;
        }
        local known=false;
        foreach(i,c in def.choices) {
            if(c.id==choice)known=true;
            if(!f.has("NE010.ChoiceAvailable."+i) || typeof f.get("NE010.ChoiceAvailable."+i)!="bool")throw "Invalid saved vignette choice availability";
            foreach(key,maximum in {Label=1024,Result=8192}) {
                local value=f.get("NE010."+key+"."+i);if(typeof value!="string" || value.len()>maximum)throw "Invalid saved vignette choice text";
            }
        }
        if(status=="prepared" ? !(typeof choice=="bool" && !choice):!known)throw "Invalid saved vignette answer";
        if(::NarrativeExpansion.DirectorRules.integer(f,"Count."+def.id)<1)throw "Invalid saved vignette occurrence";
    },
    function reason(def,resuming=false) {
        local N=::NarrativeExpansion,L=N.DirectorRules,flags=this.flags(),day=N.Director.day();
        if(resuming && flags.get("NE010.Prepared")==def.id)return this.savedActors(def)==null ? "saved_participant_unavailable":"eligible";
        if(L.integer(flags,"Count."+def.id)>=def.maximum_occurrences)return "occurrence_limit";
        if(!L.spaced(flags,"Story."+def.id,day,def.cooldown_days))return "story_cooldown";
        local ctx=this.context(),reason=N.StoryContext.requirements(ctx,def.requirements,def.requirement_key);N.StoryContext.check(ctx,N.Director.Context==null);if(reason!="eligible")return reason;
        return this.select(def)==null ? "participants_unavailable":"eligible";
    },
    function variantMatches(variant,actors,ctx=null) {
        if(!("when" in variant))return true;
        local c=variant.when;
        if("counter" in c && ctx==null){local value=this.counter(actors[c.actor],c.counter);return value!=null && value>=c.minimum;}
        return ::NarrativeExpansion.StoryContext.condition(ctx==null ? this.context():ctx,c,actors);
    },
    function compatible(variant,tokens) {
        if("requires_tokens" in variant)foreach(t in variant.requires_tokens)if(!(t in tokens))return false;
        if("excludes_tokens" in variant)foreach(t in variant.excludes_tokens)if(t in tokens)return false;
        return true;
    },
    function prepare(event) {
        local N=::NarrativeExpansion,S=N.SceneSafety,def=event.m.NEVignette,flags=this.flags(),epoch=S.Epoch;
        local saved=flags.get("NE010.Prepared")==def.id && N.Director.pending()==def.id;
        if("external_revision" in def && flags.get("NE010.ExternalRevision")!=def.external_revision)throw "Vignette pack revision changed";
        if(saved)this.validateSaved(def);
        local actors=saved ? this.savedActors(def):this.select(def);if(actors==null)throw "Vignette participants are unavailable";
        if(flags!=this.flags() || epoch!=S.Epoch)throw "Vignette selection changed campaigns";
        event.m.NEActors=actors;S.capture(event);S.checkCampaign(event);
        if(!saved) {
            local names={},body="",composition="",tokens={},ctx=N.StoryContext.begin();
            foreach(i,selector in def.participants){local bro=actors[selector.id];names[selector.id] <- this.name(bro);S.checkCampaign(event);
                flags.set("NE010.Actor."+i,bro.getID());S.checkCampaign(event);local uid=this.participantUID(bro,true);S.checkCampaign(event);
                flags.set("NE010.ActorUID."+i,uid);}
            foreach(section in def.sections) {
                local options=[];foreach(variant in section.variants)if(this.compatible(variant,tokens) && this.variantMatches(variant,actors,ctx))options.push(variant);
                S.checkCampaign(event);if(options.len()==0)throw "Vignette component has no factual variant";
                local variant=options[::Math.rand(0,options.len()-1)];
                if("provides_tokens" in variant)foreach(t in variant.provides_tokens)tokens[t] <- true;
                body+=(body.len()>0 ? "\n\n":"")+this.render(variant.text,names);composition+=(composition.len()>0 ? ",":"")+section.id+":"+variant.id;
            }
            if(body.len()>8192)throw "Vignette rendered body is oversized";
            flags.set("NE010.Body",body);flags.set("NE010.Composition",composition);
            foreach(i,choice in def.choices){local label=this.render(choice.label,names),result=this.render(choice.text,names);
                if(label.len()>1024 || result.len()>8192)throw "Vignette rendered answer is oversized";
                flags.set("NE010.ChoiceAvailable."+i,this.variantMatches(choice,actors,ctx));flags.set("NE010.Label."+i,label);flags.set("NE010.Result."+i,result);}
            N.StoryContext.check(ctx,true);S.checkCampaign(event);
            local facts="";foreach(key,value in ctx.Counters)facts+=key+"="+value+";";
            foreach(key,value in ctx.Facts)facts+=key+"="+(value==null ? "unavailable":value.Day+":"+value.Observed+":"+value.Eligible)+";";
            foreach(key,value in ctx.Memories)facts+=key+"="+value.Day+":"+value.Importance+";";
            if(ctx.CompanyEpoch!=null)facts+="company_epoch="+ctx.CompanyEpoch+";";
            if(facts.len()>4096)throw "Vignette factual receipt is oversized";
            flags.set("NE010.Context",facts);
            flags.set("NE010.Status","prepared");flags.set("NE010.Choice",false);flags.set("NE010.Prepared",def.id);
            foreach(role,bro in actors)bro.getFlags().set("NE010.LastStoryDay",N.Director.day());
        }
        event.m.Title=def.title;event.m.Screens=[{ID="A",Text="[img]"+def.image+"[/img]"+flags.get("NE010.Body"),Image="",List=[],Characters=[],Options=[],
            function start(event){::NarrativeExpansion.VignetteRuntime.prompt(event,this);}}];
        foreach(i,choice in def.choices)event.m.Screens.push(this.resultScreen(i,choice));
    },
    function resource(group){if(group=="crowns")return ::World.Assets.getMoney();if(group=="tools")return ::World.Assets.getArmorParts();
        if(group=="ammo")return ::World.Assets.getAmmo();if(group=="medicine")return ::World.Assets.getMedicine();if(group=="provisions")return ::World.Assets.getFood();return 0;},
    function rawResource(group) {
        if(group=="crowns")return ::World.Assets.getMoney();
        return ::World.Assets.m[group=="tools" ? "ArmorParts":group=="medicine" ? "Medicine":"Ammo"];
    },
    function resourceRoom(group,amount) {
        if(amount<=0 || ["tools","medicine","ammo"].find(group)==null)return;
        // Native getters floor fractional stores; native adders clamp against difficulty/retinue caps.
        local A=::World.Assets,key=group=="tools" ? "ArmorParts":group=="medicine" ? "Medicine":"Ammo";
        local raw=this.rawResource(group),capacity=::Const.Difficulty.MaxResources[A.getEconomicDifficulty()][key]+A.m[key+"MaxAdditional"];
        if((typeof raw!="integer" && typeof raw!="float") || !(raw>=0 && raw<=2147483647)
            || (typeof capacity!="integer" && typeof capacity!="float") || !(capacity>=0 && capacity<=2147483647) || raw+amount>capacity)
            throw "Vignette needs room for the complete resource gain";
    },
    function crowns(before,amount) {
        local plan={Money=before};::NarrativeExpansion.SceneSafety.checkMoney(plan,amount);
    },
    function preflight(event,choice) {
        local S=::NarrativeExpansion.SceneSafety;S.checkCampaign(event);local totals={};
        local choiceIndex=event.m.NEVignette.choices.find(choice);
        if(choiceIndex==null || this.flags().get("NE010.ChoiceAvailable."+choiceIndex)!=true)throw "Vignette choice was not offered";
        if(this.savedActors(event.m.NEVignette)==null)throw "Saved vignette participant identity changed";
        foreach(key,bro in event.m.NEActors)S.checkPreparedActor(event,key);
        foreach(effect in choice.effects){local spec=this.Effects[effect.id],group=spec[0],amount=spec[1];
            if("actor" in effect){S.checkPreparedActor(event,effect.actor);
                if(group=="xp" && event.m.NEActors[effect.actor].getXP()>2147483647-amount)throw "Vignette XP limit reached";}
            if(group=="temporary") {
                local bro=event.m.NEActors[effect.actor],until=bro.getFlags().get("NE010.RestedUntil"),day=::World.getTime().Days.tointeger();
                if(typeof until=="integer" && until>day)throw "Vignette rest is already active";
                if(until!=null && !(typeof until=="bool" && !until) && typeof until!="integer")throw "Invalid vignette rest expiry";
                if(typeof until=="integer" && until<0)throw "Invalid vignette rest expiry";
            }
            if(["crowns","tools","medicine","provisions","ammo"].find(group)!=null){
                local before=group in totals ? totals[group]:this.resource(group);S.checkCampaign(event);
                if((typeof before!="integer" && typeof before!="float") || !(before>=0 && before<=2147483647) || before+amount<0 || before+amount>2147483647)throw "Vignette resource unavailable";
                totals[group] <- before+amount;
                if(group=="crowns")this.crowns(before,amount);
                this.resourceRoom(group,amount);S.checkCampaign(event);
                if(group=="provisions" && amount>0 && !::World.Assets.getStash().hasEmptySlot())throw "Vignette needs a stash slot";
            }
        }
        S.checkCampaign(event);
    },
    function prompt(event,screen) {
        local def=event.m.NEVignette;
        foreach(key,bro in event.m.NEActors)screen.Characters.push(bro.getImagePath());
        if(this.flags().get("NE010.Status")=="prepared")foreach(i,choice in def.choices){
            local available=true;try{this.preflight(event,choice);}catch(error){available=false;}
            if(!available)continue;local choiceID=choice.id;
            screen.Options.push({Text=this.flags().get("NE010.Label."+i),function getResult(event){return choiceID;}});
        }
        if(screen.Options.len()==0)screen.Options.push({Text="Back to the road.",function getResult(event){return 0;}});
    },
    function provisions(event,amount) {
        local S=::NarrativeExpansion.SceneSafety;
        if(amount>0){local food=::new("scripts/items/supplies/bread_item");S.checkCampaign(event);food.setAmount(amount);
            if(!::World.Assets.getStash().hasEmptySlot())throw "Vignette stash slot changed";
            ::World.Assets.getStash().add(food);S.checkCampaign(event);
            if(!S.ownsItem(food))throw "Vignette provisions were not delivered";::World.Assets.updateFood();return;}
        local remaining=-amount;
        foreach(food in clone ::World.Assets.getFoodItems()) {
            S.checkCampaign(event);local available=food.getAmount(),used=available<remaining ? available:remaining;
            food.setAmount(available-used);S.checkCampaign(event);remaining-=used;
            if(food.getAmount()<=0)::World.Assets.getStash().remove(food);if(remaining<=0)break;
        }
        if(remaining>0)throw "Vignette provisions changed during payment";::World.Assets.updateFood();
    },
    function apply(event,effect,screen) {
        local spec=this.Effects[effect.id],group=spec[0],amount=spec[1],bro="actor" in effect ? event.m.NEActors[effect.actor]:null;
        local resource=["crowns","tools","medicine","ammo"].find(group)!=null,before=resource ? this.rawResource(group):null;
        if(resource){this.resourceRoom(group,amount);if(group=="crowns")this.crowns(before,amount);::NarrativeExpansion.SceneSafety.checkCampaign(event);}
        if(group=="mood"){if(amount>0)bro.improveMood(amount,"A moment on the road");else bro.worsenMood(-amount,"A moment on the road");}
        else if(group=="xp")bro.addXP(amount);
        else if(group=="crowns")::World.Assets.addMoney(amount);
        else if(group=="tools")::World.Assets.addArmorParts(amount);
        else if(group=="medicine")::World.Assets.addMedicine(amount);
        else if(group=="ammo")::World.Assets.addAmmo(amount);
        else if(group=="temporary") {
            bro.getFlags().set("NE010.RestedUntil",::World.getTime().Days.tointeger()+1);
            if(!bro.getSkills().hasSkill("effects.ne_vignette_rested"))bro.getSkills().add(::new("scripts/skills/effects/ne_vignette_rested_effect"));
            bro.getSkills().update();
        }
        else if(group=="provisions")this.provisions(event,amount);
        ::NarrativeExpansion.SceneSafety.checkCampaign(event);
        if(resource){local delta=this.rawResource(group)-before-amount;if(delta< -0.0001 || delta>0.0001)throw "Vignette resource effect did not complete exactly";}
        if(group!="none"){
            local text=group=="mood" ? this.name(bro)+::Const.MoodStateEvent[bro.getMoodState()]
                :(bro!=null ? this.name(bro)+": ":"")+amount+" "+group;
            ::NarrativeExpansion.BB.notice(screen,::NarrativeExpansion.BB.resultIcon(group,bro),text);
        }
    },
    function choose(event,index,choice,screen) {
        local S=::NarrativeExpansion.SceneSafety,flags=this.flags();S.checkCampaign(event);
        if(flags.get("NE010.Prepared")!=event.m.NEVignette.id || ::NarrativeExpansion.Director.pending()!=event.m.NEVignette.id)throw "Vignette instance changed";
        if("external_revision" in event.m.NEVignette && flags.get("NE010.ExternalRevision")!=event.m.NEVignette.external_revision)
            throw "Vignette pack revision changed";
        local status=flags.get("NE010.Status");
        if(status=="completed" && flags.get("NE010.Choice")==choice.id)return;
        if(status!="prepared")throw "Vignette answer is already consumed or interrupted";
        this.preflight(event,choice);
        flags.set("NE010.Status","started");flags.set("NE010.Choice",choice.id);
        try {
            foreach(effect in choice.effects){S.checkCampaign(event);if("actor" in effect)S.checkPreparedActor(event,effect.actor);
                this.apply(event,effect,screen);S.checkCampaign(event);foreach(key,bro in event.m.NEActors)S.checkPreparedActor(event,key);}
            flags.set("NE010.Status","completed");
        }catch(error){if(S.current(event))flags.set("NE010.Status","interrupted");throw error;}
    },
    function resultScreen(index,choice) {
        return {ID=choice.id,Text="",Image="",List=[],Characters=[],Options=[{Text="Back to the road.",function getResult(event){return 0;}}],
            function start(event){local V=::NarrativeExpansion.VignetteRuntime;
                try{V.choose(event,index,choice,this);this.Text="[img]"+event.m.NEVignette.image+"[/img]"+V.flags().get("NE010.Result."+index);}
                catch(error){this.Text="The moment passes. An interrupted answer is not repeated; effects already carried out remain.";::NarrativeExpansion.BB.log("VIGNETTE_INTERRUPTED "+error);}
            }};
    }
};
// Native skill onNewDay is tied to payroll after 08:00. Calendar expiry must
// also refresh cached properties at the actual day boundary and after reload.
::NarrativeExpansion.MH.hook("scripts/states/world_state",function(q){
    q.onUpdate=@(__original)function(){local result=__original();::NarrativeExpansion.VignetteRuntime.expireRest();return result;};
});
