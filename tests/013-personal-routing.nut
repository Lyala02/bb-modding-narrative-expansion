// Production JSON/compiler/runner and public DCD outcome admission. Native
// player.addXP and event routing run against explicit world/roster fixtures.
loadfile(vargv[0]+"/tests/081-company-fixture.nut").call(getroottable(),vargv[0],vargv[1],vargv[2]);
local N=::NarrativeExpansion,D=::DynamicCharacterDossier;
N.Modules.canWrite <- function(handle){return handle!=null && ::NarrativeExpansion.Extension.resolve(handle)!=null;};
N.MH <- {Hooks={},function hook(path,callback){local q={getCurrentProperties=null,onUpdate=null,update=null};callback(q);this.Hooks[path] <- q;}};
dofile(vargv[0]+"/mod/narrative_expansion_stage1/integration/personal_lives.nut");
N.MH.hook=function(path,callback){};
for(local i=3;i<vargv.len();i++)dofile(vargv[i]);D.Extensions.Frozen=true;
::Const.Combat <- {GlobalXPMult=1.0,GlobalXPVeteranLevelMult=0.5};::Const.Difficulty <- {XPMult=[1.0]};
::World.Assets.m <- {XPMult=1.0};::World.Assets.getDifficulty <- function(){return 0;};::Math.maxf <- ::Math.max;
::World.EntityManager.getSettlements=function(){return [{function getTile(){return {};},function isMilitary(){return true;}}];};
local oldBrother=::roadBrother;
::roadBrother=function(uid){local b=oldBrother(uid);b.m.CurrentProperties <- {XPGainMult=1.25};b.m.CombatStats <- {XPGained=0};b.addXP <- ::player.addXP;return b;};
function definition(key){foreach(d in ::NarrativeExpansion.Registry.Definitions)if(d.Scene.Schedule.key==key)return d;throw key;}
function choose(e,id){foreach(i,o in e.m.ActiveScreen.Options)if(o.getResult(e)==id){check(e.processInput(i),"native decision "+id);return;}
    throw "Missing decision "+id;}
function show(key){local d=definition(key);::Road.Daytime=d.Scene.Setting.time!="night";local e=::roadEvent(d);e.onUpdateScore();check(e.getScore()>0,"eligible "+key);e.fire();return e;}
function start(id,choice="Hire"){local lives=::NarrativeExpansion.PersonalLives,d=lives.Definitions[id];::roadFresh(definition(d.Recruit));local e=show(d.Recruit);choose(e,choice);
    check(::Road.Errors.len()==0,"recruit native path "+id);local bro=::Road.Roster.top();bro.Days=0;return {Event=e,Bro=bro};}
function advance(id,stage){local d=::NarrativeExpansion.PersonalLives.Definitions[id],bro=::Road.Roster.top();bro.Days=stage=="Follow" ? d.Service:d.FinalService;
    ::Road.Day=300+bro.Days;return show(stage=="Follow" ? d.Follow:d.Finale);}
