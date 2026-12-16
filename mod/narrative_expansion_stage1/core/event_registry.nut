::NarrativeExpansion.Registry <- {
    Definitions = [],
    function register(_definition) {
        if (typeof _definition != "table") throw "Event definition must be a table";
        foreach (key in ["ID", "Title", "Text", "StatePrefix", "Conditions", "Actors", "Choices", "Weight"])
            if (!(key in _definition)) throw "Event definition missing " + key;
        foreach (key in ["ID", "Title", "Text", "StatePrefix"])
            if (typeof _definition[key] != "string" || _definition[key].len() == 0) throw "Invalid event " + key;
        foreach (key in ["Conditions", "Actors", "Choices"])
            if (typeof _definition[key] != "array") throw "Event " + key + " must be an array";
        if (typeof _definition.Weight != "integer" || _definition.Weight <= 0 || _definition.Choices.len() == 0)
            throw "Invalid event metadata: " + _definition.ID;
        if ("TestOnly" in _definition && typeof _definition.TestOnly != "bool") throw "TestOnly must be a bool";
        if("Pack" in _definition && ["Stories","Backgrounds","Techniques"].find(_definition.Pack)==null)throw "Invalid narrative content pack";
        if("Training" in _definition && (!("Pack" in _definition) || _definition.Pack!="Techniques" || ::NarrativeExpansion.TechniqueLedger.definition(_definition.Training)==null))throw "Invalid narrative training metadata";
        if("Chain" in _definition) {
            local chain=_definition.Chain;
            if(typeof chain!="table" || chain.len()!=4 || !("ID" in chain) || !("Stage" in chain) || !("DelayDays" in chain) || !("Repeat" in chain)
                || ["ashen_oath","last_tale","ninth_seat","posted_account","waystone_mark","later_oath"].find(chain.ID)==null || typeof chain.Stage!="string" || chain.Stage.len()>24
                || typeof chain.DelayDays!="integer" || chain.DelayDays<0 || chain.DelayDays>30 || typeof chain.Repeat!="bool"
                || (chain.Repeat && (chain.Stage!="aftermath" || chain.DelayDays<7)))throw "Invalid persistent chain metadata";
        }
        this.validateConditions(_definition.Conditions);
        if("Reaction" in _definition) {
            local r=_definition.Reaction;
            if(typeof r!="table" || r.len()!=2 || !("Kind" in r) || !("Actor" in r)
                || ["survival","arena","service","first_kill","withdrawals","champion","veteran","kraken"].find(r.Kind)==null || typeof r.Actor!="string")throw "Invalid deed reaction metadata";
            if("onEnter" in _definition || "onChoice" in _definition)throw "Deed reactions use preflighted effects, not custom callbacks";
        }
        local actors = {};
        foreach (actor in _definition.Actors) {
            if (!("ID" in actor) || !("select" in actor) || typeof actor.ID != "string" || actor.ID.len() == 0
                || typeof actor.select != "function" || actor.ID in actors) throw "Invalid/duplicate actor in " + _definition.ID;
            if("qualified" in actor && typeof actor.qualified!="function")throw "Invalid actor qualification in "+_definition.ID;
            actors[actor.ID] <- true;
        }
        foreach (hook in ["onEnter", "onChoice", "onResult"])
            if (hook in _definition && typeof _definition[hook] != "function") throw "Invalid custom hook: " + hook;
        if("Reaction" in _definition && !(_definition.Reaction.Actor in actors))throw "Deed reaction actor is unavailable";
        if("Reaction" in _definition && _definition.Reaction.Kind=="veteran") {
            if(!("newcomer" in actors) || _definition.Reaction.Actor=="newcomer")throw "Veteran reaction newcomer is unavailable";
            local guarded=false;
            foreach(condition in _definition.Conditions)if(condition.Reason=="missing_actor_newcomer")guarded=true;
            if(!guarded)throw "Veteran reaction requires guarded newcomer";
        }
        foreach (existing in this.Definitions)
            if (existing.ID == _definition.ID || existing.StatePrefix == _definition.StatePrefix)
                throw "Duplicate event ID or state prefix: " + _definition.ID;
        local choices = {};
        local hasFallback = false;
        foreach (choice in _definition.Choices) {
            if("Chain" in _definition) {
                if(!("Transition" in choice))throw "Missing persistent story transition";local t=choice.Transition;
                if(typeof t!="table" || t.len()!=3 || !("Stage" in t) || !("Status" in t) || !("Postpone" in t)
                    || typeof t.Stage!="string" || ["waiting","success","failure","abandoned"].find(t.Status)==null || typeof t.Postpone!="bool")throw "Invalid persistent story transition";
                if(_definition.Chain.Repeat && (choice.Effects.len()>0 || t.Stage!="aftermath" || t.Status!="success"))throw "Repeated aftermath cannot grant effects or reopen progression";
            }
            foreach (key in ["ID", "Label", "Text", "Close", "Outcome", "Requires", "Effects"])
                if (!(key in choice)) throw "Choice missing " + key + " in " + _definition.ID;
            foreach (key in ["ID", "Label", "Text", "Close", "Outcome"])
                if (typeof choice[key] != "string" || choice[key].len() == 0) throw "Invalid choice " + key;
            if (typeof choice.Requires != "array" || typeof choice.Effects != "array") throw "Choice conditions/effects must be arrays";
            this.validateConditions(choice.Requires);
            if("Reaction" in _definition && (!("Memory" in choice) || typeof choice.Memory!="string"
                || choice.Memory.len()==0 || choice.Memory.len()>256))throw "Invalid deed reaction memory";
            if("Personality" in choice) {
                if(!("Reaction" in _definition) || ["arena","champion"].find(_definition.Reaction.Kind)==null || typeof choice.Personality!="table")throw "Invalid reaction personality variants";
                foreach(profile,variant in choice.Personality)if(["former_slave","greedy","brutal"].find(profile)==null
                    || typeof variant!="table" || variant.len()!=2 || !("Text" in variant) || typeof variant.Text!="string" || variant.Text.len()==0
                    || !("Mood" in variant) || ["integer","float"].find(typeof variant.Mood)==null || !(variant.Mood>= -0.5 && variant.Mood<=0.5))throw "Invalid reaction personality variant";
            }
            if (choice.Requires.len() == 0) hasFallback = true;
            if (choice.ID == "A" || choice.ID in choices) throw "Invalid/duplicate choice ID: " + choice.ID;
            choices[choice.ID] <- true;
            foreach (effect in choice.Effects)
                if (!("Name" in effect) || !("apply" in effect) || typeof effect.Name != "string" || typeof effect.apply != "function") throw "Invalid effect in " + _definition.ID;
            if("Reaction" in _definition)foreach(effect in choice.Effects)
                if(!("preflight" in effect) || typeof effect.preflight!="function")throw "Deed reaction effect requires preflight";
        }
        if (!hasFallback) throw "Event needs an unconditional exit choice: " + _definition.ID;
        this.Definitions.push(_definition);
    },
    function validateConditions(_conditions) {
        foreach (condition in _conditions)
            if (!("Reason" in condition) || !("matches" in condition) || typeof condition.Reason != "string"
                || typeof condition.matches != "function") throw "Invalid condition";
    },
    function active() {
        local definitions = [];
        foreach (definition in this.Definitions)
            if (!("TestOnly" in definition) || !definition.TestOnly || ::NarrativeExpansion.TestMode) definitions.push(definition);
        return definitions;
    }
};
