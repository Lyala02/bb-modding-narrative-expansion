local N = ::NarrativeExpansion;
local mod = N.MH;
mod.hook("scripts/events/event_manager", function(q) {
    q.create = @(__original) function() {
        __original();
        // Director installs five gateways; direct story objects are lazy debug views.
        if("Director" in ::NarrativeExpansion)return;
        foreach (definition in ::NarrativeExpansion.Registry.active()) {
            if (this.getEvent(definition.ID) != null) throw "Duplicate native event: " + definition.ID;
            local event = ::new("scripts/events/ne_narrative_event");
            event.configure(definition); this.m.Events.push(event);
            ::NarrativeExpansion.BB.log("EVENT_REGISTERED id=" + definition.ID);
        }
    };
});
mod.hook("scripts/states/world_state", function(q) {
    q.onShow = @(__original) function() {
        local result=__original();
        // Collection belongs to the Exchange. Observe its saved public status
        // when returning to the world, outside its payment transaction.
        ::NarrativeExpansion.CrossModPilots.observeClaim();
        return result;
    };
    q.onUpdate = @(__original) function() {
        local result=__original();
        // In-world shops return through ordinary frames without world.onShow.
        // Read the public saved receipt only after native payment has returned.
        if("CrossModPilots" in ::NarrativeExpansion)::NarrativeExpansion.CrossModPilots.observeClaim();
        // The event scheduler is idle while the world is paused. MSU changes
        // still settle on a world frame after loading/combat has finished.
        if("Modules" in ::NarrativeExpansion)::NarrativeExpansion.Modules.synchronize();
        return result;
    };
    q.onInit = @(__original) function() {
        if("Modules" in ::NarrativeExpansion)::NarrativeExpansion.Modules.reset();
        if("Test060" in ::NarrativeExpansion)::NarrativeExpansion.Test060.reset();
        ::NarrativeExpansion.SceneSafety.advanceEpoch();
        if ("Reactions" in ::NarrativeExpansion) ::NarrativeExpansion.Reactions.advanceEpoch();
        return __original();
    };
    q.onSerialize = @(__original) function(_out) {
        ::NarrativeExpansion.BB.snapshot("SAVE"); return __original(_out);
    };
    q.onDeserialize = @(__original) function(_in) {
        if("Modules" in ::NarrativeExpansion)::NarrativeExpansion.Modules.reset();
        if("Test060" in ::NarrativeExpansion)::NarrativeExpansion.Test060.reset();
        ::NarrativeExpansion.SceneSafety.advanceEpoch();
        // Native deserialize reuses World.Flags: object identity cannot reject
        // a prepared choice left over from the previously loaded campaign.
        if ("Reactions" in ::NarrativeExpansion) ::NarrativeExpansion.Reactions.advanceEpoch();
        local result = __original(_in); ::NarrativeExpansion.BB.snapshot("LOAD");
        if (::NarrativeExpansion.TestMode) ::NarrativeExpansion.BB.schedulerSnapshot(::World.Events, "LOAD");
        return result;
    };
});
// Persist names in vanilla item tags rather than the unserialized m.Name field.
mod.hook("scripts/items/item", function(q) {
    q.getName = @(__original) function() {
        return ::NarrativeExpansion.BB.itemName(this, __original());
    };
});
mod.hook("scripts/events/event_manager", function(q) {
    q.m.NEProbeAt <- -9000.0;
    q.m.NEProbeReason <- "";
    q.m.NESchedulerLogAt <- -9000.0;
    local scheduleTests=function(manager, original) {
        if("Test060" in ::NarrativeExpansion)::NarrativeExpansion.Test060.update();
        if (!::NarrativeExpansion.TestMode || !::NarrativeExpansion.PromptTests) {
            local result = original();
            if (::NarrativeExpansion.TestMode && ::Time.getRealTimeF() - manager.m.NESchedulerLogAt >= 15.0) {
                manager.m.NESchedulerLogAt = ::Time.getRealTimeF();
                ::NarrativeExpansion.BB.schedulerSnapshot(manager, "NORMAL");
            }
            return result;
        }
        local now = ::Time.getRealTimeF();
        if (now - manager.m.NEProbeAt >= 3.0) {
            manager.m.NEProbeAt = now;
            foreach (definition in ::NarrativeExpansion.Registry.active()) {
                if("Packs" in ::NarrativeExpansion && "Pack" in definition && !::NarrativeExpansion.Packs.enabled(definition.Pack))continue;
                if("Test060" in ::NarrativeExpansion && ::NarrativeExpansion.Test060.Target!=null && definition.ID!=::NarrativeExpansion.Test060.Target)continue;
                local event = manager.getEvent(definition.ID);
                // Actor-scoped receipts must use this attempt's selected learner,
                // not references retained from the previous native event screen.
                local reason = event.getBlockReason();
                local ctx = ::NarrativeExpansion.Runner.context(event);
                if (ctx.state.event.get("Completed")) continue;
                local label = definition.ID + ":" + reason;
                if (label != manager.m.NEProbeReason) {
                    manager.m.NEProbeReason = label; ctx.log("TEST_CONDITION " + reason + " day=" + ctx.world.day());
                }
                if (reason == "eligible" && manager.canFireEvent()) {
                    event.clear(); event.update();
                    if (event.getScore() > 0 && manager.fire(definition.ID, false)) {
                        manager.m.IsEventShown = true;
                        ctx.log("TEST_TRIGGER successful"); return;
                    }
                }
                break;
            }
        }
        return original();
    };
    q.update = @(__original) function() {
        ::NarrativeExpansion.BB.repairCheckClock(this);
        if("Modules" in ::NarrativeExpansion)::NarrativeExpansion.Modules.synchronize();
        return scheduleTests(this, __original);
    };
});

// Reconstruct owned NE effects before native combat deployment uses costs.
mod.hook("scripts/entity/tactical/player",function(q){
    q.onCombatStart = @(__original) function(){
        if(::NarrativeExpansion.SceneSafety.active(this))::NarrativeExpansion.Techniques.combatStart(this);
        if("Ninth" in ::NarrativeExpansion && ::NarrativeExpansion.SceneSafety.active(this))::NarrativeExpansion.Ninth.restore(this);
        return __original();
    };
    q.updateLevel = @(__original) function(){local before=this.getLevel(),result=__original();
        if(this.getLevel()!=before && "Ninth" in ::NarrativeExpansion && ::NarrativeExpansion.Ninth.owned(this)){
            try{::NarrativeExpansion.Ninth.restore(this);}catch(error){::NarrativeExpansion.BB.log("NINTH_MEMORY pending="+error);}
            this.getSkills().update();::NarrativeExpansion.Modules.Pending=true;
        }
        return result;
    };
});
