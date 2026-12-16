this.ne_foundation_preparation_item <- this.inherit("scripts/items/item",{
    m={},function create(){this.item.create();this.m.ID="misc.ne_foundation_preparation";this.m.Name="Sealed Foundation Preparation";
        this.m.Description="A thick glass bottle sealed at the White Retort. The old man could promise a powerful restoration, but not which part of the body would remember first.";
        this.m.Icon="consumables/ne_foundation_experiment.png";this.m.SlotType=::Const.ItemSlot.None;this.m.ItemType=::Const.Items.ItemType.Usable;this.m.IsUsable=true;this.m.IsAllowedInBag=false;this.m.Value=0;},
    function configure(kind,source,hidden=false){this.getFlags().set("NE090.Result",kind);this.getFlags().set("NE090.Source",source);this.getFlags().set("NE090.Hidden",hidden);},
    function getName(){if(this.getFlags().get("NE090.Hidden")==true)return this.m.Name;
        local k=this.getFlags().get("NE090.Result");return k=="wholeness" ? "Wholeness":k=="spring" ? "Second Spring":"Deep Renewal";},
    function getIcon(){return this.getFlags().get("NE090.Hidden")==true ? this.m.Icon:"consumables/ne_foundation_"+this.getFlags().get("NE090.Result")+".png";},
    function getTooltip(){local hidden=this.getFlags().get("NE090.Hidden")==true,k=this.getFlags().get("NE090.Result");
        local description=hidden ? this.m.Description:"A restorative preparation from the White Retort.";
        local rows=[{id=1,type="title",text=this.getName()},{id=2,type="description",text=description},{id=3,type="image",image=this.getIcon()}];
        if(!hidden){
            if(k=="spring"){
                rows.push({id=20,type="text",icon="ui/icons/fatigue.png",text="+15 maximum"});
                rows.push({id=21,type="text",icon="ui/icons/initiative.png",text="+10"});
                rows.push({id=22,type="text",icon="ui/icons/warning.png",text="Removes Old, including its Resolve and reserve benefits."});
            }else{
                rows.push({id=20,type="text",icon="ui/icons/health.png",text=(k=="wholeness" ? "+10":"+20")+" maximum"});
                if(k!="wholeness")rows.push({id=21,type="text",icon="ui/icons/fatigue.png",text="+10 maximum"});
                rows.push({id=22,type="text",icon="ui/icons/health.png",text=k=="wholeness" ? "Heals and removes all injuries.":"Heals the recipient."});
            }
        }
        rows.push({id=4,type="text",icon="ui/icons/special.png",text="World map. Permanent; strongest bonus per attribute, no stacking. Unavailable or redundant treatment is not consumed."});return rows;},
    function onUse(bro,item=null){return ::NarrativeExpansion.OldCraftTreatments.use(this,bro);}
});
