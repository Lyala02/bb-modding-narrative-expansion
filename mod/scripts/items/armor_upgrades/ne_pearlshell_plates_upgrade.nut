this.ne_pearlshell_plates_upgrade <- this.inherit("scripts/items/armor_upgrades/armor_upgrade",{
    m={},function create(){this.armor_upgrade.create();this.m.ID="armor_upgrade.ne_pearlshell_plates";this.m.Name="Pearlshell Plates";
        this.m.Description="Pale layers cut from a Great Pearlshell that died long before your company was born. The White Retort's preparation makes the old shell hold beneath a blow.";this.m.ArmorDescription="Ancient pale shell plates cover the breast and shoulders.";
        this.m.Icon="armor_upgrades/ne_pearlshell_plates.png";this.m.IconLarge=this.m.Icon;this.m.OverlayIcon="armor_upgrades/ne_pearlshell_icon.png";this.m.OverlayIconLarge="armor_upgrades/ne_pearlshell_inventory.png";
        this.m.SpriteFront="ne_pearlshell_front";this.m.SpriteBack="ne_pearlshell_back";this.m.SpriteDamagedFront="ne_pearlshell_front_damaged";this.m.SpriteDamagedBack="ne_pearlshell_back_damaged";this.m.SpriteCorpseFront="ne_pearlshell_front_dead";this.m.SpriteCorpseBack="ne_pearlshell_back_dead";
        this.m.ConditionModifier=40;this.m.StaminaModifier=3;this.m.Value=3000;},
    function onBeforeDamageReceived(attacker,skill,hit,p){
        if(hit.BodyPart!=::Const.BodyPart.Body || attacker==null)return;
        local wearer=this.getArmor().getContainer().getActor();
        if(wearer!=null && attacker.getID()==wearer.getID())return;
        // A fully direct hit adds back whatever DamageReceivedDirectMult removes, so reduce the whole hit instead.
        if(("DamageDirect" in hit) && hit.DamageDirect>=1.0)p.DamageReceivedRegularMult*=0.8;
        else p.DamageReceivedDirectMult*=0.8;
    },
    function onArmorTooltip(rows){rows.push({id=26,type="text",icon="ui/icons/direct_damage.png",text="-20% armour-ignoring damage from other combatants' body hits"});},
    function getTooltip(){local rows=this.armor_upgrade.getTooltip();
        rows.push({id=23,type="text",icon="ui/icons/armor_body.png",text="+40"});
        rows.push({id=24,type="text",icon="ui/icons/fatigue.png",text="-3 maximum"});
        this.onArmorTooltip(rows);return rows;}
});
