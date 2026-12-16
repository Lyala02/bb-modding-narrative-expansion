this.ne_soul_memory_effect <- this.inherit("scripts/skills/skill",{
    m={Family="",Rank=0,Sources=""},
    function create(){this.m.ID="effects.ne_soul_memory";this.m.Type=this.Const.SkillType.StatusEffect;this.m.Order=this.Const.SkillOrder.VeryLast;
        this.m.IsActive=false;this.m.IsStacking=false;this.m.IsHidden=false;this.m.IsSerialized=false;},
    function configure(family,rank,sources){if(!(family in ::NarrativeExpansion.NinthLedger.Gifts) || rank<1 || rank>2)throw "Invalid soul memory";
        this.m.Family=family;this.m.Rank=rank;this.m.Sources=sources;this.m.ID="effects.ne_memory_"+family;
        this.m.Name=::NarrativeExpansion.NinthLedger.Gifts[family]+(rank==1 ? " I":" II");this.m.Icon="ui/skills/ne_memory_"+family+".png";
        this.m.Description="Remembered from "+sources+".";},
    function getTooltip(){local rank=this.m.Rank,rows=[{id=1,type="title",text=this.getName()},{id=2,type="description",text=this.getDescription()}];
        if(this.m.Family=="war")rows.push({id=3,type="text",icon="ui/icons/armor_damage.png",text="+"+(10*rank)+"%"});
        else if(this.m.Family=="hunt"){
            rows.push({id=3,type="text",icon="ui/icons/ranged_skill.png",text="+"+(5*rank)});
            rows.push({id=4,type="text",icon="ui/icons/initiative.png",text="+"+(5*rank)});}
        else if(this.m.Family=="labour")rows.push({id=3,type="text",icon="ui/icons/fatigue.png",text="+"+(2*rank)+" recovery / turn"});
        else if(this.m.Family=="counsel"){
            rows.push({id=3,type="text",icon="ui/icons/xp_received.png",text="+"+(10*rank)+"%"});
            rows.push({id=4,type="text",icon="ui/icons/bravery.png",text="+"+(5*rank)});}
        return rows;},
    function onUpdate(p){local rank=this.m.Rank;
        if(this.m.Family=="war")p.DamageArmorMult*=1.0+0.1*rank;
        else if(this.m.Family=="hunt"){p.RangedSkill+=5*rank;p.Initiative+=5*rank;}
        else if(this.m.Family=="labour")p.FatigueRecoveryRate+=2*rank;
        else if(this.m.Family=="counsel"){p.XPGainMult+=0.1*rank;p.Bravery+=5*rank;}
    }
});
