// Native effects are independently preflighted. No effect owns event scheduling.
::NarrativeExpansion.SceneEffects <- {
    Readers={crowns=function(){return ::World.Assets.getMoney();},medicine=function(){return ::World.Assets.getMedicine();},
        tools=function(){return ::World.Assets.getArmorParts();},ammo=function(){return ::World.Assets.getAmmo();},food=function(){return ::World.Assets.getFood();}},
    function affordable(resources){foreach(key,amount in resources)if(this.Readers[key]()<amount)return false;return true;},
    function spendFood(amount,ctx){local remaining=amount;foreach(food in clone ::World.Assets.getFoodItems()){
        ::NarrativeExpansion.SceneSafety.checkCampaign(ctx.sceneEvent);
        local used=::Math.minf(remaining,food.getAmount());food.setAmount(food.getAmount()-used);remaining-=used;
        if(food.getAmount()<=0)::World.Assets.getStash().remove(food);if(remaining<=0)break;
    }if(remaining>0)throw "Native provisions changed before payment";::World.Assets.updateFood();},
    function make(def){local handler=this[def.type];return ::NarrativeExpansion.Effects.effect(def.type,
        function(ctx){handler.apply(ctx,def);},function(ctx,plan){handler.preflight(ctx,plan,def);});},
    Resource={
        function preflight(ctx,plan,d){local E=::NarrativeExpansion.SceneEffects;
            if(!("Resources" in plan)){plan.Resources <- {};foreach(key,read in E.Readers)plan.Resources[key] <- read();}
            local next=plan.Resources[d.resource]+d.amount;
            if(d.resource=="crowns"){local money={Money=plan.Resources.crowns};::NarrativeExpansion.SceneSafety.checkMoney(money,d.amount);next=money.Money;}
            if(next<0 || next>2147483647)throw "Insufficient scene "+d.resource;plan.Resources[d.resource]=next;},
        function apply(ctx,d){local E=::NarrativeExpansion.SceneEffects;if(d.amount<0 && !E.affordable({[d.resource]=-d.amount}))throw "Scene resource changed";
            if(d.resource=="crowns"){
                local money={Money=::World.Assets.getMoney()};::NarrativeExpansion.SceneSafety.checkMoney(money,d.amount);
                ::World.Assets.addMoney(d.amount);::NarrativeExpansion.SceneSafety.checkCampaign(ctx.sceneEvent);
                if(::World.Assets.getMoney()!=money.Money)throw "Scene crowns were not delivered exactly";
            }
            else if(d.resource=="medicine")::World.Assets.addMedicine(d.amount);
            else if(d.resource=="tools")::World.Assets.addArmorParts(d.amount);
            else if(d.resource=="ammo")::World.Assets.addAmmo(d.amount);
            else E.spendFood(-d.amount,ctx);
            ::NarrativeExpansion.BB.notice(ctx.sceneScreen,::NarrativeExpansion.BB.resultIcon(d.resource),(d.amount<0 ? "Spent ":"Received ")+::Math.abs(d.amount)+" "+d.resource+".");
        }
    },
    Mood={
        function preflight(ctx,plan,d){if("optional" in d && d.optional && (!(d.actor in ctx.actors) || ctx.actors[d.actor]==null))return;::NarrativeExpansion.SceneSafety.checkActor(ctx,d.actor,plan);},
        function apply(ctx,d){if("optional" in d && d.optional && (!(d.actor in ctx.actors) || ctx.actors[d.actor]==null))return;::NarrativeExpansion.SceneSafety.checkActor(ctx,d.actor);local bro=ctx.actors[d.actor];
            if(d.amount>0)bro.improveMood(d.amount,d.reason);else bro.worsenMood(-d.amount,d.reason);
            ::NarrativeExpansion.BB.notice(ctx.sceneScreen,::NarrativeExpansion.BB.resultIcon("mood",bro),bro.getName()+": "+d.reason+".");}
    },
    MoodAll={
        function preflight(ctx,plan,d){::NarrativeExpansion.SceneSafety.checkCampaign(ctx.sceneEvent);},
        function apply(ctx,d){local N=::NarrativeExpansion;foreach(bro in N.Scenes.roster()){
            N.SceneSafety.checkCampaign(ctx.sceneEvent);if(!N.SceneSafety.active(bro))continue;
            if(d.amount>0)bro.improveMood(d.amount,d.reason);else bro.worsenMood(-d.amount,d.reason);
            N.SceneSafety.checkCampaign(ctx.sceneEvent);
        }N.BB.notice(ctx.sceneScreen,"ui/icons/mood_04.png",d.reason+".");}
    },
    Injury={
        function preflight(ctx,plan,d){::NarrativeExpansion.SceneSafety.checkActor(ctx,d.actor,plan);},
        function apply(ctx,d){::NarrativeExpansion.SceneSafety.checkActor(ctx,d.actor);local bro=ctx.actors[d.actor];
            if(d.severity=="light")bro.addLightInjury();else bro.addInjury(d.severity=="brawl" ? ::Const.Injury.Brawl : ::Const.Injury.Helping);
            ::NarrativeExpansion.BB.notice(ctx.sceneScreen,"ui/icons/days_wounded.png",bro.getName()+" was injured.");}
    },
    Stat={
        Names={Hitpoints="Hitpoints",Stamina="Fatigue",Bravery="Resolve",Initiative="Initiative",MeleeSkill="Melee Skill",RangedSkill="Ranged Skill",MeleeDefense="Melee Defence",RangedDefense="Ranged Defence"},
        function preflight(ctx,plan,d){::NarrativeExpansion.SceneSafety.checkActor(ctx,d.actor,plan);local key="NE.SceneStat."+ctx.nativeEvent.m.NEDefinition.Scene.Schedule.key;
            if(ctx.actors[d.actor].getFlags().get(key)==true)throw "This lasting story reward was already received";},
        function apply(ctx,d){::NarrativeExpansion.SceneSafety.checkActor(ctx,d.actor);local bro=ctx.actors[d.actor],key="NE.SceneStat."+ctx.nativeEvent.m.NEDefinition.Scene.Schedule.key;
            if(bro.getFlags().get(key)==true)throw "Repeated lasting scene reward";
            bro.getBaseProperties()[d.stat]+=d.amount;bro.getFlags().set(key,true);bro.getSkills().update();
            ::NarrativeExpansion.BB.notice(ctx.sceneScreen,"ui/icons/bravery.png",bro.getName()+" gains "+d.amount+" "+this.Names[d.stat]+" permanently.");}
    },
    BrawlDeaths={
        Memory="The captain ordered him shot after a brawl tore through the company. His companions stood aside as the watch raised its crossbows.",
        function preflight(ctx,plan,d){local records=[];foreach(key in d.actors)records.push({actor=key,key="sentenced",memory=this.Memory});
            ::NarrativeExpansion.SceneRecords.preflight(ctx,{Records=records});
            local slots=0;foreach(key in d.actors){::NarrativeExpansion.SceneSafety.checkActor(ctx,key,plan);local bro=ctx.actors[key];
            if(bro.isGuest() || bro.getFlags().get("IsPlayerCharacter")==true)throw "A protected brother cannot be sentenced in this scene";
            foreach(item in bro.getItems().getAllItems())if(item!=null && item!=-1)slots++;
        }if(ctx.actors[d.actors[0]]==ctx.actors[d.actors[1]] || ::World.Assets.getStash().getNumberOfEmptySlots()<slots)throw "Both distinct brothers' equipment needs stash room";},
        function apply(ctx,d){local N=::NarrativeExpansion;
            foreach(key in d.actors){N.SceneSafety.checkActor(ctx,key);local bro=ctx.actors[key],name=bro.getName();
                N.SceneRecords.write(ctx,{actor=key,key="sentenced",memory=this.Memory});
                N.SceneSafety.checkCampaign(ctx.sceneEvent);
                local cause=::new("scripts/skills/effects/ne_brawl_execution_effect"),fallen=bro.getObituaryInfo(cause,bro,::Const.FatalityType.None);
                N.SceneSafety.checkCampaign(ctx.sceneEvent);fallen.Battles=bro.getLifetimeStats().Battles;::World.Statistics.addFallen(fallen);
                N.SceneSafety.checkCampaign(ctx.sceneEvent);if(N.Extension.getArchivedNarrative("memorial",N.Scenes.uid(bro))==null)throw "Native brawl obituary was not accepted";
                bro.getItems().transferToStash(::World.Assets.getStash());N.SceneSafety.checkCampaign(ctx.sceneEvent);
                ::World.getPlayerRoster().remove(bro);N.SceneSafety.checkCampaign(ctx.sceneEvent);
                if(key in ctx.sceneTargets)delete ctx.sceneTargets[key];
                ::NarrativeExpansion.BB.notice(ctx.sceneScreen,"ui/icons/kills.png",name+" was killed on the captain's order.");
            }
        }
    },
    Watchman={
        function preflight(ctx,plan,d){::NarrativeExpansion.SceneSafety.checkActor(ctx,d.actor,plan);},
        function apply(ctx,d){local N=::NarrativeExpansion,bro=ctx.actors[d.actor];N.SceneSafety.checkActor(ctx,d.actor);
            if(bro.getBackground().getID()!="background.ne_last_watchman")throw "The Watchman profile belongs to its event-only background";
            if(bro.getLevel()!=1 || bro.getXP()>=::Const.LevelXP[1])throw "Only the newly rescued Watchman's starting growth may be set";
            bro.m.Talents=[0,3,2,0,2,0,0,0];bro.m.Attributes=[];bro.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints-1);
            bro.m.XP=::Const.LevelXP[1];bro.updateLevel();
            N.SceneSafety.checkActor(ctx,d.actor);
            local proof=N.SceneRecords.write(ctx,{actor=d.actor,key="watchman",memory="The company freed him from beneath his own old gravestone. He joined as its Last Watchman, carrying the discipline of a long, unexplained vigil.",reward="last_lantern"});
            if(!bro.unlockPerk("perk.ne_last_lantern"))throw "The Watchman's ordinary starting perk point could not be spent";
        }
    }
};
