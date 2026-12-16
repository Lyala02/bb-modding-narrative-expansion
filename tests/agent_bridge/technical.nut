// Disposable technical audit. World/time/stat prerequisites are explicit fixtures.
::NETechnicalAudit <- {
    Killer=null,Partner=null,Battle=null,Context=null,
    function actor(uid){foreach(b in ::World.getPlayerRoster().getAll())if(::Dossier.get(b).UID==uid)return b;throw "Audit actor absent";},
    function add(name,level=1){local r=::World.getTemporaryRoster();if(r.getAll().len()!=0)throw "Temporary roster occupied";
        local b=r.create("scripts/entity/tactical/player");b.setStartValuesEx(["farmhand_background"],false);b.setName(name);b.setTitle("");
        b.fillTalentValues();b.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints-1);
        ::World.getPlayerRoster().add(b);r.remove(b);b.onHired();
        b.m.XP=level==1 ? 0 : ::Const.LevelXP[level-1];b.updateLevel();
        if(level==1){b.m.Level=1;b.m.LevelUps=0;b.m.PerkPoints=0;}
        b.getSkills().update();return b;
    },
    function supply(){local A=::World.Assets;if(A.getFood()<80 && A.getStash().hasEmptySlot()){A.getStash().add(::new("scripts/items/supplies/bread_item"));A.updateFood();}},
    function mountain(){local size=::World.getMapSize();
        for(local x=5;x<size.X-5;x++)for(local y=5;y<size.Y-5;y++){local tile=::World.getTileSquare(x,y);
            if(tile.Type==::Const.World.TerrainType.Mountains){::World.State.getPlayer().setPos(tile.Pos);return {X=x,Y=y};}}
        throw "Generated world has no mountain tile";
    },
    function travel(){local player=::World.State.getPlayer(),origin=player.getTile(),nav=::World.getNavigator(),settings=nav.createSettings(),size=::World.getMapSize();
        settings.ActionPointCosts=::Const.World.TerrainTypeNavCost;settings.RoadMult=1.0/::Const.World.MovementSettings.RoadMult;
        for(local x=0;x<size.X;x++)for(local y=0;y<size.Y;y++){local tile=::World.getTileSquare(x,y),distance=origin.getDistanceTo(tile);
            if(distance<4 || distance>8 || tile.Type==::Const.World.TerrainType.Ocean)continue;
            local path=nav.findPath(origin,tile,settings,0);if(path.isEmpty())continue;
            player.setPath(path);return true;}
        throw "Audit could not establish a genuine native travel path";
    },
    function snapshot(){local N=::NarrativeExpansion,people=[],swords=0;
        foreach(b in ::World.getPlayerRoster().getAll())people.push({UID=::Dossier.get(b).UID,Name=b.getNameOnly(),Background=b.getBackground().getID(),
            Ninth=N.Ninth.owned(b),LastTale=::Dossier.hasMilestone(b,"beyond_the_last_tale"),Melee=b.getBaseProperties().MeleeSkill,Resolve=b.getBaseProperties().Bravery});
        people.sort(@(a,b)a.UID<b.UID ? -1:1);
        local items=clone ::World.Assets.getStash().getItems();foreach(b in ::World.getPlayerRoster().getAll())items.extend(b.getItems().getAllItems());
        foreach(item in items)if(item!=null && item!=-1 && item.getID()=="weapon.ne_ashen_oath")swords++;
        local c=::CompanyProfile.getSummary();return {Version=N.Version,Day=::World.getTime().Days.tointeger(),Stories={Ashen=N.Stories.read("ashen_oath"),Tale=N.Stories.read("last_tale"),Ninth=N.Stories.read("ninth_seat")},
            People=people,Swords=swords,NativeFallen=::World.Statistics.getFallen().len(),Company=c==null ? null:c.Counters,
            OldCraft={Toll=N.OldCraft.has("Source.toll"),Letter=N.OldCraft.has("Source.letter"),Personal=N.OldCraft.has("Personal")}};
    }
};
local B=::AgentBridge,A=::NETechnicalAudit;
// Session fixture flags are not serialized. Isolate before a cold world's
// callbacks can admit ambient attacks/ambitions; a fresh origin intro stays live.
B.IsolateAI=true;
::NarrativeExpansion.MH.hook("scripts/states/world_state",function(q){
    q.onDeserialize=@(__original)function(input){
        ::AgentBridge.IsolateAI=true;::AgentBridge.IsolateEvents=true;
        return __original(input);
    };
});
B.register("technical.noop",function(args){return true;},"owned");
B.register("technical.currency",function(args){local N=::NarrativeExpansion,A=::World.Assets,original=A.getMoney(),out={};
    try{
        A.m.Money=16777216.0;local rejected=false;try{N.SceneSafety.checkMoney({Money=A.getMoney()},1);}catch(e){rejected=true;}out.Shared <- rejected;
        rejected=false;try{N.Reactions.checkMoney({Money=A.getMoney()},1);}catch(e){rejected=true;}out.Reaction <- rejected;
        rejected=false;try{N.SceneEffects.Resource.preflight({}, {}, {resource="crowns",amount=1});}catch(e){rejected=true;}out.Scene <- rejected;
        A.m.Money=16777218.0;out.OldCraft <- !N.OldCraft.canPay(1);
        local plan={Money=A.getMoney()};N.SceneSafety.checkMoney(plan,-2);A.addMoney(-2);out.NativeExact <- A.getMoney()==plan.Money && plan.Money==16777216;
        A.m.Money=original;out.Restored <- A.getMoney()==original;return out;
    }catch(e){A.m.Money=original;throw e;}
});
B.register("technical.benchmark",function(args){
    ::NEDirectorAudit.test(function(){::NarrativeExpansion.Director.debugClearCooldowns();});
    local available="clock" in getroottable() && typeof getroottable()["clock"]=="function",start=available ? getroottable()["clock"]():null;
    local result=::AgentBridge.Actions["director.benchmark"].Fn(args);
    local elapsed=available ? getroottable()["clock"]()-start:null;
    return {Rows=result,ProcessClockSeconds=elapsed,ProcessClockUsable=elapsed!=null && elapsed>0};
});
B.register("technical.advance",function(args){
    if(typeof args.Day!="integer" || args.Day<::World.getTime().Days || args.Day>500)throw "Bounded future fixture day required";
    ::World.Assets.addMoney(100000);B.waitDay(args.Day,function(w){::NETechnicalAudit.supply();});return {Target=args.Day};
});
B.register("technical.night",function(args){B.job(function(w){},function(w){
    if(!::World.getTime().IsDaytime){w.setPause(true);w.m.LastWorldSpeedMult=1.0;return B.ready();}
    ::NETechnicalAudit.supply();w.setAutoPause(false);w.setPause(false);w.m.LastWorldSpeedMult=1000.0;return false;
});return true;});
B.register("technical.light",function(args){return {Night=!::World.getTime().IsDaytime};},"owned");
B.register("technical.seed",function(args){
    local rows=::World.getPlayerRoster().getAll();if(rows.len()!=3)throw "Expected fresh starting trio";
    local a=::NETechnicalAudit;a.Killer=::Dossier.get(rows[0]).UID;a.Partner=::Dossier.get(rows[1]).UID;
    if(rows[0].getLifetimeStats().Kills!=0)throw "First-kill positive control requires an unblooded starter";
    foreach(b in rows){foreach(slot in [::Const.ItemSlot.Mainhand,::Const.ItemSlot.Offhand]){local item=b.getItems().getItemAtSlot(slot);if(item!=null)b.getItems().unequip(item);}
        b.getItems().equip(::new("scripts/items/weapons/arming_sword"));b.getSkills().update();}
    for(local i=0;i<8;i++){local bro=a.add("Audit veteran "+i,7);
        foreach(item in clone bro.getItems().getAllItems())if(item!=null && item!=-1)bro.getItems().unequip(item);}
    ::World.Assets.addMoney(100000);
    return {Killer=a.Killer,Partner=a.Partner,Fixture="Eight level-seven native recruits and supplies; natural service ages through accelerated world updates"};
});
B.register("technical.battle",function(args){
    local a=::NETechnicalAudit,w=::World.State,party=::World.spawnEntity("scripts/entity/world/party",w.getPlayer().getTile().Coords);
    party.setName("Technical audit opposition");party.setFaction(::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits).getID());party.getController().clearOrders();
    local troop=clone ::Const.World.Spawn.Troops.BanditThug;troop.Variant <- 0;troop.Name <- "";party.getTroops().push(troop);
    a.Battle={Phase=0,Next=0.0,Before=::CompanyProfile.getSummary().Counters.battles};
    B.TacticalStep=function(state){local a=::NETechnicalAudit,f=a.Battle,now=::Time.getRealTimeF();if(::Time.getRound()<1 || now<f.Next)return;
        state.m.IsAIPaused=true;
        if(f.Phase==0){local killer=a.actor(a.Killer),attack=null;
            foreach(skill in killer.getSkills().getAllSkillsOfType(::Const.SkillType.Active))if(skill.isAttack() && !skill.isRanged()){attack=skill;break;}
            if(attack==null)throw "Native armed killer has no attack";
            foreach(enemy in ::Tactical.Entities.getAllHostilesAsArray())if(enemy.isAlive())enemy.kill(killer,attack,::Const.FatalityType.None,true);
            f.Phase=1;f.Next=now+2.0;return;}
        if(f.Phase==1 && state.m.TacticalCombatResultScreen.isVisible() && !state.m.TacticalCombatResultScreen.isAnimating()){
            state.tactical_combat_result_screen_onLeavePressed();f.Phase=2;::AgentBridge.TacticalStep=null;}
    };
    B.fixtureBattle(party,"NETechnicalAudit");return {Before=a.Battle.Before,Fixture="Real native combat and kill callbacks with controlled enemy death; no natural difficulty claim"};
});
B.register("technical.providers",function(args){local N=::NarrativeExpansion,C=N.StoryContext,a=::NETechnicalAudit,killer=a.actor(a.Killer),other=a.actor(a.Partner),ctx=C.begin();
    local first=C.fact(ctx,killer,{id="first_lifetime_kill",within_days=5}),pair=C.sharedBattle(ctx,killer,other,5);
    local memory=C.memory(ctx,killer,{types=["first_kill","first_observed_kill"],within_days=5,minimum_importance=0});
    C.check(ctx,true);a.Context=ctx;
    ::Dossier.addMilestone(killer,"leviathans_bane",{fixture="Explicit award must not become observed history"});
    local explicitObserved=C.fact(C.begin(),killer,{id="leviathans_bane",within_days=5});
    return {FirstKill=first,SharedBattle=pair,Memory=memory,ExplicitObserved=explicitObserved,CompanyBattles=::CompanyProfile.getSummary().Counters.battles,
        NativeBattleFresh=C.recentBattle(C.begin(),1),Counter=C.counter(C.begin(),killer,"battles")};
});
B.register("technical.old_context",function(args){local failed=false;try{::NarrativeExpansion.StoryContext.check(::NETechnicalAudit.Context,true);}catch(e){failed=true;}
    ::NETechnicalAudit.Context=null;return {Rejected=failed};
});
B.register("technical.qualify",function(args){
    local a=::NETechnicalAudit,rows=::World.getPlayerRoster().getAll();
    a.add("Audit vessel",1);rows=::World.getPlayerRoster().getAll();
    foreach(b in rows){b.getBaseProperties().MeleeSkill=130;b.getBaseProperties().Bravery=100;b.getSkills().update();}
    foreach(id in ["leviathans_bane","the_unbroken_line","lorebreaker","winters_bane"])::Dossier.addMilestone(a.actor(a.Killer),id,{fixture="Explicit Last Tale prerequisite, not a native legendary battle"});
    local position=a.mountain();return {Position=position,Night=!::World.getTime().IsDaytime};
});
B.register("technical.explain",function(args){::NETechnicalAudit.travel();local paused=::World.State.isPaused();::World.State.setPause(false);
    try{local D=::NarrativeExpansion.Director,row=D.explain(args.ID);row.GatewayScore <- D.score(row.Bucket,::World.Events);::World.State.setPause(paused);return row;}
    catch(e){::World.State.setPause(paused);throw e;}
},"owned");
B.register("technical.blockers",function(args){local N=::NarrativeExpansion,D=N.Director,meta=clone D.Index["event.ne_ashen_trial"];
    meta.earliest_after_days=0;local contracts=::World.Contracts,world=::World.State,contract=contracts.m.Active,escort=world.m.EscortedEntity,last=::World.Flags.get("NE010.LastBattleDay"),result={};
    try{
        meta.blocking <- ["active_contract"];contracts.m.Active={};result.Contract <- D.chainReason(meta);contracts.m.Active=contract;
        meta.blocking=["escorting"];world.m.EscortedEntity={};result.Escort <- D.chainReason(meta);world.m.EscortedEntity=escort;
        meta.blocking=["recent_battle"];::World.Flags.set("NE010.LastBattleDay",::World.getTime().Days.tointeger());result.Battle <- D.chainReason(meta);::World.Flags.set("NE010.LastBattleDay",last);
        meta.blocking=[];result.Unblocked <- D.chainReason(meta);return result;
    }catch(e){contracts.m.Active=contract;world.m.EscortedEntity=escort;::World.Flags.set("NE010.LastBattleDay",last);throw e;}
});
B.register("technical.refs",function(args){local checked=0;
    foreach(row in args.Rows){local obj=::new(row.Script);if(obj==null || obj.getID()!=row.ID)throw "Native constructor/ID mismatch "+row.Script;checked++;}
    local N=::NarrativeExpansion,C=N.StoryContext,bro=::NETechnicalAudit.actor(::NETechnicalAudit.Killer),had=bro.getSkills().hasSkill("effects.trained");
    if(!had)bro.getSkills().add(::new("scripts/skills/effects_world/trained_effect"));
    local positive=C.matches(C.begin(),bro,{query="any",skills_all=["effects.trained"]}) && C.condition(C.begin(),{actor="brother",skill="effects.trained"},{brother=bro});
    if(!had)bro.getSkills().removeByID("effects.trained");
    return {Constructors=checked,EffectSelector=positive};
});
B.register("technical.open",function(args){return ::NEDirectorAudit.test(function(){local D=::NarrativeExpansion.Director;
    ::NETechnicalAudit.travel();D.debugClearCooldowns();::World.State.setPause(false);
    return ::AgentBridge.withEvent(function(){return D.debugForceStory(args.ID);});
});});
B.register("technical.choice",function(args){local e=::World.Events.m.ActiveEvent;if(e==null)throw "No current audit event";
    foreach(i,o in e.m.ActiveScreen.Options)if("ID" in o && o.ID==args.ID)return i;
    if("NEDefinition" in e.m && e.m.NEDefinition!=null)foreach(c in e.m.NEDefinition.Choices)if(c.ID==args.ID){
        local label=e.buildText(c.Label);foreach(i,o in e.m.ActiveScreen.Options)if(o.Text==label || o.Text==c.Label)return i;}
    throw "Requested choice was not offered";
},"owned");
B.register("technical.snapshot",function(args){return ::NETechnicalAudit.snapshot();},"owned");
B.register("technical.position",function(args){return ::NETechnicalAudit.mountain();});
B.register("technical.old_craft",function(args){local O=::NarrativeExpansion.OldCraft,day=::World.getTime().Days.tointeger();
    // Skip only the already-characterized introduction; followups use real native choices.
    while(::World.getPlayerRoster().getSize()<6)::NETechnicalAudit.add("Audit letter witness");
    O.set("TollOffered",true);O.set("Recognized",true);O.set("HabitatDone",true);O.set("HabitatDay",day-31);
    return {Stage=O.road(),Bucket=::NarrativeExpansion.Director.metadata(::NarrativeExpansion.Director.Index["event.ne_old_craft_road"]).bucket};
});
B.register("technical.scheduler",function(args){
    local N=::NarrativeExpansion,M=::World.Events,kind=args.Kind,rows=M.m.Events,last=M.m.LastBattleTime,lastID=M.m.LastEventID;
    local stats=::World.Statistics,news=stats.m.News,oldRandom=::Math.rand;
    if(["ordinary","news","post_battle","special"].find(kind)==null)throw "Unknown native scheduling fixture";
    ::NEDirectorAudit.test(function(){::NarrativeExpansion.Director.debugClearCooldowns();});
    local native=::new("scripts/events/event");native.m.ID="event.ne_technical_scheduler";native.m.Title="Technical scheduling fixture";
    native.m.Screens=[{ID="A",Text="A controlled native scheduling check.",Image="",List=[],Characters=[],Options=[{Text="Continue",function getResult(e){return 0;}}],function start(e){}}];
    native.onUpdateScore=function(){this.m.Score=kind=="news" ? 2000:kind=="post_battle" ? 500:100;};
    if(kind=="special")native.m.IsSpecial=true;
    local gateway=null;foreach(e in rows)if(e.getID()=="event.ne_gateway_vignette")gateway=e;
    if(gateway==null)throw "Native gateway absent";
    try{
        stats.m.News=kind=="news" ? [{}]:[];::Math.rand=function(lo,hi){return lo;};
        gateway.update();if(gateway.getScore()<=0)throw "Positive NE scheduling control is unavailable";
        M.m.Events=[gateway,native];M.m.LastEventID="";M.m.LastBattleTime=kind=="post_battle" ? ::Time.getVirtualTimeF():0.0;
        if(kind=="special"){if(!::AgentBridge.withEvent(function(){return M.fire(native.getID());}))throw "Native special fire refused";}
        else{local gen=M.selectEvent(),steps=0;while(resume gen==false){if(++steps>1000)throw "Native selection did not finish";}}
        local selected=M.m.ActiveEvent==null ? null:M.m.ActiveEvent.getID();
        M.m.Events=rows;M.m.LastBattleTime=last;M.m.LastEventID=lastID;stats.m.News=news;::Math.rand=oldRandom;
        return {Selected=selected,Kind=kind,Fixture="Real installed native selector, controlled competing event/priority/readiness/RNG"};
    }catch(e){M.m.Events=rows;M.m.LastBattleTime=last;M.m.LastEventID=lastID;stats.m.News=news;::Math.rand=oldRandom;throw e;}
});
