// Required public library boundary. Feature-specific capabilities are negotiated on load.
local N=::NarrativeExpansion;
N.DossierBridge <- {
    function available() { return "Dossier" in getroottable() && typeof ::Dossier=="table" && "APIVersion" in ::Dossier && ::Dossier.APIVersion==1; },
    function requireCompatible() {
        if(!this.available()) throw "Narrative Expansion "+::NarrativeExpansion.Version+" requires Dynamic Character Dossier >=0.10.4 with API 1 when installed.";
        foreach(method in ["get","getMilestones","hasMilestone","record","has","count","hasCapability","getEligibility"])
            if(!(method in ::Dossier) || typeof ::Dossier[method]!="function")
                throw "Narrative Expansion "+::NarrativeExpansion.Version+" requires Dossier capability: "+method+" (install DCD >=0.10.4).";
        if(::Dossier.hasCapability("builtin_eligibility_v1")!=true)
            throw "Narrative Expansion "+::NarrativeExpansion.Version+" requires DCD builtin_eligibility_v1 (install DCD >=0.10.4).";
    },
    function record(bro,event,choice,text) {
        if (!this.available())throw "Narrative provenance provider is unavailable";
        local written=::Dossier.record(bro,"narrative_event",{event=event,choice=choice,text=text},
            {source="mod_narrative_expansion_stage1",dedupeKey=event,importance="anchor"});
        if(written!=true && !::Dossier.has(bro,event,choice))throw "Narrative provenance was denied";
        ::NarrativeExpansion.BB.log("DOSSIER_RECORD uid="+::Dossier.get(bro).UID+" event="+event+" choice="+choice);
    },
    function firstWithNarrative(event,choice) {
        if (!this.available()) return null;
        foreach(bro in ::World.getPlayerRoster().getAll()) if (::Dossier.has(bro,event,choice)) return bro;
        return null;
    }
};
N.DossierBridge.requireCompatible();
// One small 0.4 consumer proof. Eligibility only; no perk or combat effect.
N.Conditions.DossierMilestone <- function(actor,id) {
    return this.test("missing_dossier_milestone",function(ctx) {
        // Defend against a capability removed after required startup checks.
        // API 1 alone does not imply the required public read capabilities.
        return ::NarrativeExpansion.DossierBridge.available() && "hasMilestone" in ::Dossier
            && typeof ::Dossier.hasMilestone=="function" && actor in ctx.actors
            && ctx.actors[actor]!=null && ::Dossier.hasMilestone(ctx.actors[actor],id);
    });
};
local baseContext=N.BB.context;
N.BB.context=function(event,screen=null) {
    local ctx=baseContext(event,screen);
    ctx.dossier <- ::NarrativeExpansion.DossierBridge;
    if("Reactions" in ::NarrativeExpansion) ctx.reactions <- ::NarrativeExpansion.Reactions;
    return ctx;
};
foreach(definition in N.Registry.Definitions) if (definition.ID=="event.ne_stage1_stranger_by_the_road") {
    // Preserve the existing compiler definitions and accepted recruitment mechanics.
    local previous="onChoice" in definition ? definition.onChoice : null;
    definition.onChoice <- function(ctx,choice) {
        if(previous!=null) previous(ctx,choice);
        if (choice=="Help") ctx.dossier.record(ctx.actors.stranger,ctx.event.ID,choice,"The company rescued him by the roadside.");
    };
}
if (N.DossierTest) {
    if (!N.DossierBridge.available()) throw "Dossier integration test requires Dossier API v1";
    // Isolate this consumer spike from the deferred architecture/compiler checks.
    for(local i=N.Registry.Definitions.len()-1;i>=0;i--)
        if (("TestOnly" in N.Registry.Definitions[i] && N.Registry.Definitions[i].TestOnly)
            || "Reaction" in N.Registry.Definitions[i]) N.Registry.Definitions.remove(i);
    ::include("narrative_expansion_stage1/custom/dossier_probe");
}
N.BB.log("DOSSIER_INTEGRATION available="+N.DossierBridge.available()+" isolated_test="+N.DossierTest);