local routes=0;
foreach(id,d in N.PersonalLives.Definitions){
    foreach(hire,cost in d.RecruitCosts){if(hire=="Leave")continue;
        foreach(follow,followCost in d.FollowCosts)foreach(final,finalCost in d.FinalCosts){
            local started=start(id,hire),bro=started.Bro,uid=bro.UID;
            check(N.PersonalLives.read(id).UID==uid && N.PersonalLives.read(id).Status=="recruited","exact durable recruited UID");
            check(bro.m.DCDData.Recruitment.Kind=="event","native recruitment provenance");
            local recruitment=bro.m.DCDData.Recruitment,sourceIDs={sapper="013_sapper_recruit",bailiff="013_bailiff_hire",veteran="013_veteran_hire"};
            check(recruitment.Event==N.ID+":"+sourceIDs[id] && recruitment.Title==definition(d.Recruit).Title && recruitment.Owner==N.ID,"exact declared recruitment event/title/provider retained");
            check(recruitment.Text=="" && recruitment.Region=="The Black Fens","generic event provenance adds no redundant title sentence and preserves observed region");
            check(D.Recruitment.describe(recruitment)=="Joined during "+recruitment.Title+" in The Black Fens.","real public-DCD recruitment renders one complete contextual sentence");
            local count=::Road.Roster.len(),money=::World.Assets.Money;started.Event.setScreen(started.Event.getScreen(hire));
            check(::Road.Roster.len()==count && ::World.Assets.Money==money,"recruit result replay has no effect");
            bro.Name="Renamed "+id;local e=advance(id,"Follow");check(e.m.NEActors.subject==bro && e.m.NESceneNames.subject==bro.Name,"followup uses actual renamed actor");choose(e,follow);
            check(N.PersonalLives.read(id).Approach==follow && N.PersonalLives.read(id).Status=="followed","saved approach");
            e=advance(id,"Finale");check(e.m.NESceneNames.personal_approach==N.PersonalLives.approach(id,follow),"finale uses captured previous choice");
            local beforeXP=bro.m.XP,beforeMood=bro.Mood;money=::World.Assets.Money;local tools=::World.Assets.Tools;choose(e,final);
            check(::Road.Errors.len()==0,"completed route "+id+" "+hire+" "+follow+" "+final+(::Road.Errors.len()>0?::Road.Errors[0]:""));
            local rows=bro.m.DCDData.StoryData.Outcomes,qualifies=final in d.Proofs;
            check(rows.len()==(qualifies?1:0) && bro.m.XP==beforeXP+(qualifies?125:0),"exactly qualified choices get100 native-scaled XP and one memory");
            check(::World.Assets.Money==money-("crowns" in finalCost?finalCost.crowns:0) && ::World.Assets.Tools==tools-("tools" in finalCost?finalCost.tools:0),"finale pays exact scoped costs");
            if(qualifies){local r=rows[0],p=r.Outcome.Participants;
                check(r.Day==::Road.Day && r.Outcome.Event==N.ID+":"+d.Finale && r.Outcome.Choice==N.ID+":"+d.Proofs[final] && r.Outcome.Instance==N.ID+":"+d.Finale+"."+d.Proofs[final],"exact event choice instance and accepted day");
                check(p.len()==1 && p[0].UID==uid && p[0].Role=="recipient" && p[0].Name==bro.Name && r.Outcome.Item=="","one actual recipient, no foreign peer/item");
                check(N.PersonalLives.read(id).Status=="completed" && N.PersonalLives.read(id).Proof==d.Proofs[final],"final memory commits the one-way completion receipt");
            }else check(N.PersonalLives.read(id).Status=="closed" && bro.Mood==beforeMood,"declined finale has no completion,XP or mood reward");
            local xp=bro.m.XP,mood=bro.Mood;money=::World.Assets.Money;e.setScreen(e.getScreen(final));
            check(bro.m.XP==xp && bro.Mood==mood && ::World.Assets.Money==money && rows.len()==(qualifies?1:0),"result rendering cannot replay reward/cost");
            foreach(other in ::Road.Roster)if(other!=bro)check(other.m.DCDData.StoryData.Outcomes.len()==0,"uninvolved brothers receive no personal outcome");
            routes++;
        }
    }
    ::roadFresh(definition(d.Recruit));local declined=show(d.Recruit);choose(declined,"Leave");
    check(N.PersonalLives.read(id).Status=="declined" && ::Road.Roster.len()==10,"leave consumes company-once recruitment without creating a recruit");
    local retry=::roadEvent(definition(d.Recruit));retry.onUpdateScore();check(retry.getScore()==0,"declined recruitment cannot nag");
}
// Meaningful custom provenance remains an extra paragraph fragment. These
// are the current Old Craft and mirror payloads, admitted through real DCD's
// recruitment API on fresh native-hire receipt fixtures; no saved rows are edited.
foreach(i,source in [
    {Event=N.ID+":old_craft_recruit",Title="A Trade with Moving Men",Text="Left his apprenticeship at the White Retort by his own choice to join the company."},
    {Event=N.ID+":third_witness",Title="The House of the Third Witness",Text="Joined after the company opened the third frame at the mirror house."}
]){
    local custom=::roadBrother(910+i);::Road.Roster.push(custom);custom.onHired();local handle=N.Extension.capture(custom);
    check(N.Extension.completeRecruitmentSource(handle,source),"specific custom recruitment context is still admitted");
    local recruitment=custom.m.DCDData.Recruitment;
    check(recruitment.Text==source.Text && D.Recruitment.describe(recruitment)=="Joined during "+source.Title+" in The Black Fens. "+source.Text,"specific Old Craft/mirror detail remains visible without generic string deduplication");
}
// Service, inter-scene dates, warm state and exact actor ownership are distinct.
local started=start("sapper"),bro=started.Bro,d=N.PersonalLives.Definitions.sapper;
::Road.Day=306;bro.Days=10;local e=::roadEvent(definition(d.Follow));e.onUpdateScore();check(e.getScore()==0,"service cannot bypass seven-day gap");
::Road.Day=307;bro.Days=9;e.onUpdateScore();check(e.getScore()==0,"elapsed time cannot bypass minimum company service");
bro.Days=10;e.onUpdateScore();check(e.getScore()>0,"both gates admit at boundary");
local saved=::DynamicCharacterDossier.Store.copy(::World.Flags.Values);::World.Flags.Values=::DynamicCharacterDossier.Store.copy(saved);N.SceneSafety.advanceEpoch();
e=::roadEvent(definition(d.Follow));e.onUpdateScore();check(e.getScore()>0,"same-build warm restoration retains exact UID eligibility");
e.fire();::Road.Roster.remove(::Road.Roster.find(bro));local replacement=::roadBrother(900);replacement.Background.ID=d.Background;replacement.Name=bro.Name;replacement.Days=40;::Road.Roster.push(replacement);
local money=::World.Assets.Money;choose(e,"Pay");check(::World.Assets.Money==money && ::Road.Errors.len()==1,"dismissed prepared actor cannot be replaced by name/background");
N.PersonalLives.reconcile();check(N.PersonalLives.read("sapper").Status=="lost","missing recruited UID closes future participation");
// The actual world-frame hook must not snapshot full unrelated dossiers on
// every frame. Only the expected backgrounds need bounded public UID handles.
started=start("sapper");bro=started.Bro;
local frame=N.MH.Hooks["scripts/states/world_state"].onUpdate(function(){return "native-frame";}),snapshots=::Dossier.get,capture=N.Extension.capture,captureCount=0;
::Dossier.get=function(candidate){throw "Frame reconciliation copied a complete dossier";};
N.Extension.capture=function(candidate){check(candidate.getBackground().getID()==N.PersonalLives.Definitions.sapper.Background,"unrelated background never asks for a public UID handle");captureCount++;return capture(candidate);};
check(frame()=="native-frame" && N.PersonalLives.read("sapper").Status=="recruited" && captureCount==1,"world frame preserves the exact living recruit with one small public handle");
local readableCapture=N.Extension.capture;N.Extension.capture=function(candidate){return null;};
check(frame()=="native-frame" && N.PersonalLives.read("sapper").Status=="recruited","a temporarily unreadable public UID cannot invent a departure");N.Extension.capture=readableCapture;
::Road.Roster.remove(::Road.Roster.find(bro));replacement=::roadBrother(901);replacement.Background.ID=d.Background;::Road.Roster.push(replacement);
check(frame()=="native-frame" && N.PersonalLives.read("sapper").Status=="lost","same-background replacement cannot inherit a missing exact UID");
::Dossier.get=snapshots;N.Extension.capture=capture;
started=start("sapper");bro=started.Bro;
N.Extension.capture=function(candidate){local h=capture(candidate);::World.Flags=::flags();::World.Flags.set("ReconcileForeignOwner",true);N.SceneSafety.advanceEpoch();return h;};
check(frame()=="native-frame" && ::World.Flags.get("ReconcileForeignOwner")==true && N.PersonalLives.read("sapper").Status==false,"a public UID read cannot close a story in another campaign");
N.Extension.capture=capture;
// Full public outcome envelope refuses before a supply debit or native XP.
started=start("sapper");bro=started.Bro;e=advance("sapper","Follow");choose(e,"Inspect");e=advance("sapper","Finale");
for(local i=0;i<64;i++)D.Narrative.record(N.ID,bro.m.DCDData,{Event=N.ID+":earlier",Choice=N.ID+":past",Instance=N.ID+":past"+i,Title="Earlier event",Text="An earlier observed fact.",Participants=[],Item=""},::Road.Day);
local xp=bro.m.XP,tools=::World.Assets.Tools;money=::World.Assets.Money;choose(e,"Brace");
check(::World.Assets.Money==money && ::World.Assets.Tools==tools && bro.m.XP==xp && ::Road.Errors.len()==1,"full envelope preflights before exact costs and XP");
// A cost that changes ownership and throws cannot erase a loaded campaign.
started=start("bailiff");bro=started.Bro;e=advance("bailiff","Follow");choose(e,"Hear");e=advance("bailiff","Finale");
local addMoney=::World.Assets.addMoney,loaded=null;
::World.Assets.addMoney=function(amount){this.Money+=amount;::World.Flags=::flags();::World.Flags.set("ForeignOwner",true);::NarrativeExpansion.SceneSafety.advanceEpoch();loaded=::World.Flags;throw "foreign load during native payment";};
choose(e,"Support");::World.Assets.addMoney=addMoney;
check(::World.Flags==loaded && ::World.Flags.get("ForeignOwner")==true && ::World.Flags.get(N.PersonalLives.prefix("bailiff")+"Status")==false,"late callback cannot write personal completion into another owner");
// Unknown/partial XP is blocked by the durable intent; result cannot retry it.
started=start("veteran");bro=started.Bro;e=advance("veteran","Follow");choose(e,"Details");e=advance("veteran","Finale");
bro.addXP=function(amount,scale){this.m.XP+=17;throw "unknown native XP completion";};xp=bro.m.XP;choose(e,"Names");
check(bro.m.XP==xp+17 && N.PersonalLives.read("veteran").Status=="intent_Finale" && bro.m.DCDData.StoryData.Outcomes.len()==0,"partial native XP leaves replay-blocking intent without a false memory");
e.setScreen(e.getScreen("Names"));check(bro.m.XP==xp+17,"interrupted XP is never retried by rendering");
// Qualification itself is a public-provider read and may replace the owner.
// This load occurs after native XP, during the second durable-UID read.
started=start("veteran");bro=started.Bro;e=advance("veteran","Follow");choose(e,"Details");e=advance("veteran","Finale");
local nativeXP=bro.addXP,providerGet=::Dossier.get,armed=false,uidReads=0;
bro.addXP=function(amount,scale){nativeXP.call(this,amount,scale);armed=true;};
::Dossier.get=function(candidate){local value=providerGet(candidate);if(armed && candidate==bro){uidReads++;if(uidReads==2){
    ::World.Flags=::flags();::World.Flags.set("QualificationOwner",true);::NarrativeExpansion.SceneSafety.advanceEpoch();}}
    return value;};
