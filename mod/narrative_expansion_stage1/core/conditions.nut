::NarrativeExpansion.Conditions <- {
    function test(_reason, _matches) { return {Reason = _reason, matches = _matches}; },
    function MinimumDay(_day) { return this.test("before_minimum_day", function(ctx) { return ctx.world.day() >= _day; }); },
    function Travelling() { return this.test("not_travelling", function(ctx) { return ctx.world.travelling(); }); },
    function Unpaused() { return this.test("paused", function(ctx) { return !ctx.world.paused(); }); },
    function CompanyPresent() { return this.test("empty_roster", function(ctx) { return ctx.company.size() > 0; }); },
    function NotOrigin(_id) { return this.test("incompatible_origin", function(ctx) { return ctx.company.origin() != _id; }); },
    function Once() { return this.test("already_completed", function(ctx) { return !ctx.state.event.get("Completed"); }); },
    function Medicine(_amount) { return this.test("insufficient_medicine", function(ctx) { return ctx.company.medicine() >= _amount; }); },
    function RosterRoom() { return this.test("full_roster", function(ctx) { return ctx.company.rosterRoom(); }); },
    function HasActor(_key) { return this.test("missing_actor_" + _key, function(ctx) { return _key in ctx.actors && ctx.actors[_key] != null; }); },
    function StashRoom() { return this.test("full_stash", function(ctx) { return ctx.company.stashRoom(); }); },
    function Crowns(_amount) { return this.test("insufficient_crowns", function(ctx) { return ctx.reactions.money() >= _amount; }); },
    function DeedReaction(_actor,_kind) { return this.test("deed_reaction_unavailable", function(ctx) { return ctx.reactions.available(ctx,_actor,_kind); }); },
    function BackgroundAllowed(script) {return this.test("background_origin_unavailable",function(ctx){return ctx.backgrounds.allowed(script);});},
    function Coastal() {return this.test("not_near_coastal_settlement",function(ctx){return ctx.backgrounds.nearCoast();});},
    function TrainingEligible(id) {return this.test("training_unavailable",function(ctx){return ctx.techniques.available(ctx,id);});},
    function blockReason(_conditions, ctx) {
        foreach (condition in _conditions) if (!condition.matches(ctx)) return condition.Reason;
        return "eligible";
    }
};
