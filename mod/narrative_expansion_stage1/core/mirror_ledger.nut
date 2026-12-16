// One campaign encounter. Only bounded primitive receipts enter the save.
::NarrativeExpansion.MirrorLedger <- {
    Prefix="NE080.Mirror.",
    function status(flags){
        if(!flags.has(this.Prefix+"Status"))return "unspent";
        local value=flags.get(this.Prefix+"Status");
        if(["committed","victory","defeat"].find(value)==null)throw "Invalid mirror encounter state";
        return value;
    },
    function freeze(flags,rows,day){
        if(this.status(flags)!="unspent" || rows.len()<8 || rows.len()>16)throw "Invalid mirror commitment";
        local seen={};foreach(row in rows){
            if(typeof row.UID!="integer" || row.UID<1 || typeof row.Name!="string" || row.Name.len()>80 || row.UID in seen)throw "Invalid reflected company identity";
            seen[row.UID] <- true;
        }
        foreach(i,row in rows){flags.set(this.Prefix+"UID"+i,row.UID);flags.set(this.Prefix+"Name"+i,row.Name);}
        flags.set(this.Prefix+"Count",rows.len());flags.set(this.Prefix+"Day",day);flags.set(this.Prefix+"Status","committed");
    },
    function participants(flags){local n=flags.get(this.Prefix+"Count"),rows=[];
        if(typeof n!="integer" || n<8 || n>16)throw "Invalid mirror participant receipt";
        for(local i=0;i<n;i++)rows.push({UID=flags.get(this.Prefix+"UID"+i),Name=flags.get(this.Prefix+"Name"+i)});
        return rows;
    },
    function finish(flags,won){local status=this.status(flags),next=won ? "victory":"defeat";
        if(status==next)return false;
        if(status!="committed")throw "Mirror result has no native battle commitment";
        flags.set(this.Prefix+"Status",next);return true;
    },
    function peers(rows,uid,living=null){local ordered=[],out=[];
        if(living!=null)foreach(row in rows)if(!(row.UID in living))ordered.push(row);
        foreach(row in rows)if(living==null || row.UID in living)ordered.push(row);
        foreach(row in ordered)if(row.UID!=uid && out.len()<8)out.push({UID=row.UID,Name=row.Name,Role="participant"});return out;
    }
};
