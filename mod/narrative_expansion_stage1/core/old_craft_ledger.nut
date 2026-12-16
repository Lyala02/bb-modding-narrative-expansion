// Finite chapter receipts, not a general wallet or quest engine.
::NarrativeExpansion.OldCraftLedger <- {
    Prefix="NE090.", Sources={toll=1,formula_a=2,formula_b=2,stillwater=3,letter=1},
    Recipes={experiment={Staters=2,Crowns=2000},wholeness={Staters=2,Crowns=2500},spring={Staters=2,Crowns=2500},renewal={Staters=3,Crowns=3500},apex={Staters=4,Crowns=6000}},
    function number(flags,key,maximum=2147483647){local v=flags.get(this.Prefix+key);if(v==null || v==false)return 0;
        if(typeof v!="integer" || v<0 || v>maximum)throw "Invalid Old Craft state: "+key;return v;},
    function has(flags,key){return flags.get(this.Prefix+key)==true;},
    function set(flags,key,value){if(["integer","bool","string"].find(typeof value)==null)throw "Old Craft state must be scalar";flags.set(this.Prefix+key,value);},
    function balance(flags){return this.number(flags,"Staters",9);},
    function grant(flags,source){if(!(source in this.Sources))throw "Unknown Stater source";
        if(this.has(flags,"Source."+source))return false;
        local next=this.balance(flags)+this.Sources[source];if(next>9)throw "Stater supply exceeds its chapter bound";
        this.set(flags,"Source."+source,true);this.set(flags,"Staters",next);return true;},
    function spend(flags,recipe,receipt){if(!(recipe in this.Recipes) || typeof receipt!="string" || receipt.len()==0 || receipt.len()>40)throw "Invalid Foundation commission";
        if(this.has(flags,"Spent."+receipt))return false;
        local cost=this.Recipes[recipe].Staters,balance=this.balance(flags);if(balance<cost)return false;
        this.set(flags,"Spent."+receipt,true);this.set(flags,"Staters",balance-cost);return true;},
    function trust(flags){return (this.has(flags,"DeliveredA") ? 1:0)+(this.has(flags,"DeliveredB") ? 1:0)+(this.has(flags,"AssistedHabitat") ? 1:0);},
    function bonuses(kind){if(kind=="wholeness")return [10,0,0];if(kind=="spring")return [0,15,10];if(kind=="renewal")return [20,10,0];if(kind=="apex")return [20,15,10];throw "Unknown Foundation treatment";},
    function combine(before,kind){local next=this.bonuses(kind);for(local i=0;i<3;i++)next[i]=before[i]>next[i] ? before[i]:next[i];return next;}
};
