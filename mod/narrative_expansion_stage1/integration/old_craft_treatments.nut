local N=::NarrativeExpansion;
N.OldCraftTreatments <- {
    Keys=["HP","Fatigue","Initiative"],
    function current(bro){local out=[],L=::NarrativeExpansion.OldCraftLedger;foreach(key in this.Keys)out.push(L.number(bro.getFlags(),"Body."+key,30));return out;},
    function mutations(bro){local out=[];foreach(row in ::NarrativeExpansion.OldCraftText.Mutations)if(bro.getSkills().hasSkill(row.ID))out.push(row);return out;},
    function plan(bro,kind){local N=::NarrativeExpansion,L=N.OldCraftLedger;
        if(!N.SceneSafety.active(bro) || bro.isGuest())return null;
        local before=this.current(bro),after=L.combine(before,kind),skills=bro.getSkills(),injuries=skills.getAllSkillsOfType(::Const.SkillType.Injury),permanent=skills.getAllSkillsOfType(::Const.SkillType.PermanentInjury);
        local old=skills.hasSkill("trait.old"),mutations=kind=="apex" ? this.mutations(bro):[],changed=false;
        local hollowed=kind=="apex" && skills.hasSkill("trait.ne_hollowed");
        for(local i=0;i<3;i++)if(after[i]!=before[i])changed=true;
        if((kind=="wholeness" || kind=="apex") && (injuries.len()>0 || bro.getHitpoints()<bro.getHitpointsMax()))changed=true;
        if((kind=="spring" || kind=="apex") && old)changed=true;if(mutations.len()>0 || hollowed)changed=true;
        if(!changed)return null;
        // A contradictory native mutation tally must be investigated, not erased.
        if(kind=="apex" && bro.getFlags().getAsInt("ActiveMutations")!=mutations.len())return null;
        local ids=[];foreach(injury in injuries)ids.push(injury.getID());ids.sort();
        local signature=kind+"|"+before[0]+"|"+before[1]+"|"+before[2]+"|"+old;
        foreach(id in ids)signature+="|"+id;foreach(row in mutations)signature+="|"+row.ID;
        if(hollowed)signature+="|trait.ne_hollowed";
        return {Before=before,After=after,Permanent=permanent.len(),Old=old,Mutations=mutations,Hollowed=hollowed,Signature=signature};
    },
    function memory(kind,plan){if(kind=="apex")return "Underwent the Great Restoration at the White Retort. His wounds were mended and his natural strength renewed."+(plan.Mutations.len()>0 ? " The Anatomists' alterations were removed.":"")+(plan.Hollowed ? " The weakness left by the Last Due was gone.":"");
        if(kind=="wholeness")return plan.Permanent>0 ? "Drank Wholeness. Wounds which had seemed permanent released their hold, and his body grew stronger.":"Drank Wholeness at the scholar's direction. His body grew stronger through the Old Craft.";
        if(kind=="spring")return "Drank Second Spring. His body recovered an earlier strength; what he had lived through remained his own.";
        return "Drank Deep Renewal. Breath came more easily, and there was strength in him that ordinary rest had never returned.";
    },
    function apply(bro,kind,source,event=null,expected=null,item=null){local N=::NarrativeExpansion,L=N.OldCraftLedger;
        local world=::World.Flags,epoch=N.SceneSafety.Epoch,flags=bro.getFlags();
        local itemFlags=item==null ? null:item.getFlags();
        local current=function(){return world==::World.Flags && epoch==N.SceneSafety.Epoch && N.SceneSafety.active(bro) && bro.getFlags()==flags
            && (item==null || item.getFlags()==itemFlags && N.SceneSafety.ownsItem(item)
                && itemFlags.get("NE090.Result")==kind && itemFlags.get("NE090.Source")==source && itemFlags.get("NE090.Used")==true);};
        if(!current())return false;
        local plan=this.plan(bro,kind);
        if(plan==null || expected!=null && plan.Signature!=expected)return false;
        local key="treatment_"+source,text=this.memory(kind,plan),H=N.OldCraftHistory;
        if(!H.ready(bro,key,"The Old Craft",text) || !current())return false;
        local confirmed=this.plan(bro,kind);if(confirmed==null || confirmed.Signature!=plan.Signature || !current())return false;
        if(L.has(flags,"Treatment."+source))return false;
        if(event!=null)N.SceneSafety.checkCampaign(event);
        L.set(flags,"Treatment."+source,true);
        local skills=bro.getSkills();
        if(kind=="wholeness" || kind=="apex"){
            skills.removeByType(::Const.SkillType.Injury);if(!current())throw "Foundation world changed during recovery";
            for(local i=1;i<=4;i++){local sprite=bro.getSprite("permanent_injury_"+i);sprite.Visible=false;sprite.resetBrush();}
        }
        if(kind=="spring" || kind=="apex"){skills.removeByID("trait.old");if(!current())throw "Foundation world changed during rejuvenation";flags.set("IsRejuvinated",true);}
        if(kind=="apex"){
            foreach(row in plan.Mutations){skills.removeByID(row.ID);if(!current())throw "Foundation world changed during mutation removal";}
            if(plan.Hollowed){skills.removeByID("trait.ne_hollowed");if(!current())throw "Foundation world changed while removing Hollowed";}
            flags.set("ActiveMutations",0);flags.set("PotionsUsed",0);flags.set("PotionLastUsed",0.0);
        }
        if(!current())throw "Foundation subject or preparation changed during treatment";
        foreach(i,key in this.Keys)L.set(flags,"Body."+key,plan.After[i]);
        if(!skills.hasSkill("effects.ne_foundation"))skills.add(::new("scripts/skills/effects/ne_foundation_effect"));
        skills.update();if(!current())throw "Foundation subject or preparation changed during property refresh";
        bro.setHitpoints(bro.getHitpointsMax());bro.updateInjuryVisuals(false);bro.setDirty(true);
        // Heavy-weapon proficiency changes can affect the equipped weapon's skills.
        if(kind=="apex")foreach(slot in [::Const.ItemSlot.Mainhand,::Const.ItemSlot.Offhand]){local item=bro.getItems().getItemAtSlot(slot);
            if(item!=null){bro.getItems().unequip(item);if(!current())throw "Foundation world changed during equipment refresh";bro.getItems().equip(item);if(!current())throw "Foundation world changed during equipment refresh";}}
        if(!current())throw "Foundation subject or preparation changed before its Chronicle";
        H.record(bro,"treatment_"+source,"The Old Craft",text,kind=="apex" ? "remembered_form":(plan.Permanent>0 && kind=="wholeness" ? "made_whole":null));
        return true;
    },
    function use(item,bro){local N=::NarrativeExpansion;
        // Stash use passes a WeakTableRef. Dossier resolves to the actor table.
        bro=N.SceneSafety.unwrap(bro);if(bro==null)return false;
        local flags=item.getFlags(),kind=flags.get("NE090.Result"),source=flags.get("NE090.Source");
        if(flags.get("NE090.Used")==true)return false;
        if(["c1","c2","c3","c4"].find(source)==null || ["wholeness","spring","renewal"].find(kind)==null)return false;
        if(!N.OldCraft.settled())return false;
        if(!N.SceneSafety.ownsItem(item))return false;
        if(this.plan(bro,kind)==null)return false;
        flags.set("NE090.Used",true);
        local applied=this.apply(bro,kind,source,null,null,item);
        if(!applied)flags.set("NE090.Used",false);
        return applied;
    }
};
