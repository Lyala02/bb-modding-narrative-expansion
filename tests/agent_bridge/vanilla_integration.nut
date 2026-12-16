// Disposable source-bound native fixtures; excluded from the normal package.
::NEVanillaAudit <- {
    function find(role){foreach(bro in ::World.getPlayerRoster().getAll())if(bro.getFlags().get("ABIntegration.Role")==role)return bro;throw "Missing integration actor "+role;},
    function add(script,role,level=1){
        local temporary=::World.getTemporaryRoster();if(temporary.getAll().len()!=0)throw "Temporary roster occupied";
        local bro=temporary.create("scripts/entity/tactical/player");bro.setStartValuesEx([script],false);bro.setName("Integration "+role);bro.setTitle("");
        bro.fillTalentValues();bro.fillAttributeLevelUpValues(::Const.XP.MaxLevelWithPerkpoints-1);
        bro.getFlags().set("ABIntegration.Role",role);::World.getPlayerRoster().add(bro);temporary.remove(bro);bro.onHired();
        if(level>1){bro.m.XP=::Const.LevelXP[level-1];bro.updateLevel();}
        bro.getSkills().update();return bro;
    },
    function snapshot(){local rows=[];
        foreach(bro in ::World.getPlayerRoster().getAll()){
            local role=bro.getFlags().get("ABIntegration.Role");if(typeof role!="string")continue;
            local bg=bro.getBackground(),p=bro.getCurrentProperties(),f=bro.getFlags();
            rows.push({Role=role,ID=bg.getID(),Lowborn=bg.isLowborn(),Noble=bg.isNoble(),Combat=bg.isCombatBackground(),Hidden=bg.isHidden(),
                Ethnicity=bg.getEthnicity(),XP=p.XPGainMult,AP=p.ActionPoints,Level=bro.getLevel(),Wage=bg.m.DailyCost,
                Head=bro.getSprite("head").HasBrush ? bro.getSprite("head").getBrush().Name:null,
                Learned=f.has("learned"),Anatomist=f.has("learnedFromAnatomist"),Oathtaker=f.has("learnedFromOathtaker"),Trained=bro.getSkills().hasSkill("effects.trained"),
                Melee=bro.getBaseProperties().MeleeSkill,HP=bro.getBaseProperties().Hitpoints,Stamina=bro.getBaseProperties().Stamina,Resolve=bro.getBaseProperties().Bravery});
        }
        rows.sort(function(a,b){return a.Role<b.Role ? -1:a.Role>b.Role ? 1:0;});return rows;
    }
};
local A=::NEVanillaAudit,B=::AgentBridge;
B.register("integration.environment",function(args){
    local mode=::Settings.getVideoMode();
    return {Video={Width=mode.Width,Height=mode.Height,Fullscreen=mode.Fullscreen,Borderless=mode.Borderless,UIScale=mode.UIScale},
        Audio={Master=::Settings.getSoundVolume(::Const.Sound.Channel.Master),Music=::Settings.getSoundVolume(::Const.Sound.Channel.Music),Effects=::Settings.getSoundVolume(::Const.Sound.Channel.Effects),Ambience=::Settings.getSoundVolume(::Const.Sound.Channel.Ambience)}};
},"any");
B.register("integration.setup",function(args){
    local a=::NEVanillaAudit;::AgentBridge.IsolateAI=true;::AgentBridge.IsolateEvents=true;
    if(args.Oath){a.add("ne_restored_apprentice_background","apprentice",4);return a.snapshot();}
    foreach(row in [{Script="ne_corpse_carter_background",Role="carter"},{Script="ne_tollboat_hand_background",Role="tollboat"},
        {Script="ne_disbanded_levy_background",Role="levy"},{Script="ne_last_watchman_background",Role="watchman"},
        {Script="ne_company_cantor_background",Role="cantor"},{Script="ne_caravan_ropewalker_background",Role="ropewalker"},
        {Script="ne_restored_apprentice_background",Role="apprentice"},{Script="ne_stage1_roadside_stranger_background",Role="stranger"},
        {Script="ne_uncounted_background",Role="uncounted"}])a.add(row.Script,row.Role,row.Role=="apprentice" ? 4:1);
    a.add("hedge_knight_background","martial_teacher",6);a.add("anatomist_background","anatomist_teacher",1);
    foreach(row in [{Script="militia_background",Role="ninth_lowborn"},{Script="adventurous_noble_background",Role="ninth_noble"}]){
        local bro=a.add(row.Script,row.Role),event={m={NEActors={}}};::NarrativeExpansion.SceneSafety.capture(event);
        // Native creation can supply starting experience/level-ups. This
        // conversion fixture explicitly supplies a wholly unearned vessel.
        bro.m.Level=1;bro.m.XP=0;bro.m.LevelUps=0;bro.m.PerkPoints=0;
        // Real conversion method, zero inheritance supplied. This isolates
        // background identity/wage transport, not the eight-sacrifice rite.
        try{::NarrativeExpansion.Ninth.reward(bro,{Bonus=[0,0,0,0,0,0,0,0],Stars=[0,0,0,0,0,0,0,0]},event);}
        catch(error){throw "Direct background conversion "+row.Role+": "+error;}
    }
    return a.snapshot();
});
B.register("integration.snapshot",function(args){return ::NEVanillaAudit.snapshot();},"owned");
B.register("integration.actor_id",function(args){return ::NEVanillaAudit.find(args.Role).getID();},"owned");
B.register("integration.cached_frontend_reply",function(args){local request=clone args.Request;request.Token <- ::AgentBridge.Config.Token;return ::AgentBridge.command(request);},"owned");
B.register("integration.militia_filter",function(args){
    local roster={Rows=clone ::World.getPlayerRoster().getAll(),getAll=function(){return clone this.Rows;},remove=function(bro){this.Rows.remove(this.Rows.find(bro));}};
    local origin=::new("scripts/scenarios/world/militia_scenario");origin.onUpdateHiringRoster(roster);
    local rows=[];foreach(bro in roster.Rows){if(!bro.getBackground().isLowborn())throw "Native militia admitted a non-lowborn actor";local role=bro.getFlags().get("ABIntegration.Role");if(typeof role=="string")rows.push(role);}
    rows.sort();return rows;
});
B.register("integration.fire",function(args){
    local event=::World.Events.getEvent(args.ID);if(event==null)throw "Native event absent";
    event.clear();event.update();if(event.getScore()<=0)throw "Native eligibility refused "+args.ID;
    if(event.m.Apprentice!=::NEVanillaAudit.find("apprentice"))throw "Native teacher selected a different actor";
    if(!::AgentBridge.withEvent(function(){return ::World.Events.fire(args.ID,false);}))throw "Native fire refused";
    return {Score=event.getScore(),Background=event.m.Apprentice.getBackground().getID()};
});
B.register("integration.repeat_scores",function(args){local rows=[];
    foreach(id in args.IDs){local event=::World.Events.getEvent(id);event.clear();event.update();rows.push({ID=id,Score=event.getScore()});}return rows;
});
B.register("integration.menu_reset",function(args){::AgentBridge.IsolateEvents=false;::AgentBridge.IsolateAI=false;return true;},"any");
