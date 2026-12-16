// Numeric copies of NE's four mundane lessons and nonmagical scars only.
this.ne_reflection_training_effect <- this.inherit("scripts/skills/skill",{
    m={Lessons=[]},
    function create(){this.m.ID="effects.ne_reflection_training";this.m.Type=::Const.SkillType.Special;this.m.Order=::Const.SkillOrder.VeryLast;this.m.IsHidden=true;this.m.IsActive=false;this.m.IsSerialized=false;},
    function eligible(actor,condition){
        if(condition=="always")return true;
        if(condition=="one_hand_empty_offhand"){
            local w=actor.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand),off=actor.getItems().getItemAtSlot(::Const.ItemSlot.Offhand);
            return w!=null && off==null && w.isItemType(::Const.Items.ItemType.OneHanded) && w.isItemType(::Const.Items.ItemType.MeleeWeapon);
        }
        if(condition=="formation" && actor.isPlacedOnMap()){
            local tile=actor.getTile();for(local i=0;i<6;i++)if(tile.hasNextTile(i)){
                local next=tile.getNextTile(i);if(!next.IsOccupiedByActor)continue;local other=next.getEntity();
                if(other.isAlive() && actor.isAlliedWith(other) && other.getFlags().get("NE080.Reflection")==true)return true;
            }
        }
        return false;
    },
    function onUpdate(p){local actor=this.getContainer().getActor();
        foreach(id in this.m.Lessons)foreach(effect in ::NarrativeExpansion.ReflectionLessons[id])if(this.eligible(actor,effect.Condition)){
            if(effect.Multiply)p[effect.Stat]*=effect.Value;else p[effect.Stat]+=effect.Value;
        }
    }
});
