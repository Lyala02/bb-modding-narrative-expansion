// Small native scene adapter. Scheduling/math, effects and DCD records are separate.
local N=::NarrativeExpansion;
N.Scenes <- {
    function prefix(event){return event.m.NEDefinition.StatePrefix+".";},
    function event(ctx){return ctx.nativeEvent;},
    function roster(){local out=[];foreach(raw in ::World.getPlayerRoster().getAll()){
        local bro=::NarrativeExpansion.SceneSafety.unwrap(raw);if(::NarrativeExpansion.SceneSafety.active(bro) && !bro.isGuest())out.push(bro);
    }return out;},
    function uid(bro){return ::Dossier.get(bro).UID;},
    function actor(uid){foreach(bro in this.roster())if(this.uid(bro)==uid)return bro;return null;},
    function healthy(bro){return bro.getHitpoints()>=bro.getHitpointsMax()*0.8 && bro.getSkills().getAllSkillsOfType(::Const.SkillType.TemporaryInjury | ::Const.SkillType.SemiInjury).len()==0;},
    function stats(bro){local p=bro.getBaseProperties().getClone(),out={};
        foreach(skill in bro.getSkills().getAllSkillsOfType(::Const.SkillType.Trait | ::Const.SkillType.PermanentInjury))skill.onUpdate(p);
        foreach(key,range in ::NarrativeExpansion.SceneLedger.Bounds){local mult=p[key+"Mult"];out[key] <- ::Math.floor(p[key]*(p[key]>=0 ? mult:1.0/mult)).tointeger();}return out;},
    function qualifies(bro,selector,ctx=null){
        if(!::NarrativeExpansion.SceneSafety.active(bro) || bro.isGuest())return false;
        local profile=selector.profile;
        if("background" in selector && bro.getBackground().getID()!=selector.background)return false;
        if("minimum_service" in selector && bro.getDaysWithCompany()<selector.minimum_service)return false;
        if("filter" in selector && !::NarrativeExpansion.Custom[selector.filter](ctx,bro))return false;
        if("without_trait" in selector && bro.getSkills().hasSkill(selector.without_trait))return false;
        if(profile=="healthy" && !this.healthy(bro))return false;
        if(profile=="wounded" && bro.getHitpoints()>=bro.getHitpointsMax())return false;
        if(profile=="learner"){
            if(bro.getLevel()>=11 && bro.getPerkPoints()==0)return false;
            if(bro.getSkills().hasSkill("perk.ne_"+selector.perk))return false;
            local handle=::NarrativeExpansion.Extension.capture(bro),rows=::NarrativeExpansion.Extension.getStoryRewards(handle);
            return rows!=null && !(::NarrativeExpansion.ID+":"+selector.perk in rows);
        }
        if(profile=="writer" && ["background.monk","background.anatomist","background.apprentice","background.ne_restored_apprentice"].find(bro.getBackground().getID())==null)return false;
        if(profile=="newcomer" && bro.getDaysWithCompany()>14)return false;
        if(profile=="veteran" && bro.getDaysWithCompany()<20)return false;
        if((profile=="discontent" || profile=="troubled") && bro.getMoodState()>=::Const.MoodState.Neutral)return false;
        if(profile=="discontent" && (bro.getFlags().get("IsPlayerCharacter")==true || !this.healthy(bro)))return false;
        return true;
    },
    function select(ctx,selector){
        local N=::NarrativeExpansion;if(!("Extension" in N) || !N.Extension.isReady())return null;
        local event=this.event(ctx),prefix=this.prefix(event),flags=::World.Flags;
        if(flags.get(prefix+"Pending")==true){local uid=flags.get(prefix+"Actor."+selector.id),bro=typeof uid=="integer" ? this.actor(uid):null;
            return bro!=null && this.qualifies(bro,selector,ctx) ? bro:null;}
        local pool=[];foreach(bro in this.roster()){
            if(!this.qualifies(bro,selector,ctx))continue;local used=false;foreach(key,other in ctx.actors)if(other==bro)used=true;
            if(!used)pool.push(bro);
        }
        local runtime=this;pool.sort(function(a,b){if("stat" in selector){local delta=runtime.stats(b)[selector.stat]-runtime.stats(a)[selector.stat];if(delta!=0)return delta;}
            if(selector.profile=="newest" && a.getDaysWithCompany()!=b.getDaysWithCompany())return a.getDaysWithCompany()<b.getDaysWithCompany() ? -1:1;
            return runtime.uid(a)-runtime.uid(b);});
        if(pool.len()==0)return null;
        local rotation="stat" in selector ? 0:N.SceneLedger.integer(flags,prefix+"Count")%pool.len();return pool[rotation];
    },
    function terrain(kind){
        if(kind=="any")return true;local tile=::World.State.getPlayer().getTile(),T=::Const.World.TerrainType;
        if(kind=="mountains")return tile.Type==T.Mountains;
        if(kind=="marsh")return tile.Type==T.Swamp;
        if(kind=="forest")return tile.Type==T.Forest || tile.Type==T.LeaveForest || tile.Type==T.AutumnForest || tile.Type==T.SnowyForest;
        if(kind=="open")return tile.Type==T.Plains || tile.Type==T.Steppe || tile.Type==T.Farmland || tile.Type==T.Hills;
        if(kind=="water"){
            if(tile.Type==T.Mountains || tile.Type==T.Snow || tile.Type==T.SnowyForest || tile.Type==T.Swamp)return false;
            for(local i=0;i<6;i++)if(tile.hasNextTile(i) && tile.getNextTile(i).Type==T.Ocean)return true;return false;
        }
        if(kind=="road")return tile.HasRoad;
        local remote=true;foreach(town in ::World.EntityManager.getSettlements())if(tile.getDistanceTo(town.getTile())<4)remote=false;
        if(kind=="remote")return remote;
        // The ruined wayside structure is authored inside the scene; require
        // remote old-road/hill country without creating a second map location.
        return kind=="ruins" && remote && (tile.HasRoad || tile.Type==T.Hills || tile.Type==T.Mountains);
    },
    function setting(setting){
        local N=::NarrativeExpansion;if(!N.Reactions.settled() || !N.Extension.isReady() || ::World.State.isPaused())return false;
        if(this.roster().len()<setting.minimum_roster || !this.terrain(setting.terrain))return false;
        local day=::World.getTime().IsDaytime;
        if((setting.time=="day" && !day) || ((setting.time=="night" || setting.time=="evening") && day))return false;
        if("background" in setting && !N.Backgrounds.allowed(setting.background))return false;
        if("near_settlement" in setting){local near=false;foreach(town in ::World.EntityManager.getSettlements())if(::World.State.getPlayer().getTile().getDistanceTo(town.getTile())<=setting.near_settlement)near=true;if(!near)return false;}
        return !("resources" in setting) || N.SceneEffects.affordable(setting.resources);
    },
    function condition(setting){return {Reason="scene_setting_unavailable",function matches(ctx){
        if(!::NarrativeExpansion.Scenes.setting(setting))return false;
        if("When" in ctx.nativeEvent.m.NEDefinition && !ctx.nativeEvent.m.NEDefinition.When(ctx))return false;
        foreach(actor in ctx.nativeEvent.m.NEDefinition.Actors)if(ctx.actors[actor.ID]==null && (!("Optional" in actor) || !actor.Optional))return false;return true;
    }};},
    function resourceCondition(resources){return {Reason="insufficient_scene_resources",function matches(ctx){return ::NarrativeExpansion.SceneEffects.affordable(resources);}};},
    function scheduled(event){local N=::NarrativeExpansion,p=this.prefix(event),config=event.m.NEDefinition.Scene,day=::World.getTime().Days;
        if(::World.Flags.get(p+"Pending")!=true && "performer" in config.Setting && config.Setting.performer && !N.SceneLedger.spaced(::World.Flags,"NE081.Performer.Last",day,15))return false;
        return N.SceneLedger.available(::World.Flags,p,config.Schedule,day);},
    function prepare(event){
        local N=::NarrativeExpansion,S=N.SceneSafety,L=N.SceneLedger,p=this.prefix(event),flags=::World.Flags,config=event.m.NEDefinition.Scene;
        S.checkCampaign(event);if(!this.scheduled(event) || !this.setting(config.Setting))throw "Scene is no longer eligible";
        foreach(actor in event.m.NEDefinition.Actors)if(event.m.NEActors[actor.ID]==null && !actor.Optional)throw "A scene participant is missing";
        if(flags.get(p+"Pending")!=true){
            local count=L.integer(flags,p+"Count")+1;if(count>config.Schedule.maximum_occurrences)throw "Scene occurrence limit reached";
            foreach(key,bro in event.m.NEActors){local uid=bro==null ? 0:this.uid(bro);S.checkCampaign(event);flags.set(p+"Actor."+key,uid);}
            foreach(choice in event.m.NEDefinition.Choices)if("Check" in choice){
                local check=choice.Check,roll=::Math.rand(0,99);flags.set(p+"Roll."+choice.ID,roll);
                if(!("contest" in check && check.contest))flags.set(p+"Success."+choice.ID,L.succeeds(this.stats(event.m.NEActors[check.actor]),check.weights,check.difficulty,roll));
            }
            if(config.Contest!=null){local best=null,bestScore=-1.0;foreach(key in config.Contest.actors){
                local score=L.contest(this.stats(event.m.NEActors[key]),config.Contest.weights,::Math.rand(0,100));
                if(score>bestScore){best=key;bestScore=score;}
            }flags.set(p+"Winner",best);}
            S.checkCampaign(event);flags.set(p+"Count",count);flags.set(p+"ShownDay",::World.getTime().Days);
            if("performer" in config.Setting && config.Setting.performer)flags.set("NE081.Performer.Last",::World.getTime().Days);
            flags.set("NE.Scenes.Last",::World.getTime().Days);flags.set("NE.Scenes."+config.Schedule.family,::World.getTime().Days);
            if("competition" in config.Schedule && config.Schedule.competition)flags.set("NE.Scenes.Competition",::World.getTime().Days);
            flags.set(p+"Completed",false);flags.set(p+"Pending",true);
        }
        if(config.Contest!=null){local key=flags.get(p+"Winner");if(typeof key!="string" || !(key in event.m.NEActors))throw "Invalid saved contest result";
            event.m.NEActors.winner <- event.m.NEActors[key];event.m.NESceneActors.winner <- event.m.NESceneActors[key];}
        event.m.NESceneNames <- {};foreach(key,bro in event.m.NEActors)if(bro!=null)event.m.NESceneNames[key] <- bro.getNameOnly();
        event.m.NESceneStep <- "A";
    },
    function renderNames(text,names){local result="",cursor=0;
        while(cursor<text.len()){
            local start=text.find("%",cursor);if(start==null){result+=text.slice(cursor);break;}
            local end=text.find("%",start+1);if(end==null){result+=text.slice(cursor);break;}
            result+=text.slice(cursor,start);local key=text.slice(start+1,end);
            result+=key in names ? names[key]:text.slice(start,end+1);cursor=end+1;
        }return result;
    },
    function render(text,actors){local names={};foreach(key,bro in actors)if(bro!=null)names[key] <- bro.getName();
        return this.renderNames(text,names);
    },
    function displayText(event,text,nativeFormatter) {
        return ::NarrativeExpansion.BB.literalText(event,text,"NESceneNames" in event.m ? event.m.NESceneNames:{},nativeFormatter);
    },
    function prompt(event,screen,step="A"){
        local N=::NarrativeExpansion;N.SceneSafety.checkCampaign(event);screen.Options=[];screen.Characters=[];
        foreach(key,bro in event.m.NEActors)if(key!="winner" && bro!=null && screen.Characters.len()<3)screen.Characters.push(bro.getImagePath());
        local text=step=="A" ? event.m.NEDefinition.Text:screen.Text;
        if(step=="A" && "Variants" in event.m.NEDefinition.Scene)text=event.m.NEDefinition.Scene.Variants[(N.SceneLedger.integer(::World.Flags,this.prefix(event)+"Count")-1)%3];
        screen.Text=text;
        foreach(choice in event.m.NEDefinition.Choices)if(choice.From==step && N.Conditions.blockReason(choice.Requires,N.Runner.context(event))=="eligible"){
            screen.Options.push(N.Runner.option(choice));
        }
        if("onPrompt" in event.m.NEDefinition)event.m.NEDefinition.onPrompt(N.Runner.context(event,screen),screen);
    },
    function branch(event,choice,screen){
        ::NarrativeExpansion.SceneSafety.checkCampaign(event);
        if((event.m.NESceneStep!=choice.From && event.m.NESceneStep!=choice.ID) || event.m.NEChoiceApplied!=null)throw "Scene decision no longer belongs to this step";
        if(::NarrativeExpansion.Conditions.blockReason(choice.Requires,::NarrativeExpansion.Runner.context(event))!="eligible")throw "Scene decision is unavailable";
        event.m.NESceneStep=choice.ID;screen.Text=choice.Text;this.prompt(event,screen,choice.ID);
    },
    function resolve(event,choice){
        local N=::NarrativeExpansion;N.SceneSafety.checkCampaign(event);
        if(event.m.NESceneStep!=choice.From && event.m.NEChoiceApplied!=choice.ID)throw "Scene answer belongs to another decision";
        local resolved=clone choice;
        if("Check" in choice){local check=choice.Check,success=false;
            if("contest" in check && check.contest)success=::World.Flags.get(this.prefix(event)+"Winner")==check.actor;
            else{success=::World.Flags.get(this.prefix(event)+"Success."+choice.ID);if(typeof success!="bool")throw "Invalid saved scene check result";}
            local variant=success ? choice.Success:choice.Failure;resolved.Text=variant.Text;resolved.Effects=variant.Effects;resolved.Records=variant.Records;
            resolved.Outcome=choice.Outcome+(success ? "_success":"_failure");
        }
        return resolved;
    },
    function effect(definition){return ::NarrativeExpansion.SceneEffects.make(definition);},
    function finished(ctx,choice){
        local N=::NarrativeExpansion;N.SceneRecords.remember(ctx,choice);N.SceneSafety.checkCampaign(ctx.sceneEvent);
        ::World.Flags.set(this.prefix(ctx.sceneEvent)+"Pending",false);
    }
};
