local N=::NarrativeExpansion;
N.SwordBalance <- {
    Defaults={Activations=1,ActivationFatigue=15,OwnerDamageMin=25,OwnerDamageMax=30,OwnerPenetration=16,OwnerResolve=5,EchoDamage=100,EchoAccuracy=100,VisualIntensity=70,
        Enabled=true,StunImmunity=true,SuppressZoneOfControl=true,StayOnHex=true,KeepSword=true,RecordingTurns=1},
    snapshot=function(){local row={};foreach(key,value in this.Defaults)row[key] <- value;
        row.Enabled=::NarrativeExpansion.Packs.enabled("Stories");
        foreach(key,value in row)if(typeof this.Defaults[key]=="integer" && typeof value=="float" && value==::Math.floor(value))row[key]=value.tointeger();
        foreach(key,value in row)if(typeof value!=typeof this.Defaults[key])throw "Invalid sword balance type";
        foreach(key in ["Activations","ActivationFatigue","OwnerDamageMin","OwnerDamageMax","OwnerPenetration","OwnerResolve","EchoDamage","EchoAccuracy","VisualIntensity"])
            if(row[key]<0 || row[key]>200)throw "Invalid sword balance range";
        if(row.Activations<1 || row.Activations>3 || row.OwnerPenetration>100 || row.RecordingTurns!=1 || !row.StayOnHex || !row.KeepSword)throw "Unsupported stance rules";
        return row;}
};
N.Echoes <- {
    Skills=["actives.overhead_strike","actives.split","actives.swing","actives.split_shield"],
    effect=function(actor){return actor==null ? null : actor.getSkills().getSkillByID("effects.ne_echo");},
    sword=function(actor){return actor.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);},
    restoreMaster=function(actor){local N=::NarrativeExpansion,flags=actor.getFlags();if(flags.get("NE070.Bladebound")!=true)return;
        local handle=N.Extension.capture(actor);if(handle==null || flags.get("NE070.BladeboundUID")!=handle.UID || N.Extension.resolve(handle)!=actor
            || flags.get("NE070.BladeboundInstance")!=N.ID+":ashen_oath")throw "Invalid Bladebound entitlement";
        if(!actor.getSkills().hasSkill("effects.ne_echo"))actor.getSkills().add(::new("scripts/skills/effects/ne_echo_effect"));return true;},
    entitled=function(actor,sword) {
        if(actor==null || sword==null || sword.getID()!="weapon.ne_ashen_oath" || !actor.isAlive())return false;
        local flags=actor.getFlags(),uid=flags.get("NE070.BladeboundUID");
        return typeof uid=="integer" && uid>0 && flags.get("NE070.Bladebound")==true && sword.getFlags().get("NE070.MasterUID")==uid
            && flags.get("NE070.BladeboundInstance")==::NarrativeExpansion.ID+":ashen_oath"
            && sword.getFlags().get("NE070.StoryInstance")==flags.get("NE070.BladeboundInstance");
    },
    legalTile=function(origin,tile) {
        return tile!=null && ::Math.abs(tile.Level-origin.Level)<=1 && tile.Type!=::Const.Tactical.TerrainType.Impassable
            && (tile.IsEmpty || tile.IsOccupiedByActor);
    },
    footprint=function(actor,target,id) {
        local coords=[],origin=actor.getTile(),dir=origin.getDirectionTo(target),tiles=[target];
        if(id=="actives.split" && target.hasNextTile(dir))tiles.push(target.getNextTile(dir));
        if(id=="actives.swing")for(local i=1;i<=2;i++) {local side=(dir-i+6)%6;if(origin.hasNextTile(side)) {local tile=origin.getNextTile(side);
            tiles.push(tile);}}
        foreach(tile in tiles)if(this.legalTile(origin,tile))coords.push({X=tile.SquareCoords.X,Y=tile.SquareCoords.Y});
        return coords;
    },
    committed=function(skill,item) {
        local actor=skill.getContainer().getActor(),effect=this.effect(actor);
        if(effect==null || this.Skills.find(skill.getID())==null || !skill.m.NEDirectUse || effect.m.State.Replaying || !this.entitled(actor,item))return;
        if(skill.m.NETargetCoords==null)return;
        local coords=skill.m.NETargetCoords;::NarrativeExpansion.EchoLedger.record(effect.m.State,skill.getID(),coords);
        if(effect.m.State.Active && effect.m.State.Recording)::NarrativeExpansion.EchoMarkers.remember(actor);
    },
    valid=function(actor,effect){if(!actor.isAlive() || !actor.isPlacedOnMap() || !this.entitled(actor,this.sword(actor)))return false;
        local tile=actor.getTile();return tile.SquareCoords.X==effect.m.State.X && tile.SquareCoords.Y==effect.m.State.Y;},
    breakStance=function(actor){local effect=this.effect(actor);if(effect==null)return;
        ::NarrativeExpansion.EchoMarkers.forget(actor);
        local active=effect.m.State.Active;::NarrativeExpansion.EchoLedger.breakStance(effect.m.State);
        if(active && actor.isAlive()){actor.getSkills().update();if(actor.isPlacedOnMap())actor.setZoneOfControl(actor.getTile(),true);actor.setDirty(true);}},
    tick=function(actor) {
        local effect=this.effect(actor);if(effect==null)return;local state=effect.m.State;
        if(state.Active && (!this.valid(actor,effect) || actor.getMoraleState()==::Const.MoraleState.Fleeing)){this.breakStance(actor);return;}
        local skills=actor.getSkills(),busy=skills.isBusy();
        local nativeBusy="NENativeBusy" in skills.m ? skills.m.NENativeBusy : busy;
        if(nativeBusy || ::Tactical.getNavigator().isTravelling(actor) || ::Time.getRealTimeF()<effect.m.NextAt)return;
        if(!state.Pending)return;
        if(!this.valid(actor,effect) || actor.getCurrentProperties().IsStunned || actor.getMoraleState()==::Const.MoraleState.Fleeing){this.breakStance(actor);return;}
        if(state.Record>=state.Records.len()){this.breakStance(actor);return;}
        local row=state.Records[state.Record],coord=row.Coords[state.Strike];
        state.Strike++;if(state.Strike>=row.Coords.len()){state.Record++;state.Strike=0;}
        local size=::Tactical.getMapSize();if(coord.X<0 || coord.Y<0 || coord.X>=size.X || coord.Y>=size.Y)return;
        local tile=::Tactical.getTileSquare(coord.X,coord.Y);if(!this.legalTile(actor.getTile(),tile))return;
        local target=tile.IsOccupiedByActor ? tile.getEntity() : null;
        local hit=target!=null && target.isAlive() && target.isAttackable() && !actor.isAlliedWith(target);
        local skill=actor.getSkills().getSkillByID(row.Skill);if(skill==null){this.breakStance(actor);return;}
        local visualSettings=::Const.Tactical.Settings;
        // Native FX configuration is milliseconds; the real-time clock is seconds.
        local duration=(visualSettings.AttackEffectFadeInDuration+visualSettings.AttackEffectStayDuration+visualSettings.AttackEffectFadeOutDuration)/1000.0;
        state.Replaying=true;effect.m.NextAt=::Time.getRealTimeF()+::Math.max(0.5,duration);
        if(!skill.isUsable()){state.Replaying=false;this.breakStance(actor);return;}
        try {
            if(row.Skill=="actives.split_shield") {
                if(hit && skill.onVerifyTarget(actor.getTile(),tile))skill.onUse(actor,tile);
                else skill.spawnAttackEffect(tile,::Const.Tactical.AttackEffectSplitShield);
            }
            else {
                // Match the ordinary greatsword visual without replaying an AoE
                // around every saved coordinate a second time.
                local visual=row.Skill=="actives.overhead_strike" ? ::Const.Tactical.AttackEffectBash
                    : row.Skill=="actives.split" ? ::Const.Tactical.AttackEffectSplit : ::Const.Tactical.AttackEffectSwing;
                skill.spawnAttackEffect(tile,visual);
                if(hit)skill.attackEntity(actor,target);
            }
        }catch(e){state.Replaying=false;this.breakStance(actor);throw e;}
        state.Replaying=false;
    },
    refund=function(actor,amount,before){local effect=this.effect(actor);
        // Native perks cap their refunds, although native AP itself can exceed
        // the maximum. Echo kills award their points immediately; later perk
        // callbacks must not erase points already earned above that maximum.
        if(effect!=null && effect.m.InBattle && (effect.m.State.Replaying || before>actor.getActionPointsMax())) {
            actor.setActionPoints(before+amount);actor.setDirty(true);
        }
    }
};
N.MH.hook("scripts/skills/skill",function(q) {
    q.m.NEDirectUse <- false;q.m.NETargetCoords <- null;
    q.use = @(__original) function(tile,forFree=false) {
        local N=::NarrativeExpansion,actor=this.getContainer().getActor(),effect=N.Echoes.effect(actor),active=::Tactical.TurnSequenceBar.getActiveEntity();
        if(effect!=null && effect.m.State.Pending && !effect.m.State.Replaying && !forFree)return false;
        local prior=this.m.NEDirectUse,coords=this.m.NETargetCoords;
        this.m.NEDirectUse <- !forFree && active!=null && active.getID()==actor.getID() && (effect==null || !effect.m.State.Replaying);
        this.m.NETargetCoords <- tile!=null && this.m.NEDirectUse && N.Echoes.Skills.find(this.getID())!=null ? N.Echoes.footprint(actor,tile,this.getID()) : null;
        try{local result=__original(tile,forFree);this.m.NEDirectUse <- prior;this.m.NETargetCoords <- coords;return result;
        }catch(e){this.m.NEDirectUse <- prior;this.m.NETargetCoords <- coords;throw e;}
    };
});
N.MH.hook("scripts/skills/skill_container",function(q) {
    q.m.NENativeBusy <- false;
    q.update = @(__original) function(){local actor=this.getActor(),effect=::NarrativeExpansion.Echoes.effect(actor);
        local before=actor!=null ? actor.getActionPoints() : 0,maximum=actor!=null ? actor.getActionPointsMax() : 0;
        local overflow=effect!=null && effect.m.InBattle && actor.isAlive() && maximum>0 && before>maximum;
        local result=__original();
        // Native property refreshes cap AP after kills, inventory actions and
        // Wait. Keep earned overflow, while still applying changed AP limits.
        if(overflow && actor.isAlive() && actor.getActionPointsMax()==maximum && actor.getActionPoints()==maximum)actor.setActionPoints(before);
        return result;};
    q.isBusy = @(__original) function(){local busy=__original();this.m.NENativeBusy <- busy;
        local effect=::NarrativeExpansion.Echoes.effect(this.getActor());return busy || (effect!=null && effect.m.State.Pending && !effect.m.State.Replaying);};
    q.buildPropertiesForUse = @(__original) function(skill,target){local p=__original(skill,target),effect=::NarrativeExpansion.Echoes.effect(this.getActor());
        if(effect!=null && effect.m.State.Replaying){p.DamageTotalMult*=effect.m.Config.EchoDamage/100.0;p.MeleeSkillMult*=effect.m.Config.EchoAccuracy/100.0;}
        return p;};
});
N.MH.hook("scripts/entity/tactical/actor",function(q) {
    q.hasZoneOfControl = @(__original) function(){local effect=::NarrativeExpansion.Echoes.effect(this);
        return effect!=null && effect.m.State.Active && effect.m.Config.SuppressZoneOfControl ? false : __original();};
    q.onTurnStart = @(__original) function(){
        if(this.getMoraleState()==::Const.MoraleState.Fleeing)::NarrativeExpansion.Echoes.breakStance(this);
        local result=__original(),effect=::NarrativeExpansion.Echoes.effect(this);
        if(effect!=null && effect.m.State.Active && !effect.m.State.Recording)effect.m.State.Pending=true;return result;};
    q.onMovementStep = @(__original) function(tile,levelDifference){
        if(this.getMoraleState()==::Const.MoraleState.Fleeing)::NarrativeExpansion.Echoes.breakStance(this);
        return __original(tile,levelDifference);
    };
});
N.MH.hook("scripts/states/tactical_state",function(q) {
    q.onUpdate = @(__original) function(){local result=__original(),actor=::Tactical.TurnSequenceBar.getActiveEntity();
        if(actor!=null)::NarrativeExpansion.Echoes.tick(actor);return result;};
});
N.MH.hook("scripts/skills/perks/perk_berserk",function(q) {
    q.onTargetKilled = @(__original) function(target,skill){local actor=this.getContainer().getActor(),active=::Tactical.TurnSequenceBar.getActiveEntity();
        local eligible=!this.m.IsSpent && !actor.isAlliedWith(target) && active!=null && active.getID()==actor.getID(),before=actor.getActionPoints();
        local result=__original(target,skill);if(eligible && this.m.IsSpent)::NarrativeExpansion.Echoes.refund(actor,4,before);return result;};
});
N.MH.hook("scripts/skills/traits/glorious_quickness_trait",function(q) {
    q.onTargetKilled = @(__original) function(target,skill){local actor=this.getContainer().getActor(),active=::Tactical.TurnSequenceBar.getActiveEntity();
        local eligible=!actor.isAlliedWith(target) && active!=null && active.getID()==actor.getID(),before=actor.getActionPoints();
        local result=__original(target,skill);if(eligible)::NarrativeExpansion.Echoes.refund(actor,1,before);return result;};
});

// Vanilla Disarmed keeps the weapon equipped. Only an accepted native effect
// ends the stance; resisted/immune/garbage additions leave it untouched.
N.MH.hook("scripts/skills/effects/disarmed_effect",function(q) {
    q.onAdded = @(__original) function() {
        local actor=this.getContainer().getActor(),result=__original();
        if(!this.m.IsGarbage && this.m.WeaponID!="")::NarrativeExpansion.Echoes.breakStance(actor);
        return result;
    };
});
