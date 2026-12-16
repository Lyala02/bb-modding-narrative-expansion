// Pure wage/song calculations; native callbacks and event prose stay elsewhere.
::NarrativeExpansion.CompanyLedger <- {
    function increment(wage,percent){
        if(["integer","float"].find(typeof wage)==null || !(wage>=0 && wage<=32767) || [0,10,20,30].find(percent)==null)throw "Invalid wage settlement";
        return ::Math.ceil(wage*percent/100.0).tointeger();
    },
    function bonus(wages){local sum=0.0;foreach(wage in wages){
        if(["integer","float"].find(typeof wage)==null || !(wage>0 && wage<=2147483647))throw "Invalid bonus wage";
        sum+=wage;if(sum>2147483647/5.0)throw "Bonus exceeds native crowns";
    }
    return ::Math.ceil(sum*5).tointeger();},
    function negotiation(percent,roll){
        if([0,10,20,30].find(percent)==null || typeof roll!="integer" || roll<0 || roll>99)throw "Invalid negotiation";
        return roll<({[0]=15,[10]=45,[20]=80,[30]=100})[percent];
    },
    function comparison(rows){
        local top=null,low=null;
        foreach(row in rows)if(row.Pay>0 && (top==null || row.Pay>top.Pay || (row.Pay==top.Pay && row.UID<top.UID)))top=row;
        if(top==null || top.Days<10)return null;
        foreach(row in rows)if(row.UID!=top.UID && row.Level==top.Level && row.Days>=10 && row.Pay>0 && top.Pay>row.Pay*2
            && (low==null || row.Pay<low.Pay || (row.Pay==low.Pay && row.UID<low.UID)))low=row;
        return low==null ? null:{High=top,Low=low};
    },
    function mood(result,deserters=false){return result=="victory" ? 0.15:(result=="retreat" && deserters ? 0.0:0.10);},
    function songChance(optimist,pessimist,insecure){local chance=80+(optimist?10:0)-(pessimist?10:0)-(insecure?15:0);
        return ::Math.max(50,::Math.min(90,chance));}
};
