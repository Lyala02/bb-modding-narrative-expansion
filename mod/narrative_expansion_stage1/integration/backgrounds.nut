local N=::NarrativeExpansion;
N.Backgrounds <- {
    CurrentSettlement=null,
    Definitions=[
        {Script="ne_corpse_carter_background",Base="gravedigger_background",ID="background.ne_corpse_carter",Coastal=false},
        {Script="ne_tollboat_hand_background",Base="fisherman_background",ID="background.ne_tollboat_hand",Coastal=true},
        {Script="ne_disbanded_levy_background",Base="militia_background",ID="background.ne_disbanded_levy",Coastal=false},
        {Script="ne_last_watchman_background",Base="gravedigger_background",ID="background.ne_last_watchman",Coastal=false,EventOnly=true},
        {Script="ne_uncounted_background",Base="gravedigger_background",ID="background.ne_uncounted",Coastal=false,EventOnly=true},
        {Script="ne_company_cantor_background",Base="minstrel_background",ID="background.ne_company_cantor",Coastal=false,EventOnly=true},
        {Script="ne_caravan_ropewalker_background",Base="juggler_background",ID="background.ne_caravan_ropewalker",Coastal=false,EventOnly=true},
        {Script="ne_siege_sapper_background",Base="miner_background",ID="background.ne_siege_sapper",Coastal=false,EventOnly=true},
        {Script="ne_disgraced_bailiff_background",Base="messenger_background",ID="background.ne_disgraced_bailiff",Coastal=false,EventOnly=true},
        {Script="ne_broken_banner_veteran_background",Base="retired_soldier_background",ID="background.ne_broken_banner_veteran",Coastal=false,EventOnly=true}
    ],
    function find(script){foreach(def in this.Definitions)if(def.Script==script)return def;return null;},
    function owned(bro){if(bro==null)return false;foreach(def in this.Definitions)if(def.ID==bro.getBackground().getID())return true;return false;},
    function removeDisabled(roster){
        if(::NarrativeExpansion.Packs.enabled("Backgrounds"))return;
        local remove=[];foreach(bro in roster.getAll())if(this.owned(bro))remove.push(bro);
        foreach(bro in remove)roster.remove(bro);
    },
    function settlePools(){
        if(::NarrativeExpansion.Packs.enabled("Backgrounds"))return;
        foreach(settlement in ::World.EntityManager.getSettlements())this.removeDisabled(::World.getRoster(settlement.getID()));
    },
    function nearCoast(){
        local player=::World.State.getPlayer();
        foreach(settlement in ::World.EntityManager.getSettlements())
            if(settlement.isCoastal() && player.getTile().getDistanceTo(settlement.getTile())<=3)return true;
        return false;
    },
    function allowed(script){
        if(!::NarrativeExpansion.Packs.enabled("Backgrounds"))return false;
        local def=this.find(script);if(def==null)return script=="ne_stage1_roadside_stranger_background";
        // Native militia also filters the finished hiring roster by lowborn
        // status; its draft-list callback alone does not express that rule.
        if(::World.Assets.getOrigin().getID()=="scenario.militia"
            && ["ne_company_cantor_background","ne_caravan_ropewalker_background","ne_disgraced_bailiff_background","ne_broken_banner_veteran_background"].find(script)!=null)return false;
        // Let the current native origin filter the equivalent baseline.
        local candidates=[def.Base];::World.Assets.getOrigin().onUpdateDraftList(candidates);
        return candidates.find(def.Base)!=null;
    },
    function addFiltered(draft){
        if(!::NarrativeExpansion.Packs.enabled("Backgrounds") || this.CurrentSettlement==null)return;
        // Called after native onUpdateDraftList; each custom background shares
        // its baseline's attributes/lowborn status, so origin exclusions apply.
        foreach(def in this.Definitions)
            if(!("EventOnly" in def) && draft.find(def.Base)!=null && (!def.Coastal || this.CurrentSettlement.isCoastal()) && draft.find(def.Script)==null)
                draft.push(def.Script);
    },
    function qualifies(bro,kind){
        bro=::NarrativeExpansion.SceneSafety.unwrap(bro);
        if(!::NarrativeExpansion.Reactions.settled() || !::NarrativeExpansion.SceneSafety.active(bro))return false;
        if(kind=="undead"){
            return ::Dossier.hasMilestone(bro,"grave_walker");
        }
        return kind=="military" && bro.getBackground().isCombatBackground();
    },
    function select(kind){
        if(!::NarrativeExpansion.Reactions.settled())return null;
        foreach(candidate in ::World.getPlayerRoster().getAll()){
            local bro=::NarrativeExpansion.SceneSafety.unwrap(candidate);if(!::NarrativeExpansion.SceneSafety.active(bro))continue;
            if(this.qualifies(bro,kind))return bro;
        }
        return null;
    }
};
N.MH.hook("scripts/entity/world/settlement",function(q){
    q.updateRoster = @(__original) function(force=false){
        local previous=::NarrativeExpansion.Backgrounds.CurrentSettlement;
        ::NarrativeExpansion.Backgrounds.CurrentSettlement=this;
        try{local result=__original(force);::NarrativeExpansion.Backgrounds.CurrentSettlement=previous;return result;}
        catch(error){::NarrativeExpansion.Backgrounds.CurrentSettlement=previous;throw error;}
    };
});
N.MH.hookTree("scripts/scenarios/world/starting_scenario",function(q){
    q.onUpdateDraftList = @(__original) function(draft){
        local result=__original(draft);::NarrativeExpansion.Backgrounds.addFiltered(draft);return result;
    };
});
N.MH.hook("scripts/ui/screens/world/modules/world_town_screen/town_hire_dialog_module",function(q){
    q.queryHireInformation = @(__original) function(){
        ::NarrativeExpansion.Backgrounds.removeDisabled(::World.getRoster(this.m.RosterID));return __original();
    };
    q.onHireRosterEntry = @(__original) function(entityID){
        local entry=this.findEntityWithinRoster(entityID);
        if(::NarrativeExpansion.Backgrounds.owned(entry) && !::NarrativeExpansion.Packs.enabled("Backgrounds"))
            return {Result=::Const.UI.Error.RosterEntryNotFound,Assets=null};
        local epoch=::NarrativeExpansion.SceneSafety.Epoch,world=::World.Flags,flags=entry==null ? null : entry.getFlags();
        local result=__original(entityID);
        if(typeof result=="table" && "Result" in result && result.Result==0 && ::NarrativeExpansion.Backgrounds.owned(entry)
            && epoch==::NarrativeExpansion.SceneSafety.Epoch && world==::World.Flags && flags==entry.getFlags() && ::NarrativeExpansion.SceneSafety.active(entry))
            try{
                local written=::Dossier.record(entry,"narrative_event",{event="event.ne_hiring_pool",choice="Hire",title="Joined from the hiring roster",text="The company recruited him from a settlement hiring roster as a "+entry.getBackground().getName()+".",category="events"},
                    {source=::NarrativeExpansion.ID,dedupeKey="ne_pool_hire",importance="anchor"});
                if(written!=true && !::Dossier.has(entry,"event.ne_hiring_pool","Hire"))throw "Hiring provenance was denied";
            }catch(error){
                // The native transfer and fee have completed. Preserve its UI
                // result and report missing provenance without claiming a fact.
                ::NarrativeExpansion.BB.log("HIRING_PROVENANCE unavailable="+error);
            }
        return result;
    };
});
