// DCD's public facade is the only biography/reward boundary used by scenes.
::NarrativeExpansion.SceneRecords <- {
    function identity(ctx,record){local N=::NarrativeExpansion,key=ctx.nativeEvent.m.NEDefinition.Scene.Schedule.key;
        return {Instance=N.ID+":"+key+"."+record.key,Event=N.ID+":"+key,Choice=N.ID+":"+record.key};
    },
    function preflight(ctx,choice){local N=::NarrativeExpansion;if(!N.Extension.isReady())throw "DCD is not ready for a story outcome";
        foreach(record in choice.Records){local planned="scenePlan" in ctx && record.actor in ctx.scenePlan.Created;
            N.SceneSafety.checkActor(ctx,record.actor,planned ? ctx.scenePlan:null);
            if(N.Scenes.renderNames(record.memory,ctx.nativeEvent.m.NESceneNames).len()>256)throw "The rendered story memory exceeds DCD's text bound";
            // A newly planned native player has an empty dossier. Actual actor
            // admission is checked again after recruitment before writing.
            if(planned)continue;
            local handle=N.Extension.capture(ctx.actors[record.actor]);if(handle==null)throw "The story recipient cannot be captured";
            local rows=N.Extension.getOutcomes(handle),identity=this.identity(ctx,record),duplicate=false;
            if(rows!=null)foreach(row in rows)if(row.Outcome.Instance==identity.Instance && row.Outcome.Choice==identity.Choice)duplicate=true;
            if(rows==null || (!duplicate && rows.len()>=64))throw "The story recipient cannot accept another outcome";
            if("reward" in record){local bro=ctx.actors[record.actor];if(bro.getLevel()>=11 && bro.getPerkPoints()==0)throw "This brother has no future native perk point";}
        }
    },
    function write(ctx,record){
        local N=::NarrativeExpansion,S=N.SceneSafety,event=ctx.nativeEvent;
        S.checkActor(ctx,record.actor);local bro=ctx.actors[record.actor],handle=N.Extension.capture(bro);
        if(handle==null || N.Extension.resolve(handle)!=bro)throw "Story memory recipient changed";
        local peers=[],seen={};foreach(role,captured in event.m.NESceneActors)if(captured.UID!=handle.UID){
            local uid=captured.UID;if(uid in seen)continue;seen[uid] <- true;
            local name=role in event.m.NESceneNames ? event.m.NESceneNames[role]:captured.Actor.getNameOnly();
            peers.push({UID=uid,Role="participant",Name=name});if(peers.len()==8)break;
        }
        local personal="PersonalLives" in N && N.PersonalLives.ownsProof(ctx);
        local outcome=this.identity(ctx,record);outcome.Title <- event.m.NEDefinition.Title;
        outcome.Text <- N.Scenes.renderNames(record.memory,event.m.NESceneNames);outcome.Participants <- peers;outcome.Item <- "item" in record ? record.item:"";
        if(personal)outcome=N.PersonalLives.proof(ctx,record).Outcome;
        local proof=outcome.Instance+"|"+outcome.Event+"|"+outcome.Choice;
        if(!N.Extension.recordOutcome(handle,outcome)){
            local found=false,rows=N.Extension.getOutcomes(handle);if(rows!=null)foreach(row in rows)if(row.Outcome.Instance==outcome.Instance && row.Outcome.Choice==outcome.Choice)found=true;
            if(!found)throw "DCD refused the story memory";
        }
        S.checkCampaign(event);
        if(personal){S.checkActor(ctx,"subject");N.PersonalLives.proof(ctx,record);N.PersonalLives.memoryWritten(ctx,record);}
        if("distinction" in record){local id=N.ID+":"+record.distinction;if(!N.Extension.awardStoryDistinction(handle,id,proof)){
            local found=false;foreach(row in ::Dossier.getMilestones(bro))if(row.ID==id)found=true;if(!found)throw "Story distinction refused";
        }}
        if("reward" in record){local id=N.ID+":"+record.reward;if(!N.Extension.grantStoryReward(handle,id,proof)){
            local rows=N.Extension.getStoryRewards(handle);if(rows==null || !(id in rows))throw "Story reward refused";
        }
            N.Modules.Pending=true;
        }
        return proof;
    },
    function remember(ctx,choice){foreach(record in choice.Records)this.write(ctx,record);}
};
