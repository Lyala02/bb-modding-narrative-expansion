// Persistent chain adapter. Production accesses DCD only through its public facade.
local N=::NarrativeExpansion;
foreach(capability in ["narrative_outcomes_v1","qualified_story_distinctions_v1","last_tale_opportunity_v1","archived_narrative_v1"])
    if(!N.Extension.hasCapability(capability))throw "Persistent NE stories require DCD "+capability;
local ashenMedal={Name="The Ashen Oath",Description="Awakened the sword and became its permanent master.",
    Flavor="The blade remembers only one hand.",Icon="ui/traits/ne_bladebound.png",Tier="Legendary",Hidden=true,Title="the Bladebound",
    Benefit="Bladebound powers the Ashen Oath only in its original master's hands."};
N.Extension.registerStoryDistinction(N.ID+":ashen_master",ashenMedal);
if("registerMilestoneSymbol" in N.Extension && N.Extension.hasCapability("milestone_symbol_icons_v1"))
    N.Extension.registerMilestoneSymbol(N.ID+":ashen_master",{Tier=ashenMedal.Tier,Inset=10});
N.Stories <- {
    ledger=function(){return ::NarrativeExpansion.StoryLedger;},
    read=function(id){return this.ledger().read(::World.Flags,id);},
    day=function(){return ::World.getTime().Days;},
    recipient=function(id) {
        local uid=this.read(id).Recipient;if(uid==0)return null;
        foreach(bro in ::World.getPlayerRoster().getAll())if(bro.isAlive() && ::Dossier.get(bro).UID==uid)return bro;
        return null;
    },
    permanent=function(bro){local p=bro.getBaseProperties().getClone();
        // Innate traits/lasting injuries belong to permanent qualification.
        // Equipment, morale, temporary effects and earned reward effects do not.
        foreach(skill in bro.getSkills().getAllSkillsOfType(::Const.SkillType.Trait | ::Const.SkillType.PermanentInjury))skill.onUpdate(p);
        return {Melee=::Math.floor(p.MeleeSkill*p.MeleeSkillMult),Resolve=::Math.floor(p.Bravery*p.BraveryMult)};},
    candidates=function(kind) {
        local rows=[],N=::NarrativeExpansion;
        if(!N.Extension.isReady())return rows;
        foreach(bro in ::World.getPlayerRoster().getAll()) {
            if(!bro.isAlive())continue;local handle=N.Extension.capture(bro);if(handle==null)continue;
            local stats=this.permanent(bro);
            if(kind=="TaleCandidate") {
                local opportunity=N.Extension.getLastTaleOpportunity(handle);
                if(opportunity==null || opportunity.Status!="available" || !opportunity.Eligible)continue;
            }
            rows.push({Actor=bro,UID=handle.UID,Melee=stats.Melee,Resolve=stats.Resolve});
        }
        rows.sort(function(a,b){local av=a.Melee+a.Resolve,bv=b.Melee+b.Resolve;
            return av!=bv ? (av>bv ? -1 : 1) : a.UID<b.UID ? -1 : a.UID>b.UID ? 1 : 0;});
        return rows;
    },
    qualifies=function(stats){return stats.Melee>100 && stats.Resolve>70;},
    mountains=function(){return ::World.State.getPlayer().getTile().Type==::Const.World.TerrainType.Mountains;},
    candidate=function(ctx,kind,index){if(!("StoryCandidates" in ctx))ctx.StoryCandidates <- {};
        if(!(kind in ctx.StoryCandidates)) {
            local rows=this.candidates(kind);
            if(kind=="SwordCandidate") {
                local qualified=[];foreach(i,row in rows)if(this.qualifies(row))qualified.push(i);
                if(rows.len()<3 || qualified.len()==0)rows=[];
                else {
                    local offered=[rows.remove(qualified[::Math.rand(0,qualified.len()-1)])];
                    for(local i=0;i<2;i++)offered.push(rows.remove(::Math.rand(0,rows.len()-1)));
                    for(local i=offered.len()-1;i>0;i--){local j=::Math.rand(0,i),swap=offered[i];offered[i]=offered[j];offered[j]=swap;}
                    rows=offered;
                }
            }
            ctx.StoryCandidates[kind] <- rows;
        }
        local rows=ctx.StoryCandidates[kind];return index<rows.len() ? rows[index].Actor : null;},
    eligible=function(chain) {
        if(chain.ID=="ninth_seat")return ::NarrativeExpansion.Ninth.eligible(chain);
        local N=::NarrativeExpansion;if(!N.Extension.isReady())return false;
        local row=this.read(chain.ID);
        if(chain.ID=="later_oath"){local oath=this.read("ashen_oath");if(!((oath.Variation=="awakened" && oath.Status=="success") || (oath.Variation=="oathscarred" && oath.Status=="failure")))return false;}
        if(chain.ID=="waystone_mark" && chain.Stage=="pour" && ["upper_run","flow_stopped","survey_requested"].find(row.Variation)==null)return false;
        if(chain.ID=="ashen_oath" && chain.Stage=="trial") {
            if(!this.ledger().eligible(row,chain,this.day()))return false;
            if(!this.mountains() || !::World.Assets.getStash().hasEmptySlot())return false;
            local rows=this.candidates("SwordCandidate"),qualified=false;
            foreach(candidate in rows)if(this.qualifies(candidate))qualified=true;
            if(rows.len()<3 || !qualified)return false;
        }
        if(chain.ID=="last_tale" && row.Recipient>0 && row.Status=="waiting" && this.recipient(chain.ID)==null) {
            row.Stage="aftermath";row.Status="lost";row.Day=this.day();row.Variation="recipient_lost";
            this.ledger().write(::World.Flags,chain.ID,row);
            if(chain.Stage!="aftermath")return false;
        }
        if(chain.ID=="last_tale" && chain.Stage!="aftermath" && row.Recipient==0 && this.candidates("TaleCandidate").len()==0)return false;
        return this.ledger().eligible(row,chain,this.day(),::World.Flags);
    },
    begin=function(chain){return this.ledger().begin(::World.Flags,chain,this.day());},
    finish=function(chain,transition){local adjusted=clone transition,row=this.read(chain.ID);
        if(adjusted.Status=="success" && ["oathscarred","abandoned","master_lost","recipient_lost"].find(row.Variation)!=null)adjusted.Status=row.Variation=="oathscarred" ? "failure" : ["master_lost","recipient_lost"].find(row.Variation)!=null ? "lost" : "abandoned";
        return this.ledger().finish(::World.Flags,chain,adjusted,this.day());},
    interrupt=function(id){return this.ledger().interrupt(::World.Flags,id);},
    postpone=function(chain){return this.ledger().postpone(::World.Flags,chain,this.day());},
    freeze=function(event){if(event.m.NEDefinition.Chain.ID=="ninth_seat")return ::NarrativeExpansion.Ninth.freeze(event);
        local handles={},N=::NarrativeExpansion;foreach(key,actor in event.m.NEActors)if(actor!=null) {
        local handle=N.Extension.capture(actor);if(handle==null || N.Extension.resolve(handle)!=actor)throw "Story candidate is no longer current";
        handles[key] <- handle;
    }
        if(event.m.NEDefinition.Chain.ID=="ashen_oath" && event.m.NEDefinition.Chain.Stage=="trial") {
            local seen={},qualified=false;
            foreach(key in ["candidate1","candidate2","candidate3"]) {
                if(!(key in handles) || handles[key].UID in seen)throw "Three distinct sword candidates are required";
                seen[handles[key].UID] <- true;
                if(this.qualifies(this.permanent(event.m.NEActors[key])))qualified=true;
            }
            if(!qualified)throw "No suitable brother can draw the Ashen Oath";
        }
        N.SceneSafety.checkCampaign(event);event.m.NEStoryHandles <- handles;},
    guard=function(ctx){local N=::NarrativeExpansion;N.SceneSafety.postflight(ctx);
        foreach(key,handle in ctx.sceneEvent.m.NEStoryHandles)if(!(key in ctx.actors) || N.Extension.resolve(handle)!=ctx.actors[key])throw "Story participant data owner changed";
        N.SceneSafety.checkCampaign(ctx.sceneEvent);},
    storySword=function(){local items=clone ::World.Assets.getStash().getItems();foreach(bro in ::World.getPlayerRoster().getAll())
        foreach(item in bro.getItems().getAllItems())if(item!=null)items.push(item);
        foreach(item in items)if(item!=null && item.getID()=="weapon.ne_ashen_oath" && item.getFlags().get("NE070.StoryInstance")==::NarrativeExpansion.ID+":ashen_oath")return item;
        return null;},
    preflight=function(event,choice,ctx){local chain=event.m.NEDefinition.Chain;
        if(chain.ID=="ninth_seat")return ::NarrativeExpansion.Ninth.preflight(event,choice,ctx);
        local safety=::NarrativeExpansion.SceneSafety;
        foreach(key,bro in ctx.actors)if(bro!=null){ctx.sceneTargets[key] <- true;safety.checkActor(ctx,key);
            if(!(key in event.m.NEStoryHandles) || ::NarrativeExpansion.Extension.resolve(event.m.NEStoryHandles[key])!=bro)throw "Story candidate handle expired";}
        if(chain.ID!="ashen_oath")return;
        if(chain.Stage=="trial") {
            if(choice.Transition.Postpone)return;
            if(!this.mountains())throw "The sword remains in its mountain stone";
            if(!::World.Assets.getStash().hasEmptySlot())throw "Make room in the stash before drawing the sword";
            if(::World.Flags.has("NE070.SwordCreated") || this.read("ashen_oath").Recipient!=0)throw "The Ashen Oath has already been answered";
            foreach(key in ["candidate1","candidate2","candidate3"])if(!(key in ctx.actors) || ctx.actors[key]==null)throw "The displayed sword candidates are no longer available";
        }
    },
    prompt=function(event,screen){local chain=event.m.NEDefinition.Chain;
        if(chain.ID=="ninth_seat")return ::NarrativeExpansion.Ninth.prompt(event,screen);
        if(chain.ID=="waystone_mark" && chain.Stage=="pour"){local reports={upper_run="The herder cut the upper bypass as you proposed. His helpers stopped when they uncovered a line of dressed stones; the waller would not line a new turn until someone had examined them. The temporary cut has kept most of the water away from the graves.",flow_stopped="The waller replaced the slab as you requested. The gutter supplied enough water for the flock, but its edge began to crumble. While cutting back the loose earth, his helpers uncovered a line of dressed stones.",survey_requested="The reeve hired a mason from another village. He followed the visible channel without opening the graves, and uncovered a line of dressed stones where the earth had washed from their tops."};
            local variation=this.read("waystone_mark").Variation;if(!(variation in reports))throw "Waystone interim plan is unavailable";
            event.m.NELiteralNames.waystone_report <- reports[variation];return;}
        if(chain.ID=="later_oath"){local oath=this.read("ashen_oath"),fact="";
            if(oath.Variation=="awakened" && oath.Status=="success")fact="The old company account records that the blade was drawn from the mountain stone.";
            else if(oath.Variation=="oathscarred" && oath.Status=="failure")fact="The old company account records a failed attempt: the blade stayed in the mountain stone.";
            event.m.NELiteralNames.oath_fact <- fact;return;}
        if(chain.ID=="ashen_oath" && chain.Stage=="trial") {
            screen.Characters=[];screen.List=[];
            // The event choices remain visible when the body scrolls.
            screen.Text="[b]One attempt. Failure permanently costs 15 Resolve.[/b]\n\n"+event.m.NEDefinition.Text;
            local ready=[];
            foreach(key in ["candidate1","candidate2","candidate3"]) {
                local brother=event.m.NEActors[key];
                screen.Characters.push(brother.getImagePath());
                if(this.qualifies(this.permanent(brother)))ready.push(brother.getNameOnly());
            }
            local names="";
            foreach(index,name in ready)names+=(index==0 ? "" : ", ")+name;
            screen.List.push({id=10,icon="ui/traits/ne_bladebound.png",text="Ready to try: "+names});
        }
    },
    memory=function(ctx,id,bro,choice,text) {
        local N=::NarrativeExpansion,handle=N.Extension.capture(bro);
        if(handle==null || N.Extension.resolve(handle)!=bro)throw "Story recipient is no longer current";
        local outcome={Event=N.ID+":"+ctx.event.ID.slice(9),Choice=N.ID+":"+choice.tolower(),Instance=N.ID+":"+id,
            Title=id=="ashen_oath" ? "The Ashen Oath" : "Beyond the Last Tale",Text=text,
            Participants=[{UID=handle.UID,Role=id=="ashen_oath" && choice=="Awakened" ? "master" : "recipient",Name=bro.getNameOnly()}],Item=id=="ashen_oath" && choice=="Awakened" ? "ne_ashen_oath" : ""};
        return {Handle=handle,Outcome=outcome,Proof=outcome.Instance+"|"+outcome.Event+"|"+outcome.Choice};
    },
    recordMemory=function(entry) {
        local N=::NarrativeExpansion,handle=entry.Handle,outcome=entry.Outcome;
        if(!N.Extension.recordOutcome(handle,outcome)) {
            local found=false,rows=N.Extension.getOutcomes(handle);if(rows!=null)foreach(row in rows)
                if(row.Outcome.Event==outcome.Event && row.Outcome.Choice==outcome.Choice && row.Outcome.Instance==outcome.Instance)found=true;
            if(!found)throw "DCD story outcome was denied";
        }
        return entry;
    },
    remember=function(ctx,id,bro,choice,text){return this.recordMemory(this.memory(ctx,id,bro,choice,text));},
    commit=function(ctx,id,bro) {
        local N=::NarrativeExpansion,row=this.read(id);
        if(row.Status!="executing" || row.Recipient!=0 || !N.SceneSafety.active(bro))throw "Story commitment unavailable";
        local handle=N.Extension.capture(bro);if(handle==null)throw "Story recipient unavailable";
        if(id=="last_tale" && !N.Extension.claimLastTale(handle,N.ID+":"+id))throw "DCD opportunity was already consumed";
        row.Recipient=handle.UID;row.RecipientName=bro.getNameOnly();this.ledger().write(::World.Flags,id,row);
    },
    libraryNote=function(id,choice,row){
        local notes={posted_account={Sit="case_opened",WalkOff="reply_refused",CompanyRoll="weights_checked",MillerCount="carrier_questioned",Later="inquiry_closed",NameTheMen="public_evidence",LeaveBoard="limited_reply",PullBoard="notice_declined",DropName="reply_withdrawn"},waystone_mark={Hear="runnel_opened",Pass="left_blocked",LongWay="upper_run",Pebble="flow_stopped",Pour="survey_requested",BookDry="shared_water",HaltUp="pasture_moved",ShutBook="withdrew_judgement"},later_oath={Correct="collection_stopped",WalkOff="uncle_sent_home",WriteShort="public_correction",AskMaster="recipient_consulted",Withdraw="uncle_restitution",LetSpeak="supervised_work",StopHim="public_apology",LeaveFact="captain_restitution"}};
        if(!(id in notes) || !(choice in notes[id]))return;
        local token=notes[id][choice];
        if(typeof token!="string" || token.len()==0 || token.len()>24 || ["oathscarred","abandoned","master_lost","recipient_lost"].find(token)!=null)throw "Library story variation is not admitted";
        row.Variation=token;this.ledger().write(::World.Flags,id,row);
    },
    choice=function(ctx,choice) {
        local N=::NarrativeExpansion,id=ctx.sceneEvent.m.NEDefinition.Chain.ID,row=this.read(id);
        if(id=="ninth_seat")return N.Ninth.choice(ctx,choice);
        this.guard(ctx);
        if(id=="posted_account" || id=="waystone_mark" || id=="later_oath"){this.libraryNote(id,choice,row);return;}
        if(choice=="Candidate1" || choice=="Candidate2" || choice=="Candidate3") {
            local key=choice.tolower(),bro=ctx.actors[key];this.commit(ctx,id,bro);
            if(id=="ashen_oath")this.drawSword(ctx,bro);
            else this.remember(ctx,id,bro,choice,"He followed the nameless chronicler towards the ending written for him.");
            return;
        }
        if(choice=="King" || choice=="Bearer") {row.Variation=choice.tolower();this.ledger().write(::World.Flags,id,row);return;}
        if(id=="last_tale" && choice=="Leave") {row.Variation="abandoned";this.ledger().write(::World.Flags,id,row);return;}
        local bro=this.recipient(id);if(bro==null)return;
        if(id=="last_tale" && (choice=="Reject" || choice=="BackDown")) {
            local result=this.remember(ctx,id,bro,choice,choice=="Reject" ? "He rejected the ending written for him and crossed into the unwritten page." : "He withdrew from the written ground alive. The unwritten path closed without its reward.");
            if(!N.Extension.finishLastTale(result.Handle,N.ID+":"+id,choice=="Reject" ? "success" : "abandoned",result.Proof))throw "DCD finale authority refused this choice";
            row.Variation=choice=="Reject" ? "unwritten" : "abandoned";this.ledger().write(::World.Flags,id,row);
        }
    },
    drawSword=function(ctx,bro) {
        local N=::NarrativeExpansion,row=this.read("ashen_oath"),stats=this.permanent(bro),success=this.qualifies(stats);
        this.guard(ctx);
        local memory=success ? "Drew the Ashen Oath from the mountain stone above a spring. The company disputed the old account; the blade remained in his hand."
            : "Failed to draw the sword from its mountain stone. Nobody spoke a judgment, but he carried one away with him.";
        local result=this.memory(ctx,"ashen_oath",bro,success ? "Awakened" : "Failed",memory);
        if(success) {
            if(::World.Flags.has("NE070.SwordCreated") || ::World.Flags.has("NE070.AshenMaster") || result.Handle.UID!=row.Recipient)throw "The Ashen Oath already has an answer";
            if(!N.Extension.canRecordOutcomes(result.Handle,[result.Outcome]))throw "The brother's Chronicle cannot accept the trial";
            this.guard(ctx);
            local stash=::World.Assets.getStash(),sword=::new("scripts/items/weapons/ne_ashen_oath");
            sword.getFlags().set("NE070.StoryInstance",N.ID+":ashen_oath");
            sword.bindMaster(row.Recipient,bro.getNameOnly());
            this.guard(ctx);
            if(::World.Assets.getStash()!=stash || !stash.hasEmptySlot())throw "The company stash changed before delivery";
            local slot=stash.add(sword);
            this.guard(ctx);
            local items=stash.getItems();
            if(::World.Assets.getStash()!=stash || typeof slot!="integer" || slot<0 || slot>=items.len() || items[slot]!=sword)
                throw "The sword's delivery could not be confirmed";
            ::World.Flags.set("NE070.SwordCreated",true);
            this.recordMemory(result);
            this.guard(ctx);
            ::World.Flags.set("NE070.AshenMaster",row.Recipient);
            bro.getFlags().set("NE070.Bladebound",true);bro.getFlags().set("NE070.BladeboundUID",row.Recipient);
            bro.getFlags().set("NE070.BladeboundInstance",N.ID+":ashen_oath");
            this.guard(ctx);
            if(!bro.getSkills().hasSkill("trait.ne_bladebound"))bro.getSkills().add(::new("scripts/skills/traits/ne_bladebound_trait"));
            this.guard(ctx);N.Echoes.restoreMaster(bro);
            if(!N.Extension.awardStoryDistinction(result.Handle,N.ID+":ashen_master",result.Proof))throw "Ashen mastery provenance was denied";
            ctx.sceneScreen.Text="[img]gfx/ui/events/ne_ashen_oath_draw.png[/img]The chosen brother braces his feet and pulls. For a moment the blade gives no sign of moving. Then the water in the old channel trembles and the iron comes free with a sound like a breath let out through clenched teeth.\n\nHe nearly falls. The others catch him, laugh too loudly and immediately begin explaining how they would have done it. The spring has found its old course.\n\nNobody agrees on whether the stone split before the blade moved. The new owner is listening to something inside the hilt. When you ask what he hears, he says only that it has stopped.";
            ctx.sceneScreen.List.push({id=10,icon="ui/items/"+sword.getIcon(),text="The company gains the Ashen Oath"});
            ctx.sceneScreen.List.push({id=11,icon="ui/traits/ne_bladebound.png",text=bro.getNameOnly()+" becomes Bladebound"});
        } else {
            this.recordMemory(result);
            this.guard(ctx);
            if(!bro.getSkills().hasSkill("trait.ne_oathscarred"))bro.getSkills().add(::new("scripts/skills/traits/ne_oathscarred_trait"));
            this.guard(ctx);bro.worsenMood(0.5,"Found unworthy by the Ashen Oath");
            ctx.sceneScreen.Text="[img]gfx/ui/events/ne_ashen_oath_unworthy.png[/img]He pulls until his knuckles pale. His boot slips and he catches himself against the stone. Someone begins to offer advice and thinks better of it.\n\nAt last he steps away. He says the grip is bad. A little later he says his hands were cold. By the time the men begin the descent he has stopped offering explanations, which troubles them more.\n\nThe spring keeps to its newer course, leaving the blade dry. Nothing has spoken a judgment. He has heard one all the same.";
            ctx.sceneScreen.List.push({id=10,icon="ui/traits/ne_oathscarred.png",text=bro.getNameOnly()+" becomes Oathscarred (-15 Resolve)"});
            ctx.sceneScreen.List.push({id=11,icon="ui/icons/mood_01.png",text=bro.getNameOnly()+" loses mood"});
        }
        this.guard(ctx);bro.getSkills().update();
        ctx.sceneScreen.Characters.push(bro.getImagePath());
        row.Variation=success ? "awakened" : "oathscarred";this.ledger().write(::World.Flags,"ashen_oath",row);
    }
};
