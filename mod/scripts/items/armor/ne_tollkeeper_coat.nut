this.ne_tollkeeper_coat <- this.inherit("scripts/items/armor/mail_shirt",{
    m={},
    function create(){this.mail_shirt.create();this.m.ID="armor.body.ne_tollkeeper_coat";this.m.Name="The Tollkeeper's Coat";
        this.m.Description="Sound mail sewn beneath a weathered leather coat. Its seamstress remembered an order which its new owner never placed.";
        this.m.Condition=143;this.m.ConditionMax=143;this.m.Value=750;this.m.IconLarge="armor/ne_tollkeeper_coat.png";this.m.Icon="armor/ne_tollkeeper_coat_70x70.png";
    }
    function updateVariant(){this.m.Sprite="ne_tollkeeper_body";this.m.SpriteDamaged="ne_tollkeeper_body_damaged";this.m.SpriteCorpse="ne_tollkeeper_body_dead";
        this.m.IconLarge="armor/ne_tollkeeper_coat.png";this.m.Icon="armor/ne_tollkeeper_coat_70x70.png";
    }
});
