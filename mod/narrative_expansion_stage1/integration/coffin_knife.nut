local N = ::NarrativeExpansion;

local function isKnifeBlow(killer, skill)
{
    if (killer == null || skill == null) return false;
    local id = skill.getID();
    if (id != "actives.stab" && id != "actives.puncture") return false;

    local S = ::NarrativeExpansion.SceneSafety;
    local knife = S.unwrap(skill.getItem());
    return knife != null && knife.getID() == "weapon.ne_coffin_knife"
        && knife == S.unwrap(killer.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand));
}

local function hookCorpse(q)
{
    q.m.NECoffinKnifeDeath <- false;

    q.onDeath = @(__original) function(killer, skill, tile, fatality)
    {
        local previous = this.m.NECoffinKnifeDeath;
        local ordinary = !("IsResurrectingOnFatality" in this.m) || !this.m.IsResurrectingOnFatality;
        local mark = ordinary && fatality != ::Const.FatalityType.Unconscious && isKnifeBlow(killer, skill);
        if (!mark && !previous) return __original(killer, skill, tile, fatality);

        this.m.NECoffinKnifeDeath = mark;
        try {
            local result = __original(killer, skill, tile, fatality);
            this.m.NECoffinKnifeDeath = previous;
            return result;
        } catch (error) {
            this.m.NECoffinKnifeDeath = previous;
            throw error;
        }
    };

    q.generateCorpse = @(__original) function(tile, fatality, killer)
    {
        local corpse = __original(tile, fatality, killer);
        if (corpse != null && this.m.NECoffinKnifeDeath)
        {
            corpse.IsResurrectable = false;
            corpse.NECoffinKnifeBuried <- true;
        }
        return corpse;
    };
}

N.MH.hook("scripts/entity/tactical/human", hookCorpse);
N.MH.hook("scripts/entity/tactical/enemies/zombie", hookCorpse);
N.MH.hook("scripts/entity/tactical/tactical_entity_manager", function(q) {
    q.onResurrect = @(__original) function(corpse, force = false)
    {
        // A Wiederganger or an Undead Scourge victim may already have a
        // resurrection queued when its corpse is generated.
        if ("NECoffinKnifeBuried" in corpse && corpse.NECoffinKnifeBuried) return null;
        return __original(corpse, force);
    };
});
