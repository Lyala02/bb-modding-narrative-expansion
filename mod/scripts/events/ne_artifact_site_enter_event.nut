this.ne_artifact_site_enter_event <- this.inherit("scripts/events/event",{
    m={NEActors={},NEAKey="",NEAStage="",NEAAllowed={},NEAGeneration=0,NEAReceipt=null,NEALocation=null},
    function create(){this.m.ID="event.ne_artifact_site_enter";this.m.Title="An occupied relic site";this.m.IsSpecial=true;this.m.Cooldown=0.0;
        foreach(id in ["Approach","Victory","Defeat","Reward","Pending","Blocked","Closed","Done","Uncertain"])
            this.m.Screens.push({ID=id,Text="",Image="",List=[],Characters=[],Options=[],function start(event){
                if(this.ID=="Victory" || this.ID=="Defeat")::NarrativeExpansion.ArtifactStories.prepare(event,true);
                ::NarrativeExpansion.ArtifactStories.render(event,this);
            }});
    },
    function onDetermineStartScreen(){return ::NarrativeExpansion.ArtifactStories.starting(this,true);},
    function onPrepare(){::NarrativeExpansion.ArtifactStories.prepare(this,true);this.m.Title=::NarrativeExpansion.ArtifactStories.definition(this.m.NEAKey).site_name;},
    function buildText(text){return ::NarrativeExpansion.BB.literalText(this,text,{},this.event.buildText);},
    function onUpdateScore(){},function onPrepareVariables(vars){},function onClear(){this.m.NEAAllowed={};this.m.NEAReceipt=null;this.m.NEALocation=null;}
});
