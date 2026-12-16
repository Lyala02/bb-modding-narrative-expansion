// Eleven authored exceptions. Items own battle state; no campaign registry or actor
// references are serialized. Native equipment serialization remains authoritative.
local N=::NarrativeExpansion;
N.Artifacts <- {
    Items = {
        mournmail={Script="scripts/items/armor/ne_mournmail",Name="Mournmail",Icon="armor/ne_mournmail",Rule="Fight better as this armour takes damage: one step per 20% armour lost this battle, up to 4. Changing wearers ends the effect.",Stats=[["melee_skill","+3 Melee Skill / step"],["bravery","+3 Resolve / step"]]},
        nine_notches={Script="scripts/items/weapons/ne_nine_notches",Name="Nine Notches",Icon="weapons/melee/ne_nine_notches",Rule="Deal more damage while fatigued, including this attack's cost. Enemy kills restore Fatigue once per attack; free reactions do not.",Stats=[["damage_dealt","+2% Damage / 10 Fatigue; max +20%"],["fatigue","-3 Fatigue / kill"]]},
        last_man_falchion={Script="scripts/items/weapons/ne_last_man_falchion",Name="Last Man's Falchion",Icon="weapons/melee/ne_last_man_falchion",Rule="Fight better while no living ally is adjacent, including guests and animals.",Stats=[["melee_skill","+8 Melee Skill with this sword"],["melee_defense","+8 Melee Defence"]]},
        pilgrims_coat={Script="scripts/items/armor/ne_pilgrims_coat",Name="Pilgrim's Coat",Icon="armor/ne_pilgrims_coat",Rule="Gain Resolve and Melee Defence per current permanent injury, up to 3. Injury penalties remain.",Stats=[["bravery","+5 Resolve / injury"],["melee_defense","+3 Melee Defence / injury"]]},
        bridgekeeper_spear={Script="scripts/items/weapons/ne_bridgekeeper_spear",Name="Bridgekeeper's Spear",Icon="weapons/melee/ne_bridgekeeper_spear",Rule="Gain combat bonuses per adjacent living enemy at turn start, up to 3. Lasts until next turn; waiting adds nothing. Unequipping clears it.",Stats=[["melee_skill","+5 Melee Skill / enemy with this spear"],["melee_defense","+3 Melee Defence / enemy"],["fatigue","At 3 enemies: -1 Fatigue for Thrust / Spearwall"]]},
        ashglass_crossbow={Script="scripts/items/weapons/ne_ashglass_crossbow",Name="Ashglass Crossbow",Icon="weapons/ranged/ne_ashglass_crossbow",Rule="Misses improve accuracy and armour penetration. A normal shot must miss its intended enemy, up to 3 misses. Any hit or weapon swap clears the bonus. Normal hit limits apply.",Stats=[["ranged_skill","+8 Ranged Skill / miss"],["direct_damage","+5 percentage points Armour Penetration / miss"]]},
        hollow_kings_buckler={Script="scripts/items/shields/ne_hollow_kings_buckler",Name="The Hollow King's Buckler",Icon="shields/ne_hollow_kings_buckler",Rule="Gain combat bonuses until battle ends when enemy damage breaks this equipped shield. Dropping it grants nothing.",Stats=[["melee_skill","+15 Melee Skill"],["bravery","+15 Resolve"],["damage_dealt","+10% Damage"]]},
        late_bell={Script="scripts/items/weapons/ne_late_bell",Name="The Late Bell",Icon="weapons/melee/ne_late_bell",Rule="Strike harder and more accurately at enemies who ended their turn this round without being stunned or fleeing. Waiting does not count; the bonus ends when they act again.",Stats=[["melee_skill","+10 Melee Skill with this mace"],["damage_dealt","+15% Damage with this mace"],["initiative","-8 Initiative"]]},
        watchmans_token={Script="scripts/items/accessory/ne_watchmans_token",Name="Watchman's Token",Icon="accessory/ne_watchmans_token",Rule="Gain defence by ending an unstunned, non-fleeing turn with 4+ AP. Lasts until next turn; waiting grants nothing. Unequipping clears it.",Stats=[["melee_defense","+10 Melee Defence"],["ranged_defense","+10 Ranged Defence"]]},
        saints_rib={Script="scripts/items/accessory/ne_saints_rib",Name="Saint's Rib",Icon="accessory/ne_saints_rib",Rule="Survive one lethal enemy attack at 1 HP, once per battle after other rescues. Gain bonuses next turn, then 30 Fatigue. No ongoing-damage protection; unequipping cannot reset or avoid the cost.",Stats=[["action_points","+4 Action Points next turn"],["bravery","+20 Resolve next turn"],["damage_dealt","+15% Damage next turn"]]},
        last_yew={Script="scripts/items/weapons/ne_last_yew",Name="The Last Yew",Icon="weapons/ranged/ne_last_yew",Rule="Shoot farther with this bow. Both shots gain one tile of range; Aimed Shot gains one more. Bow Mastery and downhill range work normally. Visibility, cover and ordinary hit penalties still apply.",Stats=[["vision","Quick Shot: 7 tiles; 8 with Bow Mastery"],["vision","Aimed Shot: 9 tiles; 10 with Bow Mastery"]]}
    },
    function owner(item) {
        local S=::NarrativeExpansion.SceneSafety;item=S.unwrap(item);
        return item==null || item.getContainer()==null ? null : S.unwrap(item.getContainer().getActor());
    },
    function key(item) {
        // Native skill items are WeakTableRef proxies. Read only their member
        // table for admission: unwrapping an ordinary consumable here can keep
        // its owner alive in VM temporary slots during delegated native use.
        if(typeof item=="instance" && "WeakTableRef" in ::getroottable() && item instanceof ::WeakTableRef && item.isNull())return null;
        return item!=null && ("NEArtifactKey" in item.m) && (item.m.NEArtifactKey in this.Items) ? item.m.NEArtifactKey : null;
    },
    function equipped(item) {
        item=::NarrativeExpansion.SceneSafety.unwrap(item);
        local actor=this.owner(item);
        return actor!=null && ::NarrativeExpansion.SceneSafety.unwrap(actor.getItems().getItemAtSlot(item.m.SlotType))==item;
    },
    function configure(item,key) {
        item.m.NEArtifactKey <- key;
        item.m.NEArtifactBattle <- false;
        item.m.NEArtifactStartOwner <- -1;
        item.m.NEArtifactStartCondition <- 0.0;
        item.m.NEArtifactLowCondition <- 0.0;
        item.m.NEArtifactChangedOwner <- false;
        item.m.NEArtifactBridge <- 0;
        item.m.NEArtifactCorrection <- 0;
        item.m.NEArtifactShot <- null;
        item.m.NEArtifactRefundReady <- false;
        item.m.NEArtifactRefundToken <- null;
        item.m.NEArtifactSaintUsed <- false;
        item.m.NEArtifactBreakUsed <- false;
        local row=this.Items[key];
        item.m.Name=row.Name;
        item.m.IconLarge=row.Icon+".png";
        item.m.Icon=row.Icon+"_70x70.png";
    },
    function begin(item) {
        local actor=this.owner(item);
        item.m.NEArtifactBattle=true;
        item.m.NEArtifactStartOwner=actor==null ? -1 : actor.getID();
        item.m.NEArtifactStartCondition=item.getCondition();
        item.m.NEArtifactLowCondition=item.getCondition();
        item.m.NEArtifactChangedOwner=false;
        item.m.NEArtifactBridge=0;
        item.m.NEArtifactCorrection=0;
        item.m.NEArtifactShot=null;
        item.m.NEArtifactRefundReady=false;
        item.m.NEArtifactRefundToken=null;
        item.m.NEArtifactSaintUsed=false;
        item.m.NEArtifactBreakUsed=false;
    },
    function finish(item) {
        item.m.NEArtifactBattle=false;
        item.m.NEArtifactBridge=0;
        item.m.NEArtifactCorrection=0;
        item.m.NEArtifactShot=null;
        item.m.NEArtifactRefundReady=false;
        item.m.NEArtifactRefundToken=null;
    },
    function equip(item) {
        local actor=this.owner(item);
        if(item.m.NEArtifactBattle && actor!=null && actor.getID()!=item.m.NEArtifactStartOwner)
            item.m.NEArtifactChangedOwner=true;
        local effect=::new("scripts/skills/effects/ne_artifact_effect");
        effect.configure(item.m.NEArtifactKey);
        item.addSkill(effect);
    },
    function unequip(item) {
        item.m.NEArtifactBridge=0;
        item.m.NEArtifactCorrection=0;
        item.m.NEArtifactShot=null;
        item.m.NEArtifactRefundReady=false;
        item.m.NEArtifactRefundToken=null;
        if(item.m.NEArtifactBattle && item.m.NEArtifactKey=="mournmail")item.m.NEArtifactChangedOwner=true;
    },
    function tooltip(item,rows) {
        return this.ruleTooltip(item.m.NEArtifactKey,rows);
    },
    function ruleTooltip(key,rows) {
        local row=this.Items[key];
        rows.push({id=91,type="text",icon="ui/icons/special.png",text=row.Rule});
        foreach(i,stat in row.Stats)rows.push({id=92+i,type="text",icon="ui/icons/"+stat[0]+".png",text=stat[1]});
        return rows;
    },
    function ownsAttack(item,skill) {
        item=::NarrativeExpansion.SceneSafety.unwrap(item);
        return item!=null && item.m.NEArtifactBattle && this.equipped(item)
            && skill!=null && skill.isAttack() && ::NarrativeExpansion.SceneSafety.unwrap(skill.getItem())==item;
    },
    function hostile(actor,target) {
        return actor!=null && target!=null && !actor.isAlliedWith(target);
    },
    function adjacent(actor,allied) {
        if(actor==null || !actor.isPlacedOnMap())return 0;
        local count=0,tile=actor.getTile();
        for(local i=0;i<6;i++)if(tile.hasNextTile(i)) {
            local next=tile.getNextTile(i);
            if(next.IsOccupiedByActor) {
                local other=next.getEntity();
                if(other!=null && other.isAlive() && !other.isDying() && other.isAlliedWith(actor)==allied)++count;
            }
        }
        return count;
    },
    function mournSteps(item) {
        if(!item.m.NEArtifactBattle || item.m.NEArtifactChangedOwner || item.m.NEArtifactStartCondition<=0 || !this.equipped(item))return 0;
        local actor=this.owner(item);
        if(actor.getID()!=item.m.NEArtifactStartOwner)return 0;
        local lost=::Math.max(0,::Math.min(item.m.NEArtifactStartCondition-item.m.NEArtifactLowCondition,
            item.m.NEArtifactStartCondition-item.getCondition()));
        return ::Math.min(4,::Math.floor(lost.tofloat()/item.m.NEArtifactStartCondition*5.0+0.00001));
    },
    function paid(item,skill) {
        return this.ownsAttack(item,skill) && ("NEArtifactPaidUse" in skill.m) && skill.m.NEArtifactPaidUse;
    },
    function use(item,skill) {
        if(item.m.NEArtifactKey=="nine_notches") {
            item.m.NEArtifactRefundReady=this.paid(item,skill);
            item.m.NEArtifactRefundToken=("NEArtifactUseToken" in skill.m) ? skill.m.NEArtifactUseToken : null;
        }
        if(item.m.NEArtifactKey=="ashglass_crossbow") {
            item.m.NEArtifactShot=null;
            if(this.paid(item,skill) && skill.getID()=="actives.shoot_bolt") {
                local token=skill.m.NEArtifactUseToken;
                item.m.NEArtifactShot={Counter=::Const.SkillCounter,Skill=skill,Token=token,
                    AimHostile=token!=null && ("AimHostile" in token) && token.AimHostile,
                    Miss=false,Hit=false,Initial=item.m.NEArtifactCorrection};
            }
        }
    },
    function shot(item,skill,target,hit) {
        if(!this.ownsAttack(item,skill) || item.m.NEArtifactShot==null)return;
        local shot=item.m.NEArtifactShot;
        if(shot.Skill!=skill)return;
        if(hit && (!("NEArtifactResolvingShot" in skill.m) || skill.m.NEArtifactResolvingShot!=shot.Counter))return;
        if(!hit && (!this.paid(item,skill) || !shot.AimHostile || shot.Token==null
            || shot.Token!=skill.m.NEArtifactUseToken || shot.Counter!=::Const.SkillCounter))return;
        if(hit) {shot.Hit=true;item.m.NEArtifactCorrection=0;}
        else if(!shot.Miss && !shot.Hit) {shot.Miss=true;item.m.NEArtifactCorrection=::Math.min(3,shot.Initial+1);}
    },
    function completed(target) {
        return target!=null && ("NEArtifactCompletedRound" in target.m)
            && target.m.NEArtifactCompletedRound==::Tactical.TurnSequenceBar.getCurrentRound();
    },
    function rescueAvailable(actor,id) {
        local rescue=actor.getSkills().getSkillByID(id);
        return rescue!=null && (!rescue.isSpent() || rescue.getLastFrameUsed()==::Time.getFrame());
    },
    function trySaint(actor,attacker,damage) {
        if(actor==null || !actor.isAlive() || actor.isDying() || !actor.m.IsAbleToDie || damage<actor.getHitpoints() || damage<=0)return false;
        local context=actor.m.NEArtifactIncoming;
        if(context==null || context.Skill==null || !context.Skill.isAttack()
            || context.Skill.isType(::Const.SkillType.DamageOverTime) || !this.hostile(actor,attacker))return false;
        local item=actor.getItems().getItemAtSlot(::Const.ItemSlot.Accessory);
        if(item==null || !("NEArtifactKey" in item.m) || item.m.NEArtifactKey!="saints_rib"
            || !item.m.NEArtifactBattle || item.m.NEArtifactSaintUsed)return false;
        if(this.rescueAvailable(actor,"effects.lorekeeper_potion") || this.rescueAvailable(actor,"perk.nine_lives"))return false;
        item.m.NEArtifactSaintUsed=true;
        if(!actor.getSkills().hasSkill("effects.ne_artifact_last_breath"))
            actor.getSkills().add(::new("scripts/skills/effects/ne_artifact_last_breath_effect"));
        // All native/MSU damage callbacks and their property refresh are finished.
        // The actor now subtracts this exact already-rounded damage immediately.
        // This short-lived reserve is not healing or a maximum-HP modifier.
        context.Reservation <- {Before=actor.m.Hitpoints,Reserved=damage+1};
        actor.m.Hitpoints=damage+1;
        context.Saint=true;
        return true;
    },
    function shieldBroken(item,actor,before,wasEquipped=false) {
        if(!wasEquipped || before<=0 || item.getCondition()>0 || actor==null || !actor.isAlive() || actor.isDying()
            || !item.m.NEArtifactBattle || item.m.NEArtifactBreakUsed)return;
        item.m.NEArtifactBreakUsed=true;
        if(!actor.getSkills().hasSkill("effects.ne_artifact_hollow_king"))
            actor.getSkills().add(::new("scripts/skills/effects/ne_artifact_hollow_king_effect"));
    }
};

