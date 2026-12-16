// Reuse a vanilla stat/equipment/appearance baseline; keep a unique saved identity.
this.ne_stage1_roadside_stranger_background <- this.inherit("scripts/skills/backgrounds/vagabond_background", {
    m = {},
    function create() {
        this.vagabond_background.create();
        this.m.ID = "background.ne_stage1_roadside_stranger";
        this.m.Name = "Roadside Stranger";
        this.m.BackgroundDescription = "The company found him wounded beside the road and spent medicine to get him on his feet. He offered his hands in return. He still checks the ditches when the column passes a wreck, though he asks another man to come with him before climbing down.";
        this.m.HiringCost = 0;
        this.m.DailyCost = 6;
        this.m.GoodEnding = "%name% used his pay from the %companyname% to rent a room near a busy road. When a wounded traveller reached the door, he fetched the town barber and stayed to hear what the treatment would cost.";
        this.m.BadEnding = "%name% left the company with a blanket and a few coins sewn into it. He found work on the road again, but would no longer travel far enough ahead of a caravan to lose sight of its guards.";
    },
    function onBuildDescription() {
        return this.m.BackgroundDescription;
    }
});
