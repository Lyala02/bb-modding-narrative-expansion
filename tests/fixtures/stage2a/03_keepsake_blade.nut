local N = ::NarrativeExpansion;
local C = N.Conditions;
local E = N.Effects;
N.Registry.register({
    ID = "event.ne_stage2a_keepsake_blade", StatePrefix = "NEStage2A.KeepsakeBlade", TestOnly = true,
    Title = "A Blade to Remember", Weight = 10,
    Text = "[img]gfx/ui/events/event_16.png[/img]You find an ordinary shortsword. The men suggest calling it Roadkeeper.",
    Conditions = [C.Once(), C.MinimumDay(2), C.Unpaused(), C.Travelling(), C.CompanyPresent()],
    Actors = [],
    function onChoice(ctx, choice) {
        if (choice == "Keep") {
            ctx.state.item(ctx.actors.blade).set("NEStage2A.Keepsake", true);
            ctx.log("CUSTOM_CHOICE item_history=true");
        }
    },
    Choices = [
        {
            ID = "Keep", Outcome = "kept", Label = "Keep it. Add Roadkeeper to the stash.",
            Text = "[img]gfx/ui/events/event_16.png[/img]The shortsword goes into your stash as Roadkeeper. Its name and story marker should survive saving, loading, and equipping it.",
            Close = "A useful keepsake.", Requires = [C.StashRoom()],
            Effects = [E.AddItem("blade", "scripts/items/weapons/shortsword"), E.RenameItem("blade", "Roadkeeper")]
        },
        {
            ID = "Leave", Outcome = "left", Label = "Leave the sword.",
            Text = "[img]gfx/ui/events/event_16.png[/img]You leave the blade where it lies.",
            Close = "Onward.", Requires = [], Effects = []
        }
    ]
});
