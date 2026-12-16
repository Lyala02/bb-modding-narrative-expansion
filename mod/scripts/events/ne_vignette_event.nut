this.ne_vignette_event <- this.inherit("scripts/events/event",{
    m={NEVignette=null,NEActors=null},
    function create(){this.m.Cooldown=0.0;this.m.Screens=[];},
    function configure(def){this.m.NEVignette=def;this.m.ID=def.id;this.m.Title=def.title;this.m.NEActors={};},
    function onPrepare(){::NarrativeExpansion.VignetteRuntime.prepare(this);},
    function onUpdateScore(){this.m.Score=1;},function onPrepareVariables(vars){},
    // Authoring forbids native percent tokens: every role is already composed
    // and saved. A second template pass would interpret a player's name.
    function buildText(text){return text;},
    function onClear(){this.m.NEActors={};this.m.NESceneActors <- {};this.m.NESceneItems <- {};this.m.NESceneWorld <- null;this.m.NESceneEpoch <- null;}
});
