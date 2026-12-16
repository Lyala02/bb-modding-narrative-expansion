local N=::NarrativeExpansion;
N.Techniques <- {
    SpacingDays=3,LastDayKey="NE.Techniques.LastDisplayedDay",
    function equipped(bro,id){
        if(!::NarrativeExpansion.SceneSafety.active(bro))return false;
        local def=::NarrativeExpansion.TechniqueLedger.definition(id);if(def==null || !bro.getSkills().hasSkill(def.Skill))return false;
        local slot=id=="shield_drill" ? ::Const.ItemSlot.Offhand : ::Const.ItemSlot.Mainhand;
        local item=bro.getItems().getItemAtSlot(slot);if(item==null)return false;
        return id=="shield_drill" ? item.isItemType(::Const.Items.ItemType.Shield) : item.isWeaponType(::Const.Items.WeaponType.Bow);
    },
    function teacher(id){
        if(!::NarrativeExpansion.Packs.enabled("Techniques") || !::NarrativeExpansion.Reactions.settled())return null;
        if(this.fixtureRoute(id)){
            local fixture=::NarrativeExpansion.Test060.find("teacher");
            return this.equipped(fixture,id) && ::Dossier.hasMilestone(fixture,"veteran") ? fixture : null;
        }
        foreach(candidate in ::World.getPlayerRoster().getAll()){
            local bro=::NarrativeExpansion.SceneSafety.unwrap(candidate);
            if(this.equipped(bro,id) && ::Dossier.hasMilestone(bro,"veteran"))return bro;
        }return null;
    },
    function learner(id,teacher){
        if(teacher==null || !this.equipped(teacher,id))return null;
        if(this.fixtureRoute(id)){
            foreach(role in ["1","2","3"]){local bro=::NarrativeExpansion.Test060.find(role);
                if(bro!=teacher && this.equipped(bro,id) && ::NarrativeExpansion.TechniqueLedger.read(bro.getFlags())==null
                    && !bro.getFlags().get(::NarrativeExpansion.TechniqueLedger.definition(id).Receipt+".Completed"))return bro;
            }return null;
        }
        foreach(candidate in ::World.getPlayerRoster().getAll()){
            local bro=::NarrativeExpansion.SceneSafety.unwrap(candidate);
            if(bro!=teacher && this.equipped(bro,id) && ::NarrativeExpansion.TechniqueLedger.read(bro.getFlags())==null
                && !bro.getFlags().get(::NarrativeExpansion.TechniqueLedger.definition(id).Receipt+".Completed"))return bro;
        }return null;
    },
    function fixtureRoute(id){
        if(!::NarrativeExpansion.TestMode || !("Test060" in ::NarrativeExpansion))return false;
        local target=id=="shield_drill" ? "event.ne_shield_and_door" : "event.ne_ten_breaths_before_shot";
        return ::NarrativeExpansion.Test060.Target==target;
    },
    function spaced(){local previous=::World.Flags.get(this.LastDayKey);return typeof previous!="integer" || ::World.getTime().Days-previous>=this.SpacingDays;},
    function available(ctx,id){
        local prepared="sceneEvent" in ctx && ::NarrativeExpansion.SceneSafety.current(ctx.sceneEvent)
            && "NETrainingPromptDay" in ctx.sceneEvent.m && ctx.sceneEvent.m.NETrainingPromptDay==::World.getTime().Days;
        return ::NarrativeExpansion.Packs.enabled("Techniques") && (this.spaced() || prepared) && "teacher" in ctx.actors && "learner" in ctx.actors
            && ctx.actors.teacher!=ctx.actors.learner && this.equipped(ctx.actors.teacher,id) && this.equipped(ctx.actors.learner,id)
            && ::Dossier.hasMilestone(ctx.actors.teacher,"veteran") && ::NarrativeExpansion.TechniqueLedger.read(ctx.actors.learner.getFlags())==null;
    },
    function check(ctx,id){
        ::NarrativeExpansion.SceneSafety.checkActor(ctx,"teacher");::NarrativeExpansion.SceneSafety.checkActor(ctx,"learner");
        if(!this.available(ctx,id))throw "Narrative training no longer eligible";
        local teacher=::NarrativeExpansion.Extension.capture(ctx.actors.teacher),learner=::NarrativeExpansion.Extension.capture(ctx.actors.learner);
        if(!::NarrativeExpansion.Modules.canWrite(teacher) || !::NarrativeExpansion.Modules.canWrite(learner)
            || ::NarrativeExpansion.Extension.resolve(teacher)!=ctx.actors.teacher || ::NarrativeExpansion.Extension.resolve(learner)!=ctx.actors.learner)
            throw "Narrative training provider is not ready";
        ::NarrativeExpansion.SceneSafety.checkCampaign(ctx.sceneEvent);
    },
    function award(ctx,id){
        this.check(ctx,id);local L=::NarrativeExpansion.TechniqueLedger,def=L.definition(id),learner=ctx.actors.learner,teacher=ctx.actors.teacher;
        local teacherRef=::NarrativeExpansion.Extension.capture(teacher),learnerRef=::NarrativeExpansion.Extension.capture(learner);
        if(!::NarrativeExpansion.Modules.canWrite(teacherRef) || !::NarrativeExpansion.Modules.canWrite(learnerRef)
            || ::NarrativeExpansion.Extension.resolve(teacherRef)!=teacher || ::NarrativeExpansion.Extension.resolve(learnerRef)!=learner)
            throw "Narrative training identity cannot be captured";
        local day=::World.getTime().Days,source=::NarrativeExpansion.ID+":"+id;
        local learnerFlags=learner.getFlags();::NarrativeExpansion.Modules.Pending=true;
        L.begin(learnerFlags,id,day,teacherRef.UID,source);
        try{
            ::NarrativeExpansion.SceneSafety.checkCampaign(ctx.sceneEvent);
            if(::NarrativeExpansion.Extension.resolve(teacherRef)!=teacher || ::NarrativeExpansion.Extension.resolve(learnerRef)!=learner)throw "Narrative training identity changed";
            // Publish an inactive row until native ownership has completed.
            // A later interruption must not leave an active benefit claim.
            if(::NarrativeExpansion.Extension.setPresentation(learnerRef,::NarrativeExpansion.ID+":training",this.presentation(L.read(learnerFlags),false))!=true)
                throw "Narrative training presentation was denied";
            ::NarrativeExpansion.SceneSafety.checkCampaign(ctx.sceneEvent);
            ::NarrativeExpansion.SceneSafety.checkActor(ctx,"learner");
            L.finish(learnerFlags);this.restore(learner);
            ::NarrativeExpansion.Extension.recordTeaching(teacherRef,learnerRef,{source=source});
            if(!::NarrativeExpansion.Modules.canWrite(teacherRef) || !::NarrativeExpansion.Modules.canWrite(learnerRef)
                || ::NarrativeExpansion.Extension.resolve(teacherRef)!=teacher || ::NarrativeExpansion.Extension.resolve(learnerRef)!=learner
                || !::Dossier.hasMilestone(teacher,"teacher") || !::Dossier.hasMilestone(learner,"learned_on_road"))
                throw "Narrative teaching attestation was not accepted";
            if(::NarrativeExpansion.Extension.resolve(teacherRef)!=teacher || ::NarrativeExpansion.Extension.resolve(learnerRef)!=learner
                || !::NarrativeExpansion.Modules.canWrite(teacherRef) || !::NarrativeExpansion.Modules.canWrite(learnerRef))
                throw "Narrative teaching identity changed during qualification read";
            ::NarrativeExpansion.SceneSafety.checkCampaign(ctx.sceneEvent);
            ::NarrativeExpansion.SceneSafety.checkActor(ctx,"learner");::NarrativeExpansion.SceneSafety.checkActor(ctx,"teacher");
            this.restore(learner);
            ::NarrativeExpansion.BB.notice(ctx.sceneScreen,def.Icon,learner.getName()+" learns "+def.Name);
            ::NarrativeExpansion.BB.log("TECHNIQUE_AWARDED uid="+learnerRef.UID+" id="+id+" teacher="+teacherRef.UID+" day="+day);
        }catch(error){
            // A changed epoch must never write into a loaded campaign.
            if(::NarrativeExpansion.SceneSafety.current(ctx.sceneEvent) && ::NarrativeExpansion.SceneSafety.active(learner) && learner.getFlags()==learnerFlags)L.interrupt(learnerFlags);
            throw error;
        }
    },
    function presentation(row,enabled){
        local def=::NarrativeExpansion.TechniqueLedger.definition(row.ID);
        return {Title=def.Name,Text=row.ID=="shield_drill" ? "Knock Back costs 3 less Fatigue. Taught in The Shield and the Door." : "Aimed Shot costs 2 less Fatigue. Taught in Ten Breaths Before the Shot.",Icon="ui/"+def.Icon,Day=row.Day,Enabled=enabled};
    },
    function restore(bro,acceptedOnly=false){
        local row=::NarrativeExpansion.TechniqueLedger.read(bro.getFlags()),skills=bro.getSkills(),existing=skills.getSkillByID("effects.ne_earned_technique");
        // Combat reconstruction uses the last accepted saved status. A world
        // toggle still waiting for DCD must not write through a combat lock.
        local enabled=acceptedOnly ? row!=null && row.PresentationEnabled : ::NarrativeExpansion.Packs.enabled("Techniques");
        if(!acceptedOnly && row!=null && row.Status=="earned" && row.PresentationEnabled!=enabled){
            local handle=::NarrativeExpansion.Extension.capture(bro),flags=bro.getFlags();
            if(!::NarrativeExpansion.Modules.canWrite(handle) || ::NarrativeExpansion.Extension.resolve(handle)!=bro
                || ::NarrativeExpansion.Extension.setPresentation(handle,::NarrativeExpansion.ID+":training",this.presentation(row,enabled))!=true)
                throw "Technique toggle presentation was denied";
            if(::NarrativeExpansion.Extension.resolve(handle)!=bro || flags!=bro.getFlags())throw "Technique toggle identity changed";
            flags.set(::NarrativeExpansion.TechniqueLedger.Prefix+"PresentationEnabled",enabled);
        }
        if(row==null || row.Status!="earned" || !enabled){
            if(existing!=null)skills.removeByID("effects.ne_earned_technique");return;
        }
        if(existing==null){existing=::new("scripts/skills/effects/ne_earned_technique_effect");existing.configure(row);skills.add(existing);}
        else existing.configure(row);
    },
    function combatStart(bro){
        try{this.restore(bro,true);}
        catch(error){::NarrativeExpansion.BB.log("TECHNIQUE_COMBAT_RESTORE unavailable="+error);}
    }
};
