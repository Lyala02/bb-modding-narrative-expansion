// Native operations and supported Dossier API calls stay at this boundary.
// Fixed once-company scenes; thin public eligibility reads, no relationship graph.
::NarrativeExpansion.Reactions <- {
    SpacingDays=7,LastDayKey="NE.DeedReactions.LastDisplayedDay",Maximum=2147483647,Epoch=0,
    kinds=["survival","arena","service","first_kill","withdrawals","champion","veteran","kraken"],
    function advanceEpoch(){this.Epoch++;},
    function unwrap(value) {
        if(typeof value=="weakref")return this.unwrap(value.ref());
        if(typeof value=="instance" && "WeakTableRef" in getroottable() && value instanceof ::WeakTableRef)return this.unwrap(value.get());
        return typeof value=="table" ? value : null;
    },
    function active(bro) {
        bro=this.unwrap(bro);if(bro==null)return false;
        local alive=null;try{alive=bro.isAlive;}catch(error){}
        if(typeof alive!="function" || !alive.call(bro))return false;
        foreach(candidate in ::World.getPlayerRoster().getAll())if(this.unwrap(candidate)==bro)return true;
        return false;
    },
    function settled() {
        if("Tactical" in getroottable() && "State" in ::Tactical && ::Tactical.State!=null)return false;
        if(!("World" in getroottable()) || !("State" in ::World))return false;
        local state=this.unwrap(::World.State);
        if(state==null)return false;
        // Native BB instances delegate script methods to their prototype.
        // Own-slot membership silently excludes a valid settled world state.
        try {return typeof state.getCombatStartTime=="function" && state.getCombatStartTime()==0;}
        catch(error){return false;}
    },
    function displayedDay(){return ::World.getTime().Days;},
    function spaced() {
        local previous=::World.Flags.get(this.LastDayKey);
        return typeof previous!="integer" || this.displayedDay()-previous>=this.SpacingDays;
    },
    function money() {
        local value=::World.Assets.getMoney();
        // Vanilla restores Money with readF32. Accept exact whole crowns without
        // changing the native balance; fractional/unsafe values stay invalid.
        if(typeof value=="float" && value>=0.0 && value<2147483648.0){
            local whole=value.tointeger();if(whole.tofloat()==value)value=whole;
        }
        if(typeof value!="integer" || value<0 || value>this.Maximum)throw "Invalid native company crowns";
        return value;
    },
    function nearArena() {
        // The arena is a native settlement building; proximity is three tiles.
        local player=::World.State.getPlayer();
        foreach(settlement in ::World.EntityManager.getSettlements())
            if(settlement.hasBuilding("building.arena") && player.getTile().getDistanceTo(settlement.getTile())<=3)return true;
        return false;
    },
    function proof(bro,kind) {
        bro=this.unwrap(bro);
        if(!this.settled() || !this.active(bro) || this.kinds.find(kind)==null)return null;
        if(["first_kill","withdrawals","champion","veteran","kraken"].find(kind)!=null) {
            local ids={first_kill="first_lifetime_kill",withdrawals="company_retreats",champion="champions_bane",veteran="veteran",kraken="leviathans_bane"};
            local fact=::Dossier.getEligibility(bro,ids[kind]);
            if(typeof fact!="table" || !("Eligible" in fact) || fact.Eligible!=true)return null;
            if(kind=="veteran")return bro.getDaysWithCompany()>10 && this.newcomer(bro)!=null ? ids[kind] : null;
            // The precise company-withdrawal total proves status even if its threshold date is unknown.
            if(kind=="withdrawals")return "Source" in fact && fact.Source=="observed" && "Value" in fact && fact.Value>=3 ? ids[kind] : null;
            if(!("Observed" in fact) || fact.Observed!=true)return null;
            if(kind=="champion")return "Data" in fact && typeof fact.Data=="table" && "enemy" in fact.Data
                && typeof fact.Data.enemy=="string" && fact.Data.enemy.len()>0 ? ids[kind] : null;
            if(!("Day" in fact) || typeof fact.Day!="integer" || fact.Day<=0)return null;
            local elapsed=this.displayedDay()-fact.Day;
            return elapsed>=2 && elapsed<=(kind=="kraken" ? 30 : 14) ? ids[kind] : null;
        }
        if(kind=="service") {
            local days=bro.getDaysWithCompany();
            if(["integer","float"].find(typeof days)==null || days<100 || days>110 || days!=days.tointeger())return null;
            return ::Dossier.hasMilestone(bro,"old_guard") ? "old_guard" : null;
        }
        if(kind=="arena" && !this.nearArena())return null;
        local found=null,latest=-1;
        foreach(medal in ::Dossier.getMilestones(bro)) {
            if(kind=="arena" && ["arena_champion","arena_legend"].find(medal.ID)!=null)found=medal.ID;
            if(kind=="survival" && ["survivor","twice_born"].find(medal.ID)!=null && medal.Source=="observed"
                && typeof medal.Day=="integer" && medal.Day>0) {
                local elapsed=this.displayedDay()-medal.Day;
                if(elapsed>=2 && elapsed<=14 && medal.Day>latest){found=medal.ID;latest=medal.Day;}
            }
        }
        return found;
    },
    function first(kind) {
        if(!this.settled() || !this.spaced())return null;
        foreach(candidate in ::World.getPlayerRoster().getAll()) {
            local bro=this.unwrap(candidate);
            if(this.proof(bro,kind)!=null)return bro;
        }
        return null;
    },
    function witness(primary,offset) {
        primary=this.unwrap(primary);if(primary==null || !this.active(primary))return null;
        local others=[];
        foreach(candidate in ::World.getPlayerRoster().getAll()) {
            local bro=this.unwrap(candidate);if(bro!=primary && this.active(bro))others.push(bro);
        }
        // Stable native roster order breaks equal-service ties.
        for(local i=1;i<others.len();i++) {
            local value=others[i],j=i;
            while(j>0 && value.getDaysWithCompany()>others[j-1].getDaysWithCompany()) {
                others[j]=others[j-1];j--;
            }
            others[j]=value;
        }
        return offset>=0 && offset<others.len() ? others[offset] : null;
    },
    function isNewcomer(primary,bro) {
        if(!this.active(primary) || !this.active(bro) || bro==primary)return false;
        local days=bro.getDaysWithCompany();
        return ["integer","float"].find(typeof days)!=null && days>=0 && days<=10 && days<primary.getDaysWithCompany();
    },
    function newcomer(primary) {
        primary=this.unwrap(primary);if(!this.active(primary))return null;
        local selected=null;
        foreach(candidate in ::World.getPlayerRoster().getAll()) {
            local bro=this.unwrap(candidate);if(!this.isNewcomer(primary,bro))continue;
            local days=bro.getDaysWithCompany();
            if(selected==null || days<selected.getDaysWithCompany())selected=bro;
        }
        return selected;
    },
    function available(ctx,key,kind) {
        return this.spaced() && key in ctx.actors && this.proof(ctx.actors[key],kind)!=null
            && !::Dossier.has(ctx.actors[key],ctx.event.ID);
    },
    function capture(event) {
        event.m.NEReactionWorld <- ::World.Flags;event.m.NEReactionEpoch <- this.Epoch;event.m.NEReactionUIDs <- {};
        foreach(key,value in event.m.NEActors)if(value!=null)event.m.NEReactionUIDs[key] <- ::Dossier.get(value).UID;
    },
    function checkActor(ctx,key,optional=false) {
        if(!(key in ctx.actors) || ctx.actors[key]==null) {
            if(optional)return null;throw "Reaction actor is missing: "+key;
        }
        local bro=this.unwrap(ctx.actors[key]);
        if(!this.active(bro))throw "Reaction actor left the company: "+key;
        local event=ctx.reactionEvent;
        if(!(key in event.m.NEReactionUIDs) || ::Dossier.get(bro).UID!=event.m.NEReactionUIDs[key])throw "Reaction actor identity changed: "+key;
        return bro;
    },
    function checkMoney(plan,delta) {
        if(typeof delta!="integer" || delta==0 || delta>1000 || delta< -1000)throw "Invalid reaction crown amount";
        ::NarrativeExpansion.SceneSafety.checkMoney(plan,delta);
    },
    function checkMood(ctx,key,amount,reason,optional=false) {
        if(["integer","float"].find(typeof amount)==null || !(amount>= -0.5 && amount<=0.5) || amount==0
            || typeof reason!="string" || reason.len()==0 || reason.len()>256 || typeof optional!="bool")throw "Invalid reaction mood change";
        return this.checkActor(ctx,key,optional);
    },
    function personality(bro) {
        if(bro.getBackground().getID()=="background.slave")return "former_slave";
        local skills=bro.getSkills();
        if(skills.hasSkill("trait.greedy"))return "greedy";
        if(skills.hasSkill("trait.bloodthirsty") || skills.hasSkill("trait.ne_stage1_ruthless"))return "brutal";
        return "ordinary";
    },
    function changeMoney(ctx,delta) {
        local plan={Money=this.money()};this.checkMoney(plan,delta);
        ::World.Assets.addMoney(delta);
        if("reactionEvent" in ctx)this.checkCampaign(ctx.reactionEvent);
        else ::NarrativeExpansion.SceneSafety.checkCampaign(ctx.sceneEvent);
        if(::World.Assets.getMoney()!=plan.Money)throw "Narrative crowns were not delivered exactly";
        ::NarrativeExpansion.BB.notice("reactionScreen" in ctx ? ctx.reactionScreen : ctx.sceneScreen,"ui/icons/asset_money.png",delta>0 ? "You gain "+delta+" crowns" : "You lose "+(-delta)+" crowns");
    },
    function changeMood(ctx,key,amount,reason,optional=false) {
        local bro=this.checkMood(ctx,key,amount,reason,optional);if(bro==null)return;
        if(key==ctx.reactionEvent.m.NEDefinition.Reaction.Actor && "Personality" in ctx.reactionChoice
            && ctx.reactionPersonality in ctx.reactionChoice.Personality)amount=ctx.reactionChoice.Personality[ctx.reactionPersonality].Mood;
        if(amount==0)return;
        if(amount>0)bro.improveMood(amount,reason);else bro.worsenMood(-amount,reason);
        ::NarrativeExpansion.BB.notice(ctx.reactionScreen,::Const.MoodStateIcon[bro.getMoodState()],bro.getName()+::Const.MoodStateEvent[bro.getMoodState()]);
    },
    function checkCampaign(event) {
        if(!this.settled() || !("NEReactionWorld" in event.m) || event.m.NEReactionWorld!=::World.Flags
            || !("NEReactionEpoch" in event.m) || event.m.NEReactionEpoch!=this.Epoch)throw "Reaction campaign or combat state changed";
    },
    function preflight(event,choice,ctx) {
        this.checkCampaign(event);
        ctx.reactionEvent <- event;
        ctx.reactionChoice <- choice;
        local meta=event.m.NEDefinition.Reaction,bro=this.checkActor(ctx,meta.Actor);
        if(meta.Kind=="veteran" && !this.isNewcomer(bro,this.checkActor(ctx,"newcomer")))
            throw "The prepared newcomer no longer qualifies";
        ctx.reactionPersonality <- ["arena","champion"].find(meta.Kind)!=null ? this.personality(bro) : "ordinary";
        if(!this.available(ctx,meta.Actor,meta.Kind))throw "Reaction qualification or spacing changed";
        if(typeof choice.Memory!="string" || choice.Memory.len()==0 || choice.Memory.len()>256
            || event.m.NEDefinition.Title.len()>256 || event.m.ID.len()>64 || choice.ID.len()>64)throw "Invalid reaction memory";
        if(::Dossier.count(bro,"narrative_event")>=this.Maximum)throw "Reaction narrative count is exhausted";
        local plan={Money=this.money()};
        foreach(effect in choice.Effects) {
            if(!("preflight" in effect) || typeof effect.preflight!="function")throw "Reaction effect has no preflight";
            effect.preflight(ctx,plan);
        }
        if("Personality" in choice && ctx.reactionPersonality in choice.Personality)ctx.reactionScreen.Text=choice.Personality[ctx.reactionPersonality].Text;
    },
    function started(ctx,choice) {
        // Native effects are not transactions. Persist a terminal replay guard
        // before the first effect; an exceptional interrupted scene is not retried.
        local day=ctx.world.day(),displayedDay=this.displayedDay();this.checkCampaign(ctx.reactionEvent);
        ctx.state.event.set("Completed",true);ctx.state.event.set("ReactionStatus","started");
        ctx.state.event.set("Outcome",choice.Outcome);ctx.state.event.set("Day",day);
        ctx.state.event.set("ActorUID",ctx.reactionEvent.m.NEReactionUIDs[ctx.reactionEvent.m.NEDefinition.Reaction.Actor]);
        ctx.state.company.set(this.LastDayKey,displayedDay);
    },
    function memoryKey(def) {
        return def.ID;
    },
    function remember(ctx,choice) {
        local def=ctx.reactionEvent.m.NEDefinition,bro=this.checkActor(ctx,def.Reaction.Actor);
        local written=::Dossier.record(bro,"narrative_event",{event=ctx.event.ID,choice=choice.ID,title=def.Title,
            text=choice.Memory,category="events"},{source="mod_narrative_expansion_stage1",dedupeKey=this.memoryKey(def),importance="anchor"});
        if(!written && !::Dossier.has(bro,ctx.event.ID,choice.ID))throw "Reaction memory key conflicts with another record";
        this.checkCampaign(ctx.reactionEvent);
        ctx.state.event.set("ReactionStatus","completed");
    },
    function interrupted(ctx) {
        local event=ctx.reactionEvent;
        if(event.m.NEReactionWorld!=::World.Flags || event.m.NEReactionEpoch!=this.Epoch)return;
        ctx.state.event.set("ReactionStatus","interrupted");ctx.state.event.set("Outcome","interrupted");
    },
    function failedScreen(event,screen,error) {
        ::NarrativeExpansion.BB.log("event="+event.m.ID+" REACTION_ABORTED error="+error);
        local end=screen.Text.find("[/img]");
        local image=end==null ? "" : screen.Text.slice(0,end+6);
        local current="NEReactionEpoch" in event.m && event.m.NEReactionEpoch==this.Epoch
            && "NEReactionWorld" in event.m && event.m.NEReactionWorld==::World.Flags;
        // Native fire sets the once-company cooldown before the choice. A refusal
        // with no effects must remain eligible later, without changing an event
        // restored by a different load or replaying a saved terminal outcome.
        if(current && event.m.NEChoiceApplied==null && !::World.Flags.get(event.m.NEDefinition.StatePrefix+".Completed"))
            event.m.CooldownUntil=0.0;
        screen.Text=image+(event.m.NEChoiceApplied==null || !current
            ? "The conversation ends before you can carry out your answer. Nothing is agreed."
            : "The conversation breaks off before your answer can be carried out in full. What has already been paid or done cannot be called back.");
        screen.Options[0].Text="Back to the road.";
    }
};
