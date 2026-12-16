// Eleven finite authored recoveries. Only bounded primitives enter campaign flags.
// Native actors, World objects and safe DCD handles are reacquired per operation.
local N=::NarrativeExpansion;
N.ArtifactStories <- {
    Prefix="NE012.Artifact.",SiteOwner="NE012.ArtifactSite",CombatPrefix="NE012Artifact:",PendingBattle=null,
    Statuses=["fresh","rumor","placing","site","combat","victory","granting","kept","left","declined","defeat","blocked"],
    function definition(key){foreach(row in ::NarrativeExpansion.ArtifactStoryContent.Rows)if(row.key==key)return row;throw "Unknown artifact recovery";},
    function prefix(key){this.definition(key);return this.Prefix+key+".";},
    function integer(v,maximum=2147483647){return typeof v=="integer" && v>=0 && v<=maximum;},
    function number(flags,key,maximum=2147483647){if(!flags.has(key))return 0;local n=flags.get(key);if(!this.integer(n,maximum))throw "Invalid artifact receipt integer";return n;},
    function read(key){local flags=::World.Flags,p=this.prefix(key),status=flags.has(p+"Status") ? flags.get(p+"Status"):"fresh";
        if(this.Statuses.find(status)==null)throw "Invalid artifact recovery status";
        local r={Status=status,Day=this.number(flags,p+"Day"),Site=this.number(flags,p+"Site"),X=this.number(flags,p+"X"),Y=this.number(flags,p+"Y"),Count=this.number(flags,p+"Count",24),Recipient=this.number(flags,p+"Recipient"),Followup=this.number(flags,p+"Followup"),Participants=[]};
        for(local i=0;i<r.Count;i++){local uid=this.number(flags,p+"UID"+i),name=flags.get(p+"Name"+i);
            if(uid<1 || typeof name!="string" || name=="" || name.len()>80)throw "Invalid artifact participant receipt";
            foreach(old in r.Participants)if(old.UID==uid)throw "Duplicate artifact participant";
            r.Participants.push({UID=uid,Name=name});}
        if(["site","combat","victory","granting","kept"].find(status)!=null && r.Site<1)throw "Artifact site receipt missing";
        if(["combat","victory","granting","kept"].find(status)!=null && r.Count<1)throw "Artifact battle participants missing";
        return r;
    },
    function day(key){return this.read(key).Day;},
    function capture(){local S=::NarrativeExpansion.SceneSafety;return {Flags=::World.Flags,Epoch=S.Epoch,Assets=::World.Assets,World=S.unwrap(::World.State),Day=::World.getTime().Days.tointeger(),Extension=::NarrativeExpansion.Extension};},
    function current(c){local N=::NarrativeExpansion;return c.Flags==::World.Flags && c.Epoch==N.SceneSafety.Epoch && c.Assets==::World.Assets && c.World==N.SceneSafety.unwrap(::World.State) && c.Day==::World.getTime().Days.tointeger() && c.Extension==N.Extension;},
    function check(c,event=null){if(!this.current(c))throw "Artifact campaign or calendar changed";if(event!=null)::NarrativeExpansion.SceneSafety.checkCampaign(event);},
    function put(c,key,value){this.check(c);local error=null;try{c.Flags.set(key,value);}catch(e){error=e;}
        this.check(c);if(!c.Flags.has(key) || c.Flags.get(key)!=value)throw "Artifact receipt write not confirmed";
    },
    function change(c,key,status,fields=null){local p=this.prefix(key);this.put(c,p+"Status","blocked");
        if(fields!=null)foreach(k,v in fields)this.put(c,p+k,v);
        this.put(c,p+"Day",c.Day);this.put(c,p+"Status",status);
    },
    function active(){local found=null;foreach(def in ::NarrativeExpansion.ArtifactStoryContent.Rows){local status=this.read(def.key).Status;
            if(["rumor","placing","site","combat","victory","granting","blocked"].find(status)!=null){if(found!=null)throw "Multiple active artifact recoveries";found=def.key;}}
        return found;
    },
    function ready(){local N=::NarrativeExpansion;if(!N.HasDossier || !("Extension" in N) || !N.Extension.isReady() || !N.Packs.enabled("Stories") || !N.OldCraft.settled())return false;
        if(::MSU.Serialization.IsLoading || ::MSU.Serialization.IsSaving || ::World.Contracts.getActiveContract()!=null || ::World.State.getEscortedEntity()!=null || ::World.getGuestRoster().getSize()!=0 || ::World.getTemporaryRoster().getAll().len()!=0)return false;
        return true;
    },
    function reason(meta){local key=meta.artifact,stage=meta.artifact_stage,r=this.read(key),def=this.definition(key),day=::World.getTime().Days.tointeger();
        if(!this.ready())return "artifact_world_unavailable";
        if(r.Day>day)return "artifact_future_date";
        local active=this.active();if(active!=null && active!=key)return "artifact_another_active";
        if(stage=="rumor"){
            if(r.Status!="fresh")return "artifact_already_offered";
            if(day<def.min_day || this.players().len()<6)return "artifact_prerequisites";
            local last=this.number(::World.Flags,this.Prefix+"LastStarted");
            if(last>day || last>0 && day-last<::NarrativeExpansion.ArtifactStoryContent.Gap)return "artifact_pool_gap";
            return "eligible";
        }
        if(stage=="investigation")return r.Status=="rumor" && day>=r.Day+1 ? "eligible":"artifact_investigation_stage";
        if(stage=="reward")return r.Status=="victory" && day>=r.Day+1 ? "eligible":"artifact_reward_stage";
        if(stage=="followup")return "followup" in def && r.Status=="kept" && r.Followup==0 && day>=r.Day+7 && this.itemFound(key)!=null ? "eligible":"artifact_followup_stage";
        return "artifact_unknown_stage";
    },
    function players(){::World.Assets.updateFormation();local out=[];
        foreach(raw in ::World.getPlayerRoster().getAll()){local bro=::NarrativeExpansion.SceneSafety.unwrap(raw);
            if(bro==null || !bro.isAlive() || bro.isGuest() || bro.getPlaceInFormation()<0 || bro.getPlaceInFormation()>17)continue;
            out.push(bro);if(out.len()>=::World.Assets.getBrothersMaxInCombat())break;}
        if(out.len()>24)throw "Artifact participant bound exceeded";return out;
    },
    function rows(players){local N=::NarrativeExpansion,out=[],seen={};foreach(bro in players){local h=N.Extension.capture(bro),name=bro.getNameOnly();
            if(h==null || N.Extension.resolve(h)!=bro || !this.integer(h.UID) || h.UID<1 || h.UID in seen || typeof name!="string" || name=="" || name.len()>80)throw "Artifact deployed identity unavailable";
            seen[h.UID] <- true;out.push({UID=h.UID,Name=name});}
        return out;
    },
    function route(origin,target){local nav=::World.getNavigator(),settings=nav.createSettings();settings.ActionPointCosts=::Const.World.TerrainTypeNavCost;settings.RoadMult=1.0/::Const.World.MovementSettings.RoadMult;
        local path=nav.findPath(origin,target,settings,0);if(path.isEmpty())return false;local previous=origin,distance=0;
        for(local i=0;i<96 && !path.isEmpty();i++){local tile=::World.getTile(path.getCurrent());if(tile.Type==::Const.World.TerrainType.Ocean || tile.Type==::Const.World.TerrainType.Mountains)return false;
            distance+=previous.getDistanceTo(tile);if(distance>32)return false;previous=tile;path.pop();}
        return path.isEmpty() && previous.ID==target.ID;
    },
    function placement(key){local def=this.definition(key),player=::World.State.getPlayer(),origin=player.getTile(),placer=::new("scripts/factions/actions/build_unique_locations_action"),owner=::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits);
        if(owner==null)return null;placer.setFaction(owner);local allowed=def.terrain=="hills" ? ::Const.World.TerrainType.Hills : def.terrain=="forest" ? ::Const.World.TerrainType.Forest : ::Const.World.TerrainType.Plains,blocked=[];
        for(local i=0;i<::Const.World.TerrainType.COUNT;i++)if(i!=allowed)blocked.push(i);
        // At most four native searches of 64 tries and four private path probes.
        for(local attempt=0;attempt<4;attempt++){local tile=placer.getTileToSpawnLocation(64,blocked,3,30,1000,4,4,origin);if(tile==null)continue;
            local distance=origin.getDistanceTo(tile),dx=tile.Pos.X-player.getPos().X,dy=tile.Pos.Y-player.getPos().Y,vision=player.getVisionRadius()+16.0;
            if(distance<8 || distance>14 || tile.IsOccupied || tile.HasRoad || tile.HasRiver || dx*dx+dy*dy<=vision*vision || !this.route(origin,tile))continue;
            return tile;}
        return null;
    },
    function site(key){local r=this.read(key);if(r.Site<1)return null;local S=::NarrativeExpansion.SceneSafety,location=S.unwrap(::World.getEntityByID(r.Site));
        if(location==null || !location.isAlive() || location.getTypeID()!="location.ne_artifact_site" || location.getFlags().get(this.SiteOwner)!=key || location.getName()!=this.definition(key).site_name)return null;
        local t=location.getTile();if(t.SquareCoords.X!=r.X || t.SquareCoords.Y!=r.Y)return null;
        foreach(raw in ::World.EntityManager.getLocations())if(S.unwrap(raw)==location)return location;return null;
    },
    function place(event,key){local c=this.capture();this.check(c,event);if(this.reason({artifact=key,artifact_stage="investigation"})!="eligible")throw "Artifact investigation changed";
        local tile=this.placement(key);this.check(c,event);if(tile==null)return false;
        local x=tile.SquareCoords.X,y=tile.SquareCoords.Y;this.change(c,key,"placing",{X=x,Y=y});
        local location=null;try{location=::World.spawnLocation("scripts/entity/world/locations/ne_artifact_site_location",tile.Coords);this.check(c,event);
            if(location==null || !location.isAlive() || location.getTypeID()!="location.ne_artifact_site")throw "Artifact site spawn unavailable";
            this.put(c,this.prefix(key)+"Site",location.getID());location.configure(key);location.onSpawned();this.check(c,event);
            if(location.getTile().SquareCoords.X!=x || location.getTile().SquareCoords.Y!=y || ::World.State.getPlayer().isAbleToSee(location))throw "Artifact site placement changed or visible";
            this.change(c,key,"site");if(this.site(key)!=location)throw "Artifact site binding not confirmed";
            location.setDiscovered(true);this.check(c,event);location.setVisibleInFogOfWar(true);this.check(c,event);return true;
        }catch(e){if(this.current(c))this.change(c,key,"blocked");throw e;}
    },
    function enemyRows(group){local rows=[];
        // Native Auto deployment consumes ID and Row as well as Script. Start
        // from the ordinary unit envelope and the real troop preset, including
        // its optional metadata; never mutate the shared native definitions.
        function add(troop,n){local preset=::Const.World.Spawn.Troops[troop];for(local i=0;i<n;i++){
            local row=clone ::Const.World.Spawn.Unit;foreach(k,v in preset)row[k] <- v;
            row.Faction=::Const.Faction.Enemy;row.Variant=0;rows.push(row);
        }}
        if(group=="brigands"){add("BanditRaider",8);add("BanditMarksman",2);}
        else if(group=="deserters"){add("BanditRaider",9);add("BanditMarksman",2);add("BanditLeader",1);}
        else if(group=="ancient_dead"){add("SkeletonMedium",8);add("SkeletonHeavy",2);}
        else if(group=="undead"){add("Zombie",8);add("ZombieKnight",2);}
        else if(group=="goblins"){add("GoblinSkirmisher",7);add("GoblinAmbusher",3);}
        else {throw "Unknown artifact native encounter";}
        return rows;
    },
    function combat(event,key){local c=this.capture(),r=this.read(key),site=this.site(key);this.check(c,event);
        if(!this.ready() || this.PendingBattle!=null || r.Status!="site" || site==null || ::NarrativeExpansion.SceneSafety.unwrap(::World.State.getLastLocation())!=site || !("NEALocation" in event.m) || event.m.NEALocation!=site)throw "Artifact battle requires exact visited site";
        local players=this.players();if(players.len()<6)throw "Six deployed brothers are required";local rows=this.rows(players),p=::Const.Tactical.CombatInfo.getClone();
        // Auto deployment and ordinary ambience both require the actual world
        // tile even when a tactical template is supplied explicitly.
        p.CombatID=this.CombatPrefix+key;p.Tile=site.getTile();p.TerrainTemplate="tactical."+this.definition(key).terrain;p.Entities=this.enemyRows(this.definition(key).enemy_group);
        p.IsUsingSetPlayers=true;p.Players=players;p.IsFleeingProhibited=false;p.IsLootingProhibited=false;
        this.check(c,event);if(this.site(key)!=site || this.read(key).Status!="site")throw "Artifact battle binding changed";
        // Native startScriptedCombat saves the world on its later dispatch.
        // Until deployment really starts, that save must retain a retryable site,
        // not a combat receipt whose private callback cannot survive a reload.
        local pending={Context=c,Key=key,Site=site,CombatID=p.CombatID,Properties=p,Players=clone players,Rows=rows,Started=false};this.PendingBattle=pending;
        p.BeforeDeploymentCallback=function(){::NarrativeExpansion.ArtifactStories.deployment(p);};
        try{event.registerToShowAfterCombat("Victory","Defeat");this.check(c,event);
            if(!::World.State.startScriptedCombat(p,false,false,false))throw "Artifact combat start unconfirmed";
        }catch(e){if(this.PendingBattle==pending && this.current(c)){
                this.change(c,key,"blocked");if(this.PendingBattle==pending && this.current(c))this.PendingBattle=null;
            }
            throw e;
        }
        return 0;
    },
    function deployment(properties){local pending=this.PendingBattle;
        try{
            if(pending==null || pending.Properties!=properties || pending.Started)throw "Unmatched artifact deployment callback";
            this.check(pending.Context);local S=::NarrativeExpansion.SceneSafety,state=S.unwrap(::Tactical.State),r=this.read(pending.Key),tile=pending.Site.getTile(),given=properties.Tile;
            // Native world-tile getters return fresh wrappers. Their identity
            // is not tile identity: bind the stable native ID and both saved
            // coordinates while retaining the exact site/properties lineage.
            if(state==null || state.m.StrategicProperties!=properties || properties.CombatID!=pending.CombatID || this.site(pending.Key)!=pending.Site
                || tile==null || given==null || given.ID!=tile.ID || given.SquareCoords.X!=r.X || given.SquareCoords.Y!=r.Y
                || tile.SquareCoords.X!=r.X || tile.SquareCoords.Y!=r.Y || r.Status!="site" || r.Count!=0)throw "Artifact deployment binding changed";
            if(!properties.IsUsingSetPlayers || properties.Players.len()!=pending.Players.len() || pending.Rows.len()!=pending.Players.len())throw "Artifact deployed selection changed";
            foreach(i,bro in pending.Players){
                if(S.unwrap(properties.Players[i])!=bro || !S.active(bro) || bro.isGuest() || bro.getPlaceInFormation()<0 || bro.getPlaceInFormation()>17)throw "Artifact deployed actor changed";
            }
            local rows=this.rows(pending.Players),fields={Count=rows.len()};
            foreach(i,row in rows){if(row.UID!=pending.Rows[i].UID || row.Name!=pending.Rows[i].Name)throw "Artifact deployed identity changed";fields["UID"+i] <- row.UID;fields["Name"+i] <- row.Name;}
            pending.Started=true;this.change(pending.Context,pending.Key,"combat",fields);
        }catch(e){
            if(pending!=null && this.PendingBattle==pending && pending.Properties==properties && this.current(pending.Context))this.change(pending.Context,pending.Key,"blocked");
            throw e;
        }
    },
    function forgetBattle(state){local pending=this.PendingBattle,S=::NarrativeExpansion.SceneSafety;
        // Quitting has no battle outcome. A late callback cannot own a newer token.
        if(pending!=null && pending.Properties==state.m.StrategicProperties && S.unwrap(::Tactical.State)==S.unwrap(state) && this.current(pending.Context))this.PendingBattle=null;
    },
    function nativeBattleEnded(state){if("IsExitingToMenu" in state.m && state.m.IsExitingToMenu){
            this.forgetBattle(state);
            return;
        }
        local props=state.m.StrategicProperties;if(props==null || typeof props.CombatID!="string" || props.CombatID.find(this.CombatPrefix)!=0)return;
        local key=props.CombatID.slice(this.CombatPrefix.len()),pending=this.PendingBattle,r=this.read(key);
        if(["victory","defeat","kept","left"].find(r.Status)!=null)return;
        if(pending==null || !pending.Started || pending.Properties!=props || ::NarrativeExpansion.SceneSafety.unwrap(::Tactical.State)!=::NarrativeExpansion.SceneSafety.unwrap(state) || pending.Key!=key || pending.CombatID!=props.CombatID || !this.current(pending.Context) || this.site(key)!=pending.Site || r.Status!="combat")throw "Unmatched artifact native battle result";
        local result=::Tactical.Entities.getCombatResult(),won=result==::Const.Tactical.CombatResult.EnemyDestroyed || result==::Const.Tactical.CombatResult.EnemyRetreated;
        this.change(pending.Context,key,won ? "victory":"defeat");this.PendingBattle=null;
    },
    function recipient(key){local N=::NarrativeExpansion,r=this.read(key),unknown=false,present=false;
        foreach(raw in ::World.getPlayerRoster().getAll()){
            local bro=N.SceneSafety.unwrap(raw);if(bro==null){unknown=true;continue;}
            if(!bro.isAlive() || bro.isGuest())continue;
            local h=N.Extension.capture(bro);
            if(h==null || N.Extension.resolve(h)!=bro){unknown=true;continue;}
            foreach(saved in r.Participants)if(h.UID==saved.UID && (r.Recipient==0 || r.Recipient==saved.UID)){
                present=true;local row={Status="ready",Actor=bro,Handle=h,Name=saved.Name};
                if(N.Extension.canRecordOutcomes(h,[this.outcome(key,row)]))return row;
            }
        }
        // A provider refusal is not evidence of death or departure. Only a
        // fully identified living roster can establish that no original remains.
        return {Status=present ? "capacity":unknown ? "unavailable":"absent"};
    },
    function outcome(key,row){local N=::NarrativeExpansion,def=this.definition(key),owner=N.ID;
        return {Event=owner+":artifact_"+key,Choice=owner+":keep",Instance=owner+":artifact."+key,Title=def.name,
            Text="Helped recover "+def.name+" after the company defeated the occupiers at "+def.site_name+". The company kept the artifact.",
            Participants=[{UID=row.Handle.UID,Role="recipient",Name=row.Name}],Item="ne_"+key};
    },
    function itemFound(key){local items=clone ::World.Assets.getStash().getItems();items.extend(::World.Assets.getOverflowItems());foreach(b in ::World.getPlayerRoster().getAll())items.extend(b.getItems().getAllItems());
        foreach(item in items)if(item!=null && item!=-1 && item.getFlags().get(this.Prefix+"Item")==key)return item;return null;
    },
    function canClaim(key){local N=::NarrativeExpansion,r=this.read(key);if(!this.ready() || r.Status!="victory" || ::World.getTime().Days<r.Day+1 || !::World.Assets.getStash().hasEmptySlot())return false;
        local row=this.recipient(key);return row.Status=="absent" || row.Status=="ready";
    },
    function transition(key){return {Context=this.capture(),Receipt=this.read(key)};},
    function claim(event,key){local N=::NarrativeExpansion,step=this.transition(key),c=step.Context,r=step.Receipt;this.check(c,event);
        if(r.Status=="kept")return true;if(r.Status!="victory" || !this.canClaim(key))return false;
        if(this.itemFound(key)!=null)throw "Artifact already present without completed grant";
        local selected=this.recipient(key);if(selected.Status!="ready" && selected.Status!="absent")return false;
        local row=selected.Status=="absent" ? null:selected,outcome=row==null ? null:this.outcome(key,row),item=::new(N.Artifacts.Items[key].Script),stash=::World.Assets.getStash();
        this.check(c,event);if(row!=null && (N.Extension.resolve(row.Handle)!=row.Actor || !N.Extension.canRecordOutcomes(row.Handle,[outcome])) || !stash.hasEmptySlot() || this.read(key).Status!="victory")return false;
        item.getFlags().set(this.Prefix+"Item",key);this.change(c,key,"granting",{Recipient=row==null ? 0:row.Handle.UID});
        try{stash.add(item);this.check(c,event);if(::World.Assets.getStash()!=stash || this.itemFound(key)!=item || row!=null && (!N.SceneSafety.active(row.Actor) || N.Extension.resolve(row.Handle)!=row.Actor))throw "Artifact delivery not confirmed";
            // The item receipt is final once delivery is proven. A foreign record
            // callback may fail without reopening this grant or holding the pool.
            this.change(c,key,"kept");
        }catch(e){if(this.current(c))this.change(c,key,"blocked");throw e;}
        this.check(c,event);
        if(row!=null && !N.Extension.recordOutcome(row.Handle,outcome))throw "Artifact personal memory not confirmed";
        this.check(c,event);
        return true;
    },
    function close(event,key,status){local c=this.capture();this.check(c,event);local r=this.read(key);
        if(["rumor","site","victory"].find(r.Status)==null)throw "Artifact choice already closed";
        if(status!="declined" && status!="left")throw "Invalid artifact closure";this.change(c,key,status);
    },
    function alternate(event,key){local c=this.capture(),def=this.definition(key),r=this.read(key);this.check(c,event);
        if(!("alternate" in def) || r.Status!="victory" || c.Day<r.Day+1)throw "Artifact settlement unavailable";
        local before=::World.Assets.getMoney(),amount=def.alternate.crowns;::NarrativeExpansion.SceneSafety.checkMoney({Money=before},amount);
        this.change(c,key,"granting");try{::World.Assets.addMoney(amount);this.check(c,event);
            if(::World.Assets.getMoney()!=before+amount)throw "Artifact crown payment unconfirmed";this.change(c,key,"left");return true;
        }catch(e){if(this.current(c))this.change(c,key,"blocked");throw e;}
    },
    function configure(event,key,stage){local def=this.definition(key);if(["rumor","investigation","reward","followup"].find(stage)==null || stage=="followup" && !("followup" in def))throw "Unknown artifact event stage";
        event.m.NEAKey=key;event.m.NEAStage=stage;event.m.ID="event.ne_artifact_"+key+"_"+stage;event.m.Title=this.definition(key).name;
    },
    function prepare(event,enter=false){event.m.NEActors={};event.m.NEAAllowed={};event.m.NEAGeneration++;event.m.NEAReceipt=null;event.m.NEARecordUnconfirmed <- false;
        event.m.NEALocation=enter ? ::NarrativeExpansion.SceneSafety.unwrap(::World.State.getLastLocation()):null;
        if(enter){local site=event.m.NEALocation;if(site==null || site.getTypeID()!="location.ne_artifact_site")throw "Artifact visit has no owned site";event.m.NEAKey=site.getFlags().get(this.SiteOwner);this.definition(event.m.NEAKey);if(this.site(event.m.NEAKey)!=site)throw "Artifact visit binding changed";}
        ::NarrativeExpansion.SceneSafety.capture(event);
    },
    function starting(event,enter=false){local r=this.read(event.m.NEAKey);
        if(enter){if(r.Status=="site")return this.ready() && this.players().len()>=6 ? "Approach":"Blocked";if(r.Status=="victory")return ::World.getTime().Days>=r.Day+1 ? "Reward":"Pending";return "Closed";}
        return this.reason({artifact=event.m.NEAKey,artifact_stage=event.m.NEAStage})=="eligible" ? (event.m.NEAStage=="rumor" ? "Rumor":event.m.NEAStage=="investigation" ? "Investigation":event.m.NEAStage=="followup" ? "Followup":"Reward"):"Blocked";
    },
    function textFor(key,id){local def=this.definition(key),keys={Rumor="rumor",Investigation="investigation",Approach="approach",Victory="victory",Defeat="defeat",Reward="reward"};
        if(id in keys)return def.text[keys[id]];
        if(id=="Followup" && "followup" in def)return def.followup.text;
        if(id=="Blocked")return "You call the men back. This will have to wait until the company is ready.";
        if(id=="Pending"){
            if(this.read(key).Status=="rumor")return "The company cannot find a way to the place from here. You keep the directions and return to the road.";
            return "There is still business to settle over the recovery. You leave it until the company can attend to it.";
        }
        if(id=="Uncertain")return "You gather the company and take your leave.";
        return "You have no further business here today. The company moves on.";
    },
    function claimWarning(key){
        if(!this.ready())return "Cannot collect yet. Return when the company is ready; nothing issued.";
        if(::World.getTime().Days<this.day(key)+1)return "Return after one day to settle the recovery. Nothing issued yet.";
        if(!::World.Assets.getStash().hasEmptySlot())return "No room in the stash. Free one slot to collect; nothing issued.";
        return "Cannot collect yet. The surviving participants' records are unavailable. Nothing issued.";
    },
    function render(event,screen){local N=::NarrativeExpansion,key=event.m.NEAKey,def=this.definition(key);N.SceneSafety.checkCampaign(event);
        event.m.NEAAllowed={};event.m.NEAGeneration++;screen.List=[];screen.Characters=[];screen.Options=[];
        local state=this.read(key).Status,proseID=screen.ID;
        if(screen.ID=="Victory" && state!="victory" || screen.ID=="Defeat" && state!="defeat")proseID="Uncertain";
        screen.Text="[img]"+def.art+"[/img]"+this.textFor(key,proseID);
        if(screen.ID=="Done" && event.m.NEAReceipt!=null)screen.Text="[img]"+def.art+"[/img]"+event.m.NEAReceipt;
        if(screen.ID=="Reward"){
            local rule=N.Artifacts.Items[key];
            screen.List.push({id=9,icon="ui/icons/special.png",text=rule.Rule});
            foreach(i,stat in rule.Stats)screen.List.push({id=10+i,icon="ui/icons/"+stat[0]+".png",text=stat[1]});
        }
        local warning=proseID=="Blocked" ? "Not ready. Bring six deployed brothers; finish contracts and escorts, and dismiss guests. Nothing awarded."
            : proseID=="Pending" ? (state=="rumor" ? "No reachable site. Investigate later; nothing spent or recovered.":this.claimWarning(key))
            : proseID=="Uncertain" ? "Recovery unconfirmed. Keep anything received; further claims are suspended."
            : screen.ID=="Done" && event.m.NEARecordUnconfirmed ? "The brother's Chronicle entry could not be confirmed.":null;
        if(warning!=null)screen.List.push({id=90,icon="ui/icons/warning.png",text=warning});
        function option(event,screen,id,label){event.m.NEAAllowed[id] <- true;screen.Options.push({ID=id,Text=label,Generation=event.m.NEAGeneration,function getResult(e){return ::NarrativeExpansion.ArtifactStories.choose(e,this.ID,this.Generation);}});}
        if(screen.ID=="Rumor"){option(event,screen,"AcceptRumor",def.choices.rumor_accept);option(event,screen,"DeclineRumor",def.choices.rumor_decline);}
        else if(screen.ID=="Investigation"){option(event,screen,"Place",def.choices.investigation_accept);option(event,screen,"DeclineInvestigation",def.choices.investigation_decline);}
        else if(screen.ID=="Approach"){option(event,screen,"Fight",def.choices.fight);option(event,screen,"Withdraw",def.choices.withdraw);}
        else if(screen.ID=="Followup" && "followup" in def)option(event,screen,"Remember",def.followup.label);
        else if(screen.ID=="Reward"){
            if(this.canClaim(key))option(event,screen,"Keep",def.choices.keep);
            else screen.List.push({id=90,icon="ui/icons/warning.png",text=this.claimWarning(key)});
            if("alternate" in def)option(event,screen,"Alternate",def.alternate.label);
            option(event,screen,"Leave",def.choices.leave);option(event,screen,"Close","Decide later.");
        }else option(event,screen,"Close","Back to the road.");
    },
    function choose(event,id,generation){local N=::NarrativeExpansion;N.SceneSafety.checkCampaign(event);
        if(generation!=event.m.NEAGeneration || !(id in event.m.NEAAllowed))throw "Stale artifact choice";event.m.NEAAllowed={};
        if(id=="Close"){if(event.m.NEALocation!=null)event.m.NEALocation.setVisited(false);return 0;}
        local key=event.m.NEAKey,def=this.definition(key),step=this.transition(key),c=step.Context,r=step.Receipt,text=null;
        try{
            if(id=="AcceptRumor" || id=="DeclineRumor"){
                if(this.reason({artifact=key,artifact_stage="rumor"})!="eligible")throw "Artifact rumor changed";
                this.put(c,this.Prefix+"LastStarted",c.Day);this.change(c,key,id=="AcceptRumor" ? "rumor":"declined");text=def.text[id=="AcceptRumor" ? "rumor_accept":"rumor_decline"];
            }else if(id=="Place"){if(!this.place(event,key))return "Pending";text=def.text.investigation_accept+"\n\nYou mark "+def.site_name+" on the company map.";}
            else if(id=="DeclineInvestigation"){if(r.Status!="rumor")throw "Artifact investigation closed";this.close(event,key,"declined");text=def.text.investigation_decline;}
            else if(id=="Fight")return this.combat(event,key);
            else if(id=="Withdraw"){if(r.Status!="site" || this.site(key)!=event.m.NEALocation)throw "Artifact site changed";this.close(event,key,"declined");text="The company leaves "+def.site_name+" without entering the occupied ground.";}
            else if(id=="Keep"){if(!this.claim(event,key))return "Pending";text=def.text.keep;}
            else if(id=="Alternate"){this.alternate(event,key);text=def.alternate.text;}
            else if(id=="Remember"){
                if(event.m.NEAStage!="followup" || this.reason({artifact=key,artifact_stage="followup"})!="eligible")throw "Artifact recollection changed";
                this.put(c,this.prefix(key)+"Followup",c.Day);text=def.followup.receipt;
            }
            else if(id=="Leave"){if(r.Status!="victory" || c.Day<r.Day+1)throw "Artifact recovery not ready";this.close(event,key,"left");text=def.text.leave;}
            else {throw "Unknown artifact choice";}
            this.check(c,event);event.m.NEAReceipt=text;return "Done";
        }catch(e){
            if(!this.current(c))throw e;
            N.BB.log("ARTIFACT_CHOICE_ABORTED key="+key+" error="+e);
            if(id=="Keep" && this.read(key).Status=="kept"){
                this.check(c,event);
                event.m.NEAReceipt=def.text.keep;
                event.m.NEARecordUnconfirmed=true;
                return "Done";
            }
            return "Uncertain";
        }
    },
    function reset(){this.PendingBattle=null;},
    function reconcile(){if(!this.ready())return;foreach(def in ::NarrativeExpansion.ArtifactStoryContent.Rows){local r=this.read(def.key);
            if(["placing","granting"].find(r.Status)!=null || r.Status=="combat" && this.PendingBattle==null){local c=this.capture();this.change(c,def.key,"blocked");}}
    }
};
// Only an actual native battle-result boundary may establish victory.
N.MH.hook("scripts/states/tactical_state",function(q){
q.onQuitToMainMenu=@(__original) function(){
    local A=::NarrativeExpansion.ArtifactStories,pending=A.PendingBattle,result=__original();
    if(A.PendingBattle==pending && this.m.IsExitingToMenu)A.forgetBattle(this);
    return result;
};
q.onBattleEnded=@(__original) function(){
    local A=::NarrativeExpansion.ArtifactStories,pending=A.PendingBattle,S=::NarrativeExpansion.SceneSafety;
    local owned=pending!=null && pending.Properties==this.m.StrategicProperties && S.unwrap(::Tactical.State)==S.unwrap(this);
    try{A.nativeBattleEnded(this);}catch(e){
        if(owned && A.PendingBattle==pending && A.current(pending.Context))try{A.change(pending.Context,pending.Key,"blocked");if(A.PendingBattle==pending)A.PendingBattle=null;}catch(ignored){}
        ::NarrativeExpansion.BB.log("ARTIFACT_NATIVE_RESULT_ABORTED "+e);
    }
    return __original();
};});
N.MH.hook("scripts/events/event_manager",function(q){q.create=@(__original) function(){__original();this.m.Events.push(::new("scripts/events/ne_artifact_site_enter_event"));};});
N.MH.hook("scripts/states/world_state",function(q){
    q.onInit=@(__original) function(){::NarrativeExpansion.ArtifactStories.reset();return __original();};
    q.onDeserialize=@(__original) function(input){::NarrativeExpansion.ArtifactStories.reset();return __original(input);};
});
