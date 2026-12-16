// Bounded named story instances. Native flags hold scalars and serialize normally.
::NarrativeExpansion.StoryLedger <- {
    IDs=["ashen_oath","last_tale","ninth_seat","posted_account","waystone_mark","later_oath"],Keys=["Stage","Status","Day","Recipient","RecipientName","Variation"],
    prefix=function(id){if(this.IDs.find(id)==null)throw "Unsupported persistent story";return "NE070."+id+".";},
    read=function(flags,id) {
        local prefix=this.prefix(id);
        if(!flags.has(prefix+"Stage"))return {Stage="discovery",Status="waiting",Day=0,Recipient=0,RecipientName="",Variation="unknown"};
        local row={};foreach(key in this.Keys){if(!flags.has(prefix+key))throw "Incomplete persistent story";row[key] <- flags.get(prefix+key);}
        if(typeof row.Stage!="string" || row.Stage.len()>24 || ["waiting","executing","interrupted","success","failure","abandoned","lost"].find(row.Status)==null
            || typeof row.Day!="integer" || row.Day<0 || typeof row.Recipient!="integer" || row.Recipient<0
            || typeof row.RecipientName!="string" || row.RecipientName.len()>80 || typeof row.Variation!="string" || row.Variation.len()>24)throw "Invalid persistent story";
        return row;
    },
    write=function(flags,id,row){local prefix=this.prefix(id);foreach(key in this.Keys)flags.set(prefix+key,row[key]);},
    eligible=function(row,chain,day,flags=null){
        local epilogue=chain.ID=="last_tale" && chain.Stage=="aftermath";
        local done="NE070.Event.last_tale.aftermath.Completed";
        if(epilogue && flags!=null && flags.has(done) && flags.get(done)==true)return false;
        local terminal=(epilogue || ("Repeat" in chain && chain.Repeat)) && row.Stage=="aftermath"
            && ["success","failure","abandoned","lost"].find(row.Status)!=null;
        return (row.Status=="waiting" || terminal) && row.Stage==chain.Stage && day>=row.Day+chain.DelayDays;},
    begin=function(flags,chain,day){local row=this.read(flags,chain.ID);if(!this.eligible(row,chain,day,flags))return false;
        row.Status="executing";this.write(flags,chain.ID,row);return true;},
    finish=function(flags,chain,transition,day){local row=this.read(flags,chain.ID);
        if(row.Status!="executing")throw "Story choice was not committed";
        row.Stage=transition.Stage;row.Status=transition.Status;row.Day=day;this.write(flags,chain.ID,row);},
    interrupt=function(flags,id){local row=this.read(flags,id);if(row.Status=="executing"){row.Status="interrupted";this.write(flags,id,row);}},
    postpone=function(flags,chain,day){local row=this.read(flags,chain.ID);
        if(!this.eligible(row,chain,day,flags))return false;row.Day=day+1;this.write(flags,chain.ID,row);return true;}
};