choose(e,"Names");::Dossier.get=providerGet;
check(uidReads>=2 && ::World.Flags.get("QualificationOwner")==true && ::World.Flags.get(N.PersonalLives.prefix("veteran")+"Status")==false,"post-qualification fence protects a loaded owner after XP");
// Real director methods route finite personal stages without reading the older
// StoryLedger. The urgency clock starts only when service and gap both qualify.
N.HasDossier <- true;::MSU <- {Serialization={IsLoading=false,IsSaving=false}};N.OldCraft <- {function settled(){return true;}};
dofile(vargv[0]+"/mod/narrative_expansion_stage1/core/director_rules.nut");
dofile(vargv[0]+"/mod/narrative_expansion_stage1/integration/director.nut");
N.StoryLedger <- {function read(...){throw "Finite personal stage must not read the legacy story ledger";}};
started=start("sapper");bro=started.Bro;local meta=N.Director.Index[definition(N.PersonalLives.Definitions.sapper.Follow).ID],manager={m={NEDirectorCache={}}};
manager.m.NEDirectorCache[meta.id] <- ::roadEvent(definition(N.PersonalLives.Definitions.sapper.Follow));
::Road.Day=307;bro.Days=7;check(N.Director.chainDay(meta)==310 && N.Director.reason(meta,manager)=="chain_earliest","director waits for actual service eligibility");
::Road.Day=310;bro.Days=10;check(N.Director.chainDay(meta)==310 && N.Director.reason(meta,manager)=="eligible","director uses the same admitted personal actor");
::Road.Day=323;bro.Days=23;check(N.Director.chainDay(meta)==310 && !N.Director.urgent(meta),"preferred wait counts from eligibility, not just recruitment");
::Road.Day=325;bro.Days=25;check(N.Director.urgent(meta) && N.Director.chainReason(meta)=="eligible","late personal continuation gains urgency without expiry");
check(N.DirectorContent.GlobalGap==3 && N.DirectorContent.Buckets.continuation.score==4 && N.DirectorContent.Buckets.character.score==8,"new content does not raise native gateway budgets");
::Road.Roster.remove(::Road.Roster.find(bro));check(N.Director.chainDay(meta)==null && N.Director.reason(meta,manager)=="chain_date","missing exact personal actor closes director continuation");
foreach(id,personal in N.PersonalLives.Definitions){started=start(id);bro=started.Bro;
    foreach(stage in ["Follow","Finale"]){local sceneDefinition=definition(stage=="Follow" ? personal.Follow:personal.Finale),definitionID=sceneDefinition.ID,rule=N.Director.Index[definitionID];
        ::Road.Daytime=sceneDefinition.Scene.Setting.time!="night";manager.m.NEDirectorCache[definitionID] <- ::roadEvent(sceneDefinition);
        local previous=stage=="Follow" ? N.PersonalLives.read(id).RecruitDay:N.PersonalLives.read(id).FollowDay;
        local earliest=::Math.max(previous+7,300+(stage=="Follow" ? personal.Service:personal.FinalService));
        ::Road.Day=earliest-1;bro.Days=::Road.Day-300;
        check(N.Director.chainDay(rule)==earliest && N.Director.reason(rule,manager)=="chain_earliest","every personal stage waits for its actual eligible date");
        ::Road.Day=earliest;bro.Days=::Road.Day-300;
        check(N.Director.reason(rule,manager)=="eligible" && N.DirectorRules.urgency(rule,::Road.Day,N.Director.chainDay(rule))==1,"every personal stage enters the unchanged gateway at its own eligibility");
        ::Road.Day=earliest+15;bro.Days=::Road.Day-300;
        check(N.Director.urgent(rule) && N.DirectorRules.urgency(rule,::Road.Day,N.Director.chainDay(rule))==5 && N.Director.reason(rule,manager)=="eligible","every overdue personal continuation retains eligibility and bounded urgency");
        if(stage=="Follow"){local followEvent=show(personal.Follow);choose(followEvent,id=="sapper" ? "Refuse":id=="bailiff" ? "Hear":"Details");}
    }
}
local seenStage=null;N.CompanyLives <- {function directorDay(stage){seenStage=stage;return ::Road.Day-7;}};
foreach(stage in ["change","end"]){local company=N.Director.Index["event.ne_013_company_"+stage];
    check(N.Director.chainReason(company)=="eligible" && seenStage==(stage=="change" ? "Change":"End"),"director delegates only the named company stage to its owner");
    local start=N.Director.chainDay(company);check(N.DirectorRules.urgency(company,start,start)==1 && N.DirectorRules.urgency(company,start+15,start)==5 && N.DirectorRules.gateway("continuation","default","normal",5)==400,"both admitted company continuations use the same bounded urgency and gateway cap");}
local lives=N.PersonalLives,company=N.CompanyLives;delete N.PersonalLives;delete N.CompanyLives;N.HasDossier=false;
check(N.Director.chainDay(meta)==null && N.Director.chainDay(N.Director.Index["event.ne_013_company_end"])==null,"standalone inspection tolerates absent curated modules");
check(N.Director.explain(meta.id,manager).Reason=="dcd_unavailable","standalone public catalogue inspection remains read-only and available");
N.PersonalLives <- lives;N.CompanyLives <- company;
print("PASS "+::Road.Passed+" personal013 routing checks, "+routes+" complete routes\n");
