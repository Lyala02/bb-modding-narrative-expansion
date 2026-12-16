local N=::NarrativeExpansion;
N.CompanyScenes <- {
    Proofs={
        glory=["champions_bane","champion_hunter","arena_champion","arena_legend","leviathans_bane","the_unbroken_line","lorebreaker","winters_bane",N.ID+":twice_tested"],
        survival=["twice_born","iron_remains"],relic=["company_relic"]
    },
    function key(ctx){return ctx.nativeEvent.m.NEDefinition.Scene.Schedule.key;},
    function prefix(ctx){return ::NarrativeExpansion.Scenes.prefix(ctx.nativeEvent);},
    function proof(ctx,bro,kind){
        local N=::NarrativeExpansion;if(!N.Extension.isReady() || !N.SceneSafety.active(bro))return null;
        local day=::World.getTime().Days,window=kind=="relic" ? 30:kind=="survival" ? 21:14,best=null;
        foreach(row in ::Dossier.getMilestones(bro))if(this.Proofs[kind].find(row.ID)!=null && typeof row.Day=="integer"
            && day>=row.Day && day-row.Day<=window && (row.Source=="observed" || row.Source==N.ID)){
            local used=bro.getFlags().get("NE081.Song.Deed."+row.ID)==true;
            local own=ctx!=null && ::World.Flags.get(this.prefix(ctx)+"Pending")==true
                && ::World.Flags.get(this.prefix(ctx)+"Deed")==row.ID && ::World.Flags.get(this.prefix(ctx)+"DeedUID")==N.Scenes.uid(bro);
            if((!used || own) && (best==null || row.Day>best.Day))best=row;
        }
        return best;
    },
    function past(bro){local bg=bro.getBackground();return bg.isNoble() || bg.isLowborn()
        || ["background.deserter","background.gravedigger"].find(bg.getID())!=null;},
    function recentDeath(){
        local archive=::NarrativeExpansion.Extension.getArchive("memorial",0,50),day=::World.getTime().Days;
        if(archive==null)return null;
        // Public archive summaries are newest first; the first page contains
        // every candidate needed to find the most recent observed death.
        local latest=null;
        foreach(row in archive.Rows)if("Day" in row && typeof row.Day=="integer" && day>=row.Day && day-row.Day<=7
            && (latest==null || row.Day>latest.Day))latest=row;
        return latest;
    },
    function recentLoss(){local day=::World.Flags.get("NE081.LastLossDay");return typeof day=="integer" && ::World.getTime().Days-day<=7;},
    function when(ctx){
        local key=this.key(ctx),N=::NarrativeExpansion,day=::World.getTime().Days;
        if(key=="unfinished_song"){
            local p=this.prefix(ctx),flags=::World.Flags;
            if(flags.get(p+"Pending")==true && flags.get(p+"PreparedCount")==flags.get(p+"Count"))return true;
            local death=this.recentDeath(),loss=flags.get("NE081.LastLossCombat");
            return (this.recentLoss() && loss!=flags.get("NE081.LastSungLoss")) || (death!=null && death.UID!=flags.get("NE081.LastSungDeath"));
        }
        if(key=="carter_room"){local row=this.recentDeath();return row!=null && day-row.Day<=3;}
        if(key=="ninth_place"){local date=::World.Flags.get(N.NinthLedger.Prefix+"Day");return typeof date=="integer" && day-date>=10;}
        if(key=="muster_name")return ::World.Assets.getFood()>0 && ::World.Assets.getMoney()>0;
        if(key=="crown_chorus")return !::World.Retinue.hasFollower("follower.paymaster") && N.CompanyPay.comparison()!=null
            && ::World.Flags.get("NE081.Pay.Active")!=true;
        return true;
    },
    function prepare(ctx){
        local N=::NarrativeExpansion,event=ctx.nativeEvent,p=this.prefix(ctx),flags=::World.Flags,count=N.SceneLedger.integer(flags,p+"Count"),key=this.key(ctx);
        if(flags.get(p+"PreparedCount")!=count){
            flags.set(p+"Roll",::Math.rand(0,99));flags.set(p+"PreparedCount",count);
            if(key=="unfinished_song"){
                local death=this.recentDeath();if(death!=null)flags.set("NE081.LastSungDeath",death.UID);
                if(this.recentLoss())flags.set("NE081.LastSungLoss",flags.get("NE081.LastLossCombat"));
            }
            foreach(kind,keys in this.Proofs)if((key=="name_rings" && kind=="glory") || (key=="no_refrain" && kind=="survival") || (key=="new_banner" && kind=="relic")){
                local bro=ctx.actors.subject,row=this.proof(ctx,bro,kind);
                if(row==null)throw "The remembered deed is no longer available";
                flags.set(p+"Deed",row.ID);flags.set(p+"DeedUID",N.Scenes.uid(bro));
                bro.getFlags().set("NE081.Song.Deed."+row.ID,true);
            }
        }
        local names=event.m.NESceneNames;
        local singer=N.CompanySupport.provider(N.CompanySupport.Cantor);
        names.cantor_line <- singer==null ? "The men listen without interrupting.":singer.getNameOnly()+" puts his instrument down. This part needs no tune.";
        if("subject" in ctx.actors && ctx.actors.subject!=null){
            local data=::Dossier.get(ctx.actors.subject),place="the company's first camps";
            if("Recruitment" in data && data.Recruitment!=null){local row=data.Recruitment;
                if(row.Kind=="settlement")place=row.Settlement;else if(row.Kind=="event")place=row.Title;else if(row.Region!="")place=row.Region;
            }
            names.join_place <- place;
        }
        local death=this.recentDeath();names.lost_name <- death!=null && "Name" in death ? death.Name:"a lost companion";
    },
    function song(ctx,amount){
        local N=::NarrativeExpansion,bro=ctx.actors.subject,flags=bro.getFlags(),key=amount>0 ? "NE081.Song.Positive":"NE081.Song.Negative";
        local used=N.SceneLedger.integer(flags,key),campaign=N.SceneLedger.integer(::World.Flags,"NE081.Song.Harm");
        if(used>=(amount>0 ? 2:1) || (amount<0 && campaign>=2) || (amount<0 && bro.getBaseProperties().Bravery<2))return false;
        flags.set(key,used+1);if(amount<0)::World.Flags.set("NE081.Song.Harm",campaign+1);
        N.SceneSafety.checkCampaign(ctx.sceneEvent);bro.getBaseProperties().Bravery+=amount;bro.getSkills().update();
        N.BB.notice(ctx.sceneScreen,"ui/icons/bravery.png",bro.getName()+(amount>0 ? " gains 1 Resolve.":" loses 1 Resolve."));return true;
    },
    function changeMood(bro,amount,reason){if(amount>0)bro.improveMood(amount,reason);else if(amount<0)bro.worsenMood(-amount,reason);},
    function preflight(ctx,choice){
        if(["Answer","Hero","Exchange"].find(choice.ID)==null || !("subject" in ctx.actors))return;
        foreach(key in ["song_warm","song_sour"])::NarrativeExpansion.SceneRecords.preflight(ctx,{Records=[{actor="subject",key=key,
            memory=key=="song_warm" ? "Answered the cantor's verse and found encouragement among his companions.":"The cantor's song left him humiliated before his companions."}]});
    },
    function choice(ctx,choice){
        local N=::NarrativeExpansion,key=this.key(ctx),roll=::World.Flags.get(this.prefix(ctx)+"Roll");
        if(key=="rain_needle" && choice=="Contest"){
            foreach(role in ["first","second"])if(ctx.actors[role]!=ctx.actors.winner){N.SceneSafety.checkActor(ctx,role);ctx.actors[role].worsenMood(0.10,"Lost the rainy camp rigging contest");}
            return;
        }
        if(["old_name","no_refrain","crown_chorus","unfinished_song"].find(key)==null)return;
        if(["Answer","Hero","Exchange","Foolish"].find(choice)==null)return;
        local target="subject" in ctx.actors ? ctx.actors.subject:null;
        if(target==null){foreach(bro in N.Scenes.roster())if(bro.getSkills().hasSkill("trait.pessimist")){target=bro;break;}}
        if(target==null)target=N.Scenes.roster()[0];
        local skills=target.getSkills(),chance=key=="old_name" ? N.CompanyLedger.songChance(skills.hasSkill("trait.optimist"),skills.hasSkill("trait.pessimist"),skills.hasSkill("trait.insecure"))
            : key=="crown_chorus" ? (skills.hasSkill("trait.greedy") ? 65:80):75;
        local success=roll<chance;
        if(key=="unfinished_song"){
            foreach(bro in N.Scenes.roster())this.changeMood(bro,success ? 0.20:(bro==target ? -0.25:0.10),success ? "Laughed at the cantor's foolish song":"The cantor's joke came too soon");
        }else{
            local amount=success ? (key=="crown_chorus" ? 0.20:key=="no_refrain" ? 0.30:0.25):(key=="no_refrain" ? -0.35:-0.30);
            this.changeMood(target,amount,success ? "Found his own answer to the company's song":"Felt humiliated by the company's song");
            if(key=="crown_chorus" && "wealthy" in ctx.actors && success)this.changeMood(ctx.actors.wealthy,0.20,"Shared a good-natured exchange of verses");
            if(key=="old_name" && success)this.song(ctx,1);
            if(!success && key!="crown_chorus")this.song(ctx,-1);
        }
        local warm={old_name="He gets the last line out. The cantor has to repeat it before the men hear the joke. This time its owner stays to accept the laugh.",
            no_refrain="He listens through the new line, objects to one word and finally nods. The singer changes that word before risking the refrain again.",
            crown_chorus="The richer man misses his rhyme. The patched man supplies it for him, badly enough to draw a protest from the singer. Both join the complaint.",
            unfinished_song="One of the men laughs before the old joke reaches its turn. His companion tells him to wait and spoils the next line himself. The singer has to begin again."};
        local sour={old_name="He loses the line. A man offers a word too late, just as he picks up his bowl and leaves. The singer finishes without asking the company to join in.",
            no_refrain="He asks the singer to stop. The strings are still sounding when he takes his bowl away. The cantor puts a hand across them and watches the place he has left.",
            crown_chorus="The next answer counts the coins again. The patched man pulls his needle free of the coat and leaves. His opponent begins explaining the joke to men who have already heard it.",
            unfinished_song="A man gets up before the turn of the joke. Two companions laugh after him, then stop when the singer asks which word they found amusing."};
        ctx.sceneScreen.Text+="\n\n"+(success ? warm[key]:sour[key]);
        // A single factual outcome includes the actual branch, not a guessed roll.
        if("subject" in ctx.actors)N.SceneRecords.write(ctx,{actor="subject",key=success ? "song_warm":"song_sour",
            memory=success ? "Answered the cantor's verse and found encouragement among his companions.":"The cantor's song left him humiliated before his companions."});
    }
};
N.SceneEffects.SongResolve <- {
    function preflight(ctx,plan,d){::NarrativeExpansion.SceneSafety.checkActor(ctx,d.actor,plan);},
    function apply(ctx,d){local prior="subject" in ctx.actors ? ctx.actors.subject:null;ctx.actors.subject <- ctx.actors[d.actor];
        try{::NarrativeExpansion.CompanyScenes.song(ctx,d.amount);if(prior==null)delete ctx.actors.subject;else ctx.actors.subject=prior;}
        catch(e){if(prior==null)delete ctx.actors.subject;else ctx.actors.subject=prior;throw e;}}
};
N.SceneEffects.Specialist <- {
    function preflight(ctx,plan,d){::NarrativeExpansion.SceneSafety.checkActor(ctx,d.actor,plan);},
    function apply(ctx,d){::NarrativeExpansion.SceneSafety.checkActor(ctx,d.actor);local N=::NarrativeExpansion,bro=ctx.actors[d.actor];
        local expected=d.profession=="cantor" ? N.CompanySupport.Cantor:N.CompanySupport.Ropewalker;
        if(bro.getBackground().getID()!=expected)throw "Specialist profile belongs to its event recruit";
        N.CompanySupport.growth(bro,d.profession);}
};
