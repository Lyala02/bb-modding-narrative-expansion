// Exactly five ordinary native registrations; chosen stories keep their native screens/effects.
this.ne_story_gateway <- this.inherit("scripts/events/event",{
    m={NEBucket=""},
    function create(){this.m.Cooldown=0.0;this.m.Screens=[];},
    function configure(bucket){this.m.NEBucket=bucket;this.m.ID="event.ne_gateway_"+bucket;this.m.Title="On the road";},
    function onUpdateScore(){this.m.Score=::NarrativeExpansion.Director.score(this.m.NEBucket,::World.Events);},
    function fire() {
        local N=::NarrativeExpansion,flags=::World.Flags,epoch=N.SceneSafety.Epoch,event=null,pending=N.Director.pending();
        try {
            event=N.Director.take(this.m.NEBucket,::World.Events);
            if(event==null)throw "eligibility changed before presentation";
            // Retain ordinary admission thresholds when the concrete event takes ownership.
            event.m.Score=this.m.Score;::World.Events.m.ActiveEvent=event;event.fire();
            if(flags!=::World.Flags || epoch!=N.SceneSafety.Epoch)return;
            if(event.m.ActiveScreen==null)throw "story prepared no screen";
        }catch(error) {
            local message=error.tostring();if(message.len()>1024)message=message.slice(0,1024);
            N.BB.log("GATEWAY_ABORTED bucket="+this.m.NEBucket+" reason="+message);
            // A failed callback may have replaced the campaign. It cannot modify its replacement.
            if(flags!=::World.Flags || epoch!=N.SceneSafety.Epoch)return;
            if(event!=null)try{event.clear();}catch(clearError){N.BB.log("GATEWAY_CLEAR_FAILED "+clearError);}
            if(flags!=::World.Flags || epoch!=N.SceneSafety.Epoch)return;
            local id=N.Director.pending();
            if(id!=null && (event!=null && id==event.getID() || event==null && pending==null)) {
                if(flags.get("NE010.Status")!="completed")flags.set("NE010.Status",flags.get("NE010.Status")=="started" ? "interrupted":"abandoned");
                flags.set("NE010.PendingID",false);
            }
            N.Director.LastFailure=message;::World.Events.m.ActiveEvent=this;
            this.m.Screens=[{ID="A",Text="The conversation cannot continue.",Image="",List=[],Characters=[],
                Options=[{Text="Back to the road.",function getResult(event){return 0;}}],function start(event){}}];
            this.setScreen(this.getScreen("A"));return;
        }
    },
    function onClear(){}
});
