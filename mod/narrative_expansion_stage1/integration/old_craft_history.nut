// Optional history only. No synthetic DCD provider, IDs or rewards when absent.
local N=::NarrativeExpansion;
N.OldCraftHistory <- {
    function api(){return ::NarrativeExpansion.HasDossier ? ::NarrativeExpansion.Extension:null;},
    function outcome(key,title,text){local id=::NarrativeExpansion.ID;
        return {Event=id+":old_craft",Choice=id+":"+key,Instance=id+":"+key,Title=title,Text=text,Participants=[],Item=""};},
    function ready(bro,key,title,text){local api=this.api();if(api==null)return true;
        local handle=api.capture(bro);return handle!=null && api.resolve(handle)==bro && api.canRecordOutcomes(handle,[this.outcome(key,title,text)]);},
    function record(bro,key,title,text,award=null){local api=this.api();if(api==null)return;
        local h=api.capture(bro),o=this.outcome(key,title,text);if(h==null || api.resolve(h)!=bro)throw "Old Craft history subject changed";
        if(!api.recordOutcome(h,o)){local found=false;foreach(row in api.getOutcomes(h))if(row.Outcome.Instance==o.Instance && row.Outcome.Choice==o.Choice)found=true;
            if(!found)throw "Old Craft Chronicle unavailable";}
        if(award!=null){local proof=o.Instance+"|"+o.Event+"|"+o.Choice;
            api.awardStoryDistinction(h,::NarrativeExpansion.ID+":"+award,proof);}
    }
};
if(N.HasDossier){
    local supportsSymbol="registerMilestoneSymbol" in N.Extension && N.Extension.hasCapability("milestone_symbol_icons_v1");
    foreach(row in [
        {ID="made_whole",Name="Made Whole",Title="the Restored",Tier="Legendary",Inset=13,Description="Had a lasting bodily injury restored through the Old Craft."},
        {ID="remembered_form",Name="The Remembered Form",Title="the Recalled",Tier="Mythical",Inset=13,Description="Underwent the Great Restoration at the White Retort."},
        {ID="stillwater_keeper",Name="Keeper of Stillwater",Title="of Stillwater",Tier="Renowned",Inset=12,Description="Helped return the host fish to the surviving Great Pearlshell basin."}
    ]) {
        local id=N.ID+":"+row.ID;
        N.Extension.registerStoryDistinction(id,{Name=row.Name,Description=row.Description,Flavor="What happened before was not undone.",Icon="ui/skills/ne_"+row.ID+".png",Tier=row.Tier,Hidden=false,Title=row.Title,Benefit="An earned remembrance; no additional combat bonus."});
        if(supportsSymbol)N.Extension.registerMilestoneSymbol(id,{Tier=row.Tier,Inset=row.Inset});
    }
}
