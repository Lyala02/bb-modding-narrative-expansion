// One technical consumer event, deliberately outside the JSON migration fixtures.
local N=::NarrativeExpansion, C=N.Conditions;
N.Registry.register({
    ID="event.ne_dossier_echo",StatePrefix="NE.DossierEcho",TestOnly=true,
    Title="A Remembered Kindness",Weight=10,
    Text="[img]gfx/ui/events/event_16.png[/img]Anselm remembers the day the company helped him. His dossier holds the memory.",
    Conditions=[C.Once(),C.MinimumDay(2),C.Unpaused(),C.Travelling(),C.CompanyPresent(),C.HasActor("witness")],
    Actors=[{ID="witness",function select(ctx){return ctx.dossier.firstWithNarrative("event.ne_stage1_stranger_by_the_road","Help");}}],
    function onEnter(ctx){ctx.log("DOSSIER_QUERY matched=true actor="+ctx.characters.name(ctx.actors.witness));},
    Choices=[{ID="Remember",Outcome="remembered",Label="Read the memory.",
        Text="[img]gfx/ui/events/event_16.png[/img]This event required the rescue recorded in Anselm's dossier. No stats or equipment change.",
        Close="Keep moving.",Requires=[],Effects=[]}]
});
