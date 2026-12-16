// PRIVATE trusted dev.eval body. Compile/test before freezing into a future run.
// Native clocks advance normally. Never write virtual time, proof dates or rows.
if("NE011ClockFixture" in getroottable())return {Installed=true,AlreadyInstalled=true,Version=1};
local B=::AgentBridge;
if(!("technical.night" in B.Actions) || !("technical.advance" in B.Actions))throw "Technical fixture actions required";
::NE011ClockFixture <- {
    Active=null,Last=null,Serial=0,
    function clock(){local t=::World.getTime();return {Day=t.Days.tointeger(),Hour=t.Hours,Night=!t.IsDaytime,
        Virtual=::Time.getVirtualTimeF(),Real=::Time.getRealTimeF(),SecondsPerDay=t.SecondsPerDay};},
    function owns(f){local B=::AgentBridge;return B.owned() && B.Mode=="world" && B.Epoch==f.Epoch
        && B.unwrap(::World.State)==f.State && ::World.Flags==f.Flags && ::World.Assets.getName()==f.Company;},
    function plain(f,status,reason=null){return {ID=f.ID,Status=status,Reason=reason,Mode=f.Mode,TargetDay=f.TargetDay,MaximumDay=f.MaximumDay,
        FirstKillDay=f.ProofDay,Start=f.Start,Latest=f.Latest,Pulses=f.Pulses,MaximumSpeed=f.MaximumSpeed,
        Scope="EXPLICIT ACCELERATED CALENDAR FIXTURE; native dates/proof untouched; real-clock pulses; no natural pacing claim"};},
    function finish(f,status,reason=null){
        if(this.owns(f)){local w=f.State;w.setPause(true);w.setLastWorldSpeedMult(::Const.World.SpeedSettings.NormalMult);}
        this.Last=this.plain(f,status,reason);this.Active=null;
    },
    function firstKill(){local a=::NETechnicalAudit,b=a.actor(a.Killer);return ::Dossier.getEligibility(b,"first_lifetime_kill");},
    function pulse(id){
        local f=this.Active;if(f==null || f.ID!=id)return;
        if(!this.owns(f)){this.finish(f,"failed","World owner or epoch changed; no stale-world pause attempted");return;}
        try{
            f.Pulses++;local now=this.clock();f.Latest=now;
            if(now.Day<f.Start.Day || now.Virtual<f.Start.Virtual){this.finish(f,"failed","Native clock moved backward");return;}
            if(now.Day>f.MaximumDay){this.finish(f,"failed","Native calendar exceeded the admitted day bound; no dates rewritten");return;}
            if(now.Real-f.Start.Real>2400.0){this.finish(f,"failed","Bounded native real-clock wait expired");return;}
            if(f.ProofDay!=null){local proof=this.firstKill();
                if(proof==null || !proof.Observed || proof.Day!=f.ProofDay || now.Day-proof.Day>3){
                    this.finish(f,"failed","Actual first-kill proof is no longer within three days");return;}}
            if((f.Mode=="night" && now.Night) || (f.Mode=="day" && now.Day>=f.TargetDay)){
                this.finish(f,"passed");return;}
            // Existing menu/event ownership must not be unpaused by a timer.
            if(!::AgentBridge.ready()){this.finish(f,"failed","World ceased to be idle during calendar fixture");return;}
            ::NETechnicalAudit.supply();
            local distance=f.Mode=="day" ? f.TargetDay-now.Day:0;
            local speed=distance>10 ? 32.0 : distance>3 ? 4.0 : ::Const.World.SpeedSettings.NormalMult;
            if(speed>f.MaximumSpeed)f.MaximumSpeed=speed;
            // setPause(false) immediately applies LastWorldSpeedMult. Clear a
            // prior accelerated speed BEFORE unpausing, not in a later job.
            local w=f.State;w.setPause(true);w.setLastWorldSpeedMult(speed);w.setAutoPause(false);w.setPause(false);
            ::Time.scheduleEvent(::TimeUnit.Real,100,function(tag){::NE011ClockFixture.pulse(tag);},id);
        }catch(error){this.finish(f,"failed","Private clock fixture exception: "+error);}
    },
    function start(mode,args){
        local B=::AgentBridge;if(!B.ready() || this.Active!=null)throw "Idle world with no active clock fixture required";
        if(B.Index!=B.Jobs.len() || B.WorldStep!=null || B.TacticalStep!=null)throw "Complete existing native jobs before bounded timing";
        local w=B.unwrap(::World.State),start=this.clock(),target=null,maximum=null,proof=null;
        if(w.m.MinWorldSpeedMult>::Const.World.SpeedSettings.NormalMult)throw "Normal native minimum world speed required";
        if(mode=="day"){
            if(!("Day" in args) || typeof args.Day!="integer" || args.Day<start.Day || args.Day>500)throw "Bounded target day required";
            target=args.Day;maximum=target;
        }else maximum=start.Day+1;
        if("MaximumDay" in args){if(typeof args.MaximumDay!="integer" || args.MaximumDay<start.Day || args.MaximumDay>maximum)throw "MaximumDay must tighten the bounded target";maximum=args.MaximumDay;}
        if("FirstKill" in args && args.FirstKill){
            if(mode!="night")throw "Fresh first-kill guard is a night-scene fixture only";
            local fact=this.firstKill();if(fact==null || !fact.Observed || fact.Day==null || start.Day-fact.Day>3)throw "A genuine recent first-kill proof is required";
            proof=fact.Day;maximum=::Math.min(maximum,proof+3).tointeger();
        }
        w.setPause(true);w.setLastWorldSpeedMult(::Const.World.SpeedSettings.NormalMult);
        this.Serial++;local f={ID=this.Serial,Mode=mode,TargetDay=target,MaximumDay=maximum,ProofDay=proof,
            Start=start,Latest=start,Pulses=0,MaximumSpeed=0.0,Epoch=B.Epoch,State=w,Flags=::World.Flags,Company=::World.Assets.getName()};
        this.Active=f;this.Last=null;
        if(mode=="day")::World.Assets.addMoney(100000);
        this.pulse(f.ID);return {Requested=true,ID=f.ID,Mode=mode,TargetDay=target,MaximumDay=maximum,FirstKillDay=proof};
    },
    function status(){return this.Active==null ? this.Last:this.plain(this.Active,"pending");}
};
B.Actions["technical.night"].Fn=function(args){return ::NE011ClockFixture.start("night",args);};
B.Actions["technical.advance"].Fn=function(args){return ::NE011ClockFixture.start("day",args);};
B.register("timing011.status",function(args){return ::NE011ClockFixture.status();},"owned");
B.register("timing011.cancel",function(args){local T=::NE011ClockFixture,f=T.Active;if(f!=null){if(!("ID" in args) || args.ID!=f.ID)throw "Exact pending clock fixture ID required";T.finish(f,"failed","Explicit operator cancellation; native dates untouched");}
    return T.status();},"owned");
return {Installed=true,Version=1,Commands=["technical.night","technical.advance","timing011.status","timing011.cancel"],
    Scope="Private real-clock calendar wrapper only; no production change, historical date rewrite or guaranteed native acceptance"};
