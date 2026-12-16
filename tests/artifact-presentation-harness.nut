// Production render/choose contracts with explicit World/DCD/stash fixtures.
// These checks separate narrative from UI information without altering effects.
local root=vargv[0];::ArtifactHarnessArgs <- [root,vargv[1]];
dofile(root+"/tests/012-artifact-stories-harness.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/artifacts.nut");
::PresentationChecks <- 0;
function pc(ok,label){if(!ok)throw "ARTIFACT PRESENTATION FAIL "+label;::PresentationChecks++;}
function ps(id){return {ID=id,Text="",List=[],Characters=[],Options=[]};}
function warning(screen){local result=[];foreach(row in screen.List)if(row.id==90)result.push(row);return result;}
function narrative(screen,def,text){pc(screen.Text=="[img]"+def.art+"[/img]"+text,"authored or plain narrative remains exact");}
local A=::NarrativeExpansion.ArtifactStories;
foreach(def in ::NarrativeExpansion.ArtifactStoryContent.Rows){
    local key=def.key,e=null,s=null,before=0,money=0;
    reset();e=toVictory(key);s=ps("Reward");before=::World.Flags.Writes;A.render(e,s);
    narrative(s,def,def.text.reward);pc(s.Text.find(::NarrativeExpansion.Artifacts.Items[key].Rule)==null,"rule stays outside authored reward narrative");
    pc("Keep" in e.m.NEAAllowed && warning(s).len()==0,"normal keep admission unchanged");
    pc(s.List.len()==::NarrativeExpansion.Artifacts.Items[key].Stats.len()+1 && ::World.Flags.Writes==before,"mechanics/stat list and read-only reward rendering preserved");
    pc(s.List[0].id==9 && s.List[0].icon=="ui/icons/special.png" && s.List[0].text==::NarrativeExpansion.Artifacts.Items[key].Rule,"complete rule is available before Keep in a separate native list row");
    foreach(mode in ["full","company","capture","capacity"]){
        reset();e=toVictory(key);if(mode=="full")::AF.Full=true;if(mode=="company")::AF.ContractActive=true;if(mode=="capture")::AF.CaptureUnknown=true;if(mode=="capacity")::AF.Capacity=false;
        before=::World.Flags.Writes;money=::World.Assets.getMoney();s=ps("Reward");A.render(e,s);narrative(s,def,def.text.reward);
        pc(s.List[0].id==9 && s.List[0].text==::NarrativeExpansion.Artifacts.Items[key].Rule,"blocked keep retains the complete decision rule");
        pc(!("Keep" in e.m.NEAAllowed) && "Leave" in e.m.NEAAllowed && "Close" in e.m.NEAAllowed,"refused keep retains free return and later decision");
        pc(!("alternate" in def) || "Alternate" in e.m.NEAAllowed,"paid return retains admission despite keep blocker");
        local rows=warning(s);pc(rows.len()==1 && rows[0].icon=="ui/icons/warning.png","one separate stock warning row");
        pc(mode=="full" ? rows[0].text.find("Free one slot")!=null : mode=="company" ? rows[0].text.find("company is ready")!=null && rows[0].text.find("records")==null : rows[0].text.find("records are unavailable")!=null,"warning names actual blocker");
        pc(::World.Flags.Writes==before && ::AF.Items.len()==0 && ::AF.Records==0 && ::World.Assets.getMoney()==money,"blocked render does not spend or award");
    }
    reset();e=toVictory(key);::AF.Day--;e=event(key,"",true);pc(A.starting(e,true)=="Pending","native early revisit selects pending");
    s=ps("Pending");before=::World.Flags.Writes;A.render(e,s);narrative(s,def,"There is still business to settle over the recovery. You leave it until the company can attend to it.");
    pc(warning(s).len()==1 && warning(s)[0].text.find("after one day")!=null && ::World.Flags.Writes==before,"pending settlement keeps its real day requirement outside prose");
    reset();A.change(A.capture(),key,"rumor");::AF.Day++;e=event(key,"investigation");s=ps("Investigation");A.render(e,s);::AF.CanPlace=false;
    pc(A.choose(e,"Place",e.m.NEAGeneration)=="Pending","no-site actual choice selects pending");s=ps("Pending");before=::World.Flags.Writes;A.render(e,s);
    narrative(s,def,"The company cannot find a way to the place from here. You keep the directions and return to the road.");
    pc(warning(s).len()==1 && warning(s)[0].text.find("No reachable site")!=null,"no-site retry information remains a separate row");
    pc(A.read(key).Status=="rumor" && A.reason({artifact=key,artifact_stage="investigation"})=="eligible" && ::AF.Spawns==0 && ::AF.Items.len()==0 && ::World.Flags.Writes==before,"no-site render preserves later investigation and no reward");
    ::AF.CanPlace=true;s=ps("Investigation");A.render(e,s);pc(A.choose(e,"Place",e.m.NEAGeneration)=="Done","actual later investigation can place normally");s=ps("Done");A.render(e,s);
    narrative(s,def,def.text.investigation_accept+"\n\nYou mark "+def.site_name+" on the company map.");pc(s.Text.find("deployed company")==null && A.read(key).Status=="site" && ::AF.Spawns==1,"map receipt omits gameplay instruction without changing site");
    reset();e=toSite(key);s=ps("Approach");A.render(e,s);money=::World.Assets.getMoney();pc(A.choose(e,"Withdraw",e.m.NEAGeneration)=="Done","actual withdraw choice still closes recovery");s=ps("Done");A.render(e,s);
    narrative(s,def,"The company leaves "+def.site_name+" without entering the occupied ground.");pc(A.read(key).Status=="declined" && ::AF.Items.len()==0 && ::World.Assets.getMoney()==money,"withdraw effect unchanged");
    pc(A.starting(e,true)=="Closed","closed native revisit remains closed");s=ps("Closed");A.render(e,s);narrative(s,def,"You have no further business here today. The company moves on.");
    reset();e=toSite(key);::AF.ContractActive=true;pc(A.starting(e,true)=="Blocked","company readiness still blocks actual approach");s=ps("Blocked");A.render(e,s);
    narrative(s,def,"You call the men back. This will have to wait until the company is ready.");pc(warning(s).len()==1 && warning(s)[0].text.find("six deployed brothers")!=null,"blocked requirement remains a separate row");
    reset();e=toVictory(key);s=ps("Reward");A.render(e,s);::AF.InsertFault="after";
    pc(A.choose(e,"Keep",e.m.NEAGeneration)=="Uncertain" && ::AF.Items.len()==1 && A.read(key).Status=="blocked","partial delivery still quarantines and never replays");
    s=ps("Uncertain");before=::World.Flags.Writes;A.render(e,s);narrative(s,def,"You gather the company and take your leave.");
    pc(warning(s).len()==1 && warning(s)[0].text.find("further claims are suspended")!=null && ::AF.Items.len()==1 && ::World.Flags.Writes==before,"uncertain warning preserves delivered item and suspended-claim meaning");
    local tip=::NarrativeExpansion.Artifacts.tooltip({m={NEArtifactKey=key}},[]);
    pc(tip[0].id==91 && tip[0].text==::NarrativeExpansion.Artifacts.Items[key].Rule,"full mechanics remain in existing native item tooltip");
}
print("ARTIFACT PRESENTATION PASS "+::PresentationChecks+" checks; eleven actual production story renders and choices with explicit edges\n");
