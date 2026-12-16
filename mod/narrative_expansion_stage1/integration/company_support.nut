// Professional benefits are background capabilities, not learned perks.
local N=::NarrativeExpansion;
N.CompanySupport <- {
    Cantor="background.ne_company_cantor",Ropewalker="background.ne_caravan_ropewalker",
    function provider(id){local chosen=null;
        foreach(raw in ::World.getPlayerRoster().getAll()){
            local bro=::NarrativeExpansion.SceneSafety.unwrap(raw);
            if(::NarrativeExpansion.SceneSafety.active(bro) && !bro.isGuest()
                && bro.getBackground().getID()==id && (chosen==null || bro.getID()<chosen.getID()))chosen=bro;
        }
        return chosen;
    },
    function finish(state,sequence,hadCantor){
        local N=::NarrativeExpansion,p=state.getStrategicProperties();
        if(state.isScenarioMode() || p==null || p.IsArenaMode)return;
        local result=::World.Statistics.getFlags().getAsInt("LastCombatResult");if([1,2].find(result)==null)return;
        if(result==2){::World.Flags.set("NE081.LastLossDay",::World.getTime().Days);::World.Flags.set("NE081.LastLossCombat",sequence);}
        if(!hadCantor || this.provider(this.Cantor)==null)return;
        // This is also the native distinction for its -0.45/-0.25 mood change.
        local outcome=result==1 ? "victory":(::Tactical.getCasualtyRoster().getSize()>0 ? "defeat":"retreat");
        local amount=N.CompanyLedger.mood(outcome,::World.Assets.getOrigin().getID()=="scenario.deserters");
        foreach(bro in ::World.getPlayerRoster().getAll())if(N.SceneSafety.active(bro) && !bro.isGuest()){
            local flags=bro.getFlags(),key="NE081.Cantor.LastCombat";
            if(flags.get(key)==sequence)continue;
            // A write-ahead receipt avoids replay if a foreign callback interrupts.
            flags.set(key,sequence);
            if(amount>0)bro.improveMood(amount,outcome=="victory" ? "The company cantor sang of the victory":"The company cantor helped him face another morning");
        }
    },
    function recruited(bro,event){
        local N=::NarrativeExpansion,handle=N.Extension.capture(bro),def=event.m.NEDefinition;
        if(handle==null || !N.Extension.completeRecruitmentSource(handle,{Event=N.ID+":"+def.ID.slice(9),Title=def.Title,
            Text=""}))throw "Recruitment source was not admitted";
    },
    function growth(bro,kind){
        if(bro.getLevel()!=1 || bro.getXP()>=::Const.LevelXP[1])throw "Only a new specialist's talents may be assigned";
        bro.m.Talents=kind=="cantor" ? [0,2,0,1,0,2,0,0]:[0,0,0,3,0,1,2,0];
        bro.m.Attributes=[];bro.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints-1);
    }
};
N.MH.hook("scripts/entity/tactical/player",function(q){
    q.getMovementSpeedMult=@(__original) function(){
        local mult=__original(),N=::NarrativeExpansion;
        return N.CompanySupport.provider(N.CompanySupport.Ropewalker)==this ? mult*1.03:mult;
    };
});
N.MH.hook("scripts/states/tactical_state",function(q){
    q.onBattleEnded=@(__original) function(){
        if(this.isScenarioMode() || this.m.IsExitingToMenu)return __original();
        local N=::NarrativeExpansion,sequence=::World.Statistics.getFlags().getAsInt("LastCombatID")+1;
        local world=::World.Flags,epoch=N.SceneSafety.Epoch;
        local had=!this.isScenarioMode() && N.CompanySupport.provider(N.CompanySupport.Cantor)!=null;
        local result=__original();if(world==::World.Flags && epoch==N.SceneSafety.Epoch)N.CompanySupport.finish(this,sequence,had);return result;
    };
});
