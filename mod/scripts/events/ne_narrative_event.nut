// One native event bridge for every registered content definition.
this.ne_narrative_event <- this.inherit("scripts/events/event", {
    m = {NEDefinition = null, NEActors = null, NEChoiceApplied = null, NEPoolLogged = false},
    function create() { this.m.Screens = []; },
    function configure(_definition) { ::NarrativeExpansion.Runner.configure(this, _definition); },
    function getBlockReason() { return ::NarrativeExpansion.Runner.blockReason(this); },
    function onUpdateScore() {
        this.m.Score = ::NarrativeExpansion.Runner.score(this);
        if (this.m.Score > 0 && !this.m.NEPoolLogged) {
            this.m.NEPoolLogged = true;
            ::NarrativeExpansion.Runner.context(this).log("POOL_ELIGIBLE weight=" + this.m.Score);
        }
    },
    function onPrepare() { ::NarrativeExpansion.Runner.prepare(this); },
    function onPrepareVariables(_vars) {::NarrativeExpansion.BB.actorVariables(this,_vars);},
    function buildText(_text) {
        if(this.m.NEDefinition!=null && "Scene" in this.m.NEDefinition)
            return ::NarrativeExpansion.Scenes.displayText(this,_text,this.event.buildText);
        if(this.m.NEDefinition==null)return this.event.buildText(_text);
        local names={};foreach(key,value in this.m.NEActors){local bro=::NarrativeExpansion.SceneSafety.unwrap(value);if(bro!=null)names[key] <- bro.getName();}
        if("NELiteralNames" in this.m)foreach(key,value in this.m.NELiteralNames)names[key] <- value;
        return ::NarrativeExpansion.BB.literalText(this,_text,names,this.event.buildText);
    },
    function onClear() {
        this.m.NEActors = {}; this.m.NEChoiceApplied = null;this.m.NETrainingPromptDay <- null;
        this.m.NENinthHandles <- {};this.m.NELiteralNames <- {};
        // Native managers retain event instances. Drop prepared actor/item/flag
        // references when a screen closes or a campaign is cleared.
        this.m.NESceneWorld <- null;this.m.NESceneEpoch <- null;
        this.m.NESceneActors <- {};this.m.NESceneItems <- {};
        this.m.NERivalBandage <- null;
        this.m.NERivalObservation <- null;
        this.m.NEReactionWorld <- null;this.m.NEReactionEpoch <- null;this.m.NEReactionUIDs <- {};
    }
});
