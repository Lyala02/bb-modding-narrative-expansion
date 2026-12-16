this.ne_last_yew_aimed_shot <- this.inherit("scripts/skills/actives/aimed_shot",{
    m={},
    function onAfterUpdate(properties){
        // Native update rebuilds range from the item on every pass. Applying
        // this after delegation gives one extra Aimed tile without accumulation.
        this.aimed_shot.onAfterUpdate(properties);
        local item=this.getItem();
        if(item!=null && item.getID()=="weapon.ne_last_yew")this.m.MaxRange+=1;
    }
});
