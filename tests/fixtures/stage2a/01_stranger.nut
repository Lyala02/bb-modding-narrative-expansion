local N = ::NarrativeExpansion;
local C = N.Conditions;
local E = N.Effects;
N.Registry.register({
    ID = "event.ne_stage1_stranger_by_the_road", StatePrefix = "NEStage1.Stranger",
    Title = "The Stranger by the Road", Weight = 30,
    Text = "[img]gfx/ui/events/event_16.png[/img]A wounded traveller sits beside the road. He has no weapon and little left to sell. He asks for medicine, offering to join the company in return.",
    Conditions = [C.Once(), C.MinimumDay(2), C.Unpaused(), C.Travelling(), C.CompanyPresent(), C.NotOrigin("scenario.manhunters")],
    Actors = [{ID = "robber", function select(ctx) { return ctx.company.firstWithoutTrait("trait.ne_stage1_ruthless", true); }}],
    Choices = [
        {
            ID = "Help", Outcome = "helped", Label = "Help him. Spend 2 medicine and recruit him.",
            Text = "[img]gfx/ui/events/event_16.png[/img]You clean and bind the traveller's wounds. He introduces himself as Anselm. By evening he can walk again, and he takes a place in the company.",
            Close = "Welcome to the company.", Requires = [C.Medicine(2), C.RosterRoom()],
            Effects = [E.SpendMedicine(2), E.Recruit("stranger", "ne_stage1_roadside_stranger_background", "Anselm", "the Roadside Stranger"),
                E.CharacterFlag("stranger", "NEStage1.Rescued", true)]
        },
        {
            ID = "Rob", Outcome = "robbed", Label = "Rob him. Take 150 crowns.",
            Text = "[img]gfx/ui/events/event_16.png[/img]A brother takes the traveller's last pouch of crowns. The man curses the company as you leave. The robber seems colder, and more certain of himself.",
            Close = "Keep moving.", Requires = [C.HasActor("robber")],
            Effects = [E.AddCrowns(150), E.AddTrait("robber", "trait.ne_stage1_ruthless", "scripts/skills/traits/ne_stage1_ruthless_trait"),
                E.CharacterFlag("robber", "NEStage1.RobbedStranger", true)]
        },
        {
            ID = "Leave", Outcome = "left", Label = "Leave him and continue travelling.",
            Text = "[img]gfx/ui/events/event_16.png[/img]The company walks on. The stranger remains beside the road. You gain and lose nothing.",
            Close = "Onward.", Requires = [], Effects = []
        }
    ]
});
