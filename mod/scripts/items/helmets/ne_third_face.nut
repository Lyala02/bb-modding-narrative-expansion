this.ne_third_face <- this.inherit("scripts/items/helmets/full_helm",{
    m={},
    function create(){this.full_helm.create();this.m.ID="armor.head.ne_third_face";this.m.Name="The Third Face";
        this.m.Description="A closed iron helm found by the third frame. The narrow slit is not quite where the eye expects it. Whatever else the house kept, the metal is sound.";
        this.m.Condition=360.0;this.m.ConditionMax=360.0;this.m.StaminaModifier=-12;this.m.Vision=-2;this.m.Value=10000;this.m.IsDroppedAsLoot=true;this.m.ReplaceSprite=true;this.updateVariant();},
    function updateVariant(){this.m.Icon="helmets/ne_third_face.png";this.m.IconLarge="helmets/ne_third_face.png";this.m.Sprite="ne_third_face";this.m.SpriteDamaged="ne_third_face_damaged";this.m.SpriteCorpse="ne_third_face_dead";}
});
