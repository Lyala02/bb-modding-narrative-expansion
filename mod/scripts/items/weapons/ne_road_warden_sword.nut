this.ne_road_warden_sword <- this.inherit("scripts/items/weapons/arming_sword",{
    m={},
    function create(){this.arming_sword.create();this.m.ID="weapon.ne_road_warden_sword";this.m.Name="The Road Warden's Sword";
        this.m.Description="A well-balanced arming sword recovered from a grave bearing the wrong name. Its plain guard has been polished by several generations of hands.";
        this.m.RegularDamage+=5;this.m.RegularDamageMax+=5;this.m.Condition+=20;this.m.ConditionMax+=20;this.m.Value=1550;
        this.m.IconLarge="weapons/melee/ne_road_warden_sword.png";this.m.Icon="weapons/melee/ne_road_warden_sword_70x70.png";this.m.ArmamentIcon="ne_road_warden_armament";
    }
});
