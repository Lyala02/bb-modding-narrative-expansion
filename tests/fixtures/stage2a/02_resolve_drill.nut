local N = ::NarrativeExpansion;
local C = N.Conditions;
local E = N.Effects;
N.Registry.register({
    ID = "event.ne_stage2a_resolve_drill", StatePrefix = "NEStage2A.ResolveDrill", TestOnly = true,
    Title = "A Hard Lesson", Weight = 10,
    Text = "[img]gfx/ui/events/event_16.png[/img]One brother volunteers for a hard lesson in keeping his nerve.",
    Conditions = [C.Once(), C.MinimumDay(2), C.Unpaused(), C.Travelling(), C.CompanyPresent(), C.HasActor("learner")],
    Actors = [{ID = "learner", function select(ctx) { return ctx.company.firstWithoutTrait("trait.ne_stage1_ruthless"); }}],
    function onEnter(ctx) { ctx.log("CUSTOM_ENTER actor=" + ctx.characters.name(ctx.actors.learner)); },
    Choices = [
        {
            ID = "Train", Outcome = "trained", Label = "Train him. Give him Ruthless (+5 Resolve).",
            Text = "[img]gfx/ui/events/event_16.png[/img]The brother learns to stand firm. Check his permanent Ruthless trait.",
            Close = "Lesson learned.", Requires = [C.HasActor("learner")],
            Effects = [E.AddTrait("learner", "trait.ne_stage1_ruthless", "scripts/skills/traits/ne_stage1_ruthless_trait"),
                E.CharacterFlag("learner", "NEStage2A.Drilled", true)]
        },
        {
            ID = "Skip", Outcome = "skipped", Label = "Skip the lesson.",
            Text = "[img]gfx/ui/events/event_16.png[/img]The company moves on without training.",
            Close = "Onward.", Requires = [], Effects = []
        }
    ]
});
