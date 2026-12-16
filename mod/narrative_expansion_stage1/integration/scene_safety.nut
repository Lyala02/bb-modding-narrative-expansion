// Existing recruitment and technical scenes share the native safety boundary.
// Created actors/items are planned before effects; native effects cannot roll back.
::NarrativeExpansion.SceneSafety <- {
    Epoch=0, Maximum=2147483647,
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
    function rosterOwner(roster,getter) {
        if(typeof getter!="function")return null;
        if(typeof roster=="weakref")return this.rosterOwner(roster.ref(),getter);
        if(typeof roster=="instance" && "WeakTableRef" in getroottable() && roster instanceof ::WeakTableRef)
            return this.rosterOwner(roster.get(),getter);
        local native=typeof roster=="instance";
        if(!native && typeof roster!="table")return null;
        if("__getTable" in roster || "__setTable" in roster) {
            if(!("__getTable" in roster) || !("__setTable" in roster)
                || typeof roster.__getTable!="table" || typeof roster.__setTable!="table")return null;
            return {Read=roster.__getTable,Write=roster.__setTable,Getter=getter};
        }
        return native ? null : {Read=roster,Write=roster,Getter=getter};
    },
    function sameRosterOwner(a,b) {
        return a!=null && b!=null && a.Read==b.Read && a.Write==b.Write && a.Getter==b.Getter;
    },
    function uid(bro) {
        // Standalone fixtures can exercise native routing without loading DCD.
        // Production startup has already required API 1 and the get capability.
        return "Dossier" in getroottable() ? ::Dossier.get(bro).UID : null;
    },
    function capture(event) {
        event.m.NESceneWorld <- ::World.Flags;event.m.NESceneEpoch <- this.Epoch;event.m.NESceneActors <- {};
        event.m.NESceneItems <- {};
        foreach(key,value in event.m.NEActors)if(value!=null) {
            local bro=this.unwrap(value);
            event.m.NESceneActors[key] <- {Actor=bro,Flags=bro.getFlags(),UID=this.uid(bro)};
        }
    },
    function current(event) {
        return "NESceneWorld" in event.m && event.m.NESceneWorld==::World.Flags
            && "NESceneEpoch" in event.m && event.m.NESceneEpoch==this.Epoch;
    },
    function checkCampaign(event) {
        local state=this.unwrap(::World.State);
        if(!this.current(event) || state==null || state.getCombatStartTime()!=0
            || ("Tactical" in getroottable() && "State" in ::Tactical && ::Tactical.State!=null)
            || state!=this.unwrap(::World.State) || !this.current(event))
            throw "Narrative campaign or combat state changed";
    },
    function checkActor(ctx,key,plan=null) {
        if("sceneTargets" in ctx)ctx.sceneTargets[key] <- true;
        if(plan!=null && key in plan.Created) {
            if(plan.Created[key]!="character")throw "Narrative target is not a character: "+key;
            return;
        }
        if(!(key in ctx.actors) || !this.active(ctx.actors[key]))throw "Narrative actor left the company: "+key;
        local bro=this.unwrap(ctx.actors[key]),captured=ctx.sceneEvent.m.NESceneActors;
        if(!(key in captured) || captured[key].Actor!=bro || captured[key].Flags!=bro.getFlags()
            || (captured[key].UID!=null && captured[key].UID!=this.uid(bro)))throw "Narrative actor identity changed: "+key;
    },
    function checkPreparedActor(event,key) {
        this.checkCampaign(event);this.checkActor({actors=event.m.NEActors,sceneEvent=event},key);
    },
    function captureCreated(ctx,key,value) {
        ctx.sceneTargets[key] <- true;
        this.checkCampaign(ctx.sceneEvent);local bro=this.unwrap(value);
        if(!this.active(bro))throw "Narrative recruit no longer belongs to the company";
        ctx.sceneEvent.m.NESceneActors[key] <- {Actor=bro,Flags=bro.getFlags(),UID=this.uid(bro)};
    },
    function ownsItem(item) {
        foreach(candidate in ::World.Assets.getStash().getItems())if(candidate==item)return true;
        foreach(bro in ::World.getPlayerRoster().getAll())if(this.active(bro))
            foreach(candidate in bro.getItems().getAllItems())if(candidate==item)return true;
        return false;
    },
    function captureItem(ctx,key,item) {
        this.checkCampaign(ctx.sceneEvent);
        if(!this.ownsItem(item))throw "Narrative item no longer belongs to the company";
        ctx.sceneEvent.m.NESceneItems[key] <- {Item=item,Flags=item.getFlags()};
    },
    function checkItem(ctx,key) {
        local captured=ctx.sceneEvent.m.NESceneItems;
        if(!(key in ctx.actors) || !(key in captured) || ctx.actors[key]!=captured[key].Item
            || !this.ownsItem(ctx.actors[key]) || ctx.actors[key].getFlags()!=captured[key].Flags)
            throw "Narrative item ownership changed: "+key;
    },
    function checkMoney(plan,delta) {
        local money=plan.Money;
        // Native save/load restores whole crowns as F32; normalize only the
        // local preflight balance, retaining strict fractional/overflow guards.
        if(typeof money=="float" && money>=0.0 && money<2147483648.0){
            local whole=money.tointeger();if(whole.tofloat()==money)money=whole;
        }
        if(typeof delta!="integer" || delta==0 || delta< -this.Maximum || delta>this.Maximum
            || typeof money!="integer" || money<0 || money>this.Maximum
            || (delta<0 && money< -delta) || (delta>0 && money>this.Maximum-delta))
            throw "Invalid or unaffordable narrative crowns";
        local next=money+delta;
        // Native money is restored/stored as F32. Reject rounding before any
        // payment or receipt, including an already unrepresentable balance.
        if(money.tofloat().tointeger()!=money || next.tofloat().tointeger()!=next)
            throw "Narrative crown change cannot survive native F32 exactly";
        plan.Money=next;
    },
    function preflight(event,choice,ctx) {
        this.checkCampaign(event);ctx.sceneEvent <- event;ctx.sceneTargets <- {};
        if("When" in event.m.NEDefinition && !event.m.NEDefinition.When(ctx))throw "Scene qualification changed";
        local prefix="missing_actor_";
        foreach(condition in event.m.NEDefinition.Conditions) {
            if(condition.Reason.find(prefix)==0)this.checkActor(ctx,condition.Reason.slice(prefix.len()));
            else if(condition.Reason=="incompatible_origin" && !condition.matches(ctx))throw "Narrative company origin is incompatible";
            else if(["background_origin_unavailable","not_near_coastal_settlement"].find(condition.Reason)!=null && !condition.matches(ctx))throw "Narrative recruitment qualification changed";
        }
        foreach(actor in event.m.NEDefinition.Actors)
            if("qualified" in actor && !actor.qualified(ctx,ctx.actors[actor.ID]))throw "Narrative actor qualification changed: "+actor.ID;
        local plan={Money=::World.Assets.getMoney(),Medicine=ctx.company.medicine(),Created={},Recruits=0,Items=0};
        ctx.scenePlan <- plan;
        foreach(effect in choice.Effects) {
            if(!("preflight" in effect) || typeof effect.preflight!="function")throw "Narrative effect has no preflight";
            effect.preflight(ctx,plan);
        }
    },
    function checkOrigin(event) {
        local ctx=::NarrativeExpansion.Runner.context(event);
        foreach(condition in event.m.NEDefinition.Conditions)
            if(condition.Reason=="incompatible_origin" && !condition.matches(ctx))throw "Narrative company origin is incompatible";
    },
    function postflight(ctx) {
        this.checkCampaign(ctx.sceneEvent);
        foreach(key,required in ctx.sceneTargets)this.checkActor(ctx,key);
        foreach(key,captured in ctx.sceneEvent.m.NESceneItems)this.checkItem(ctx,key);
        this.checkCampaign(ctx.sceneEvent);
    },
    function started(ctx,choice) {
        local day=ctx.world.day();this.checkCampaign(ctx.sceneEvent);
        ctx.state.event.set("Completed",true);ctx.state.event.set("ChoiceStatus","started");
        ctx.state.event.set("ChoiceID",choice.ID);ctx.state.event.set("Outcome",choice.Outcome);ctx.state.event.set("Day",day);
    },
    function interrupted(ctx) {
        // A synchronous load can reuse the same native Flags object. Never write
        // captured scope closures after its epoch has changed.
        if(!this.current(ctx.sceneEvent))return;
        ctx.state.event.set("ChoiceStatus","interrupted");ctx.state.event.set("Outcome","interrupted");
        if("Scene" in ctx.sceneEvent.m.NEDefinition)ctx.state.event.set("Pending",false);
    },
    function failedScreen(event,screen,error) {
        ::NarrativeExpansion.BB.log("event="+event.m.ID+" CHOICE_ABORTED error="+error);
        if("ObservedRivals" in ::NarrativeExpansion && ::NarrativeExpansion.ObservedRivals.failedScreen(event,screen))return;
        local end=screen.Text.find("[/img]"),image=end==null ? "" : screen.Text.slice(0,end+6),current=this.current(event);
        if(current && event.m.NEChoiceApplied==null && !::World.Flags.get(event.m.NEDefinition.StatePrefix+".Completed"))event.m.CooldownUntil=0.0;
        screen.Text=image+(event.m.NEChoiceApplied==null || !current
            ? "The conversation ends before you can carry out your answer. Nothing is agreed."
            : "The conversation breaks off before your answer can be carried out in full. What has already been paid or done cannot be called back.");
        screen.Options[0].Text="Back to the road.";
    }
};
