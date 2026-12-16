// Three company-once lives, not a general quest service. Durable rows contain
// only finite stages, the recruited DCD UID, dates and the selected approach.
local N=::NarrativeExpansion;
N.PersonalLives <- {
    Prefix="NE013.Personal.",
    Definitions={
        sapper={Background="background.ne_siege_sapper",Script="ne_siege_sapper_background",Recruit="ne013_sapper_recruit",Follow="ne013_sapper_measure",Finale="ne013_sapper_finale",Service=10,FinalService=30,
            RecruitCosts={Hire={crowns=450},HelpHire={crowns=350,tools=4},Leave={}},FollowCosts={Inspect={tools=4},Pay={crowns=120},Refuse={}},FinalCosts={Brace={crowns=100,tools=6},Prop={tools=2},Leave={}},Proofs={Brace="braced",Prop="propped"}},
        bailiff={Background="background.ne_disgraced_bailiff",Script="ne_disgraced_bailiff_background",Recruit="ne013_bailiff_hire",Follow="ne013_bailiff_accuse",Finale="ne013_bailiff_finale",Service=12,FinalService=35,
            RecruitCosts={Hire={crowns=350},SettleHire={crowns=400},Leave={}},FollowCosts={Hear={},Restitution={crowns=90},Dismiss={}},FinalCosts={Support={crowns=150},Testify={},Decline={}},Proofs={Support="supported",Testify="testified"}},
        veteran={Background="background.ne_broken_banner_veteran",Script="ne_broken_banner_veteran_background",Recruit="ne013_veteran_hire",Follow="ne013_veteran_rear",Finale="ne013_veteran_finale",Service=12,FinalService=35,
            RecruitCosts={Hire={crowns=650},ShareHire={crowns=600,food=10},Leave={}},FollowCosts={Share={food=8},Details={},End={}},FinalCosts={Remembrance={crowns=120},Names={},PutAway={}},Proofs={Remembrance="remembered",Names="names"}}
    },
    function descriptor(ctx){local key=ctx.nativeEvent.m.NEDefinition.Scene.Schedule.key;
        foreach(id,d in this.Definitions)foreach(stage,name in {Recruit=d.Recruit,Follow=d.Follow,Finale=d.Finale})if(key==name)return {ID=id,Stage=stage,Definition=d};
        throw "Unknown personal scene";},
    function prefix(id){return this.Prefix+id+".";},
    function read(id){local p=this.prefix(id),f=::World.Flags;return {Status=f.get(p+"Status"),UID=f.get(p+"UID"),RecruitDay=f.get(p+"RecruitDay"),FollowDay=f.get(p+"FollowDay"),Approach=f.get(p+"Approach"),Proof=f.get(p+"Proof")};},
    function subject(ctx,bro){local N=::NarrativeExpansion,d=this.descriptor(ctx),row=this.read(d.ID);
        return bro!=null && N.SceneSafety.active(bro) && !bro.isGuest() && typeof row.UID=="integer" && row.UID>0
            && N.Scenes.uid(bro)==row.UID && bro.getBackground().getID()==d.Definition.Background
            && (!("NEPersonal" in ctx.nativeEvent.m) || ctx.nativeEvent.m.NEPersonal.UID==row.UID);},
    function nearby(sapper=false){local player=::World.State.getPlayer();foreach(town in ::World.EntityManager.getSettlements()){
        if(player.getTile().getDistanceTo(town.getTile())>3)continue;
        // Quarry scenery is authored; the native settlement gate is a real
        // fortified settlement, not an invented attached-location type.
        if(!sapper || town.isMilitary())return true;
    }return false;},
    function when(ctx){local N=::NarrativeExpansion,d=this.descriptor(ctx),row=this.read(d.ID),day=::World.getTime().Days;
        if(!N.Extension.isReady())return false;
        if(d.Stage=="Recruit")return (row.Status==null || row.Status==false) && N.Backgrounds.allowed(d.Definition.Script)
            && ctx.company.rosterRoom() && ctx.company.temporaryRosterReady() && (d.ID=="veteran" || this.nearby(d.ID=="sapper"));
        local needed=d.Stage=="Follow" ? "recruited":"followed",previous=d.Stage=="Follow" ? row.RecruitDay:row.FollowDay;
        if(row.Status!=needed || typeof previous!="integer" || day<previous || day-previous<7)return false;
        local bro=N.Scenes.actor(row.UID);return this.subject(ctx,bro) && bro.getDaysWithCompany()>=(d.Stage=="Follow" ? d.Definition.Service:d.Definition.FinalService);
    },
    function directorDay(id,stage){local N=::NarrativeExpansion,d=this.Definitions[id],row=this.read(id),world=::World.Flags,epoch=N.SceneSafety.Epoch;
        if((stage!="Follow" && stage!="Finale") || row.Status!=(stage=="Follow" ? "recruited":"followed") || typeof row.UID!="integer")return null;
        local previous=stage=="Follow" ? row.RecruitDay:row.FollowDay,bro=N.Scenes.actor(row.UID);
        if(typeof previous!="integer" || bro==null || bro.isGuest() || bro.getBackground().getID()!=d.Background)return null;
        local day=::World.getTime().Days,service=bro.getDaysWithCompany(),minimum=stage=="Follow" ? d.Service:d.FinalService;
        if(world!=::World.Flags || epoch!=N.SceneSafety.Epoch || typeof service!="integer" || service<0 || previous>day)return null;
        return ::Math.max(previous+7,day-service+minimum);
    },
    function approach(id,choice){
        if(id=="sapper")return choice=="Inspect" ? "He marks where the packing can shift and makes the owner put a hand against it. \"Feel that before I move it.\""
            :choice=="Pay" ? "He costs the work aloud. When the owner asks whether the cheap answer would hold, he makes him wait for the rest of the sentence."
            :"He starts to say what the owner ought to have done, then stops and points to the loose brace. \"This first.\"";
        if(id=="bailiff")return choice=="Hear" ? "He reads a line about the cooper, then asks for it back. \"Raised his arm. I never saw the blow.\" The pen waits while he finds the shorter words."
            :choice=="Restitution" ? "He asks whether a line about the lost timber belongs here. The messenger says it belongs if he knows it. He crosses out the neighbour he never named."
            :"He has reached the part concerning the cooper. He shifts the sheet away from you, then brings it back into the light. \"He did come to ask.\"";
        return choice=="Share" ? "He has copied the names from the meal with Rolf. Oswin has a place beside his name. Dietmar has room for an answer that has not come."
            :choice=="Details" ? "He has kept the two accounts of the withdrawal. He taps the part both men saw: Oswin carried clear and buried. He leaves the next name alone."
            :"He shows you Rolf's inn written beside the list. \"If he hears anything, he can find me. I should leave him enough room to say it.\"";
    },
    function prepare(ctx){local N=::NarrativeExpansion,d=this.descriptor(ctx),e=ctx.nativeEvent;
        N.SceneSafety.checkCampaign(e);if(!this.when(ctx))throw "Personal story qualification changed";
        if(d.Stage!="Recruit"){N.SceneSafety.checkPreparedActor(e,"subject");if(!this.subject(ctx,ctx.actors.subject))throw "The recruited brother is unavailable";}
        e.m.NEPersonal <- {ID=d.ID,Stage=d.Stage,World=::World.Flags,Epoch=N.SceneSafety.Epoch,UID=this.read(d.ID).UID,Choice=null};
        if(d.Stage=="Finale")e.m.NESceneNames.personal_approach <- this.approach(d.ID,this.read(d.ID).Approach);
    },
    function current(ctx){local N=::NarrativeExpansion,e=ctx.nativeEvent;
        return N.SceneSafety.current(e) && "NEPersonal" in e.m && e.m.NEPersonal.World==::World.Flags && e.m.NEPersonal.Epoch==N.SceneSafety.Epoch;},
    function checkCurrent(ctx){::NarrativeExpansion.SceneSafety.checkCampaign(ctx.nativeEvent);if(!this.current(ctx))throw "Personal campaign owner changed";},
    function proof(ctx,record){local N=::NarrativeExpansion,d=this.descriptor(ctx);
        if(d.Stage!="Finale" || !this.current(ctx) || record.actor!="subject" || record.key!=d.Definition.Proofs[ctx.nativeEvent.m.NEPersonal.Choice])throw "Personal completion proof changed";
        N.SceneSafety.checkActor(ctx,"subject");local bro=ctx.actors.subject,handle=N.Extension.capture(bro);
        if(!this.subject(ctx,bro) || !N.Modules.canWrite(handle) || N.Extension.resolve(handle)!=bro)throw "Personal completion recipient changed";
        local outcome=N.SceneRecords.identity(ctx,record);outcome.Title <- ctx.nativeEvent.m.NEDefinition.Title;
        outcome.Text <- N.Scenes.renderNames(record.memory,ctx.nativeEvent.m.NESceneNames);outcome.Item <- "";
        outcome.Participants <- [{UID=handle.UID,Role="recipient",Name=ctx.nativeEvent.m.NESceneNames.subject}];this.checkCurrent(ctx);return {Handle=handle,Outcome=outcome};
    },
    function preflight(ctx,choice){local N=::NarrativeExpansion,d=this.descriptor(ctx),e=ctx.nativeEvent;
        N.SceneSafety.checkCampaign(e);if(!this.current(ctx) || !this.when(ctx))throw "Personal scene ownership changed";
        local costs=d.Stage=="Recruit" ? d.Definition.RecruitCosts:d.Stage=="Follow" ? d.Definition.FollowCosts:d.Definition.FinalCosts;
        if(!(choice.ID in costs))throw "Unknown personal decision";
        local cost=costs[choice.ID],plan=ctx.scenePlan;
        // The authored effects must match the finite fee/supply contract. This
        // catches a missing debit as well as an accidental double fee.
        foreach(resource,read in N.SceneEffects.Readers){local wanted=read()-(resource in cost ? cost[resource]:0);
            local planned="Resources" in plan ? plan.Resources[resource]:read();if(planned!=wanted)throw "Personal scene cost differs from its agreed terms";}
        local hired=d.Stage=="Recruit" && choice.ID!="Leave";
        if(plan.Recruits!=(hired ? 1:0) || (hired && (!("recruit" in plan.Created) || plan.Created.recruit!="character")))throw "Personal recruitment plan changed";
        if(d.Stage!="Recruit"){N.SceneSafety.checkActor(ctx,"subject");if(!this.subject(ctx,ctx.actors.subject))throw "Personal subject changed";}
        local qualifying=d.Stage=="Finale" && choice.ID in d.Definition.Proofs;
        if(choice.Records.len()!=(qualifying ? 1:0))throw "Personal memory must describe exactly one completed choice";
        e.m.NEPersonal.Choice=choice.ID;
        if(qualifying){local record=choice.Records[0];if("reward" in record || "distinction" in record || "item" in record)throw "Personal completion has no item, medal or perk reward";
            local planned=this.proof(ctx,record),existing=N.Extension.getOutcomes(planned.Handle);
            if(existing==null)throw "Personal completion history is unavailable";
            foreach(saved in existing)if(saved.Outcome.Event==planned.Outcome.Event)throw "This brother already has a personal completion memory";
            if(!N.Extension.canRecordOutcomes(planned.Handle,[planned.Outcome]))throw "Personal recipient cannot accept the exact completion memory";
            N.SceneSafety.checkCampaign(e);if(!this.current(ctx) || !this.when(ctx) || N.Extension.resolve(planned.Handle)!=ctx.actors.subject)throw "Personal proof owner changed during preflight";}
        N.SceneSafety.checkCampaign(e);if(!this.current(ctx) || !this.when(ctx))throw "Personal owner changed before commitment";
        this.checkCurrent(ctx);
        // Native effects are sequential and cannot be rolled back. Leave this
        // bounded intent closed to replay if any cost/transfer/XP write throws.
        local p=this.prefix(d.ID);::World.Flags.set(p+"Choice",choice.ID);::World.Flags.set(p+"Status","intent_"+d.Stage);
    },
    function choice(ctx,choice){local N=::NarrativeExpansion,d=this.descriptor(ctx),e=ctx.nativeEvent,p=this.prefix(d.ID);
        N.SceneSafety.checkCampaign(e);if(!this.current(ctx) || e.m.NEPersonal.Choice!=choice || ::World.Flags.get(p+"Status")!="intent_"+d.Stage || ::World.Flags.get(p+"Choice")!=choice)throw "Personal effect receipt changed";
        local day=::World.getTime().Days;
        if(d.Stage=="Recruit"){
            if(choice=="Leave"){::World.Flags.set(p+"Status","declined");return;}
            N.SceneSafety.checkActor(ctx,"recruit");local bro=ctx.actors.recruit,handle=N.Extension.capture(bro);
            if(handle==null || !N.Modules.canWrite(handle) || N.Extension.resolve(handle)!=bro || bro.getBackground().getID()!=d.Definition.Background)throw "Recruited personal identity was not admitted";
            this.checkCurrent(ctx);::World.Flags.set(p+"UID",handle.UID);::World.Flags.set(p+"RecruitDay",day);::World.Flags.set(p+"Status","recruited");return;
        }
        N.SceneSafety.checkActor(ctx,"subject");if(!this.subject(ctx,ctx.actors.subject))throw "Personal subject changed after effects";this.checkCurrent(ctx);
        if(d.Stage=="Follow"){::World.Flags.set(p+"Approach",choice);::World.Flags.set(p+"FollowDay",day);::World.Flags.set(p+"Status","followed");return;}
        if(!(choice in d.Definition.Proofs)){::World.Flags.set(p+"Status","closed");return;}
        // Intent precedes native addXP, including all native XP multipliers.
        ctx.actors.subject.addXP(100,true);N.SceneSafety.checkCampaign(e);N.SceneSafety.checkActor(ctx,"subject");
        if(!this.current(ctx) || !this.subject(ctx,ctx.actors.subject))throw "Personal XP recipient changed";this.checkCurrent(ctx);
        ::World.Flags.set(p+"Status","finishing");
    },
    function ownsProof(ctx){return "NEPersonal" in ctx.nativeEvent.m && ctx.nativeEvent.m.NEPersonal.Stage=="Finale";},
    function memoryWritten(ctx,record){local d=this.descriptor(ctx),p=this.prefix(d.ID);if(!this.current(ctx) || ::World.Flags.get(p+"Status")!="finishing")throw "Personal completion intent changed";
        ::World.Flags.set(p+"Proof",record.key);::World.Flags.set(p+"Status","completed");},
    function prompt(ctx,screen){},
    function result(ctx,choice){},
    function reconcile(){local N=::NarrativeExpansion;
        if(!N.Extension.isReady() || !N.Reactions.settled())return;
        local world=::World.Flags,epoch=N.SceneSafety.Epoch,wanted={},found={};
        foreach(id,d in this.Definitions){local row=this.read(id);if(["recruited","followed"].find(row.Status)!=null)wanted[d.Background] <- {ID=id,Row=row};}
        if(wanted.len()==0)return;
        // This runs at the settled world-frame boundary. Do not call
        // Scenes.actor: Dossier.get would deep-copy every brother's history
        // for each open chain. Only three known backgrounds need small handles.
        foreach(raw in ::World.getPlayerRoster().getAll()){
            local bro=N.SceneSafety.unwrap(raw);if(bro==null || !bro.isAlive() || bro.isGuest())continue;
            local background=bro.getBackground().getID();if(!(background in wanted))continue;
            local handle=N.Extension.capture(bro);
            // An unreadable provider is not evidence that a brother departed.
            if(handle==null)return;
            if(handle.UID==wanted[background].Row.UID){if(N.Extension.resolve(handle)!=bro)return;found[wanted[background].ID] <- true;}
            if(world!=::World.Flags || epoch!=N.SceneSafety.Epoch)return;
        }
        if(!N.Extension.isReady() || !N.Reactions.settled() || world!=::World.Flags || epoch!=N.SceneSafety.Epoch)return;
        foreach(background,target in wanted)if(!(target.ID in found)){
            local row=this.read(target.ID);
            if(row.Status==target.Row.Status && row.UID==target.Row.UID && world==::World.Flags && epoch==N.SceneSafety.Epoch)
                world.set(this.prefix(target.ID)+"Status","lost");
        }
    },
    function audience(actor){local N=::NarrativeExpansion;
        if(actor==null || !("Tactical" in getroottable()) || !("State" in ::Tactical) || ::Tactical.State==null
            || !N.SceneSafety.active(actor) || actor.isGuest() || !actor.isPlacedOnMap())return 0;
        local count=0,tile=actor.getTile();for(local i=0;i<6;i++)if(tile.hasNextTile(i)){
            local next=tile.getNextTile(i);if(!next.IsOccupiedByActor)continue;
            local other=N.SceneSafety.unwrap(next.getEntity());if(other!=actor && N.SceneSafety.active(other) && !other.isGuest() && other.isPlacedOnMap())count++;
        }
        return count==0 ? -5:count>=2 ? 5:0;
    },
    function refreshAudience(actor,properties){local N=::NarrativeExpansion;
        if(!N.SceneSafety.active(actor) || ("NEAudienceRefreshing" in actor.m && actor.m.NEAudienceRefreshing))return;
        local background=actor.getBackground(),skills=actor.getSkills();if(background==null || background.getID()!="background.ne_disgraced_bailiff" || skills.m.IsUpdating)return;
        if(background.m.NEAudienceBonus==this.audience(actor) && background.m.NEAudienceProperties==properties)return;
        actor.m.NEAudienceRefreshing <- true;
        try{skills.update();actor.m.NEAudienceRefreshing=false;}catch(error){actor.m.NEAudienceRefreshing=false;throw error;}
    }
};
N.MH.hook("scripts/entity/tactical/actor",function(q){
    q.getCurrentProperties=@(__original) function(){local p=__original();::NarrativeExpansion.PersonalLives.refreshAudience(this,p);return __original();};
});
N.MH.hook("scripts/skills/skill_container",function(q){
    q.update=@(__original) function(){
        local N=::NarrativeExpansion,container=this,state=this.m;
        if(state.IsUpdating || ("NEPersonalInitiativeUpdate" in state && state.NEPersonalInitiativeUpdate!=null))return __original();
        local affected=false;
        foreach(skill in state.Skills)if(!skill.isGarbage() && (skill.getID()=="background.ne_siege_sapper" || skill.getID()=="background.ne_broken_banner_veteran")){affected=true;break;}
        // Remember one removal transition, whose old published penalty can
        // otherwise remain in Dodge even after our background has gone.
        local previous="NEPersonalInitiativeBackground" in state && state.NEPersonalInitiativeBackground;
        state.NEPersonalInitiativeBackground <- affected;
        if(!affected && !previous)return __original();
        local actor=N.SceneSafety.unwrap(this.getActor()),dodge=this.getSkillByID("effects.dodge");
        if(actor==null || dodge==null)return __original();
        local safety=N.SceneSafety,personal=N.PersonalLives,epoch=safety.Epoch,flags=::World.Flags,token={};
        local owned=function(){return ::NarrativeExpansion==N && N.SceneSafety==safety && N.PersonalLives==personal && safety.Epoch==epoch && ::World.Flags==flags && container.m==state;};
        local current=function(){
            if(!owned())return false;
            local observed=safety.unwrap(container.getActor());if(!owned() || observed!=actor)return false;
            local skills=actor.getSkills();return owned() && skills==container;
        };
        local ownsToken=function(){return container.m==state && "NEPersonalInitiativeUpdate" in state && state.NEPersonalInitiativeUpdate==token;};
        local cleanup=function(){if(ownsToken())state.NEPersonalInitiativeUpdate=null;};
        if(!current())return __original();
        state.NEPersonalInitiativeUpdate <- token;
        try {
            local initiative=actor.getInitiative(),result=__original();
            // Native Dodge reads the previously published Initiative during
            // onAfterUpdate. Publish first, then allow at most two native/MSU
            // passes to consume it, including a maximum-Fatigue clamp.
            for(local pass=0;pass<2;pass++){
                if(!current() || !ownsToken())throw "Personal properties changed owners during update";
                if(container.getSkillByID("effects.dodge")!=dodge || !current())break;
                local observed=actor.getInitiative();if(!current())throw "Personal properties changed owners during update";
                if(observed==initiative)break;
                initiative=observed;__original();
            }
            if(!current() || !ownsToken())throw "Personal properties changed owners during update";
            cleanup();return result;
        }catch(error){
            // Native update leaves its iteration flag set on an exception.
            // Restore only our captured, still-owned container state.
            if(ownsToken())state.IsUpdating=false;
            cleanup();throw error;
        }
    };
});
N.MH.hook("scripts/states/world_state",function(q){
    q.onUpdate=@(__original) function(){local N=::NarrativeExpansion,world=::World.Flags,epoch=N.SceneSafety.Epoch,result=__original();
        if(world==::World.Flags && epoch==N.SceneSafety.Epoch)N.PersonalLives.reconcile();return result;};
});
