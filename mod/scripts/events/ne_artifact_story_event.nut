this.ne_artifact_story_event <- this.inherit("scripts/events/event",{
    m={NEActors={},NEAKey="",NEAStage="",NEAAllowed={},NEAGeneration=0,NEAReceipt=null,NEALocation=null},
    function create(){this.m.ID="event.ne_artifact_story";this.m.Title="An old recovery";this.m.IsSpecial=true;this.m.Cooldown=0.0;
        foreach(id in ["Rumor","Investigation","Reward","Followup","Pending","Blocked","Closed","Done","Uncertain"])
            this.m.Screens.push({ID=id,Text="",Image="",List=[],Characters=[],Options=[],function start(event){::NarrativeExpansion.ArtifactStories.render(event,this);}});
    },
    function configure(key,stage){::NarrativeExpansion.ArtifactStories.configure(this,key,stage);},
    function onDetermineStartScreen(){return ::NarrativeExpansion.ArtifactStories.starting(this);},
    function onPrepare(){::NarrativeExpansion.ArtifactStories.prepare(this);},
    function buildText(text){return ::NarrativeExpansion.BB.literalText(this,text,{},this.event.buildText);},
    function onUpdateScore(){},function onPrepareVariables(vars){},function onClear(){this.m.NEAAllowed={};this.m.NEAReceipt=null;this.m.NEALocation=null;}
});