N.MH.hook("scripts/skills/skill",function(q) {
    q.m.NEArtifactPaidUse <- false;
    q.m.NEArtifactUseToken <- null;
    q.m.NEArtifactResolvingShot <- -1;
    q.m.NEArtifactAttackTarget <- null;
    q.m.NEArtifactAttackDepth <- 0;
    q.use=@(__original) function(tile,forFree=false) {
        // Positive admission is in its own frame, so even VM temporary slots
        // cannot keep an ordinary consumable alive through its native use.
        if(::NarrativeExpansion.Artifacts.key(this.getItem())==null)return __original(tile,forFree);
        local item=::NarrativeExpansion.SceneSafety.unwrap(this.getItem());
        local prior=this.m.NEArtifactPaidUse,priorToken=this.m.NEArtifactUseToken,token={Paid=!forFree,AimHostile=false};
        // Native projectile obstruction can replace the intended enemy with an
        // allied blocker before its miss callback. Remember only the original
        // paid aim's relation; the callback's replacement is not new authority.
        if(!forFree && item.m.NEArtifactKey=="ashglass_crossbow" && this.getID()=="actives.shoot_bolt" && tile!=null && tile.IsOccupiedByActor)
            token.AimHostile=::NarrativeExpansion.Artifacts.hostile(::NarrativeExpansion.Artifacts.owner(item),tile.getEntity());
        // Native child m tables forward inherited '=' writes to an ancestor.
        // Own transient slots must remain visible on this exact skill during
        // property/kill callbacks, including nested free reactions.
        this.m.NEArtifactPaidUse <- !forFree;
        this.m.NEArtifactUseToken <- token;
        local clear=function() {
            if(item!=null && ("NEArtifactRefundToken" in item.m) && item.m.NEArtifactRefundToken==token) {
                item.m.NEArtifactRefundReady=false;item.m.NEArtifactRefundToken=null;
            }
        };
        try {local result=__original(tile,forFree);clear();this.m.NEArtifactPaidUse <- prior;this.m.NEArtifactUseToken <- priorToken;return result;}
        catch(e){clear();this.m.NEArtifactPaidUse <- prior;this.m.NEArtifactUseToken <- priorToken;throw e;}
    };
    q.getFatigueCost=@(__original) function() {
        local cost=__original();
        if(::NarrativeExpansion.Artifacts.key(this.getItem())!="bridgekeeper_spear")return cost;
        local item=::NarrativeExpansion.SceneSafety.unwrap(this.getItem());
        if(item!=null
            && item.m.NEArtifactBattle && item.m.NEArtifactBridge==3 && ::NarrativeExpansion.Artifacts.equipped(item)
            && (this.getID()=="actives.thrust" || this.getID()=="actives.spearwall"))return ::Math.max(0,cost-1);
        return cost;
    };
    q.onScheduledTargetHit=@(__original) function(info) {
        local prior=this.m.NEArtifactResolvingShot;
        this.m.NEArtifactResolvingShot <- ("NEArtifactShotCounter" in info.Properties) ? info.Properties.NEArtifactShotCounter : -1;
        try {local result=__original(info);this.m.NEArtifactResolvingShot <- prior;return result;}
        catch(e){this.m.NEArtifactResolvingShot <- prior;throw e;}
    };
    q.attackEntity=@(__original) function(user,target,allowDiversion=true) {
        if(::NarrativeExpansion.Artifacts.key(this.getItem())!="nine_notches")return __original(user,target,allowDiversion);
        local prior=this.m.NEArtifactAttackTarget;
        this.m.NEArtifactAttackTarget <- this.m.NEArtifactPaidUse && this.m.NEArtifactAttackDepth==0 ? target : null;
        this.m.NEArtifactAttackDepth <- this.m.NEArtifactAttackDepth+1;
        try {local result=__original(user,target,allowDiversion);this.m.NEArtifactAttackDepth <- this.m.NEArtifactAttackDepth-1;this.m.NEArtifactAttackTarget <- prior;return result;}
        catch(e){this.m.NEArtifactAttackDepth <- this.m.NEArtifactAttackDepth-1;this.m.NEArtifactAttackTarget <- prior;throw e;}
    };
});
N.MH.hook("scripts/entity/tactical/actor",function(q) {
    q.m.NEArtifactIncoming <- null;
    q.m.NEArtifactCompletedRound <- -1;
    q.m.NEArtifactActivationEligible <- false;
    q.onRoundStart=@(__original) function(){this.m.NEArtifactCompletedRound <- -1;this.m.NEArtifactActivationEligible <- false;return __original();};
    q.onTurnStart=@(__original) function() {
        this.m.NEArtifactCompletedRound <- -1;
        this.m.NEArtifactActivationEligible <- this.isAlive() && this.isPlacedOnMap()
            && !this.m.IsSkippingTurn && !this.getCurrentProperties().IsStunned && this.getMoraleState()!=::Const.MoraleState.Fleeing;
        return __original();
    };
    q.onTurnEnd=@(__original) function() {
        local admitted=this.m.NEArtifactActivationEligible && this.isTurnStarted() && this.isAlive() && this.isPlacedOnMap()
            && !this.m.IsSkippingTurn && !this.getCurrentProperties().IsStunned && this.getMoraleState()!=::Const.MoraleState.Fleeing;
        local result=__original();
        if(admitted)this.m.NEArtifactCompletedRound <- ::Tactical.TurnSequenceBar.getCurrentRound();
        this.m.NEArtifactActivationEligible <- false;
        return result;
    };
    q.onDamageReceived=@(__original) function(attacker,skill,info) {
        local prior=this.m.NEArtifactIncoming,context={Skill=skill,Saint=false,Reservation=null};
        this.m.NEArtifactIncoming <- context;
        try {local result=__original(attacker,skill,info);this.m.NEArtifactIncoming <- prior;return result;}
        catch(e){
            // A sound/appearance callback can throw between the reservation and
            // native subtraction. Remove only an unchanged, unconsumed reserve.
            // Never undo real damage or rearm an ambiguously consumed charge.
            if(context.Reservation!=null && this.m.Hitpoints==context.Reservation.Reserved)
                this.m.Hitpoints=context.Reservation.Before;
            this.m.NEArtifactIncoming <- prior;throw e;
        }
    };
    q.onActorKilled=@(__original) function(target,tile,skill) {
        local A=::NarrativeExpansion.Artifacts,item=this.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
        local admitted=item!=null && ("NEArtifactKey" in item.m) && item.m.NEArtifactKey=="nine_notches"
            && item.m.NEArtifactRefundReady && A.paid(item,skill) && ("NEArtifactUseToken" in skill.m)
            && skill.m.NEArtifactUseToken!=null && skill.m.NEArtifactUseToken==item.m.NEArtifactRefundToken
            && ("NEArtifactAttackTarget" in skill.m) && skill.m.NEArtifactAttackTarget==target
            && A.hostile(this,target) && target.isDying() && target.getXPValue()>0 && ("getCombatStats" in this);
        local kills=admitted ? this.getCombatStats().Kills : 0;
        local result=__original(target,tile,skill);
        if(admitted && this.isAlive() && !this.isDying() && item.m.NEArtifactRefundReady
            && this.getCombatStats().Kills==kills+1 && A.ownsAttack(item,skill)) {
            item.m.NEArtifactRefundReady=false;item.m.NEArtifactRefundToken=null;
            this.setFatigue(::Math.max(0,this.getFatigue()-3));
        }
        return result;
    };
});
N.MH.hook("scripts/skills/skill_container",function(q) {
    q.onDamageReceived=@(__original) function(attacker,hp,armour) {
        local result=__original(attacker,hp,armour);
        ::NarrativeExpansion.Artifacts.trySaint(this.getActor(),attacker,hp);
        return result;
    };
});
