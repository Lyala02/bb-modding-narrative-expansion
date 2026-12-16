this.ne_third_witness_enter_event <- this.inherit("scripts/events/event",{
    m={NEActors={},NEReceiptScreen=null},
    function create(){
        this.m.ID="event.ne_third_witness_enter";this.m.Title="House of the Third Witness";this.m.IsSpecial=true;
        this.m.Cooldown=999999.0*::World.getTime().SecondsPerDay;
        foreach(id,definition in ::NarrativeExpansion.MirrorText.Screens){
            local screen={ID=id,Text="",Image="",List=[],Characters=[],Options=[],
                function start(event){event.startMirrorScreen(this);}};
            this.m.Screens.push(screen);
        }
    },
    function onDetermineStartScreen(){local N=::NarrativeExpansion,status=N.MirrorLedger.status(::World.Flags);
        if(status=="victory")return N.MirrorRewards.pending() ? "Rewards":"Exhausted";
        if(status!="unspent")return "Exhausted";
        return N.Mirror.available() ? "Approach":"Blocked";
    },
    function startMirrorScreen(screen){local N=::NarrativeExpansion,data=N.MirrorText,definition=data.Screens[screen.ID],p=N.MirrorLedger.Prefix,flags=::World.Flags;
        // A native postcombat screen is a fresh world operation, not a stale
        // precombat closure. Its durable participants are read from the ledger.
        this.m.NEActors={};this.m.NELiteralNames <- {};N.SceneSafety.capture(this);N.SceneSafety.checkCampaign(this);
        local prose=(screen.ID=="Joined" || screen.ID=="Declined") && flags.get(p+"Helm")!=true ? definition.PendingHelmText:definition.Text;
        screen.Text="[img]"+data.Art[definition.Art]+"[/img]"+prose;screen.Options=[];
        if(screen.ID=="Victory" || screen.ID=="Defeat")N.Mirror.aftermath(this,screen,screen.ID=="Victory");
        if(screen.ID=="Blocked")screen.Text+="\n\nReturn after day 100 with at least eight deployed brothers, no active contract, guests or escort, and the company free to act.";
        if(screen.ID=="Rewards" || screen.ID=="Pending"){
            if(flags.get(p+"Recruit")!=true && flags.get(p+"RecruitDeclined")!=true)screen.Text+="\n\nKonrad waits beside the third frame.";
            if(flags.get(p+"Helm")!=true)screen.Text+="\n\nThe closed helm remains on the bench.";
        }
        if(this.m.NEReceiptScreen!=null && this.m.NEReceiptScreen.ID==screen.ID){screen.List.extend(this.m.NEReceiptScreen.List);screen.Characters.extend(this.m.NEReceiptScreen.Characters);}
        foreach(option in definition.Options){
            if(["Hire","HelmOnly"].find(option.ID)!=null && (flags.get(p+"Recruit")==true || flags.get(p+"RecruitDeclined")==true))continue;
            if(option.ID=="Hire" && (::World.getPlayerRoster().getSize()>=::World.Assets.getBrothersMax() || !N.Backgrounds.allowed("ne_uncounted_background")))continue;
            if(option.ID=="ClaimHelm" && (flags.get(p+"Helm")==true || flags.get(p+"Recruit")!=true && flags.get(p+"RecruitDeclined")!=true))continue;
            local id=option.ID;screen.Options.push({Text=option.Label,ID=id,function getResult(event){return event.mirrorChoice(this.ID);}});
        }
    },
    function mirrorChoice(id){local N=::NarrativeExpansion;N.SceneSafety.checkCampaign(this);
        if(id=="Prepare")return "Confirm";
        if(id=="Fight")return N.Mirror.begin(this);
        local result={ID="",List=[],Characters=[]};
        if(id=="Hire"){N.MirrorRewards.hire(this,result);result.ID="Joined";this.m.NEReceiptScreen=result;return "Joined";}
        if(id=="HelmOnly"){N.MirrorRewards.decline(this,result);result.ID="Declined";this.m.NEReceiptScreen=result;return "Declined";}
        if(id=="ClaimHelm"){local delivered=N.MirrorRewards.claimHelm(this,result);result.ID=delivered ? "Claimed":"Pending";this.m.NEReceiptScreen=result;return result.ID;}
        if(id=="Later")return "Pending";
        if(::World.State.getLastLocation()!=null)::World.State.getLastLocation().setVisited(false);
        return 0;
    },
    function buildText(text){return ::NarrativeExpansion.BB.literalText(this,text,"NELiteralNames" in this.m ? this.m.NELiteralNames:{},this.event.buildText);},
    function onUpdateScore(){},function onPrepare(){this.m.NEActors={};this.m.NEReceiptScreen=null;::NarrativeExpansion.SceneSafety.capture(this);
        if("Director" in ::NarrativeExpansion)::NarrativeExpansion.Director.explicit(this.getID());},function onPrepareVariables(vars){},function onClear(){this.m.NELiteralNames <- {};}
});
