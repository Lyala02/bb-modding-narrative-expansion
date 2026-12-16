// Optional companion for supplied disposable review saves; never in NE packages.
::ReleaseReview <- {Version="0.1.0",Pending=null,Choice=null,Mod=null,Status=null,StatusEpoch=-1};
local R=::ReleaseReview,H=::Hooks.register("mod_release_review",R.Version,"Release review tools");
H.require("mod_modern_hooks >= 0.6.0","mod_msu >= 1.9.0","mod_dynamic_character_dossier >= 0.9.3","mod_narrative_expansion_stage1 >= 0.9.2");
R.Hooks <- H;
H.queue(">mod_msu",">mod_dynamic_character_dossier",">mod_narrative_expansion_stage1",function(){
    local R=::ReleaseReview,D=::DynamicCharacterDossier,N=::NarrativeExpansion;
    ::include("release_review/catalogue");
    R.Mod=::MSU.Class.Mod("mod_release_review",R.Version,"Release review tools");
    R.owned <- function(){
        try{return ::World.Flags!=null && ::World.Flags.get("ReleaseReview.Owner")==::World.Assets.getName()
            && ::World.Assets.getName().find("AB Review ")==0 && !::World.Assets.isIronman();}catch(e){return false;}
    };
    R.report <- function(text,label=null){::logInfo("[ReleaseReview] "+text);this.Status.unlock();this.Status.setDescription(text);this.Status.set(label==null ? text:label,true,false,false,true,false);this.Status.lock("Review status");};
    R.request <- function(action){
        if(!this.owned()){this.report("Load a supplied AB Review disposable save first.","Load review save");return;}
        this.Pending={Action=action,Flags=::World.Flags,Name=::World.Assets.getName(),Epoch=D.CampaignEpoch};
        this.report("Requested. Close settings and return to the map.","Close all menus");
    };
    local page=R.Mod.ModSettings.addPage("Review");
    R.Status=page.addStringSetting("Status","Load review save","Status");R.Status.setPersistence(false);R.Status.lock("Review status");
    local choices=[];foreach(row in R.Catalogue)choices.push(row.Label);
    R.Choice=page.addEnumSetting("Story",choices[0],choices,"Story / encounter","Visual catalogue only: supplied names, original text and art paths. Pages have no gameplay effects. Gameplay routes remain in the prepared saves.");R.Choice.setPersistence(false);
    foreach(option in [{ID="Gallery",Name="Read selected story",Action="gallery"},
        {ID="Career",Name="Open careers",Action="career"},{ID="Archive",Name="Open Fallen / Former",Action="archive"},
        {ID="Company",Name="Open company profile",Action="company"},{ID="Exchange",Name="Open Exchange appointment",Action="exchange"}]) {
        local action=option.Action,button=page.addButtonSetting(option.ID,null,option.Name,"Supplied disposable review saves only. Close settings after pressing.");button.setPersistence(false);button.addBeforeChangeCallback(function(){::ReleaseReview.request(action);});
    }
    // Existing opted-in test controls remain available, with their usual labels.
    if(!D.TestMode){D.TestMode=true;::include("dynamic_character_dossier/integration/test_controls");}
    if(!N.TestMode){
        N.TestMode=true;
        // Normal NE already included test_controls while TestMode was false.
        // Native include caching will not rerun that skipped conditional body.
        local testing=N.SettingsMod.ModSettings.addPage("Testing");
        local prompt=testing.addBooleanSetting("PromptTests",false,"Prompt test events","Disposable review saves only. Prefer the targeted training buttons or the detached Review catalogue.");
        prompt.setPersistence(false);prompt.addBeforeChangeCallback(function(value){::NarrativeExpansion.PromptTests=value;});
        ::include("narrative_expansion_stage1/integration/test_060");
    }
    N.PromptTests=false;
});
H.hook("scripts/events/event_manager",function(q){q.create=@(__original)function(){__original();this.m.Events.push(::new("scripts/events/release_review_gallery_event"));};});
H.hook("scripts/states/world_state",function(q){
    q.onDeserialize=@(__original)function(input){::ReleaseReview.Pending=null;return __original(input);};
    q.onUpdate=@(__original)function(){
        local result=__original(),R=::ReleaseReview,p=R.Pending;
        if(R.owned() && R.StatusEpoch!=::DynamicCharacterDossier.CampaignEpoch){R.StatusEpoch=::DynamicCharacterDossier.CampaignEpoch;R.report("Review save ready. Hover Status for the latest detail.","Ready");}
        if(p==null)return result;
        if(!R.owned() || ::World.Flags!=p.Flags || ::World.Assets.getName()!=p.Name || ::DynamicCharacterDossier.CampaignEpoch!=p.Epoch){R.Pending=null;R.report("Cancelled: the loaded review company changed.","Company changed");return result;}
        if(::DynamicCharacterDossier.Loading || ::MSU.Serialization.IsLoading || this.isInLoadingScreen() || this.isInputLocked()
            || this.m.MenuStack.hasBacksteps() || ::MSU.SettingsScreen.isVisible() || ::MSU.SettingsScreen.isAnimating()
            || this.m.EventScreen.isVisible() || this.m.EventScreen.isAnimating() || ::Tactical.isActive())return result;
        R.Pending=null;
        try {
            if(p.Action=="gallery") {
                local selected=null;foreach(row in R.Catalogue)if(row.Label==R.Choice.getValue()){selected=row;break;}
                if(selected==null)throw "Unknown catalogue row";
                local event=::World.Events.getEvent("event.release_review_gallery");event.m.ReviewPages=selected.Pages;event.m.ReviewIndex=0;event.m.Title=selected.Title;
                local fire=function(){return ::World.Events.fire("event.release_review_gallery",false);};
                local ok="AgentBridge" in getroottable() ? ::AgentBridge.withEvent(fire):fire();
                if(!ok)throw "Native preview event refused";
            }else if(p.Action=="career")this.showCharacterScreen();
            else if(p.Action=="archive")this.topbar_options_module_onObituaryButtonClicked();
            else if(p.Action=="company") {if(!("DynamicCompanyProfile" in getroottable()))throw "Company Profile is not installed";this.DCP_openCompany();}
            else if(p.Action=="exchange") {if(!("OldExchangeRuntime" in getroottable()) || !::OldExchangeRuntime.UI.open())throw "No active Exchange appointment at this position";}
            R.report("Opened. Review freely; reload the supplied save to undo gameplay choices.","Opened");
        }catch(e){R.report("Could not open: "+e,"Unavailable");}
        return result;
    };
});
