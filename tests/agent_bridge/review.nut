// Private authoring commands for the optional review companion.
::AgentBridge.register("review.prepare_owner",function(args){
    if(!("ReleaseReview" in getroottable()))throw "Review companion absent";
    ::World.Flags.set("ReleaseReview.Owner",::World.Assets.getName());
    ::World.State.getPlayer().setVisibilityMult(0.0);::World.State.m.AIEngageCallback=null;
    return {Owned=::ReleaseReview.owned(),Rows=::ReleaseReview.Catalogue.len(),DCDTest=::DynamicCharacterDossier.TestMode,NETest=::NarrativeExpansion.TestMode,
        NETestingPage=::NarrativeExpansion.SettingsMod.ModSettings.getPage("Testing")!=null};
});
::AgentBridge.register("review.open_settings",function(args){
    local w=::World.State;w.toggleMenuScreen();w.main_menu_module_onModOptionsPressed();return true;
});
::AgentBridge.register("review.close_world_menu",function(args){
    local w=::World.State;if(w.m.WorldMenuScreen.isVisible())w.toggleMenuScreen();return true;
},"owned");
::AgentBridge.register("review.snapshot",function(args){
    local stories=[];foreach(bro in ::World.getPlayerRoster().getAll())stories.push(::Dossier.get(bro));
    return {Money=::World.Assets.getMoney(),Account=::OldExchangeRuntime.Store.capture().Raw,
        Company=::DynamicCompanyProfile.Core.copy(::DynamicCompanyProfile.Data),People=stories};
});
