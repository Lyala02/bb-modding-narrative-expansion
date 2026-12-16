// One bounded, scalar-only campaign snapshot. No actor references survive a save.
::NarrativeExpansion.NinthLedger <- {
    Prefix="NE075.Ninth.",
    Stats=["Hitpoints","Stamina","Bravery","Initiative","MeleeSkill","RangedSkill","MeleeDefense","RangedDefense"],
    Names=["Hitpoints","maximum Fatigue","Resolve","Initiative","Melee Skill","Ranged Skill","Melee Defence","Ranged Defence"],
    Gifts={war="Steel Remembers",hunt="The Patient Hand",labour="Hands That Never Rest",counsel="Lessons by Firelight"},
    Families={
        war=["ne_uncounted","assassin","assassin_southern","barbarian","brawler","companion","companion_1h","companion_1h_southern","companion_2h","companion_2h_southern","crusader","deserter","executioner","executioner_southern","gladiator","gladiator_origin","hedge_knight","kings_guard","lindwurm_slayer","manhunter","militia","nomad","old_gladiator","old_paladin","orc_slayer","paladin","raider","retired_soldier","sellsword","squire","swordmaster","ne_disbanded_levy","ne_broken_banner_veteran"],
        hunt=["beast_slayer","beast_hunter","bowyer","companion_ranged","companion_ranged_southern","houndmaster","hunter","nomad_ranged","poacher","ratcatcher","shepherd","shepherd_southern","wildman","witchhunter"],
        labour=["apprentice","beggar","beggar_southern","butcher","butcher_southern","caravan_hand","caravan_hand_southern","cripple","cripple_southern","crucified","daytaler","daytaler_southern","farmhand","fisherman","fisherman_southern","gravedigger","graverobber","lumberjack","mason","messenger","miller","miner","refugee","servant","servant_southern","slave","slave_barbarian","slave_southern","tailor","tailor_southern","vagabond","ne_corpse_carter","ne_tollboat_hand","ne_caravan_ropewalker","ne_siege_sapper"],
        counsel=["adventurous_noble","anatomist","bastard","belly_dancer","converted_cultist","cultist","disowned_noble","eunuch","eunuch_southern","flagellant","gambler","gambler_southern","historian","historian_southern","juggler","juggler_southern","killer_on_the_run","minstrel","monk","monk_turned_flagellant","pacified_flagellant","peddler","peddler_southern","pimp","regent_in_absentia","thief","thief_southern","ne_stage1_roadside_stranger","ne_ninth","ne_last_watchman","ne_company_cantor","ne_restored_apprentice","ne_disgraced_bailiff"]
    },
    function family(id){foreach(family,ids in this.Families)foreach(name in ids)if(id=="background."+name)return family;return null;},
    function offerings(rows){local out=[];foreach(row in rows)if(!row.Critical && row.Level>=7 && row.Days>=30 && row.Family!=null)out.push(row);
        out.sort(function(a,b){if(a.Days!=b.Days)return a.Days>b.Days ? -1:1;if(a.Level!=b.Level)return a.Level>b.Level ? -1:1;return a.UID<b.UID ? -1:a.UID>b.UID ? 1:0;});
        if(out.len()>8)out.resize(8);return out;},
    function vessel(rows,threshold){local out=[];foreach(row in rows)if(row.Level==1 && row.Pending==0 && row.XP<threshold && row.Family!=null)out.push(row);
        out.sort(function(a,b){if(a.Stats[2]!=b.Stats[2])return a.Stats[2]>b.Stats[2] ? -1:1;if(a.Days!=b.Days)return a.Days>b.Days ? -1:1;return a.UID<b.UID ? -1:a.UID>b.UID ? 1:0;});
        return out.len()==0 ? null:out[0];},
    function inheritance(vessel,donors){
        if(donors.len()!=8)throw "The Court requires eight offerings";
        local result={Bonus=array(8,0),Stars=clone vessel.Stars};
        foreach(row in donors)for(local i=0;i<8;i++){result.Bonus[i]+=row.Stats[i];if(row.Stars[i]>result.Stars[i])result.Stars[i]=row.Stars[i];}
        for(local i=0;i<8;i++){result.Bonus[i]=::Math.max(0,::Math.floor(result.Bonus[i]/20.0).tointeger());result.Stars[i]=::Math.min(3,result.Stars[i]);}
        return result;
    },
    function reward(vessel,donors,random){local result=this.inheritance(vessel,donors),pool=clone donors;result.Memories <- [];
        for(local draw=0;draw<2;draw++){local total=0;foreach(row in pool)total+=row.Level;local roll=random(1,total),at=0;
            foreach(index,row in pool){at+=row.Level;if(roll<=at){result.Memories.push(pool.remove(index).UID);break;}}}
        return result;
    },
    function saveRow(flags,index,row){local p=this.Prefix+"Row"+index+".";
        foreach(key in ["UID","Name","Level","Days","XP","Pending","Background","Family"])flags.set(p+key,row[key]);
        foreach(key in ["Stats","Stars"])for(local i=0;i<8;i++)flags.set(p+key+i,row[key][i]);},
    function readRow(flags,index){local p=this.Prefix+"Row"+index+".",row={};
        foreach(key in ["UID","Name","Level","Days","XP","Pending","Background","Family"])row[key] <- flags.get(p+key);
        foreach(key in ["Stats","Stars"]){row[key] <- [];for(local i=0;i<8;i++)row[key].push(flags.get(p+key+i));}
        if(typeof row.UID!="integer" || row.UID<=0 || typeof row.Name!="string" || row.Name.len()==0 || row.Name.len()>80 || typeof row.Background!="string" || row.Family==null || this.family(row.Background)!=row.Family)throw "Invalid Ninth participant snapshot";
        foreach(key in ["Level","Days","Pending"])if(typeof row[key]!="integer" || row[key]<(key=="Level" ? 1:0))throw "Invalid Ninth progression snapshot";
        if((typeof row.XP!="integer" && typeof row.XP!="float") || !(row.XP>=0 && row.XP-row.XP==0))throw "Invalid Ninth progression snapshot";
        for(local i=0;i<8;i++)if(typeof row.Stats[i]!="integer" || typeof row.Stars[i]!="integer" || row.Stars[i]<0 || row.Stars[i]>3)throw "Invalid Ninth inheritance snapshot";
        return row;},
    function save(flags,vessel,donors,reward){if(flags.has(this.Prefix+"Prepared"))throw "The Court offer is already fixed";
        this.saveRow(flags,0,vessel);foreach(index,row in donors)this.saveRow(flags,index+1,row);
        for(local i=0;i<8;i++){flags.set(this.Prefix+"Bonus"+i,reward.Bonus[i]);flags.set(this.Prefix+"Stars"+i,reward.Stars[i]);}
        for(local i=0;i<2;i++)flags.set(this.Prefix+"Memory"+i,reward.Memories[i]);
        flags.set(this.Prefix+"Prepared",true);},
    function read(flags){if(!flags.has(this.Prefix+"Prepared"))return null;
        local out={Vessel=this.readRow(flags,0),Donors=[],Bonus=[],Stars=[],Memories=[]};
        for(local i=1;i<=8;i++)out.Donors.push(this.readRow(flags,i));
        for(local i=0;i<8;i++){out.Bonus.push(flags.get(this.Prefix+"Bonus"+i));out.Stars.push(flags.get(this.Prefix+"Stars"+i));}
        for(local i=0;i<2;i++)out.Memories.push(flags.get(this.Prefix+"Memory"+i));
        local seen={};seen[out.Vessel.UID] <- true;
        foreach(row in out.Donors){if(row.UID in seen || row.Level<7 || row.Days<30)throw "Invalid fixed Court group";seen[row.UID] <- true;}
        if(out.Vessel.Level!=1 || out.Vessel.Pending!=0 || out.Memories[0]==out.Memories[1])throw "Invalid Court vessel or soul memories";
        foreach(uid in out.Memories)if(typeof uid!="integer" || !(uid in seen) || uid==out.Vessel.UID)throw "Invalid soul-memory source";
        local expected=this.inheritance(out.Vessel,out.Donors);
        for(local i=0;i<8;i++)if(typeof out.Bonus[i]!="integer" || typeof out.Stars[i]!="integer" || out.Bonus[i]!=expected.Bonus[i] || out.Stars[i]!=expected.Stars[i])throw "Disclosed inheritance differs from its fixed sources";
        return out;},
    function same(a,b){foreach(key in ["UID","Level","XP","Pending","Background","Family"])if(a[key]!=b[key])return false;
        foreach(key in ["Stats","Stars"])for(local i=0;i<8;i++)if(a[key][i]!=b[key][i])return false;return true;}
};
