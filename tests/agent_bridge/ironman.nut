// External native integration fixtures, excluded from the normal mod payload.
::NEIronmanAudit <- {Teacher=null,Learner=null,Former=null,Battle=null,Before=null};
local A=::NEIronmanAudit,B=::AgentBridge;
A.actor <- function(uid){foreach(b in ::World.getPlayerRoster().getAll())if(::Dossier.get(b).UID==uid)return b;return null;};
A.archive <- function(uid,kind){
    local D=::DynamicCharacterDossier,archive=kind=="fallen" ? D.Memorials.current():D.FormerBrothers.current(),data=D.ArchivePages.get(archive,uid);
    if(data==null)return null;
    return {UID=data.UID,Name=data.Name,Counters=data.Counters,CurrentPermanentInjuries=data.CurrentPermanentInjuries,History=data.History,
        Narrative=::NarrativeExpansion.Extension.getArchivedNarrative(kind=="fallen" ? "memorial":kind,uid)};
};
B.register("audit.personal_prepare",function(args){
    local a=::NEIronmanAudit,roster=::World.getPlayerRoster().getAll();if(roster.len()!=3)throw "Expected native starting trio";
    foreach(bro in roster){
        foreach(slot in [::Const.ItemSlot.Mainhand,::Const.ItemSlot.Offhand]){local item=bro.getItems().getItemAtSlot(slot);if(item!=null)bro.getItems().unequip(item);}
        bro.getItems().equip(::new("scripts/items/weapons/arming_sword"));bro.getItems().equip(::new("scripts/items/shields/wooden_shield"));bro.getSkills().update();
    }
    local teacher=roster[0],learner=roster[1];a.Teacher=::Dossier.get(teacher).UID;a.Learner=::Dossier.get(learner).UID;a.Former=::Dossier.get(roster[2]).UID;
    ::Dossier.addMilestone(teacher,"veteran",{fixture="Explicit disposable training prerequisite"});
    learner.getSkills().add(::new("scripts/skills/injury_permanent/missing_eye_injury"));learner.getSkills().add(::new("scripts/skills/traits/old_trait"));
    local before=::Dossier.get(learner),item=::new("scripts/items/special/fountain_of_youth_item");
    if(!item.onUse(learner))throw "Actual native Water Skin refused";
    local after=::Dossier.get(learner),recovery=0;
    foreach(row in after.History)if(row.Type=="bodily_recovery")recovery++;
    if(learner.getSkills().hasSkill("injury.missing_eye") || learner.getSkills().hasSkill("trait.old") || recovery!=1 || after.Counters.permanent_injuries!=before.Counters.permanent_injuries)throw "Native recovery/current-history mismatch";
    ::World.Assets.addMoney(10000);
    a.Before={Money=::World.Assets.getMoney(),Cost=learner.getSkills().getSkillByID("actives.knock_back").getFatigueCost(),Permanent=after.Counters.permanent_injuries};
    return {Teacher=a.Teacher,Learner=a.Learner,Former=a.Former,Recovery=after.History,Before=a.Before,Fixture="Native injury/old age, Water Skin callback, equipment and public Veteran prerequisite supplied"};
});
B.register("audit.personal_training",function(args){
    local a=::NEIronmanAudit,learner=a.actor(a.Learner),N=::NarrativeExpansion,row=N.TechniqueLedger.read(learner.getFlags());
    return {Money=::World.Assets.getMoney(),Cost=learner.getSkills().getSkillByID("actives.knock_back").getFatigueCost(),Row=row,TeacherAward=::Dossier.hasMilestone(a.actor(a.Teacher),"teacher"),LearnerAward=::Dossier.hasMilestone(learner,"learned_on_road")};
});
B.register("audit.personal_battle",function(args){
    local a=::NEIronmanAudit,w=::World.State,party=::World.spawnEntity("scripts/entity/world/party",w.getPlayer().getTile().Coords);
    party.setName("Native personal audit opposition");party.setFaction(::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits).getID());party.setVisibilityMult(1.0);party.getController().clearOrders();
    local troop=clone ::Const.World.Spawn.Troops.BanditThug;troop.Variant <- 0;troop.Name <- "";party.getTroops().push(troop);
    a.Battle={Phase=0,Next=0.0,FallenBefore=::World.Statistics.getFallen().len(),DCPBefore=::CompanyProfile.getSummary().Counters};
    B.TacticalStep=function(state){
        local a=::NEIronmanAudit,f=a.Battle,now=::Time.getRealTimeF();if(::Time.getRound()<1 || now<f.Next)return;
        state.m.IsAIPaused=true;
        if(f.Phase==0){f.Phase=1;return;}
        if(f.Phase==2){
            local enemies=::Tactical.Entities.getAllHostilesAsArray();if(enemies.len()==0)throw "Native death fixture lacks hostile actor";
            local victim=a.actor(a.Learner);if(victim==null || !victim.isPlacedOnMap())throw "Native trained actor was not deployed";
            local attack=null;foreach(skill in enemies[0].getSkills().getAllSkillsOfType(::Const.SkillType.Active))if(skill.isAttack()){attack=skill;break;}
            if(attack==null)throw "Native killer has no real attack skill";
            // Vanilla deliberately omits ordinary obituaries for a skill-less
            // scripted removal. Bind the actual attack when testing fatalities.
            victim.kill(enemies[0],attack,::Const.FatalityType.Decapitated,true);
            f.Phase=3;f.Next=now+1.0;return;
        }
        if(f.Phase==3){foreach(enemy in ::Tactical.Entities.getAllHostilesAsArray())if(enemy.isAlive())enemy.kill(a.actor(a.Teacher),null,::Const.FatalityType.None,true);f.Phase=4;f.Next=now+2.0;return;}
        if(f.Phase==4 && state.m.TacticalCombatResultScreen.isVisible() && !state.m.TacticalCombatResultScreen.isAnimating()){
            state.tactical_combat_result_screen_onLeavePressed();f.Phase=5;::AgentBridge.TacticalStep=null;
        }
    };
    B.fixtureBattle(party,"NEIronmanAudit");return {Learner=a.Learner,Before=a.Battle.DCPBefore,Fallen=a.Battle.FallenBefore};
});
B.register("audit.personal_phase",function(args){return ::NEIronmanAudit.Battle.Phase;},"owned");
B.register("audit.personal_finish",function(args){if(::NEIronmanAudit.Battle.Phase!=1)throw "Native battle not observed";::NEIronmanAudit.Battle.Phase=2;return true;},"owned");
B.register("audit.personal_archives",function(args){local a=::NEIronmanAudit;return {Fallen=a.archive(args.Learner,"fallen"),Former=a.archive(args.Former,"former"),NativeFallen=::World.Statistics.getFallen().len(),Roster=::AgentBridge.Actions["world.roster"].Fn({}),Company=::CompanyProfile.getSummary().Counters};});
B.register("audit.personal_dismiss",function(args){
    local a=::NEIronmanAudit,bro=a.actor(a.Former),screen=::World.State.m.CharacterScreen;
    if(!screen.isVisible() || screen.isAnimating())throw "Native character screen not settled";
    return screen.onDCDDismissCharacter({entityId=bro.getID(),dossierUID=a.Former,epoch=::DynamicCharacterDossier.CampaignEpoch,compensationSelected=false,reason="He took his pay and returned to the road."});
},"owned");
