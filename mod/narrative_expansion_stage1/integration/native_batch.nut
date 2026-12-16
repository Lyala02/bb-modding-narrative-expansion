// Optional test-only evidence provider. DCD does not depend on NE. This wraps
// the real scene runner without forcing eligibility, replaying rewards or
// changing how scenes are chosen. Diagnostics never change scene outcomes.
local N=::NarrativeExpansion;
if(!N.TestMode || !("Dossier" in getroottable()) || !::Dossier.hasCapability("native_batch_observer_v1"))return;
local emit=function(check,status,detail) {
    try {::Dossier.reportTestObservation(check,status,detail);}
    catch(error){::logWarning("[NE] Native batch diagnostic unavailable: "+error);}
};
local prompt=N.Runner.enterPrompt,choice=N.Runner.enterChoice;
local observe=function(event,option,screen,beforeMoney,priorCompleted) {
    try {
        local ctx=::NarrativeExpansion.Runner.context(event,screen),actors="";
        foreach(role,bro in event.m.NEActors)if(bro!=null)actors+=role+":"+::Dossier.get(bro).UID+";";
        emit("ne-choice","INFO","event="+event.m.NEDefinition.ID+" choice="+option.ID+" outcome="+option.Outcome
            +" actors="+actors+" completed="+ctx.state.event.get("Completed")+" prior_completed="+priorCompleted
            +" crowns_before="+beforeMoney+" crowns_after="+::World.Assets.getMoney()+" human_native_effect_and_chronicle_confirmation_required=true");
    }catch(error){::logWarning("[NE] Native batch observation unavailable: "+error);}
};
N.Runner.enterPrompt = function(event,screen) {
    local result=prompt.call(this,event,screen);
    emit("ne-prompt","INFO","event="+event.m.NEDefinition.ID+" available_choices="+screen.Options.len()+" natural_scheduler_unchanged=true");
    return result;
};
N.Runner.enterChoice = function(event,option,screen) {
    local completed=null,money=null;
    try {completed=this.context(event,screen).state.event.get("Completed");money=::World.Assets.getMoney();}catch(error){}
    try {
        local result=choice.call(this,event,option,screen);
        observe(event,option,screen,money,completed);
        return result;
    }catch(error){emit("ne-choice","FAIL","event="+event.m.NEDefinition.ID+" choice="+option.ID+" refused_or_interrupted="+error);throw error;}
};
