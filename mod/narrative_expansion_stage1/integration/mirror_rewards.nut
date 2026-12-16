::NarrativeExpansion.MirrorRewards <- {
    function prefix(){return ::NarrativeExpansion.MirrorLedger.Prefix;},
    function requireVictory(event){::NarrativeExpansion.SceneSafety.checkCampaign(event);
        if(::NarrativeExpansion.MirrorLedger.status(::World.Flags)!="victory")throw "Mirror rewards require a recorded victory";
    },
    function itemFound(){local p=this.prefix(),items=clone ::World.Assets.getStash().getItems();
        items.extend(::World.Assets.getOverflowItems());foreach(bro in ::World.getPlayerRoster().getAll())items.extend(bro.getItems().getAllItems());
        foreach(item in items)if(item!=null && item!=-1 && item.getFlags().get(p+"Helm")==true)return true;
        return false;
    },
    function claimHelm(event,screen){this.requireVictory(event);local p=this.prefix(),flags=::World.Flags;
        if(flags.get(p+"Helm")==true)return true;
        if(flags.get(p+"HelmStarted")==true){if(!this.itemFound())throw "Unverified helm delivery interruption";flags.set(p+"Helm",true);return true;}
        if(!::World.Assets.getStash().hasEmptySlot())return false;
        local item=::new("scripts/items/helmets/ne_third_face");this.requireVictory(event);item.getFlags().set(p+"Helm",true);
        flags.set(p+"HelmStarted",true);::World.Assets.getStash().add(item);this.requireVictory(event);
        if(!this.itemFound())throw "The helm was not admitted to company equipment";
        flags.set(p+"Helm",true);::NarrativeExpansion.BB.notice(screen,"ui/items/"+item.getIcon(),"You gain The Third Face");return true;
    },
    function recruitFound(){local p=this.prefix();foreach(bro in ::World.getPlayerRoster().getAll())if(bro.getFlags().get(p+"Recruit")==true)return bro;return null;},
    function finishHire(event,screen,bro){this.requireVictory(event);local N=::NarrativeExpansion,p=this.prefix(),flags=::World.Flags,f=bro.getFlags();
        if(!N.SceneSafety.active(bro))throw "The admitted stranger is absent";
        if(f.get(p+"Hired")!=true){
            if(f.get(p+"HiredStarted")==true)throw "Unverified native hiring interruption";
            f.set(p+"HiredStarted",true);bro.onHired();this.requireVictory(event);
            local source=N.Extension.capture(bro);if(source==null || !N.Extension.completeRecruitmentSource(source,{Event=N.ID+":third_witness",Title="The House of the Third Witness",Text="The company found him sitting behind the third frame after the fight at the mirror house."}))throw "Konrad recruitment source unavailable";
            f.set(p+"Hired",true);
        }
        local handle=N.Extension.capture(bro);if(handle==null || N.Extension.resolve(handle)!=bro)throw "Konrad Chronicle admission unavailable";
        local id=N.ID,outcome={Event=id+":third_witness",Choice=id+":konrad_joined",Instance=id+":third_witness",Title="The Uncounted",Text="The company found him sitting behind the third frame after the fight. He said he had been hired to keep count.",Participants=[],Item=""};
        if(!N.Extension.recordOutcome(handle,outcome)){
            local found=false;foreach(record in N.Extension.getOutcomes(handle))if(record.Outcome.Event==outcome.Event && record.Outcome.Choice==outcome.Choice && record.Outcome.Instance==outcome.Instance)found=true;
            if(!found)throw "Konrad's Chronicle admission interrupted";
        }
        this.requireVictory(event);flags.set(p+"Recruit",true);screen.Characters.push(bro.getImagePath());N.BB.notice(screen,bro.getBackground().getIcon(),"Konrad joins the company");
    },
    function hire(event,screen){this.requireVictory(event);local N=::NarrativeExpansion,p=this.prefix(),flags=::World.Flags;
        if(flags.get(p+"RecruitDeclined")==true)throw "The stranger has already been declined";
        if(flags.get(p+"Recruit")==true){this.claimHelm(event,screen);return;}
        if(flags.get(p+"RecruitStarted")==true){local admitted=this.recruitFound();if(admitted==null)throw "Unverified recruit admission interruption";
            this.finishHire(event,screen,admitted);this.claimHelm(event,screen);return;}
        if(::World.getPlayerRoster().getSize()>=::World.Assets.getBrothersMax())throw "Make room in the company for Konrad";
        if(::World.getTemporaryRoster().getAll().len()!=0)throw "The hiring roster is occupied";
        local temporary=::World.getTemporaryRoster(),bro=null,world=::World.Flags,epoch=N.SceneSafety.Epoch;
        local owner=N.SceneSafety.rosterOwner(temporary,::World.getTemporaryRoster);
        try{
            bro=temporary.create("scripts/entity/tactical/player");this.requireVictory(event);
            bro.setStartValuesEx(["ne_uncounted_background"],false);this.requireVictory(event);bro.setName("Konrad");bro.setTitle("the Uncounted");
            local values={Hitpoints=68,Stamina=100,Bravery=60,Initiative=115,MeleeSkill=65,RangedSkill=40,MeleeDefense=10,RangedDefense=5};
            foreach(key,value in values)bro.getBaseProperties()[key]=value;
            bro.m.Talents=[0,0,2,0,2,0,3,0];bro.m.Attributes=[];bro.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints-1);
            bro.m.XP=::Const.LevelXP[2];bro.updateLevel();bro.getBackground().buildDescription(true);bro.getSkills().update();bro.setHitpoints(bro.getHitpointsMax());
            bro.getItems().equip(::new("scripts/items/armor/linen_tunic"));this.requireVictory(event);
            ::World.Assets.getOrigin().onUpdateHiringRoster(temporary);this.requireVictory(event);
            if(temporary.getAll().find(bro)==null)throw "The company origin does not admit this stranger";
            // A temporary recruit has no living-roster handle yet. Admission is
            // marked on the actual object before the native roster transfer.
            flags.set(p+"RecruitStarted",true);bro.getFlags().set(p+"Recruit",true);
            ::World.getPlayerRoster().add(bro);this.requireVictory(event);
            N.BB.releaseTemporaryRecruit(temporary,bro,world,epoch,owner);this.requireVictory(event);
            this.finishHire(event,screen,bro);
        }catch(error){N.BB.releaseTemporaryRecruit(temporary,bro,world,epoch,owner);throw error;}
        this.claimHelm(event,screen);
    },
    function decline(event,screen){this.requireVictory(event);local p=this.prefix(),flags=::World.Flags;
        if(flags.get(p+"RecruitStarted")==true && flags.get(p+"Recruit")!=true)throw "Resolve the stranger's partial admission first";
        if(flags.get(p+"Recruit")!=true)flags.set(p+"RecruitDeclined",true);
        this.claimHelm(event,screen);
    },
    function pending(){local p=this.prefix(),flags=::World.Flags;return flags.get(p+"Helm")!=true || flags.get(p+"Recruit")!=true && flags.get(p+"RecruitDeclined")!=true;}
};
