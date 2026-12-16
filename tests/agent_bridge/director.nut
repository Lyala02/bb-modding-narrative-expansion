// Disposable consumer plugin. Normal mod packages never include this file.
::NEDirectorAudit <- {
    function test(callback){local N=::NarrativeExpansion,previous=N.TestMode;N.TestMode=true;
        try{local result=callback();N.TestMode=previous;return result;}catch(e){N.TestMode=previous;throw e;}
    },
    function actor(){local rows=::NarrativeExpansion.VignetteRuntime.brothers();rows.sort(@(a,b)a.getID()<b.getID() ? -1:1);if(rows.len()<2)throw "Need two native actors";
        local flags=::World.Flags;
        if(flags.get("NE010.Prepared")=="event.ne_vignette_quiet_work") {
            local uid=flags.get("NE010.ActorUID.0");
            foreach(b in rows)if(b.getFlags().get("NE010.ParticipantUID")==uid)return b;
            throw "Saved rest participant is unavailable";
        }
        return rows[0];},
    function snapshot(){local N=::NarrativeExpansion,b=this.actor(),pending=N.Director.inspectPending(),people=[];
        if(pending!=null)foreach(p in pending.Participants)people.push({Role=p.Role,UID=p.UID});
        return {Version=N.Version,DCD=N.HasDossier,Day=::World.getTime().Days.tointeger(),Pending=pending==null ? null:
            {ID=pending.ID,Body=pending.Body,Composition=pending.Composition,Context=pending.Context,Status=pending.Status,Participants=people},
            Count=::World.Flags.get("NE010.Count.event.ne_vignette_quiet_work"),RestUntil=b.getFlags().get("NE010.RestedUntil"),
            RestSkill=b.getSkills().hasSkill("effects.ne_vignette_rested"),
            Recovery=b.getCurrentProperties().FatigueRecoveryRate,Name=b.getNameOnly(),ActorUID=b.getFlags().get("NE010.ParticipantUID")};
    }
};
local B=::AgentBridge,A=::NEDirectorAudit;
B.register("director.environment",function(args){local mode=::Settings.getVideoMode();return {
    Video={Fullscreen=mode.Fullscreen,Borderless=mode.Borderless,Width=mode.Width,Height=mode.Height},
    Audio={Master=::Settings.getSoundVolume(::Const.Sound.Channel.Master),Music=::Settings.getSoundVolume(::Const.Sound.Channel.Music),
        Effects=::Settings.getSoundVolume(::Const.Sound.Channel.Effects),Ambience=::Settings.getSoundVolume(::Const.Sound.Channel.Ambience)}};},"any");
