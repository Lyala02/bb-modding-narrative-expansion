this.ne_old_craft_event <- this.inherit("scripts/events/event",{
    m={OCMode="road",OCLocation=null,OCGeneration=0,OCCurrent="",OCAllowed={},NEActors={}},
    function create(){this.m.ID="event.ne_old_craft_road";this.m.Title="The Old Craft";this.m.Cooldown=7.0*::World.getTime().SecondsPerDay;
        foreach(id,row in ::NarrativeExpansion.OldCraftText.Screens)this.m.Screens.push({ID=id,Text="",Image="",List=[],Characters=[],Options=[],
            function start(event){::NarrativeExpansion.OldCraft.start(event,this);}});},
    function configure(mode){this.m.OCMode=mode;this.m.IsSpecial=mode=="enter";this.m.ID=mode=="enter" ? "event.ne_old_craft_enter":"event.ne_old_craft_road";},
    function onPrepare(){::NarrativeExpansion.OldCraft.prepare(this);
        if(this.m.OCMode=="enter" && "Director" in ::NarrativeExpansion)::NarrativeExpansion.Director.explicit(this.getID());},
    function onDetermineStartScreen(){return ::NarrativeExpansion.OldCraft.starting(this);},
    function onUpdateScore(){if(this.m.OCMode=="road" && ::NarrativeExpansion.OldCraft.road()!=null)this.m.Score=12;},
    function onPrepareVariables(vars){},
    function buildText(text){return ::NarrativeExpansion.BB.literalText(this,text,::NarrativeExpansion.OldCraft.displayValues(this),this.event.buildText);},
    function onClear(){if(this.m.OCLocation!=null)this.m.OCLocation.setVisited(false);this.m.OCGeneration++;}
});
