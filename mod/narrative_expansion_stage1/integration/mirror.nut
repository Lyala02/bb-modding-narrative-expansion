// The single mirror location's native lifecycle. No general encounter broker.
::NarrativeExpansion.Mirror <- {
    ID="NEThirdWitness",Pending=null,
    function ledger(){return ::NarrativeExpansion.MirrorLedger;},
    function prefix(){return this.ledger().Prefix;},
    function players(){
        ::World.Assets.updateFormation();local out=[];
        foreach(bro in ::World.getPlayerRoster().getAll()){
            if(bro.getPlaceInFormation()>17)continue;
            if(!bro.isAlive() || bro.isGuest())throw "The deployed company is not ready";
            out.push(bro);if(out.len()>=::World.Assets.getBrothersMaxInCombat())break;
        }
        return out;
    },
    function available(){local N=::NarrativeExpansion;
        if(!N.Packs.enabled("Stories") || !N.Extension.isReady() || !N.Reactions.settled() || ::World.getTime().Days<100)return false;
        if(::World.Contracts.getActiveContract()!=null || ::World.getGuestRoster().getSize()!=0 || ::World.State.getEscortedEntity()!=null)return false;
        if(::World.getTemporaryRoster().getAll().len()!=0)return false;
        local n=this.players().len();return n>=8 && n<=16;
    },
    function outcome(won,casualties,peers=[]){local id=::NarrativeExpansion.ID;
        return {Event=id+":third_witness",Choice=id+(won ? ":mirror_victory":":mirror_withdrawal"),Instance=id+":third_witness",Title="House of the Third Witness",
            Text=won ? "Helped defeat two likenesses of the deployed company at the House of the Third Witness. "+(casualties ? "The men lost there did not return.":"The walls yielded no equipment.")
                :"Escaped the House of the Third Witness after fighting two likenesses of the company."+(casualties ? " Its walls offered no return for the men left behind.":""),Participants=peers,Item=""};
    },
    function rows(players){local out=[],N=::NarrativeExpansion;
        foreach(bro in players){local handle=N.Extension.capture(bro);if(handle==null || N.Extension.resolve(handle)!=bro)throw "Mirror source identity changed";out.push({UID=handle.UID,Name=bro.getNameOnly()});}
        return out;
    },
    function preflight(event,players,rows){local N=::NarrativeExpansion;
        N.SceneSafety.checkCampaign(event);if(!this.available() || this.ledger().status(::World.Flags)!="unspent")throw "The mirror challenge is unavailable";
        foreach(i,bro in players){local handle=N.Extension.capture(bro),peers=this.ledger().peers(rows,rows[i].UID);
            // Victory and withdrawal are alternatives, not two cumulative slots.
            foreach(won in [true,false])if(!N.Extension.canRecordOutcomes(handle,[this.outcome(won,true,peers)]))throw "A participant's Chronicle is full";
            N.SceneSafety.checkCampaign(event);
        }
    },
    function begin(event){local N=::NarrativeExpansion,players=this.players(),rows=this.rows(players);
        this.preflight(event,players,rows);local copies=[];
        foreach(front in [0,1])foreach(bro in players){copies.push(N.Reflections.snapshot(bro));N.SceneSafety.checkCampaign(event);}
        this.preflight(event,players,rows);this.Pending={Players=players,Copies=copies,Rows=rows};
        local p=::Const.Tactical.CombatInfo.getClone();p.CombatID=this.ID;p.TerrainTemplate="tactical.ne_mirror_court";
        p.PlayerDeploymentType=::Const.Tactical.DeploymentType.Custom;p.EnemyDeploymentType=::Const.Tactical.DeploymentType.Custom;
        p.IsUsingSetPlayers=true;p.Players=players;p.IsLootingProhibited=false;p.IsFleeingProhibited=false;p.IsWithoutAmbience=true;
        p.Entities=[];foreach(row in copies)p.Entities.push({Script="scripts/entity/tactical/ne_reflection",Faction=::Const.Faction.Enemy,Variant=0,Name=row.Name});
        p.PlayerDeploymentCallback=function(){::NarrativeExpansion.Mirror.deployPlayers();};
        p.EnemyDeploymentCallback=function(){::NarrativeExpansion.Mirror.deployReflections();};
        p.AfterDeploymentCallback=function(){::NarrativeExpansion.Mirror.Pending=null;};
        this.ledger().freeze(::World.Flags,rows,::World.getTime().Days);
        event.registerToShowAfterCombat("Victory","Defeat");::World.State.startScriptedCombat(p,false,false,false);
        return 0;
    },
    function tile(x,y){local tile=::Tactical.getTileSquare(x,y);
        if(!tile.IsEmpty || tile.Level!=0)throw "The mirror court deployment is obstructed";
        return tile;
    },
    function positions(players,front){local out=[];
        foreach(bro in players){local p=bro.getPlaceInFormation(),rank=p/9,file=p%9;
            // Front row faces north/east; retain each brother's native row/file.
            local x=front==2 ? 23+rank:front==1 ? 8+file:8+file;
            local y=front==2 ? 16+file:front==1 ? 10-rank:21+rank;
            out.push({X=x,Y=y});
        }
        return out;
    },
    function deployPlayers(){if(this.Pending==null)throw "Missing mirror deployment";
        local positions=this.positions(this.Pending.Players,0);
        foreach(i,bro in this.Pending.Players){local tile=this.tile(positions[i].X,positions[i].Y);::Tactical.addEntityToMap(bro,tile.Coords.X,tile.Coords.Y);
            if(!::World.getTime().IsDaytime && bro.getBaseProperties().IsAffectedByNight && !bro.getSkills().hasSkill("special.night"))bro.getSkills().add(::new("scripts/skills/special/night_effect"));}
    },
    function deployReflections(){local N=::NarrativeExpansion;if(this.Pending==null)throw "Missing reflected force";
        local n=this.Pending.Players.len();foreach(front in [1,2]){
            local positions=this.positions(this.Pending.Players,front);
            foreach(i,position in positions){local tile=this.tile(position.X,position.Y),actor=::Tactical.spawnEntity("scripts/entity/tactical/ne_reflection",tile.Coords.X,tile.Coords.Y);
                actor.setFaction(::Const.Faction.Enemy);N.Reflections.apply(actor,this.Pending.Copies[(front-1)*n+i]);
                if(!::World.getTime().IsDaytime && actor.getBaseProperties().IsAffectedByNight && !actor.getSkills().hasSkill("special.night"))actor.getSkills().add(::new("scripts/skills/special/night_effect"));
            }
        }
    },
    function aftermath(event,screen,won){local N=::NarrativeExpansion,L=this.ledger(),flags=::World.Flags,p=this.prefix();L.finish(flags,won);
        local rows=L.participants(flags),living={},lost=[];
        foreach(bro in ::World.getPlayerRoster().getAll())if(bro.isAlive()){local handle=N.Extension.capture(bro);if(handle!=null)living[handle.UID] <- bro;}
        foreach(row in rows)if(!(row.UID in living))lost.push(row.Name);
        event.m.NELiteralNames <- {mirror_lost_names=this.names(lost)};
        screen.Text+="\n\n"+(lost.len()==0 ? "Every name is answered. You let them answer twice.":"The missing names do not answer: %mirror_lost_names%.");
        foreach(row in rows)if(row.UID in living){local bro=living[row.UID],handle=N.Extension.capture(bro),outcome=this.outcome(won,lost.len()!=0,L.peers(rows,row.UID,living));
            local accepted=N.Extension.recordOutcome(handle,outcome),proof=outcome.Instance+"|"+outcome.Event+"|"+outcome.Choice;
            if(!accepted){local found=false;foreach(record in N.Extension.getOutcomes(handle))if(record.Outcome.Event==outcome.Event && record.Outcome.Choice==outcome.Choice && record.Outcome.Instance==outcome.Instance)found=true;
                if(!found)throw "Mirror Chronicle admission interrupted";
            }
            N.SceneSafety.checkCampaign(event);
            if(won && !N.Extension.awardStoryDistinction(handle,N.ID+":twice_tested",proof)){
                local found=false;foreach(award in ::Dossier.getMilestones(bro))if(award.ID==N.ID+":twice_tested")found=true;
                if(!found)throw "Mirror survivor distinction interrupted";
            }
            N.SceneSafety.checkCampaign(event);
        }
    },
    function names(values){local out="";foreach(i,v in values)out+=(i==0 ? "":", ")+v;return out;},
    function reset(){this.Pending=null;}
};