B.register("director.setup",function(args){
    ::AgentBridge.IsolateAI=true;::AgentBridge.IsolateEvents=true;
    local b=::NEDirectorAudit.actor();if(!b.getSkills().hasSkill("trait.dexterous"))b.getSkills().add(::new("scripts/skills/traits/dexterous_trait"));
    ::World.Assets.addMoney(10000);
    for(local i=0;i<4;i++)if(::World.Assets.getStash().hasEmptySlot())::World.Assets.getStash().add(::new("scripts/items/supplies/bread_item"));
    ::World.Assets.updateFood();::AgentBridge.waitDay(5);return {Fixture="Dexterous trait, supply buffer and accelerated calendar; AI/events isolated",TargetDay=5};
});
B.register("director.pool",function(args){local N=::NarrativeExpansion,gateways=[],legacy=[];
    foreach(e in ::World.Events.m.Events){local id=e.getID();if(id.find("event.ne_gateway_")==0)gateways.push(id);else if(id in N.Director.Index)legacy.push(id);}
    local before=::World.Events.m.Events.len();if(N.HasDossier)::World.Events.getEvent("event.ne_stage1_stranger_by_the_road");
    return {Gateways=gateways,DirectStoryCompetitors=legacy,PoolSizeBefore=before,PoolSizeAfter=::World.Events.m.Events.len(),
        Version=N.Version,TestMode=N.TestMode,DCD=N.HasDossier,GatewayFailure=N.Director.LastFailure,HistoricalVignette=N.Director.explain("event.ne_vignette_short_account").Reason};
});
B.register("director.benchmark",function(args){return ::NEDirectorAudit.test(function(){
    local N=::NarrativeExpansion,D=N.Director,oldRows=D.Buckets.vignette,oldMap=D.Vignettes,results=[];
    try{
        if(!("Size" in args) || [50,500,5000].find(args.Size)==null)throw "Expected a declared native scale";
        foreach(size in [args.Size]) {
            local rows=[],map=clone oldMap,source=D.Index["event.ne_vignette_quiet_work"],def=oldMap[source.id];
            for(local i=0;i<size;i++){local m=clone source;m.id="fixture_director_"+i;rows.push(m);local v=clone def;v.id=m.id;map[m.id] <- v;}
            D.Buckets.vignette=rows;D.Vignettes=map;
            local start=::Time.getRealTimeF(),score=D.score("vignette",::World.Events),scoreSeconds=::Time.getRealTimeF()-start;
            local result=D.debugBenchmark("vignette",3);result.GatewayScore <- score;result.ScoreSeconds <- scoreSeconds;results.push(result);
        }
        D.Buckets.vignette=oldRows;D.Vignettes=oldMap;return results;
    }catch(e){D.Buckets.vignette=oldRows;D.Vignettes=oldMap;throw e;}
});});
B.register("director.capacity",function(args){return ::NEDirectorAudit.test(function(){
    local N=::NarrativeExpansion,D=N.Director,V=N.VignetteRuntime,A=::World.Assets,original=A.m.ArmorParts,money=A.getMoney(),flags=::World.Flags,epoch=N.SceneSafety.Epoch;
    local limit=::Const.Difficulty.MaxResources[A.getEconomicDifficulty()].ArmorParts+A.m.ArmorPartsMaxAdditional;
    local id="event.ne_vignette_small_purchase",e=::new("scripts/events/ne_vignette_event");D.reserve(D.Index[id]);e.configure(D.Vignettes[id]);V.prepare(e);
    try {
        A.m.ArmorParts=limit;local full=false;try{V.preflight(e,e.m.NEVignette.choices[0]);}catch(error){full=true;}
        A.m.ArmorParts=limit-0.25;local fractional=false;try{V.preflight(e,e.m.NEVignette.choices[0]);}catch(error){fractional=true;}
        A.m.ArmorParts=limit-1;V.preflight(e,e.m.NEVignette.choices[0]);N.SceneSafety.checkCampaign(e);
        if(!full || !fractional || A.getMoney()!=money || flags.get("NE010.Status")!="prepared")throw "Native resource capacity refusal failed";
        V.choose(e,0,e.m.NEVignette.choices[0],{List=[]});
        if(A.m.ArmorParts!=limit || A.getMoney()!=money-20 || flags.get("NE010.Status")!="completed")throw "Native purchase delivery failed";
        V.choose(e,0,e.m.NEVignette.choices[0],{List=[]});
        if(A.m.ArmorParts!=limit || A.getMoney()!=money-20)throw "Native purchase replayed";
        A.m.ArmorParts=original;flags.set("NE010.PendingID",false);D.debugClearCooldowns();
        return {FullRefused=full,FractionalRefused=fractional,ExactRoomAccepted=true,MoneyUnchanged=true,NativeCapacity=limit,PaidExactlyOnce=true,GainDelivered=true};
    }catch(error){if(flags==::World.Flags && epoch==N.SceneSafety.Epoch)A.m.ArmorParts=original;throw error;}
});});
B.register("director.prepare",function(args){return ::NEDirectorAudit.test(function(){
    local N=::NarrativeExpansion,D=N.Director,id="event.ne_vignette_quiet_work";D.debugClearCooldowns();
    D.reserve(D.Index[id]);local event=::new("scripts/events/ne_vignette_event");event.configure(D.Vignettes[id]);
    N.VignetteRuntime.prepare(event);return ::NEDirectorAudit.snapshot();
});});
B.register("director.expire",function(args){::AgentBridge.waitDay(::World.getTime().Days.tointeger()+1);return true;});
B.register("director.open",function(args){return ::NEDirectorAudit.test(function(){return ::AgentBridge.withEvent(function(){return ::NarrativeExpansion.Director.debugForceStory("event.ne_vignette_quiet_work");});});});
B.register("director.snapshot",function(args){return ::NEDirectorAudit.snapshot();},"owned");
B.register("director.repeat",function(args){local e=::World.Events.m.ActiveEvent;
    if(e==null || e.getID()!="event.ne_vignette_quiet_work")throw "Expected owned rest result";
    local before=::NEDirectorAudit.snapshot();::NarrativeExpansion.VignetteRuntime.choose(e,1,e.m.NEVignette.choices[1],{List=[]});
    return {Before=before,After=::NEDirectorAudit.snapshot()};
},"owned");
