::NarrativeExpansion.LastDue <- {
    ScarID = "trait.ne_hollowed",
    SpentFlag = "NE.LastDue.Spent",
    HealthLoss = 30,
    FatigueLoss = 30,
    ResolveLoss = 20,

    function penalties()
    {
        return "-" + this.HealthLoss + " max HP, -" + this.FatigueLoss + " max Fatigue and -" + this.ResolveLoss + " Resolve";
    },

    function costText()
    {
        return "The blade breaks even on a miss. The wielder becomes Hollowed (" + this.penalties() + "). The Great Restoration can lift the curse.";
    }
};
