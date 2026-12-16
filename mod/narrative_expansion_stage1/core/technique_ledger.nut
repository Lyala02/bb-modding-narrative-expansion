// Scalar native actor flags own NE rewards; no DCD reward ledger is touched.
::NarrativeExpansion.TechniqueLedger <- {
    Prefix="NE.Technique.",Version=1,
    Definitions={
        shield_drill={Name="Shield Drill",Skill="actives.knock_back",Reduction=3,Icon="skills/active_10.png",Source="The Shield and the Door",Receipt="NE.060.shield_and_door"},
        bow_routine={Name="Bow Routine",Skill="actives.aimed_shot",Reduction=2,Icon="skills/active_18.png",Source="Ten Breaths Before the Shot",Receipt="NE.060.ten_breaths_before_shot"}
    },
    function definition(id){return typeof id=="string" && id in this.Definitions ? this.Definitions[id] : null;},
    function validSource(id,teacher,source){
        return typeof teacher=="integer" && teacher>=1 && teacher<=2147483647
            && typeof source=="string" && source=="mod_narrative_expansion_stage1:"+id;
    },
    function read(flags){
        local version=flags.get(this.Prefix+"Version"),id=flags.get(this.Prefix+"ID"),status=flags.get(this.Prefix+"Status");
        if(version==false){if(id!=false || status!=false)throw "Incomplete NE technique ownership";return null;}
        if(typeof version!="integer" || version!=this.Version)throw "Unsupported NE technique ledger version";
        if(["started","interrupted","earned"].find(status)==null || this.definition(id)==null)throw "Malformed NE technique ownership";
        local day=flags.get(this.Prefix+"Day"),teacher=flags.get(this.Prefix+"TeacherUID"),source=flags.get(this.Prefix+"Source"),enabled=flags.get(this.Prefix+"PresentationEnabled");
        if(typeof day!="integer" || day<1 || !this.validSource(id,teacher,source) || typeof enabled!="bool")throw "Malformed NE technique source";
        return {ID=id,Status=status,Day=day,TeacherUID=teacher,Source=source,PresentationEnabled=enabled};
    },
    function begin(flags,id,day,teacher,source){
        if(this.read(flags)!=null || this.definition(id)==null || typeof day!="integer" || day<1
            || !this.validSource(id,teacher,source))
            throw "Invalid or repeated NE technique award";
        // Completion is terminal before any external effect can run.
        flags.set(this.Prefix+"ID",id);flags.set(this.Prefix+"Day",day);flags.set(this.Prefix+"TeacherUID",teacher);
        flags.set(this.Prefix+"Source",source);flags.set(this.Prefix+"PresentationEnabled",false);flags.set(this.Prefix+"Status","started");flags.set(this.Prefix+"Version",this.Version);
    },
    function finish(flags){local row=this.read(flags);if(row==null || row.Status!="started")throw "NE technique award is not pending";flags.set(this.Prefix+"Status","earned");},
    function interrupt(flags){local row=this.read(flags);if(row!=null && row.Status=="started")flags.set(this.Prefix+"Status","interrupted");},
    function reduction(row,skill,enabled){
        if(!enabled || row==null || row.Status!="earned")return 0;
        local def=this.definition(row.ID);return def!=null && def.Skill==skill ? def.Reduction : 0;
    }
};
