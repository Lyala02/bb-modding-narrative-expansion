// Pack state is independent of event completion and earned actor ownership.
::NarrativeExpansion.Packs <- {
    Names=["Stories","Backgrounds","Techniques"],
    Requested={Stories=true,Backgrounds=true,Techniques=true},
    Applied={Stories=true,Backgrounds=true,Techniques=true},
    Pending=false,
    function valid(pack){return typeof pack=="string" && this.Names.find(pack)!=null;},
    function enabled(pack){if(!this.valid(pack))throw "Unknown narrative pack";return this.Applied[pack];},
    function request(pack,value){
        if(!this.valid(pack) || typeof value!="bool")throw "Invalid narrative pack setting";
        this.Requested[pack]=value;
        if(pack!="Techniques")this.Applied[pack]=value;
        this.Pending=this.Requested.Techniques!=this.Applied.Techniques;
    },
    function settle(){
        local changed=this.Applied.Techniques!=this.Requested.Techniques;
        this.Applied.Techniques=this.Requested.Techniques;this.Pending=false;return changed;
    },
    function snapshot(){return {Stories=this.Applied.Stories,Backgrounds=this.Applied.Backgrounds,Techniques=this.Applied.Techniques,Pending=this.Pending};}
};
