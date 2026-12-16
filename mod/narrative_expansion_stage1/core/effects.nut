::NarrativeExpansion.Effects <- {
    function effect(_name, _apply, _preflight) { return {Name = _name, apply = _apply, preflight = _preflight}; },
    function SpendMedicine(_amount) {
        return this.effect("SpendMedicine", function(ctx) {ctx.company.spendMedicine(_amount);}, function(ctx,plan) {
            if(typeof _amount!="integer" || _amount<=0 || plan.Medicine<_amount)throw "Insufficient narrative medicine";
            plan.Medicine-=_amount;
        });
    },
    function AddCrowns(_amount) {
        return this.effect("AddCrowns", function(ctx) {ctx.company.addCrowns(_amount);},
            function(ctx,plan) {::NarrativeExpansion.SceneSafety.checkMoney(plan,_amount);});
    },
    function Recruit(_key, _background, _name, _title) {
        return this.effect("Recruit", function(ctx) {
            ctx.actors[_key] <- ctx.company.recruit(_background,_name,_title);
            ::NarrativeExpansion.SceneSafety.captureCreated(ctx,_key,ctx.actors[_key]);
        },
            function(ctx,plan) {
                if(_key in plan.Created || _key in ctx.actors)throw "Narrative recruit key is already in use";
                if(!ctx.company.temporaryRosterReady())throw "Narrative temporary roster is occupied";
                if("backgrounds" in ctx && ctx.backgrounds!=null && !ctx.backgrounds.allowed(_background))throw "Native origin excludes this background";
                if(!ctx.company.rosterRoom() || plan.Recruits>=ctx.company.rosterSlots())throw "Full roster";
                plan.Recruits++;plan.Created[_key] <- "character";
            });
    },
    function AddTrait(_actor, _id, _script) {
        return this.effect("AddTrait", function(ctx) {
            ::NarrativeExpansion.SceneSafety.checkActor(ctx,_actor);
            ctx.characters.addTrait(ctx.actors[_actor],_id,_script,_actor);
        },
            function(ctx,plan) {::NarrativeExpansion.SceneSafety.checkActor(ctx,_actor,plan);});
    },
    function CharacterFlag(_actor, _key, _value) {
        return this.effect("CharacterFlag", function(ctx) {
            ::NarrativeExpansion.SceneSafety.checkActor(ctx,_actor);
            ctx.state.character(ctx.actors[_actor]).set(_key,_value);
        },
            function(ctx,plan) {::NarrativeExpansion.SceneSafety.checkActor(ctx,_actor,plan);});
    },
    function AddItem(_actor, _script) {
        return this.effect("AddItem", function(ctx) {
            ctx.actors[_actor] <- ctx.company.addItem(_script);
            ::NarrativeExpansion.SceneSafety.captureItem(ctx,_actor,ctx.actors[_actor]);
        },
            function(ctx,plan) {
                if(_actor in plan.Created || _actor in ctx.actors)throw "Narrative item key is already in use";
                if(!ctx.company.stashRoom() || plan.Items>=ctx.company.stashSlots())throw "Full stash";
                plan.Items++;plan.Created[_actor] <- "item";
            });
    },
    function RenameItem(_actor, _name) {
        return this.effect("RenameItem", function(ctx) {
            ::NarrativeExpansion.SceneSafety.checkItem(ctx,_actor);
            ctx.state.item(ctx.actors[_actor]).set("NarrativeExpansion.DisplayName",_name);
        },
            function(ctx,plan) {if(!(_actor in plan.Created) || plan.Created[_actor]!="item")throw "Narrative item is not planned";});
    },
    function SpendCrowns(_amount) {
        return {Name="SpendCrowns",function preflight(ctx,plan){ctx.reactions.checkMoney(plan,-_amount);},
            function apply(ctx){ctx.reactions.changeMoney(ctx,-_amount);}};
    },
    function ReactionCrowns(_amount) {
        return {Name="ReactionCrowns",function preflight(ctx,plan){ctx.reactions.checkMoney(plan,_amount);},
            function apply(ctx){ctx.reactions.changeMoney(ctx,_amount);}};
    },
    function LearnTechnique(id) {
        return this.effect("LearnTechnique",function(ctx){ctx.techniques.award(ctx,id);},function(ctx,plan){ctx.techniques.check(ctx,id);});
    },
    function RecruitmentRecord(actor,text) {
        return this.effect("RecruitmentRecord",function(ctx){
            ::NarrativeExpansion.SceneSafety.checkActor(ctx,actor);
            ctx.dossier.record(ctx.actors[actor],ctx.event.ID,"Recruit",text);
        },function(ctx,plan){::NarrativeExpansion.SceneSafety.checkActor(ctx,actor,plan);});
    },
    function MoodChange(_actor,_amount,_reason,_optional=false) {
        return {Name="MoodChange",function preflight(ctx,plan){ctx.reactions.checkMood(ctx,_actor,_amount,_reason,_optional);},
            function apply(ctx){ctx.reactions.changeMood(ctx,_actor,_amount,_reason,_optional);}};
    }
};
