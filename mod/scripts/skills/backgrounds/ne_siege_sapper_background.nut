// Miner rolls, talents and equipment; Wedgework changes derived attack properties.
this.ne_siege_sapper_background <- this.inherit("scripts/skills/backgrounds/miner_background",{
    m={},
    function create(){
        this.miner_background.create();this.m.ID="background.ne_siege_sapper";this.m.Name="Siege Sapper";
        this.m.Icon="ui/backgrounds/ne_siege_sapper.png";this.m.HiringCost=450;this.m.DailyCost=12;
        this.m.BackgroundDescription="He knows how timber takes a load and where iron must bite. His last gallery fell before the work was finished. He offers the same hands that helped build it, without claiming that this makes them innocent.";
        this.m.GoodEnding="%name% left the %companyname% to shore up other men's bad workmanship. He was slower to promise that a brace would hold, and more willing to stand beneath it while it was tested.";
        this.m.BadEnding="When the %companyname% broke apart, %name% found work below ground again. He kept his own wedges and asked to see the timber before agreeing a wage.";
    },
    function onBuildDescription(){return this.m.BackgroundDescription;},
    function onUpdate(p){this.miner_background.onUpdate(p);p.Initiative-=5;},
    function onAnySkillUsed(skill,target,p){
        if(skill==null || !skill.isAttack() || skill.isRanged() || !skill.m.IsWeaponSkill
            || skill.isType(::Const.SkillType.DamageOverTime))return;
        local item=::NarrativeExpansion.SceneSafety.unwrap(skill.getItem());
        if(item!=null && item.isItemType(::Const.Items.ItemType.Weapon)
            && item.isWeaponType(::Const.Items.WeaponType.Axe | ::Const.Items.WeaponType.Hammer))p.DamageArmorMult*=1.10;
    },
    function getTooltip(){local rows=this.miner_background.getTooltip();rows.push({id=21,type="text",icon="ui/icons/initiative.png",
        text="Axes / hammers: +10% direct melee armour damage. -5 Initiative."});return rows;}
});
