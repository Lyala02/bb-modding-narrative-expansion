::NarrativeExpansion.Runner <- {
    function safety(_event) {
        return "Reaction" in _event.m.NEDefinition ? ::NarrativeExpansion.Reactions : ::NarrativeExpansion.SceneSafety;
    },
    function context(_event, _screen = null) { return ::NarrativeExpansion.BB.context(_event, _screen); },
    function selectActors(_event) {
        local ctx = this.context(_event);
        foreach (actor in _event.m.NEDefinition.Actors) ctx.actors[actor.ID] <- actor.select(ctx);
    },
    function blockReason(_event) {
        if("Scene" in _event.m.NEDefinition && !::NarrativeExpansion.Scenes.scheduled(_event))return "scene_cooldown";
        if("Chain" in _event.m.NEDefinition && !::NarrativeExpansion.Stories.eligible(_event.m.NEDefinition.Chain))return "story_stage_unavailable";
        if("Packs" in ::NarrativeExpansion && "Pack" in _event.m.NEDefinition && !::NarrativeExpansion.Packs.enabled(_event.m.NEDefinition.Pack))return "pack_disabled";
        if("Reaction" in _event.m.NEDefinition && this.context(_event).state.event.get("Completed"))return "already_completed";
        _event.m.NEActors = {}; this.selectActors(_event);
        return ::NarrativeExpansion.Conditions.blockReason(_event.m.NEDefinition.Conditions, this.context(_event));
    },
    function score(_event) {
        local prompt = ::NarrativeExpansion.TestMode && ::NarrativeExpansion.PromptTests;
        if ("TestOnly" in _event.m.NEDefinition && _event.m.NEDefinition.TestOnly && !prompt) return 0;
        if (this.blockReason(_event) != "eligible") return 0;
        if (prompt) {
            local ctx = this.context(_event);
            foreach (definition in ::NarrativeExpansion.Registry.active()) {
                if("Packs" in ::NarrativeExpansion && "Pack" in definition && !::NarrativeExpansion.Packs.enabled(definition.Pack))continue;
                if("Test060" in ::NarrativeExpansion && ::NarrativeExpansion.Test060.Target!=null && definition.ID!=::NarrativeExpansion.Test060.Target)continue;
                if (definition.ID == _event.m.NEDefinition.ID) break;
                if (!ctx.state.company.get(definition.StatePrefix + ".Completed")) return 0;
            }
        }
        return _event.m.NEDefinition.Weight;
    },
    function prepare(_event) {
        _event.m.NEActors = {}; _event.m.NEChoiceApplied = null; _event.m.NELiteralNames <- {}; this.selectActors(_event);
        this.safety(_event).capture(_event);
        if("Scene" in _event.m.NEDefinition)::NarrativeExpansion.Scenes.prepare(_event);
        if("Chain" in _event.m.NEDefinition)::NarrativeExpansion.Stories.freeze(_event);
        if("Chain" in _event.m.NEDefinition && _event.m.NEDefinition.Chain.Repeat) {
            local ctx=this.context(_event);this.safety(_event).checkCampaign(_event);
            ctx.state.event.set("Completed",false);ctx.state.event.set("ChoiceStatus","prepared");
        }
        if ("onEnter" in _event.m.NEDefinition) _event.m.NEDefinition.onEnter(this.context(_event));
    },
    function enterPrompt(_event, _screen) {
        if("Scene" in _event.m.NEDefinition){::NarrativeExpansion.Scenes.prompt(_event,_screen);return;}
        local ctx = this.context(_event, _screen);
        if("Chain" in _event.m.NEDefinition)::NarrativeExpansion.Stories.prompt(_event,_screen);
        if("Training" in _event.m.NEDefinition){
            _event.m.NETrainingPromptDay <- ctx.world.day();
            ctx.state.company.set(::NarrativeExpansion.Techniques.LastDayKey,ctx.world.day());
            foreach(key in ["teacher","learner"])if(key in ctx.actors && ctx.actors[key]!=null)_screen.Characters.push(ctx.characters.portrait(ctx.actors[key]));
        }
        if("Reaction" in _event.m.NEDefinition) {
            local bro=ctx.actors[_event.m.NEDefinition.Reaction.Actor];
            if(bro!=null)_screen.Characters.push(bro.getImagePath());
            if(_event.m.NEDefinition.Reaction.Kind=="veteran" && "newcomer" in ctx.actors && ctx.actors.newcomer!=null)
                _screen.Characters.push(ctx.actors.newcomer.getImagePath());
        }
        foreach (choice in _event.m.NEDefinition.Choices) {
            if (::NarrativeExpansion.Conditions.blockReason(choice.Requires, ctx) != "eligible") continue;
            _screen.Options.push(this.option(choice));
        }
        ctx.log("EVENT_SHOWN choices=" + _screen.Options.len());
    },
    function option(_choice) {
        local id = _choice.ID;
        return {Text = _choice.Label, function getResult(_event) { return id; }};
    },
    function enterChoice(_event, _choice, _screen) {
        local ctx = this.context(_event, _screen);
        local reaction="Reaction" in _event.m.NEDefinition;
        local safety=this.safety(_event);
        safety.checkCampaign(_event);
        if (ctx.state.event.get("Completed") || _event.m.NEChoiceApplied != null) {
            // Postponement has no completed outcome or award receipt. The exact
            // applied choice is enough to redisplay its result in this prepared
            // event; prepare() clears that identity for the next eligible offer.
            if("Chain" in _event.m.NEDefinition && _choice.Transition.Postpone
                && _event.m.NEChoiceApplied==_choice.ID && !ctx.state.event.get("Completed")) {
                ctx.log("DUPLICATE_POSTPONE ignored="+_choice.ID);return;
            }
            if(reaction && (ctx.state.event.get("ReactionStatus")!="completed"
                || ctx.state.event.get("Outcome")!=_choice.Outcome))throw "Deed choice does not match a completed answer";
            if(!reaction && (ctx.state.event.get("ChoiceStatus")!="completed"
                || ctx.state.event.get("Outcome")!=_choice.Outcome
                || ctx.state.event.get("ChoiceID")!=_choice.ID))throw "Narrative choice does not match a completed answer";
            ctx.log("DUPLICATE_CHOICE ignored=" + _choice.ID); return;
        }
        local reason = ::NarrativeExpansion.Conditions.blockReason(_choice.Requires, ctx);
        if (reason != "eligible") throw "Unavailable choice " + _choice.ID + ": " + reason;
        ctx.sceneScreen <- _screen;
        if(reaction) ctx.reactionScreen <- _screen;
        if("Packs" in ::NarrativeExpansion && "Pack" in _event.m.NEDefinition && !::NarrativeExpansion.Packs.enabled(_event.m.NEDefinition.Pack))throw "Narrative content pack was disabled";
        safety.preflight(_event,_choice,ctx);
        if("Scene" in _event.m.NEDefinition)::NarrativeExpansion.SceneRecords.preflight(ctx,_choice);
        if("beforeChoice" in _event.m.NEDefinition)_event.m.NEDefinition.beforeChoice(ctx,_choice);
        // Native qualification and resource reads can synchronously load a save.
        // Admit the exact prepared campaign again before publishing replay guards.
        safety.checkCampaign(_event);
        try {
        if("Chain" in _event.m.NEDefinition) {
            ::NarrativeExpansion.Stories.preflight(_event,_choice,ctx);
            safety.checkCampaign(_event);
            if(_choice.Transition.Postpone){
                if(!::NarrativeExpansion.Stories.postpone(_event.m.NEDefinition.Chain))throw "Story stage changed before postponement";
                _event.m.NEChoiceApplied=_choice.ID;return;
            }
            if(!::NarrativeExpansion.Stories.begin(_event.m.NEDefinition.Chain))throw "Story stage changed before commitment";
        }
        safety.started(ctx,_choice);
        _event.m.NEChoiceApplied = _choice.ID;
            foreach (effect in _choice.Effects) {
                safety.checkCampaign(_event);
                ctx.log("EFFECT choice=" + _choice.ID + " name=" + effect.Name);
                try { effect.apply(ctx); }
                catch (error) {
                    ctx.log("EFFECT_FAILED choice=" + _choice.ID + " name=" + effect.Name + " error=" + error); throw error;
                }
                safety.checkCampaign(_event);
            }
            if(reaction)::NarrativeExpansion.Reactions.checkCampaign(_event);
            else ::NarrativeExpansion.SceneSafety.postflight(ctx);
            if ("onChoice" in _event.m.NEDefinition) _event.m.NEDefinition.onChoice(ctx, _choice.ID);
            if(reaction)::NarrativeExpansion.Reactions.remember(ctx,_choice);
            if("Scene" in _event.m.NEDefinition)::NarrativeExpansion.Scenes.finished(ctx,_choice);
            local completionDay=ctx.world.day();
            if(reaction)::NarrativeExpansion.Reactions.checkCampaign(_event);
            else {::NarrativeExpansion.SceneSafety.postflight(ctx);ctx.state.event.set("ChoiceStatus","completed");}
            ctx.state.event.set("Completed", true);ctx.state.event.set("Outcome",_choice.Outcome);ctx.state.event.set("Day",completionDay);
            if("Chain" in _event.m.NEDefinition)::NarrativeExpansion.Stories.finish(_event.m.NEDefinition.Chain,_choice.Transition);
        } catch(error) {
            if("Chain" in _event.m.NEDefinition && safety.current(_event))::NarrativeExpansion.Stories.interrupt(_event.m.NEDefinition.Chain.ID);
            safety.interrupted(ctx);
            throw error;
        }
        ctx.log("CHOICE outcome=" + _choice.Outcome); ::NarrativeExpansion.BB.snapshot("CHOICE");
    },
    function resultScreen(_choice) {
        return {
            ID = _choice.ID, Text = _choice.Text, Image = "", List = [], Characters = [],
            Options = [{Text = _choice.Close, function getResult(_event) { return 0; }}],
            function start(_event) {
                // Native setScreen builds button bindings only after start returns.
                // Keep refused or interrupted deed choices closeable without replaying
                // effects or claiming the authored successful result happened.
                try {
                    if("Scene" in _event.m.NEDefinition){
                        if(_choice.Next){::NarrativeExpansion.Scenes.branch(_event,_choice,this);return;}
                        local resolved=::NarrativeExpansion.Scenes.resolve(_event,_choice);
                        this.Text=resolved.Text;
                        ::NarrativeExpansion.Runner.enterChoice(_event,resolved,this);
                    }else ::NarrativeExpansion.Runner.enterChoice(_event, _choice, this);
                    if("onResult" in _event.m.NEDefinition) {
                        // Rebuild presentation from settled facts on every display.
                        // This hook must not publish rewards or repeat choice effects.
                        local runner=::NarrativeExpansion.Runner,safety=runner.safety(_event),ctx=runner.context(_event,this);
                        ctx.sceneScreen <- this;ctx.sceneEvent <- _event;
                        safety.checkCampaign(_event);
                        _event.m.NEDefinition.onResult(ctx,_choice.ID);
                        safety.checkCampaign(_event);
                    }
                }
                catch (error) {
                    ::NarrativeExpansion.Runner.safety(_event).failedScreen(_event,this,error);
                }
            }
        };
    },
    function configure(_event, _definition) {
        _event.m.NEDefinition = _definition; _event.m.NEActors = {}; _event.m.NEChoiceApplied = null;
        _event.m.ID = _definition.ID; _event.m.Title = _definition.Title;
        _event.m.Cooldown = "Scene" in _definition || "Chain" in _definition ? 0.0 : "Training" in _definition ? ::NarrativeExpansion.BB.trainingCooldown() : ::NarrativeExpansion.BB.onceCooldown();
        _event.m.Screens = [{
            ID = "A", Text = _definition.Text, Image = "", List = [], Characters = [], Options = [],
            function start(_event) { ::NarrativeExpansion.Runner.enterPrompt(_event, this); }
        }];
        foreach (choice in _definition.Choices) _event.m.Screens.push(this.resultScreen(choice));
    }
};
