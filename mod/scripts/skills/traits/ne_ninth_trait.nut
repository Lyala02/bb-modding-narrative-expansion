this.ne_ninth_trait <- this.inherit("scripts/skills/traits/character_trait",{
    m={},
    function create(){this.character_trait.create();this.m.ID="trait.ne_ninth";this.m.Name="The Ninth";
        this.m.Icon="ui/traits/ne_ninth.png";this.m.Description="Eight companions live behind his eyes. Inherited trades awaken at levels 4 and 8. Eight Keep Watch and Lend a Heartbeat need no weapon.";
        this.m.IsSerialized=false;}
});
