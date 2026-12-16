this.ne_ashen_oath <- this.inherit("scripts/items/weapons/greatsword", {
    m={},
    function create(){this.greatsword.create();this.m.ID="weapon.ne_ashen_oath";this.m.Name="The Ashen Oath";
        this.m.Condition=101;this.m.ConditionMax=101;
        this.m.IconLarge="weapons/melee/ne_ashen_oath.png";this.m.Icon="weapons/melee/ne_ashen_oath_70x70.png";this.m.ArmamentIcon="ne_ashen_oath_armament";
        this.m.Description="An unadorned greatsword whose history remembers a single master. Other hands wield an ordinary blade.";},
    function bindMaster(uid,name){if(typeof uid!="integer" || uid<1 || this.getFlags().has("NE070.MasterUID")
        || this.getFlags().get("NE070.StoryInstance")!=::NarrativeExpansion.ID+":ashen_oath")throw "The Ashen Oath cannot be rebound";
        this.getFlags().set("NE070.MasterUID",uid);this.getFlags().set("NE070.MasterName",name);},
    function owner(){return this.getContainer()==null ? null : this.getContainer().getActor();},
    function entitled(){local actor=this.owner();return ::NarrativeExpansion.Echoes.entitled(actor,this)
        && actor.getItems().getItemAtSlot(this.Const.ItemSlot.Mainhand)==this;},
    function balance(){local actor=this.owner(),effect=actor==null ? null : ::NarrativeExpansion.Echoes.effect(actor);
        return effect!=null && effect.m.InBattle ? effect.m.Config : ::NarrativeExpansion.SwordBalance.snapshot();},
    function onUpdateProperties(p){this.greatsword.onUpdateProperties(p);if(!this.entitled())return;local config=this.balance();if(!config.Enabled)return;
        p.DamageRegularMin+=config.OwnerDamageMin;p.DamageRegularMax+=config.OwnerDamageMax;p.DamageDirectAdd+=config.OwnerPenetration/100.0;p.Bravery+=config.OwnerResolve;},
    function installMasterSkills(){if(!this.entitled())return;local skills=this.owner().getSkills();
        if(!skills.hasSkill("effects.ne_echo"))skills.add(this.new("scripts/skills/effects/ne_echo_effect"));
        if(!skills.hasSkill("actives.ne_remembered_cut"))this.addSkill(this.new("scripts/skills/actives/ne_remembered_cut"));},
    function onEquip(){this.greatsword.onEquip();this.installMasterSkills();},
    function onUnequip(){local actor=this.owner();if(actor!=null)::NarrativeExpansion.Echoes.breakStance(actor);this.greatsword.onUnequip();},
    function onUse(skill){this.greatsword.onUse(skill);::NarrativeExpansion.Echoes.committed(skill,this);},
    function getTooltip(){local rows=this.greatsword.getTooltip(),flags=this.getFlags();
        if(flags.has("NE070.MasterUID"))rows.push({id=90,type="text",icon="ui/icons/special.png",text="Bound to "+flags.get("NE070.MasterName")+". "+(this.entitled() && this.balance().Enabled ? "Awake." : "Dormant.")});
        if(this.entitled() && this.balance().Enabled){local config=this.balance();
            foreach(row in rows)if(row.type=="text" && "icon" in row){
                if(row.icon=="ui/icons/regular_damage.png")row.text="Damage of [color="+this.Const.UI.Color.DamageValue+"]"+(this.m.RegularDamage+config.OwnerDamageMin)+"[/color] - [color="+this.Const.UI.Color.DamageValue+"]"+(this.m.RegularDamageMax+config.OwnerDamageMax)+"[/color]";
                else if(row.icon=="ui/icons/direct_damage.png")row.text="[color="+this.Const.UI.Color.DamageValue+"]"+(this.Math.floor((this.m.DirectDamageMult+this.m.DirectDamageAdd)*100)+config.OwnerPenetration)+"%[/color] of damage ignores armor";
            }
            rows.push({id=93,type="text",icon="ui/icons/bravery.png",text="+"+config.OwnerResolve+" Resolve"});}
        return rows;}
});
