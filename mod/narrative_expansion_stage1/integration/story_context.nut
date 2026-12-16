// Short-lived public reads. Nothing in this object is serialized or retained between draws.
::NarrativeExpansion.StoryContext <- {
    function begin() {
        return {Flags=::World.Flags,Epoch=::NarrativeExpansion.SceneSafety.Epoch,Day=::World.getTime().Days.tointeger(),
            Roster=null,Counters={},Facts={},Careers={},Memories={},Pools={},Selections={},Requirements={},Company=null,CompanyRead=false,CompanyEpoch=null,Queries=0};
    },
    function check(ctx,provider=false) {
        if(ctx.Flags!=::World.Flags || ctx.Epoch!=::NarrativeExpansion.SceneSafety.Epoch || ctx.Day!=::World.getTime().Days.tointeger())
            throw "Story context changed campaigns or day";
        if(provider && ctx.CompanyEpoch!=null) {
            ctx.Queries++;
            local current=::CompanyProfile.getSummary();
            if(current==null || current.Epoch!=ctx.CompanyEpoch)throw "Story company context changed epoch";
            if(ctx.Flags!=::World.Flags || ctx.Epoch!=::NarrativeExpansion.SceneSafety.Epoch)throw "Story provider changed campaigns";
        }
    },
    function roster(ctx) {
        this.check(ctx);if(ctx.Roster!=null)return ctx.Roster;
        local rows=[];foreach(raw in ::World.getPlayerRoster().getAll()) {
            local bro=::NarrativeExpansion.SceneSafety.unwrap(raw);
            if(::NarrativeExpansion.SceneSafety.active(bro) && !bro.isGuest())rows.push(bro);
        }
        rows.sort(@(a,b) a.getID()<b.getID() ? -1:a.getID()>b.getID() ? 1:0);ctx.Roster=rows;return rows;
    },
    function career(ctx,bro) {
        this.check(ctx);if(!::NarrativeExpansion.HasDossier)return null;
        local key=bro.getID();if(!(key in ctx.Careers)){ctx.Queries++;ctx.Careers[key] <- ::Dossier.get(bro);this.check(ctx);}
        return ctx.Careers[key];
    },
    function counter(ctx,bro,key) {
        this.check(ctx);if(!::NarrativeExpansion.HasDossier)return null;
        local id=bro.getID()+":"+key;
        if(!(id in ctx.Counters)){ctx.Queries++;ctx.Counters[id] <- ::Dossier.getCounter(bro,key);this.check(ctx);}
        return ctx.Counters[id];
    },
    function fact(ctx,bro,spec) {
        this.check(ctx);if(!::NarrativeExpansion.HasDossier)return false;
        local key=bro.getID()+":"+spec.id;
        if(!(key in ctx.Facts)){ctx.Queries++;ctx.Facts[key] <- ::Dossier.getEligibility(bro,spec.id);this.check(ctx);}
        local row=ctx.Facts[key];
        return row!=null && row.Eligible && row.Observed && typeof row.Day=="integer" && row.Day>=0 && row.Day<=ctx.Day && ctx.Day-row.Day<=spec.within_days;
    },
    function company(ctx) {
        this.check(ctx);if(ctx.CompanyRead)return ctx.Company;
        ctx.CompanyRead=true;
        if(!("CompanyProfile" in getroottable()) || ::CompanyProfile.APIVersion!=1 || !::CompanyProfile.hasCapability("company_history_v1"))return null;
        ctx.Queries++;local row=::CompanyProfile.getSummary();this.check(ctx);
        if(row==null || typeof row.Epoch!="integer" || row.Day!=ctx.Day)return null;
        ctx.Company=row;ctx.CompanyEpoch=row.Epoch;return row;
    },
    function memory(ctx,bro,spec) {
        local career=this.career(ctx,bro);if(career==null)return false;
        foreach(entry in career.History) {
            if(spec.types.find(entry.Type)==null || typeof entry.Day!="integer" || entry.Day<0 || entry.Day>ctx.Day || ctx.Day-entry.Day>spec.within_days
                || entry.Importance<spec.minimum_importance || "imported" in entry.Data && entry.Data.imported)continue;
            ctx.Memories[bro.getID()+":"+entry.Type] <- {Day=entry.Day,Importance=entry.Importance};return true;
        }
        return false;
    },
    function sharedBattle(ctx,a,b,days) {
        local company=this.company(ctx);if(company==null)return false;
        local ca=this.career(ctx,a),cb=this.career(ctx,b);if(ca==null || cb==null)return false;
        foreach(row in company.Recent) {
            if(row.Kind!="battles" || row.Owner!="native" || row.Day>ctx.Day || ctx.Day-row.Day>days)continue;
            local first=false,second=false;
            foreach(person in row.Participants){if(person.DossierUID==ca.UID)first=true;if(person.DossierUID==cb.UID)second=true;}
            if(first && second)return true;
        }
        return false;
    },
    function recentBattle(ctx,days) {
        local date=ctx.Flags.get("NE010.LastBattleDay");
        if(date==null || typeof date=="bool" && !date)return false;
        if(typeof date!="integer" || date<0 || date>ctx.Day)throw "Invalid observed story battle date";
        return ctx.Day-date<=days;
    },
    function terrain(kind) {
        if(kind=="any")return true;local tile=::World.State.getPlayer().getTile(),T=::Const.World.TerrainType;
        if(kind=="road")return tile.HasRoad;if(kind=="mountains")return tile.Type==T.Mountains;if(kind=="marsh")return tile.Type==T.Swamp;
        return tile.Type==T.Forest || tile.Type==T.LeaveForest || tile.Type==T.AutumnForest || tile.Type==T.SnowyForest;
    },
    function requirements(ctx,r,key=null) {
        this.check(ctx);if(key!=null && key in ctx.Requirements)return ctx.Requirements[key];
        local result=this.requirementReason(ctx,r);this.check(ctx);if(key!=null)ctx.Requirements[key] <- result;return result;
    },
    function requirementReason(ctx,r) {
        this.check(ctx);
        if(ctx.Day<r.minimum_day)return "minimum_day";
        if(!this.terrain(r.terrain))return "terrain";
        if(r.time=="day" && !::World.getTime().IsDaytime || r.time=="night" && ::World.getTime().IsDaytime)return "time";
        if("origins" in r && r.origins.find(::World.Assets.getOrigin().getID())==null)return "origin";
        if("dlcs" in r)foreach(id in r.dlcs)if(!(id in ::Const.DLC) || !::Const.DLC[id])return "dlc";
        if("crisis" in r && r.crisis!="any") {
            local F=::World.FactionManager,crisis=F.isCivilWar() ? "noble":F.isGreenskinInvasion() ? "greenskin":F.isUndeadScourge() ? "undead":F.isHolyWar() ? "holy":"none";
            if(r.crisis!=crisis)return "crisis";
        }
        if("location" in r && r.location!="any") {
            local found=false,tile=::World.State.getPlayer().getTile();
            foreach(town in ::World.EntityManager.getSettlements())if(tile.isSameTileAs(town.getTile())){found=true;break;}
            if((r.location=="settlement")!=found)return "location";
        }
        if("recent_battle_days" in r && !this.recentBattle(ctx,r.recent_battle_days))return "recent_battle";
        if("company" in r) {local c=this.company(ctx);if(c==null)return "company_unavailable";
            if(!(r.company.counter in c.Counters) || c.Counters[r.company.counter]<r.company.minimum)return "company_counter";}
        if(this.roster(ctx).len()<r.minimum_roster)return "minimum_roster";
        return "eligible";
    },
    function matches(ctx,bro,s) {
        local service=bro.getDaysWithCompany();
        if("minimum_service" in s && service<s.minimum_service || "maximum_service" in s && service>s.maximum_service)return false;
        if(s.query=="injured" && bro.getHitpoints()>=bro.getHitpointsMax())return false;
        if(s.query=="permanent_injury" && bro.getSkills().getAllSkillsOfType(::Const.SkillType.PermanentInjury).len()==0)return false;
        if("backgrounds" in s && s.backgrounds.find(bro.getBackground().getID())==null)return false;
        foreach(key in ["traits_all","skills_all"])if(key in s)foreach(id in s[key])if(!bro.getSkills().hasSkill(id))return false;
        if("traits_none" in s)foreach(id in s.traits_none)if(bro.getSkills().hasSkill(id))return false;
        if("equipment" in s) {
            local main=bro.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand),off=bro.getItems().getItemAtSlot(::Const.ItemSlot.Offhand),T=::Const.Items.ItemType;
            if(s.equipment=="unarmed" && main!=null || s.equipment=="shield" && (off==null || !off.isItemType(T.Shield))
                || s.equipment=="melee" && (main==null || !main.isItemType(T.MeleeWeapon)) || s.equipment=="ranged" && (main==null || !main.isItemType(T.RangedWeapon)))return false;
        }
        if(s.query=="most_battles" || "minimum_battles" in s) {
            local value=this.counter(ctx,bro,"battles");if(value==null || "minimum_battles" in s && value<s.minimum_battles)return false;
        }
        if("recent_fact" in s && !this.fact(ctx,bro,s.recent_fact))return false;
        if("recent_memory" in s && !this.memory(ctx,bro,s.recent_memory))return false;
        return true;
    },
    function pool(ctx,s,key) {
        if(key in ctx.Pools)return ctx.Pools[key];
        local rows=[];foreach(bro in this.roster(ctx))if(this.matches(ctx,bro,s)) {
            local service=bro.getDaysWithCompany(),rank=s.query=="newest" ? -service:s.query=="oldest" ? service:s.query=="most_battles" ? this.counter(ctx,bro,"battles"):
                s.query=="highest_resolve" ? bro.getBaseProperties().Bravery:s.query=="lowest_mood" ? -bro.getMood():s.query=="random" ? (bro.getID()%7919*31+ctx.Day*17)%7919:0;
            rows.push({Actor=bro,Rank=rank,ID=bro.getID()});
        }
        rows.sort(@(a,b) a.Rank!=b.Rank ? (a.Rank>b.Rank ? -1:1):a.ID<b.ID ? -1:a.ID>b.ID ? 1:0);
        ctx.Pools[key] <- rows;return rows;
    },
    function select(ctx,def,verify=true) {
        this.check(ctx);
        local key="selection_key" in def ? def.selection_key:null;
        if(key!=null && key in ctx.Selections){if(verify)this.check(ctx,true);return ctx.Selections[key];}
        local slots=[];foreach(s in def.participants) {
            local rows=this.pool(ctx,s,def.selector_keys[s.id]);if(rows.len()==0)return null;slots.push({Selector=s,Pool=rows});
        }
        slots.sort(@(a,b) a.Pool.len()!=b.Pool.len() ? a.Pool.len()-b.Pool.len():a.Selector.id<b.Selector.id ? -1:1);
        local chosen={},used={},C=this;
        // At most three roles and 27 living actors. Backtracking prevents greedy false negatives.
        local fill=null;fill=function(index) {
            if(index==slots.len()) {
                foreach(slot in slots){local s=slot.Selector;if("shared_battle_with" in s && !C.sharedBattle(ctx,chosen[s.id],chosen[s.shared_battle_with.actor],s.shared_battle_with.within_days))return false;}
                return true;
            }
            local slot=slots[index];foreach(row in slot.Pool) {
                if(row.ID in used)continue;used[row.ID] <- true;chosen[slot.Selector.id] <- row.Actor;
                if(fill(index+1))return true;delete used[row.ID];delete chosen[slot.Selector.id];
            }
            return false;
        };
        local found=fill(0);fill=null;this.check(ctx,verify);local result=found ? chosen:null;
        if(key!=null)ctx.Selections[key] <- result;return result;
    },
    function condition(ctx,c,actors) {
        if("terrain" in c)return this.terrain(c.terrain);
        if("time" in c)return (c.time=="day")==::World.getTime().IsDaytime;
        local bro=actors[c.actor];
        if("counter" in c){local value=this.counter(ctx,bro,c.counter);return value!=null && value>=c.minimum;}
        if("fact" in c)return this.fact(ctx,bro,c.fact);
        if("memory" in c)return this.memory(ctx,bro,c.memory);
        if("shared_battle_with" in c)return this.sharedBattle(ctx,bro,actors[c.shared_battle_with],c.within_days);
        if("maximum_service" in c)return bro.getDaysWithCompany()<=c.maximum_service;
        return bro.getSkills().hasSkill(c.skill);
    }
};
// Only a real, nonscenario battle admission records freshness; no historical backfill.
::NarrativeExpansion.MH.hook("scripts/states/tactical_state",function(q) {
    q.gatherBrothers=@(__original)function(victory) {
        local flags=::World.Flags,epoch=::NarrativeExpansion.SceneSafety.Epoch,scenario=this.isScenarioMode(),result=__original(victory);
        if(!scenario && flags==::World.Flags && epoch==::NarrativeExpansion.SceneSafety.Epoch && !::MSU.Serialization.IsLoading)
            flags.set("NE010.LastBattleDay",::World.getTime().Days.tointeger());
        return result;
    };
});
