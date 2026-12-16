// Plain calculations and bounded counters; no World, actors or UI dependency.
::NarrativeExpansion.SceneLedger <- {
    Bounds={Hitpoints=[45,100],Bravery=[30,100],Stamina=[80,150],Initiative=[70,160],MeleeSkill=[40,100],RangedSkill=[25,95],MeleeDefense=[0,40],RangedDefense=[0,40]},
    function integer(flags,key,fallback=0){local value=flags.get(key);if(value==null || value==false)return fallback;
        if(typeof value!="integer" || value<0 || value>2147483647)throw "Invalid scene counter: "+key;return value;},
    function spaced(flags,key,day,gap){local previous=flags.get(key);return previous==null || previous==false || (typeof previous=="integer" && day-previous>=gap);},
    function available(flags,prefix,schedule,day){
        local count=this.integer(flags,prefix+"Count");
        if(flags.get(prefix+"Pending")==true)return count>=1 && count<=schedule.maximum_occurrences;
        if(day<schedule.minimum_day || count>=schedule.maximum_occurrences)return false;
        if(!this.spaced(flags,prefix+"ShownDay",day,schedule.cooldown_days) || !this.spaced(flags,"NE.Scenes.Last",day,3)
            || !this.spaced(flags,"NE.Scenes."+schedule.family,day,schedule.family=="company" ? 6:12))return false;
        return !("competition" in schedule && schedule.competition) || this.spaced(flags,"NE.Scenes.Competition",day,20);
    },
    function score(stats,weights){local score=0.0;foreach(key,weight in weights){local range=this.Bounds[key],normal=(stats[key]-range[0])*100.0/(range[1]-range[0]);
        if(normal<0)normal=0;if(normal>100)normal=100;score+=normal*weight/100.0;}return score;},
    function contest(stats,weights,roll){return this.score(stats,weights)*0.7+roll*0.3;},
    function succeeds(stats,weights,difficulty,roll){local chance=50+this.score(stats,weights)-difficulty;if(chance<15)chance=15;if(chance>85)chance=85;return roll<chance;}
};
