// Pure scheduling rules. Native flags are an injected scalar store, not a new codec.
::NarrativeExpansion.DirectorRules <- {
    Prefix="NE010.", Maximum=2147483647,
    function integer(flags,key,fallback=0) {
        local value=flags.get(this.Prefix+key);
        if(value==null || typeof value=="bool" && value==false)return fallback;
        if(typeof value!="integer" || value<0 || value>this.Maximum)throw "Invalid director counter: "+key;
        return value;
    },
    function spaced(flags,key,day,gap) {
        local value=flags.get(this.Prefix+key);
        if(value==null || typeof value=="bool" && value==false)return true;
        if(typeof value!="integer" || value<0 || value>day)throw "Invalid director date: "+key;
        return day-value>=gap;
    },
    function weight(meta,day,chainDay,penalty=1) {
        local value=::NarrativeExpansion.DirectorContent.Rarities[meta.rarity];
        if(meta.bucket=="continuation" && chainDay!=null) {
            local late=day-chainDay-meta.preferred_after_days;
            if(late>0){local tiers=1+late/meta.urgency_step_days;if(tiers>4)tiers=4;value*=1+tiers;}
        }
        return value/penalty<1 ? 1:value/penalty;
    },
    function gateway(bucket,frequency,vignetteFrequency,urgent=false) {
        local points=::NarrativeExpansion.DirectorContent.Buckets[bucket].score;
        if(frequency=="low")points=(points+1)/2;
        else if(frequency=="high")points*=2;
        if(bucket=="vignette") {
            if(vignetteFrequency=="sparse")points=(points+1)/2;
            else if(vignetteFrequency=="frequent")points*=2;
        }
        if(urgent && bucket=="continuation") {
            local stage=typeof urgent=="integer" ? urgent:1;
            if(stage<1 || stage>5)throw "Invalid continuation urgency";
            points*=4;
            for(local i=0;i<stage;i++)points*=2;
        }
        return points>400 ? 400:points;
    },
    function urgency(meta,day,start) {
        if(meta.bucket!="continuation" || start==null)return 0;
        local earliest="earliest_after_days" in meta ? meta.earliest_after_days:meta.preferred_after_days;
        if(day<start+earliest)return 0;
        local window=meta.preferred_after_days-earliest;if(window<1)window=1;
        local stage=1+(day-start-earliest)*4/window;return stage>5 ? 5:stage;
    },
    function quiet(length,minimum) {return length=="long" ? minimum+3:length=="chain" ? minimum+2:minimum;},
    function cappedPenalty(value){return value>24 ? 24:value;},
    function roll(rows,pick) {
        if(typeof pick!="integer" || pick<1)throw "Invalid director draw";
        foreach(row in rows){if(pick<=row.Weight)return row;pick-=row.Weight;}
        throw "Director draw exceeds eligible weights";
    }
};
