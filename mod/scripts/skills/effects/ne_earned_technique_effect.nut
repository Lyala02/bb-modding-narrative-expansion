this.ne_earned_technique_effect <- this.inherit("scripts/skills/skill",{
    m={Owned=null},
    function create(){
        this.m.ID="effects.ne_earned_technique";this.m.Name="Earned Technique";this.m.Description="Instruction earned on the road.";
        this.m.Type=this.Const.SkillType.Special;this.m.Order=this.Const.SkillOrder.VeryLast;this.m.IsActive=false;
        this.m.IsStacking=false;this.m.IsHidden=false;this.m.IsSerialized=false;
    },
    function configure(row){
        local def=::NarrativeExpansion.TechniqueLedger.definition(row.ID);if(def==null || row.Status!="earned")throw "Invalid earned technique effect";
        this.m.Owned={ID=row.ID,Status=row.Status,Day=row.Day,Source=row.Source,TeacherUID=row.TeacherUID};
        this.m.Name=def.Name;this.m.Icon=def.Icon;
        this.m.Description=(row.ID=="shield_drill" ? "Knock Back" : "Aimed Shot")+": -"+def.Reduction+" base Fatigue cost.";
    },
    function getTooltip(){return [{id=1,type="title",text=this.getName()},{id=2,type="text",icon="ui/icons/fatigue.png",text=this.getDescription()}];},
    function onAfterUpdate(properties){
        // MSU resets derived costs before every recomputation. Never edit base
        // templates or multipliers; displayed and actual use the same native cost.
        foreach(skill in this.getContainer().query(this.Const.SkillType.Active,true,true)){
            local reduction=::NarrativeExpansion.TechniqueLedger.reduction(this.m.Owned,skill.getID(),true);
            if(reduction>0)skill.m.FatigueCost=this.Math.max(0,skill.m.FatigueCost-reduction);
        }
    }
});
