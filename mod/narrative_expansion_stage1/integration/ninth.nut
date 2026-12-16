local N=::NarrativeExpansion;
local ninthMedal={Name="The Ninth Seat",Description="Returned alone from the Court of Nine, carrying eight companions within him.",
    Flavor="Set another place. He never eats alone.",Icon="ui/traits/ne_ninth.png",Tier="Legendary",Hidden=true,Title="the Ninth",Benefit="A record of the transformation. Its powers belong to The Ninth, without an additional distinction bonus."};
N.Extension.registerStoryDistinction(N.ID+":ninth_seat",ninthMedal);
if("registerMilestoneSymbol" in N.Extension && N.Extension.hasCapability("milestone_symbol_icons_v1"))
    N.Extension.registerMilestoneSymbol(N.ID+":ninth_seat",{Tier=ninthMedal.Tier,Inset=13});
N.Ninth <- {
    Text={
        accepted="Took the seat without a back while eight veterans began the rite. Nobody present knew its full price.",
        offering="Took a seat at the Court of Nine to lend his learning to the companion in the ninth seat. The rite's end was missing from the account they followed.",
        returned="Returned from the Court as the Ninth. Eight companions were lost; their familiar habits remained in his hands, and their voices troubled his sleep.",
        grief="Learned that eight companions had been lost at the mountain court. Their empty places and familiar voices followed him into sleep."
    },
    function ledger(){return ::NarrativeExpansion.NinthLedger;},
    function prefix(){return this.ledger().Prefix;},
    function owned(bro){return bro.getFlags().get(this.prefix()+"Owned")==true;},
    function actor(uid){foreach(bro in ::World.getPlayerRoster().getAll())if(bro.isAlive() && ::Dossier.get(bro).UID==uid)return bro;return null;},
    function trained(bro){local p=bro.getBaseProperties().getClone(),out=[];
        // Only native innate traits. Injuries, perks, equipment and NE's earned
        // supernatural traits cannot turn a soul's training into a reward bonus.
        foreach(skill in bro.getSkills().getAllSkillsOfType(::Const.SkillType.Trait))
            if(skill.getID().find("trait.")==0 && skill.getID().find("trait.ne_")!=0 && skill.getID().find("trait.cultist_")!=0)skill.onUpdate(p);
        foreach(key in this.ledger().Stats){local mult=p[key+"Mult"];out.push(::Math.floor(p[key]*(p[key]>=0 ? mult:1.0/mult)).tointeger());}return out;},
    function row(bro){local handle=::NarrativeExpansion.Extension.capture(bro);if(handle==null || ::NarrativeExpansion.Extension.resolve(handle)!=bro)throw "Ninth participant unavailable";
        return {UID=handle.UID,Name=bro.getNameOnly(),Level=bro.getLevel(),Days=bro.getDaysWithCompany(),XP=bro.getXP(),Pending=bro.getLevelUps(),
            Background=bro.getBackground().getID(),Family=this.ledger().family(bro.getBackground().getID()),Stats=this.trained(bro),Stars=clone bro.getTalents(),
            Critical=bro.isGuest() || bro.getFlags().get("IsPlayerCharacter")==true};},
    function rows(){local rows=[];foreach(bro in ::World.getPlayerRoster().getAll())if(bro.isAlive() && !bro.isGuest())rows.push(this.row(bro));return rows;},
    function night(){return !::World.getTime().IsDaytime;},
    function eligible(chain){local N=::NarrativeExpansion;
        if(!N.Extension.isReady() || !N.Reactions.settled() || ::World.getTime().Days<100)return false;
        if(!N.StoryLedger.eligible(N.Stories.read("ninth_seat"),chain,N.Stories.day()))return false;
        local rows=this.rows(),donors=this.ledger().offerings(rows);if(donors.len()!=8)return false;
        if(chain.Stage=="discovery")return true;
        if(!this.night() || !N.Stories.mountains() || this.ledger().vessel(rows,::Const.LevelXP[1])==null)return false;
        local saved=this.ledger().read(::World.Flags);
        if(saved!=null){local people=[saved.Vessel];people.extend(saved.Donors);
            foreach(person in people){local found=null;foreach(row in rows)if(row.UID==person.UID)found=row;
                if(found==null || !this.ledger().same(person,found) || (person.UID!=saved.Vessel.UID && (found.Critical || found.Days<30)))return false;}
            donors=saved.Donors;
        }
        local count=0;foreach(row in donors)foreach(item in this.actor(row.UID).getItems().getAllItems())if(item!=null && item!=-1)count++;
        return ::World.Assets.getStash().getNumberOfEmptySlots()>=count;},
    function freeze(event){local N=::NarrativeExpansion;N.SceneSafety.checkCampaign(event);
        event.m.NENinthHandles <- {};
        if(event.m.NEDefinition.Chain.Stage!="court")return;
        local L=this.ledger(),saved=L.read(::World.Flags);
        if(saved==null){local rows=this.rows(),donors=L.offerings(rows),vessel=L.vessel(rows,::Const.LevelXP[1]);
            if(vessel==null || donors.len()!=8)throw "The Court no longer has nine participants";
            local reward=L.reward(vessel,donors,function(a,b){return ::Math.rand(a,b);});
            N.SceneSafety.checkCampaign(event);L.save(::World.Flags,vessel,donors,reward);saved=L.read(::World.Flags);}
        local people=[saved.Vessel];people.extend(saved.Donors);
        foreach(row in people){local bro=this.actor(row.UID);if(bro==null)throw "A named Court participant is no longer in the company";
            event.m.NENinthHandles[row.UID] <- N.Extension.capture(bro);}
        this.check(event,true);
    },
    function check(event,inputs){local N=::NarrativeExpansion,L=this.ledger();N.SceneSafety.checkCampaign(event);
        local saved=L.read(::World.Flags);if(saved==null)throw "The Court offer was not prepared";
        local people=[saved.Vessel];people.extend(saved.Donors);
        foreach(row in people){if(::World.Flags.get(this.prefix()+"Dead."+row.UID)==true)continue;
            if(!(row.UID in event.m.NENinthHandles))throw "The Court participant was not captured";
            local bro=N.Extension.resolve(event.m.NENinthHandles[row.UID]);
            if(bro==null || bro!=this.actor(row.UID))throw "The Court participant identity changed";
            if(inputs && !L.same(row,this.row(bro)))throw "The disclosed inheritance changed; the Court cannot take payment";
            if(row.UID!=saved.Vessel.UID){local current=this.row(bro);if(current.Critical || current.Level<7 || current.Days<30)throw "A named offering is no longer an eligible veteran";}
        }N.SceneSafety.checkCampaign(event);return saved;},
    function preflight(event,choice,ctx){if(event.m.NEDefinition.Chain.Stage!="court" || choice.ID=="Leave")return;
        local saved=this.check(event,true),count=0;
        if(!this.night() || !::NarrativeExpansion.Stories.mountains())throw "The Court opens only in mountain darkness";
        foreach(row in saved.Donors)foreach(item in this.actor(row.UID).getItems().getAllItems())if(item!=null && item!=-1)count++;
        if(::World.Assets.getStash().getNumberOfEmptySlots()<count)throw "Make room for all eight brothers' equipment and backpacks before accepting";
        this.preflightRecords(event,saved);
    },
    function donor(saved,uid){foreach(row in saved.Donors)if(row.UID==uid)return row;throw "Unknown soul-memory donor";},
    function prompt(event,screen){if(event.m.NEDefinition.Chain.Stage!="court")return;
        screen.Text=event.m.NEDefinition.Text;screen.Characters=[];screen.List=[];
        local saved=this.check(event,true),L=this.ledger(),names="";
        foreach(index,row in saved.Donors)names+=(index==0 ? "":", ")+row.Name;
        event.m.NELiteralNames <- {ninth_offerings=names,ninth_recipient=saved.Vessel.Name};
        screen.Text+="\n\nThe eight places have drawn %ninth_offerings%. %ninth_recipient% waits by the seat without a back.";
        screen.List.push({id=10,icon="ui/icons/mood_01.png",text="If you go on, all eight brothers may be lost for good."});
        screen.Characters.push(this.actor(saved.Vessel.UID).getImagePath());
    },
    function giftText(family){local text={war="+10% armour damage per memory.",hunt="+5 Ranged Skill and +5 Initiative per memory.",labour="+2 Fatigue recovery per turn per memory.",counsel="+10% XP and +5 Resolve per memory."};return text[family];},
    function outcome(choice,text,peers=[]){local id=::NarrativeExpansion.ID;
        return {Event=id+":ninth_seat",Choice=id+":"+choice,Instance=id+":ninth_seat",Title="The Ninth Seat",Text=text,Participants=peers,Item=""};},
    function remember(bro,choice,text,peers=[]){local N=::NarrativeExpansion,handle=N.Extension.capture(bro);
        if(handle==null || N.Extension.resolve(handle)!=bro)throw "Ninth Chronicle recipient changed";
        local outcome=this.outcome(choice,text,peers);
        if(!N.Extension.recordOutcome(handle,outcome)){local found=false,rows=N.Extension.getOutcomes(handle);if(rows!=null)foreach(row in rows)if(row.Outcome.Event==outcome.Event && row.Outcome.Choice==outcome.Choice && row.Outcome.Instance==outcome.Instance)found=true;
            if(!found)throw "The Ninth Chronicle record was denied";}
        return outcome.Instance+"|"+outcome.Event+"|"+outcome.Choice;},
    function peers(saved,owner){local out=[],people=[saved.Vessel];people.extend(saved.Donors);foreach(row in people)if(row.UID!=owner)
        out.push({UID=row.UID,Name=row.Name,Role=row.UID==saved.Vessel.UID ? "beneficiary":"participant"});return out;},
    function griefPeers(saved){local out=[];foreach(row in saved.Donors)out.push({UID=row.UID,Name=row.Name,Role="participant"});return out;},
    function isDonor(saved,uid){foreach(row in saved.Donors)if(row.UID==uid)return true;return false;},
    function preflightRecords(event,saved){
        local N=::NarrativeExpansion;foreach(bro in ::World.getPlayerRoster().getAll()){
            if(!bro.isAlive() || bro.isGuest())continue;
            local handle=N.Extension.capture(bro);if(handle==null || N.Extension.resolve(handle)!=bro)throw "Court record recipient changed";
            local rows=[];
            if(this.isDonor(saved,handle.UID))rows.push(this.outcome("offering",this.Text.offering,this.peers(saved,handle.UID)));
            else if(handle.UID==saved.Vessel.UID){
                rows.push(this.outcome("accepted",this.Text.accepted,this.peers(saved,handle.UID)));
                rows.push(this.outcome("returned",this.Text.returned,this.peers(saved,handle.UID)));
            }else rows.push(this.outcome("grief",this.Text.grief,this.griefPeers(saved)));
            if(!N.Extension.canRecordOutcomes(handle,rows))throw "A Court participant's Chronicle cannot admit the ritual records";
            N.SceneSafety.checkCampaign(event);
        }
    },
    function freezeSurvivors(event,saved){
        local N=::NarrativeExpansion,p=this.prefix(),flags=::World.Flags,count=0;
        foreach(bro in ::World.getPlayerRoster().getAll()){
            if(!bro.isAlive() || bro.isGuest())continue;local handle=N.Extension.capture(bro);
            if(handle==null || N.Extension.resolve(handle)!=bro)throw "Court survivor changed";
            if(this.isDonor(saved,handle.UID))continue;
            if(count>=27)throw "Unsupported Court roster size";
            flags.set(p+"Survivor"+count,handle.UID);count++;N.SceneSafety.checkCampaign(event);
        }
        flags.set(p+"SurvivorCount",count);
    },
    function grieve(event,saved){
        local N=::NarrativeExpansion,p=this.prefix(),flags=::World.Flags,count=flags.get(p+"SurvivorCount");
        if(typeof count!="integer" || count<1 || count>27)throw "Invalid Court survivor group";
        for(local i=0;i<count;i++){
            local other=this.actor(flags.get(p+"Survivor"+i));if(other==null)continue;local f=other.getFlags();
            if(f.get(p+"Grief")!=true){
                if(f.get(p+"GriefStarted")==true)throw "Unverified Court grief interruption";
                f.set(p+"GriefStarted",true);other.worsenMood(2.0,"Eight companions lost at the Court of Nine");
                N.SceneSafety.checkCampaign(event);f.set(p+"Grief",true);
            }
            if(!other.getSkills().hasSkill("trait.ne_unquiet_sleep")){
                other.getSkills().add(::new("scripts/skills/traits/ne_unquiet_sleep_trait"));N.SceneSafety.checkCampaign(event);
                other.getSkills().update();N.SceneSafety.checkCampaign(event);
            }
            if(::Dossier.get(other).UID!=saved.Vessel.UID)this.remember(other,"grief",this.Text.grief,this.griefPeers(saved));
        }
    },
    function accept(ctx){local N=::NarrativeExpansion,L=this.ledger(),p=this.prefix(),event=ctx.sceneEvent,saved=this.check(event,true),flags=::World.Flags;
        if(flags.get(p+"Committed")==true)throw "The Court has already taken its answer";
        this.preflightRecords(event,saved);this.freezeSurvivors(event,saved);
        // Publish truthful commitment records before a native obituary snapshots
        // each owner. They describe an accepted offering, not a completed death.
        this.remember(this.actor(saved.Vessel.UID),"accepted",this.Text.accepted,this.peers(saved,saved.Vessel.UID));
        foreach(row in saved.Donors)this.remember(this.actor(row.UID),"offering",this.Text.offering,this.peers(saved,row.UID));
        this.check(event,true);flags.set(p+"Committed",true);flags.set(p+"Day",::World.getTime().Days);
        local story=N.Stories.read("ninth_seat");story.Recipient=saved.Vessel.UID;story.RecipientName=saved.Vessel.Name;N.StoryLedger.write(flags,"ninth_seat",story);
        this.complete(event,saved);
        local bro=this.actor(saved.Vessel.UID);ctx.sceneScreen.Characters.push(bro.getImagePath());
        ctx.sceneScreen.Text <- ("Text" in ctx.sceneScreen ? ctx.sceneScreen.Text:"")+this.resultReport(saved);
    },
    function resultReport(saved){
        local L=this.ledger(),starIndex=[0,2,1,3,4,5,6,7],report="\n\nInherited training: ",stars="New talents: ";
        foreach(i,name in L.Names){report+=(i==0 ? "":", ")+name+" +"+saved.Bonus[i];stars+=(i==0 ? "":", ")+name+" "+saved.Stars[starIndex[i]];}
        report+=".\n\n"+stars+".\n\n";
        foreach(i,uid in saved.Memories){local row=this.donor(saved,uid);report+=row.Name+"'s trade: "+L.Gifts[row.Family]+" at level "+(i==0 ? 4:8)+". "+this.giftText(row.Family)+" ";}
        report+="\n\nEvery surviving companion loses 2 mood and gains Unquiet Sleep: -5 Resolve and -5 maximum Fatigue.";
        return report;
    },
    function donorStep(N,event,row,flags,p){if(flags.get(p+"Dead."+row.UID)==true)return;
        this.check(event,false);local bro=N.Extension.resolve(event.m.NENinthHandles[row.UID]);
        // Native noncombat sacrifice path, with exact lifetime battle count.
        // DCD owns its opaque obituary attachment and archive admission.
        if(flags.get(p+"Archived."+row.UID)!=true){
            if(flags.get(p+"ArchiveStarted."+row.UID)==true){
                if(!this.archived(row.UID))throw "Unverified obituary interruption; the Court remains interrupted";
                this.check(event,false);flags.set(p+"Archived."+row.UID,true);
            }else{
            local cause=::new("scripts/skills/effects/ne_ninth_offering_effect"),fallen=bro.getObituaryInfo(cause,bro,::Const.FatalityType.None);
            this.check(event,false);fallen.Battles=bro.getLifetimeStats().Battles;
            flags.set(p+"ArchiveStarted."+row.UID,true);::World.Statistics.addFallen(fallen);
            this.check(event,false);
            if(!this.archived(row.UID))throw "The native obituary did not admit the offering's Chronicle";
            this.check(event,false);flags.set(p+"Archived."+row.UID,true);
            }
        }
        if(flags.get(p+"Gear."+row.UID)!=true){
            if(flags.get(p+"GearStarted."+row.UID)==true)throw "Unverified equipment interruption; the Court remains interrupted";
            flags.set(p+"GearStarted."+row.UID,true);bro.getItems().transferToStash(::World.Assets.getStash());
            this.check(event,false);flags.set(p+"Gear."+row.UID,true);
        }
        ::World.getPlayerRoster().remove(bro);N.SceneSafety.checkCampaign(event);flags.set(p+"Dead."+row.UID,true);
    },
    function finishVessel(N,event,saved,flags,p){this.check(event,false);local bro=this.actor(saved.Vessel.UID);if(bro==null)throw "The Ninth did not survive commitment";
        this.reward(bro,saved,event);
        this.grieve(event,saved);
        this.check(event,false);
        local proof=this.remember(bro,"returned",this.Text.returned,this.peers(saved,saved.Vessel.UID));
        if(!N.Extension.awardStoryDistinction(N.Extension.capture(bro),N.ID+":ninth_seat",proof)){
            local accepted=false;foreach(distinction in ::Dossier.getMilestones(bro))if(distinction.ID==N.ID+":ninth_seat")accepted=true;
            if(!accepted)throw "The Ninth distinction was denied";
        }
        this.check(event,false);
        flags.set(p+"Complete",true);N.Modules.Pending=true;
    },
    function complete(event,saved){local N=::NarrativeExpansion,p=this.prefix(),flags=::World.Flags;
        this.check(event,false);
        foreach(row in saved.Donors)this.donorStep(N,event,row,flags,p);
        this.finishVessel(N,event,saved,flags,p);
    },
    function reward(bro,saved,event){local p=this.prefix(),f=bro.getFlags(),L=this.ledger(),N=::NarrativeExpansion;
        // Native skill refreshes preserve HP percentage as maxima change.
        // Keep the actual wounds and fatigue through those refreshes/recovery.
        if(f.get(p+"VitalsSaved")!=true){f.set(p+"CurrentHP",bro.getHitpoints());f.set(p+"CurrentFatigue",bro.getFatigue());f.set(p+"VitalsSaved",true);}
        if(f.get(p+"BaseSaved")!=true){foreach(i,key in L.Stats)f.set(p+"Base"+i,bro.getBaseProperties()[key]);f.set(p+"BaseSaved",true);}
        foreach(i,key in L.Stats)if(f.get(p+"Stat"+i)!=true){bro.getBaseProperties()[key]+=saved.Bonus[i];f.set(p+"Stat"+i,true);N.SceneSafety.checkCampaign(event);}
        if(f.get(p+"Rolls")!=true){
            if(bro.getLevel()!=1 || bro.getLevelUps()!=0 || bro.getXP()>=::Const.LevelXP[1])throw "Only wholly unearned level rolls may change";
            local oldTalents=bro.m.Talents,oldRolls=bro.m.Attributes;
            bro.m.Talents=clone saved.Stars;bro.m.Attributes=[];
            try{bro.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints-1);}
            catch(error){bro.m.Talents=oldTalents;bro.m.Attributes=oldRolls;throw error;}
            f.set(p+"Rolls",true);
        }
        if(f.get(p+"Background")!=true){local old=N.SceneSafety.unwrap(bro.getBackground());
            if(old==null || N.SceneSafety.unwrap(old.getContainer())!=N.SceneSafety.unwrap(bro.getSkills()))throw "The ritual vessel background is no longer current";
            f.set(p+"FormerProfession",old.getNameOnly());f.set(p+"FormerDailyCost",old.m.DailyCost);f.set(p+"FormerDailyCostMult",old.m.DailyCostMult);
            foreach(field in ["IsLowborn","IsNoble","IsCombatBackground","IsOffendedByViolence","Ethnicity"])
                f.set(p+"Former"+field,old.m[field]);
            local background=::new("scripts/skills/backgrounds/ne_ninth_background");background.m.DailyCost=old.m.DailyCost;background.m.DailyCostMult=old.m.DailyCostMult;
            bro.getSkills().removeByID(old.getID());bro.getSkills().add(background);bro.m.Background=background;background.buildDescription();f.set(p+"Background",true);
        }
        f.set(p+"Owned",true);this.restore(bro);bro.getSkills().update();
        bro.setHitpoints(f.get(p+"CurrentHP"));bro.setFatigue(f.get(p+"CurrentFatigue"));
    },
    function choice(ctx,choice){if(ctx.sceneEvent.m.NEDefinition.Chain.Stage=="court" && choice=="Accept")this.accept(ctx);},
    function archived(uid){local N=::NarrativeExpansion,archived=N.Extension.getArchivedNarrative("memorial",uid);
        if(archived==null)return false;foreach(row in archived.Outcomes)if(row.Outcome.Event==N.ID+":ninth_seat" && row.Outcome.Choice==N.ID+":offering" && row.Outcome.Instance==N.ID+":ninth_seat")return true;return false;},
    function finishCommitted(){local N=::NarrativeExpansion,p=this.prefix(),flags=::World.Flags;
        if(!N.Extension.isReady())return;
        if(flags.get(p+"Committed")!=true || flags.get(p+"Complete")==true || flags.get(p+"Stopped")==true)return;
        local saved=this.ledger().read(flags),event={m={NEActors={},NENinthHandles={}}};N.SceneSafety.capture(event);
        try{
            if(saved==null)throw "Missing fixed ritual snapshot";
            local people=[saved.Vessel];people.extend(saved.Donors);
            foreach(row in people){
                if(flags.get(p+"Dead."+row.UID)==true){if(!this.archived(row.UID))throw "An offering's native archive is missing";continue;}
                local bro=this.actor(row.UID);if(bro==null)throw "A fixed ritual participant is absent";
                event.m.NENinthHandles[row.UID] <- N.Extension.capture(bro);
                if(row.UID!=saved.Vessel.UID){if(!this.ledger().same(row,this.row(bro)))throw "An unpaid offering's inheritance changed";}
                else {local f=bro.getFlags();
                    if(f.get(p+"BaseSaved")!=true){if(!this.ledger().same(row,this.row(bro)))throw "The ritual vessel changed";}
                    else {
                        if(bro.getLevel()!=row.Level || bro.getXP()!=row.XP || bro.getLevelUps()!=0)throw "The ritual vessel progressed during interruption";
                        foreach(i,key in this.ledger().Stats)if(bro.getBaseProperties()[key]!=f.get(p+"Base"+i)+(f.get(p+"Stat"+i)==true ? saved.Bonus[i]:0))throw "Partial inherited attributes no longer match";
                        for(local i=0;i<8;i++)if(bro.getTalents()[i]!=(f.get(p+"Rolls")==true ? saved.Stars[i]:row.Stars[i]))throw "Partial inherited talents no longer match";
                        if(bro.getBackground().getID()!=(f.get(p+"Background")==true ? "background.ne_ninth":row.Background))throw "Partial background no longer matches";
                    }
                }
            }
            this.check(event,false);local count=0;
            foreach(row in saved.Donors)if(flags.get(p+"Dead."+row.UID)!=true && flags.get(p+"Gear."+row.UID)!=true)
                foreach(item in this.actor(row.UID).getItems().getAllItems())if(item!=null && item!=-1)count++;
            if(::World.Assets.getStash().getNumberOfEmptySlots()<count)return;
            this.check(event,false);foreach(row in saved.Donors)this.donorStep(N,event,row,flags,p);this.finishVessel(N,event,saved,flags,p);N.SceneSafety.checkCampaign(event);
            local story=N.Stories.read("ninth_seat");story.Stage="court";story.Status="success";story.Day=::World.getTime().Days;story.Recipient=saved.Vessel.UID;story.RecipientName=saved.Vessel.Name;N.StoryLedger.write(flags,"ninth_seat",story);
            N.BB.log("NINTH_RESUMED exact fixed participants completed");
        }catch(error){if(N.SceneSafety.current(event) && N.Extension.isReady() && N.SceneSafety.current(event)){flags.set(p+"Stopped",true);N.BB.log("NINTH_INTERRUPTED "+error);}}
    },
    function restore(bro){if(!this.owned(bro))return;
        local skills=bro.getSkills();foreach(def in [{ID="effects.ne_eight_keep_watch",Script="effects/ne_eight_keep_watch_effect"},{ID="actives.ne_lend_a_heartbeat",Script="actives/ne_lend_a_heartbeat"}])
            if(!skills.hasSkill(def.ID))skills.add(::new("scripts/skills/"+def.Script));
        local p=this.prefix(),saved=this.ledger().read(::World.Flags);if(saved==null || saved.Vessel.UID!=::Dossier.get(bro).UID)return;
        local counts={war=0,hunt=0,labour=0,counsel=0},sources={war="",hunt="",labour="",counsel=""},awakened=[];
        for(local i=0;i<2;i++)if(bro.getLevel()>=(i==0 ? 4:8)){
            local row=this.donor(saved,saved.Memories[i]);counts[row.Family]++;sources[row.Family]+=(sources[row.Family]=="" ? "":", ")+row.Name;
            awakened.push({Index=i,Row=row});
        }
        foreach(family,count in counts){local skill=skills.getSkillByID("effects.ne_memory_"+family);if(count==0)continue;
            if(skill==null){skill=::new("scripts/skills/effects/ne_soul_memory_effect");skill.configure(family,count,sources[family]);skills.add(skill);}else skill.configure(family,count,sources[family]);}
        // Grant the actual skill before admitting its factual Chronicle record.
        foreach(memory in awakened)if(::NarrativeExpansion.Extension.isReady() && bro.getFlags().get(p+"Memory"+memory.Index)!=true){local row=memory.Row;
            this.remember(bro,"memory"+memory.Index,"At level "+(memory.Index==0 ? 4:8)+", "+row.Name+"'s remembered trade awakened: "+this.ledger().Gifts[row.Family]+". "+this.giftText(row.Family),[{UID=row.UID,Name=row.Name,Role="sacrifice"}]);
            bro.getFlags().set(p+"Memory"+memory.Index,true);
        }
    }
};
