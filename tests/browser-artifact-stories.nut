// Actual production screen text/options/literal boundary. Every World/DCD edge
// comes from the explicit acquisition harness, whose semantic run is separate.
local root=vargv[0];
::ArtifactHarnessArgs <- [root,vargv[1]];
dofile(root+"/tests/012-artifact-stories-harness.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/battle_brothers.nut");
// The partial-delivery preview uses the real caught-error path. Native logging
// is another explicit browser-export edge; no game log or game is involved.
::logInfo <- function(text){};
function quoted(value){local out="\"";for(local i=0;i<value.len();i++){local c=value.slice(i,i+1);out+=c=="\\" ? "\\\\":c=="\"" ? "\\\"":c=="\n" ? "\\n":c=="\r" ? "\\r":c=="\t" ? "\\t":c;}return out+"\"";}
function json(value){
    local t=typeof value;
    if(t=="null")return "null";
    if(t=="string")return quoted(value);
    if(t=="bool" || t=="integer" || t=="float")return value.tostring();
    local out=[],join=function(rows,l,r){local s=l;foreach(i,row in rows)s+=(i ? ",":"")+row;return s+r;};
    if(t=="array"){foreach(v in value)out.push(json(v));return join(out,"[","]");}
    if(t=="table"){foreach(k,v in value)out.push(quoted(k)+":"+json(v));return join(out,"{","}");}
    throw "Plain browser values only";
}
local N=::NarrativeExpansion,A=N.ArtifactStories,rows=[],literalChecks=0;
foreach(def in N.ArtifactStoryContent.Rows){
    local profiles=["Rumor","Investigation","Approach","Victory","Defeat","Reward","FullStash","NoSurvivor","Blocked","Pending","Uncertain","Closed",
        "PendingSettlement","CompanyBusy","RecordsUnavailable","RecordsCapacity","PlacedReceipt","WithdrawReceipt"];
    if("followup" in def)profiles.push("Followup");
    foreach(stage in profiles){
        reset();local e=null,screenID=stage;
        if(["Reward","FullStash","NoSurvivor","Victory","PendingSettlement","CompanyBusy","RecordsUnavailable","RecordsCapacity"].find(stage)!=null){
            e=toVictory(def.key);
            if(stage=="Victory" || stage=="PendingSettlement")::AF.Day--;
            if(stage=="FullStash")::AF.Full=true;
            if(stage=="CompanyBusy")::AF.ContractActive=true;
            if(stage=="RecordsUnavailable")::AF.CaptureUnknown=true;
            if(stage=="RecordsCapacity")::AF.Capacity=false;
            if(stage=="NoSurvivor"){
                foreach(b in ::AF.Roster)b.Alive=false;
                ::AF.Roster=[actor(99)];e=event(def.key,"reward");
            }
            screenID=stage=="Victory" ? "Victory":stage=="PendingSettlement" ? "Pending":"Reward";
        }
        else if(stage=="Followup"){e=toVictory(def.key);A.claim(e,def.key);::AF.Day+=7;e=event(def.key,"followup");}
        else if(stage=="Approach")e=toSite(def.key);
        else if(stage=="Blocked"){e=toSite(def.key);::AF.ContractActive=true;}
        else if(stage=="Closed"){e=toSite(def.key);A.close(e,def.key,"declined");}
        else if(stage=="Pending" || stage=="PlacedReceipt"){
            A.change(A.capture(),def.key,"rumor");::AF.Day++;e=event(def.key,"investigation");
            local choice={ID="Investigation",Text="",List=[],Characters=[],Options=[]};A.render(e,choice);
            ::AF.CanPlace=stage!="Pending";screenID=A.choose(e,"Place",e.m.NEAGeneration);
        }
        else if(stage=="WithdrawReceipt"){
            e=toSite(def.key);local choice={ID="Approach",Text="",List=[],Characters=[],Options=[]};A.render(e,choice);screenID=A.choose(e,"Withdraw",e.m.NEAGeneration);
        }
        else if(stage=="Uncertain"){
            e=toVictory(def.key);local choice={ID="Reward",Text="",List=[],Characters=[],Options=[]};A.render(e,choice);
            ::AF.InsertFault="after";screenID=A.choose(e,"Keep",e.m.NEAGeneration);
        }
        else if(stage=="Defeat"){e=toSite(def.key);A.combat(e,def.key);::AF.Result=3;A.nativeBattleEnded(::Tactical.State);::Tactical.State=null;}
        else {
            if(stage=="Investigation")A.change(A.capture(),def.key,"rumor",{Day=::AF.Day-1});
            e=event(def.key,stage=="Investigation" ? "investigation":"rumor");
        }
        // All visible strings are passed through the same literal boundary as
        // the production native event. No format token exists in this schema.
        local screen={ID=screenID,Text="",List=[],Characters=[],Options=[]},writes=::World.Flags.Writes;A.render(e,screen);
        local prompt=N.BB.literalText(e,screen.Text,{},function(text){return text;});
        if(prompt!=screen.Text || ::World.Flags.Writes!=writes)throw "Artifact presentation mutated flags or formatting";
        literalChecks++;local options=[];foreach(o in screen.Options)options.push({id=o.ID,label=o.Text,text=prompt,list=screen.List,close="Back to the road.",from="A",next=false,variants=[]});
        rows.push({id="event.ne_artifact_"+def.key+"."+stage,source_event=def.key,profile=stage,title=def.name,prompt=prompt,list=screen.List,choices=options,
            preview_scope="Actual artifact render/literal boundary and option admission with explicit native/DCD/stash fixtures; button effects are not executed by Chromium."});
    }
    local receipts=["rumor_accept","rumor_decline","investigation_accept","investigation_decline","keep","leave"];
    if("followup" in def)receipts.push("followup_receipt");
    foreach(result in receipts){
        reset();local e=event(def.key),screen={ID="Done",Text="",List=[],Characters=[],Options=[]};e.m.NEAReceipt=result=="followup_receipt" ? def.followup.receipt:def.text[result];local writes=::World.Flags.Writes;A.render(e,screen);
        local prompt=N.BB.literalText(e,screen.Text,{},function(text){return text;});if(::World.Flags.Writes!=writes || prompt!=screen.Text)throw "Artifact configured result mutated state";literalChecks++;
        rows.push({id="event.ne_artifact_"+def.key+"."+result,source_event=def.key,profile=result,title=def.name,prompt=prompt,choices=[{id="Close",label="Back to the road.",text=prompt,close="Back to the road.",from="A",next=false,variants=[]}],preview_scope="Actual configured receipt render/literal boundary; no native choice effects executed."});
    }
    if("alternate" in def){reset();local e=event(def.key),screen={ID="Done",Text="",List=[],Characters=[],Options=[]};e.m.NEAReceipt=def.alternate.text;A.render(e,screen);literalChecks++;rows.push({id="event.ne_artifact_"+def.key+".alternate",source_event=def.key,profile="alternate",title=def.name,prompt=screen.Text,choices=[{id="Close",label="Back to the road.",text=screen.Text,close="Back to the road.",from="A",next=false,variants=[]}],preview_scope="Actual configured alternate-result text, not native payment proof."});}
}
print("ARTIFACT_BROWSER_JSON:"+json({schema=1,native_gameplay_accepted=false,human_taste_accepted=false,literal_boundary_checks=literalChecks,events=rows})+"\n");
