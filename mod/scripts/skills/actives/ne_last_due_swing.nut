this.ne_last_due_swing <- this.inherit("scripts/skills/actives/swing", {
    m = { Paying = false },

    function create()
    {
        this.swing.create();
        this.m.ID = "actives.ne_last_due_swing";
        this.m.Description = "Swing at one enemy.";
        this.m.IsAOE = false;
        this.m.IsTargetingActor = true;
    },

    function onTargetSelected(tile)
    {
        this.skill.onTargetSelected(tile);
    },

    function getTooltip()
    {
        local rows = this.getDefaultTooltip();
        rows.push({id = 90, type = "text", icon = "ui/icons/special.png", text = ::NarrativeExpansion.LastDue.costText()});
        return rows;
    },

    function isUsable()
    {
        local safety = ::NarrativeExpansion.SceneSafety;
        local sword = safety.unwrap(this.getItem());
        if (sword == null || sword.isSpent()) return false;
        local skills = safety.unwrap(this.getContainer());
        local actor = skills == null ? null : safety.unwrap(skills.getActor());
        return actor != null && safety.unwrap(actor.getItems().getItemAtSlot(this.Const.ItemSlot.Mainhand)) == sword
            && this.skill.isUsable();
    },

    function use(tile, forFree = false)
    {
        if (tile == null || forFree || this.m.Paying || !this.isUsable()) return false;
        this.m.Paying = true;
        local result = false;
        try { result = this.skill.use(tile, false); }
        catch (error) { this.m.Paying = false; throw error; }
        this.m.Paying = false;
        return result;
    },

    function finishSwing(user, sword)
    {
        local ne = ::NarrativeExpansion;
        if (ne.SceneSafety.unwrap(sword.getContainer()) != null) sword.removeSelf();
        if (user.isAlive() && !user.isDying() && !user.getSkills().hasSkill(ne.LastDue.ScarID))
        {
            user.getSkills().add(this.new("scripts/skills/traits/ne_hollowed_trait"));
            user.setDirty(true);
        }
    },

    function onUse(actor, tile)
    {
        if (!this.m.Paying || !this.isUsable()) return false;
        local ne = ::NarrativeExpansion;
        local user = ne.SceneSafety.unwrap(actor);
        local sword = ne.SceneSafety.unwrap(this.getItem());
        local target = tile.getEntity();
        sword.getFlags().set(ne.LastDue.SpentFlag, true);
        local hit = false;
        try
        {
            this.spawnAttackEffect(tile, this.Const.Tactical.AttackEffectSwing);
            hit = this.attackEntity(user, target);
        }
        catch (error) { this.finishSwing(user, sword); throw error; }
        this.finishSwing(user, sword);
        return hit;
    }
});
