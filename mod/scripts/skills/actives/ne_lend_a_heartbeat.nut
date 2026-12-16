this.ne_lend_a_heartbeat <- this.inherit("scripts/skills/skill",{
    m={},
    function create(){this.m.ID="actives.ne_lend_a_heartbeat";this.m.Name="Lend a Heartbeat";
        this.m.Description="Give another visible brother within 2 hexes up to 25 HP and 25 Fatigue relief. Pay 25 HP, even if he needs less; requires more than 25 HP. Once per battle.";
        this.m.Icon="ui/skills/ne_lend_a_heartbeat.png";this.m.IconDisabled="ui/skills/ne_lend_a_heartbeat_disabled.png";this.m.Overlay="";
        this.m.Type=this.Const.SkillType.Active;this.m.Order=this.Const.SkillOrder.NonTargeted;this.m.IsActive=true;this.m.IsAttack=false;
        this.m.IsTargeted=true;this.m.IsTargetingActor=true;this.m.IsUsingHitchance=false;this.m.IsVisibleTileNeeded=true;
        this.m.IsDoingAttackMove=false;this.m.IsDoingForwardMove=false;
        this.m.MinRange=1;this.m.MaxRange=2;this.m.MaxLevelDifference=4;this.m.ActionPointCost=3;this.m.FatigueCost=0;this.m.IsSerialized=false;},
    function onCombatStarted(){this.getContainer().getActor().getFlags().set("NE075.Ninth.HeartbeatUsed",false);},
    function isUsable(){local actor=this.getContainer().getActor();return actor.getHitpoints()>25 && actor.getFlags().get("NE075.Ninth.HeartbeatUsed")!=true && this.skill.isUsable();},
    function onVerifyTarget(origin,tile){local distance=origin.getDistanceTo(tile);
        if(distance<1 || distance>2 || !this.skill.onVerifyTarget(origin,tile) || tile.IsEmpty || !tile.IsVisibleForPlayer || !tile.IsVisibleForEntity)return false;
        local target=tile.getEntity(),actor=this.getContainer().getActor();if(target==actor || !target.isAlive() || target.isDying())return false;
        if(distance>1 && ::Const.Tactical.Common.getBlockedTiles(origin,tile,actor.getFaction(),true).len()>0)return false;
        local member=false;foreach(bro in ::World.getPlayerRoster().getAll())if(bro.getID()==target.getID())member=true;
        return member && (target.getHitpoints()<target.getHitpointsMax() || target.getFatigue()>0);},
    function getTooltip(){return this.getDefaultUtilityTooltip();},
    function onUse(user,tile){if(!this.isUsable() || !this.onVerifyTarget(user.getTile(),tile))return false;
        local target=tile.getEntity();user.getFlags().set("NE075.Ninth.HeartbeatUsed",true);
        user.setHitpoints(user.getHitpoints()-25);
        target.setHitpoints(this.Math.min(target.getHitpointsMax(),target.getHitpoints()+25));target.setFatigue(this.Math.max(0,target.getFatigue()-25));
        user.setDirty(true);target.setDirty(true);
        this.spawnIcon("perk_55",tile);
        return true;
    }
});
