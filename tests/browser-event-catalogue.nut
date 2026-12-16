// Export the actual generated definitions and real runner screen texts. No game.
local project=vargv[0];
// The preview executes registration/configuration only. Native scheduling,
// DCD writes and reward effects remain separate gameplay acceptance checks.
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",TestMode=true,BB={function onceCooldown(){return 0;},function trainingCooldown(){return 0;}}};
foreach(module in ["core/state_store","core/packs","core/technique_ledger","core/conditions","core/effects","core/event_registry","integration/scenes","integration/scene_effects","integration/company_scenes","integration/cross_mod_pilots","integration/observed_rivals","custom/event_hooks","core/event_runner"])
    dofile(project+"/mod/narrative_expansion_stage1/"+module+".nut");
local withVignettes=false,withPersonalLives=false;
for(local i=1;i<vargv.len();i++){if(vargv[i]=="--vignettes")withVignettes=true;else if(vargv[i]=="--personal-lives")withPersonalLives=true;else dofile(vargv[i]);}
::loadfile(project+"/tests/075-browser-court-fixture.nut").call(getroottable(),project);
function quoted(value){
    local out="\"";
    for(local i=0;i<value.len();i++){
        local c=value.slice(i,i+1);
        out+=c=="\\"?"\\\\":c=="\""?"\\\"":c=="\n"?"\\n":c=="\r"?"\\r":c=="\t"?"\\t":c;
    }
    return out+"\"";
}
function pilotText(text,definition) {
    if(definition.ID.find("event.ne_rival_")==0)return ::NarrativeExpansion.Scenes.renderNames(text,{witness="Friedrich of the Old Stone Crossing",living_company="The Iron Measure",player_company="The Long Road",destroyed_company="The Fallen Banner"});
    if(definition.ID.find("event.ne_pilot_")!=0)return text;
    return ::NarrativeExpansion.Scenes.renderNames(text,{witness="Friedrich of the Old Stone Crossing",rival_company="The Pale Sashes"});
}
function rivalResult(text,key,id,status){
    local N=::NarrativeExpansion,hadWorld="World" in getroottable(),oldWorld=hadWorld ? ::World:null;
    local hadSafety="SceneSafety" in N,oldSafety=hadSafety ? N.SceneSafety:null,p=N.ObservedRivals.prefix(key);
    ::World <- {Flags={Values={},function get(k){return k in this.Values ? this.Values[k]:false;}}};
    N.SceneSafety <- {function current(event){return true;}};
    local flags=::World.Flags;flags.Values[p+"Decision"] <- id;flags.Values[p+"Publication"] <- status;
    flags.Values[p+"GiftVerified"] <- id=="Give";flags.Values[p+"Presentation"] <- status=="unconfirmed" ? "receipt":"full";
    local e={m={NEDefinition={ID="event.ne_"+key}}},screen={Text=text};
    N.ObservedRivals.render({nativeEvent=e,sceneScreen=screen},id);
    if(hadWorld)::World=oldWorld;else delete ::World;
    if(hadSafety)N.SceneSafety=oldSafety;else delete N.SceneSafety;
    return screen.Text;
}
function rivalFailure(kind){
    local N=::NarrativeExpansion,hadWorld="World" in getroottable(),oldWorld=hadWorld ? ::World:null;
    local hadSafety="SceneSafety" in N,oldSafety=hadSafety ? N.SceneSafety:null,p=N.ObservedRivals.prefix("rival_bandage");
    ::World <- {Flags={Values={},function get(k){return k in this.Values ? this.Values[k]:false;}}};
    N.SceneSafety <- {function current(event){return true;}};
    ::World.Flags.Values[p+(kind=="verified" ? "GiftVerified":"NativeAttempt")] <- kind=="verified" ? true:kind;
    local event={m={NEDefinition={ID="event.ne_rival_bandage",Scene={Schedule={key="rival_bandage"}}}}};
    local screen={Text="[img]gfx/ui/events/ne_081_kept_bandage.png[/img]",Options=[{Text="Close"}]};
    N.ObservedRivals.failedScreen(event,screen);
    if(hadWorld)::World=oldWorld;else delete ::World;
    if(hadSafety)N.SceneSafety=oldSafety;else delete N.SceneSafety;
    return screen.Text;
}
function pilotResult(key,status) {
    local had="World" in getroottable(),old=had ? ::World:null;
    local prefix=::NarrativeExpansion.CrossModPilots.prefix(key);
    ::World <- {Flags={Values={[prefix+"Publication"]=status,[prefix+"Decision"]="Return"},function get(k){return k in this.Values ? this.Values[k]:false;}}};
    local result=::NarrativeExpansion.CrossModPilots.result(key);
    if(had)::World=old;else delete ::World;
    return result;
}
if(withPersonalLives){
    // Rendering only: native people, campaign and public DCP returns below are
    // declared fixtures. Execute the registered prepare/prompt/result callbacks;
    // never execute a choice, native effect, recruit transfer or provider write.
    local N=::NarrativeExpansion;
    N.MH <- {function hook(path,callback){}};
    foreach(module in ["integration/battle_brothers","integration/scene_safety","integration/personal_lives","integration/company_lives"])
        dofile(project+"/mod/narrative_expansion_stage1/"+module+".nut");
    N.Extension.isReady <- function(){return true;};
    N.Backgrounds <- {function allowed(script){return true;}};
    ::Dossier <- {function get(bro){return {UID=bro.UID};}};
    ::Tactical <- {State=null};
    local flags=function(){return {Values={},function get(k){return k in this.Values ? this.Values[k]:false;},function set(k,v){this.Values[k] <- v;}};};
    local history=function(kind,day,result,person=null,name=null,previous=null){return {Kind=kind,Day=day,Result=result,Provenance="reported",
        PersonUID=person,Name=name,PreviousPersonUID=previous,PreviousName=previous==null ? null:"Albrecht of the Old Crossing",Work=null};};
    local prepare=function(definition,profile="base"){
        ::World <- {Flags=flags(),Clock={Days=100},Roster=[],State={function getCombatStartTime(){return 0;}},Assets={},
            function getTime(){return this.Clock;},function getPlayerRoster(){return {function getAll(){return ::World.Roster;}};},
            EntityManager={function getSettlements(){return [{function getTile(){return {};},function isMilitary(){return true;}}];}}};
        ::World.State.getPlayer <- function(){return {function getTile(){return {function getDistanceTo(tile){return 1;}};}};};
        local e={m={NEDefinition=null,NEActors={},NEChoiceApplied=null,ID="",Title="",Cooldown=0,Screens=[]}};
        N.Runner.configure(e,definition);e.m.NESceneNames <- {};
        local company=definition.ID.find("event.ne_013_company_")==0;
        if(!company){
            local d=N.PersonalLives.descriptor({nativeEvent=e}),p=N.PersonalLives.prefix(d.ID),name=d.ID=="sapper" ? "Balthasar of the Stone Crossing":d.ID=="bailiff" ? "Matthes of the Lower Gate":"Hagen of the Copper Rooks";
            local bro={UID=701,Name=name,Flags=flags(),Background=d.Definition.Background,
                function isAlive(){return true;},function isGuest(){return false;},function getFlags(){return this.Flags;},
                function getNameOnly(){return this.Name;},function getDaysWithCompany(){return 60;},
                function getBackground(){local id=this.Background;return {function getID(){return id;}};}};
            ::World.Roster.push(bro);e.m.NESceneNames.recruit <- name;
            if(d.Stage!="Recruit"){
                e.m.NEActors.subject <- bro;e.m.NESceneNames.subject <- name;
                ::World.Flags.set(p+"UID",bro.UID);::World.Flags.set(p+"Status",d.Stage=="Follow" ? "recruited":"followed");
                ::World.Flags.set(p+"RecruitDay",30);::World.Flags.set(p+"FollowDay",80);
                local approach=profile=="base" ? (d.ID=="sapper" ? "Inspect":d.ID=="bailiff" ? "Hear":"Share"):profile;
                ::World.Flags.set(p+"Approach",approach);
            }
        }else{
            local stage=N.CompanyLives.key({nativeEvent=e}),p=N.CompanyLives.Prefix;
            ::BrowserLives <- {Epoch=8,UID=10,Person=51,Visible=true,Report=3,ReportDay=35,Status="active",Fate=null,
                Focus="caravan_guards",History=[],CaptainName="Albrecht of the Old Crossing"};
            local f=::BrowserLives;
            ::World.Clock.Days=stage=="Intro" ? 40:stage=="Change" ? 48:60;
            if(stage!="Intro"){
                foreach(k,v in {CompanyUID=10,CompanyName="The Ash Lances",PersonUID=51,CaptainName="Albrecht of the Old Crossing"})::World.Flags.set(p+k,v);
                foreach(k,v in {Decision="Listen",Day=40,ReportDay=35})::World.Flags.set(p+"Intro."+k,v);
                f.Report=4;f.ReportDay=45;f.History=[history("work",43,"setback")];
            }
            if(stage=="Intro" && profile!="base")f.Focus=profile;
            if(stage=="Change"){
                if(profile=="dead" || profile=="escaped" || profile=="unknown")f.History=[history("loss",43,profile,99,"Eckbert the Mason")];
                if(profile=="successor"){f.Person=52;f.CaptainName="Konrad of the Long Ford";f.History=[history("appointment",43,"succeeded",52,f.CaptainName,51)];}
            }
            if(stage=="End"){
                f.Report=5;f.ReportDay=58;f.History=[history("recovery",55,"returned_to_work")];
                if(profile=="destroyed" || profile=="disbanded"){
                    f.Status=profile;f.Fate=55;f.Visible=false;f.History=[history("ended",55,profile)];
                    // Explicit early terminal account; no middle conversation happened.
                }else{
                    foreach(k,v in {Decision="Hear",Day=48,ReportDay=45,PersonUID=51})::World.Flags.set(p+"Change."+k,v);
                    if(profile=="successor_recovery"){f.Person=52;f.CaptainName="Konrad of the Long Ford";
                        f.History=[history("appointment",54,"succeeded",52,f.CaptainName,51),history("recovery",55,"returned_to_work")];}
                }
            }
            // Exact public read contracts, including retained report/history and
            // stage-specific observed captain. No producer-private state is read.
            ::CompanyProfile <- {APIVersion=1,
                function hasCapability(key){return ["company_profile_history_v1","company_observed_contacts_v1","regional_companies_v1"].find(key)!=null;},
                function getObservedContacts(){local f=::BrowserLives;return {Epoch=f.Epoch,Day=::World.Clock.Days,Contacts=f.Visible ?
                    [{CompanyUID=f.UID,PersonUID=f.Person,CompanyName="The Ash Lances",Name=f.CaptainName,Focus=f.Focus}]:[]};},
                function getCompanies(page,filter){local f=::BrowserLives;return {ReportID=f.Report,Day=f.ReportDay,Total=filter==f.Status ? 1:0,
                    Rows=filter==f.Status ? [{UID=f.UID,Status=f.Status}]:[]};},
                function getCompanyProfile(uid,report){local f=::BrowserLives;if(uid!=f.UID || report!=f.Report)return null;
                    return {ReportID=f.Report,ReportDay=f.ReportDay,CompanyUID=f.UID,Name="The Ash Lances",Focus=f.Focus,Status=f.Status,FateDay=f.Fate,
                        Captain={PersonUID=f.Person,Name=f.CaptainName,Style="cautious",Status=f.Status=="active" ? "present":"unknown",Day=f.Person==51 ? 30:(::World.Clock.Days==48 ? 43:54),Provenance="reported"},History=clone f.History};},
                function getSummary(){return {Epoch=::BrowserLives.Epoch,Name="The Long Road",Counters={withdrawals=3}};}};
        }
        N.SceneSafety.capture(e);
        local ctx={nativeEvent=e,sceneEvent=e,actors=e.m.NEActors,company={function rosterRoom(){return true;},function temporaryRosterReady(){return true;}}};
        if(!definition.When(ctx))throw "Browser fixture failed real When: "+definition.ID+" / "+profile;
        definition.onEnter(ctx);local screen={Text=e.m.Screens[0].Text,Options=[],Characters=[]};
        ctx.sceneScreen <- screen;definition.onPrompt(ctx,screen);
        return {Event=e,Context=ctx,Prompt=N.Scenes.displayText(e,screen.Text,function(text){return text;})};
    };
    local result=function(preview,choice,status="recorded"){
        local e=preview.Event,ctx=preview.Context,definition=e.m.NEDefinition;
        local screen={Text=choice.Text,Options=[],Characters=[]};ctx.sceneScreen=screen;
        if(definition.ID.find("event.ne_013_company_")==0){local p=N.CompanyLives.Prefix+N.CompanyLives.key(ctx)+".";
            ::World.Flags.set(p+"Decision",choice.ID);::World.Flags.set(p+"Publication",["Part","Leave","Decline"].find(choice.ID)!=null ? "not_selected":status);}
        local before=N.CompanyLives.copy(::World.Flags.Values);definition.onResult(ctx,choice.ID);
        if(!N.CompanyLives.equal(before,::World.Flags.Values))throw "Result callback wrote browser fixture state";
        return N.Scenes.displayText(e,screen.Text,function(text){return text;});
    };
    print("[");local count=0;
    foreach(definition in N.Registry.Definitions){
        if(definition.ID.find("event.ne_013_")!=0)continue;
        if(count++>0)print(",");local preview=prepare(definition),personal=definition.ID.find("event.ne_013_company_")!=0;
        local hooks=personal ? {When=N.Custom.PersonalWhen,onEnter=N.Custom.PersonalPrepare,onPrompt=N.Custom.PersonalPrompt,onResult=N.Custom.PersonalResult,
                beforeChoice=N.Custom.PersonalPreflight,onChoice=N.Custom.PersonalChoice}:
            {When=N.Custom.CompanyLivesWhen,onEnter=N.Custom.CompanyLivesPrepare,onPrompt=N.Custom.CompanyLivesPrompt,onResult=N.Custom.CompanyLivesResult,
                beforeChoice=N.Custom.CompanyLivesPreflight,onChoice=N.Custom.CompanyLivesChoice};
        foreach(key,callback in hooks)if(!(key in definition) || definition[key]!=callback)throw "Compiled lives callback differs: "+definition.ID+" / "+key;
        print("{\"id\":"+quoted(definition.ID)+",\"title\":"+quoted(preview.Event.m.Title)+",\"prompt\":"+quoted(preview.Prompt)+",\"choices\":[");
        foreach(i,choice in definition.Choices){if(i>0)print(",");
            // prepare() resets the explicit fixture, so settled publication
            // receipts for one answer cannot leak into another answer's preview.
            preview=prepare(definition);local body=result(preview,choice);
            print("{\"id\":"+quoted(choice.ID)+",\"label\":"+quoted(N.Runner.option(choice).Text)+",\"text\":"+quoted(body)+",\"close\":"+quoted(choice.Close)+",\"from\":\"A\",\"next\":false,\"proof\":[");
            foreach(j,record in choice.Records){if(j>0)print(",");print("{\"key\":"+quoted(record.key)+",\"actor\":"+quoted(record.actor)+",\"memory\":"+quoted(N.Scenes.renderNames(record.memory,preview.Event.m.NESceneNames))+"}");}
            print("],\"variants\":[");local first=true;
            if(!personal && ["Part","Leave","Decline"].find(choice.ID)==null)foreach(status in ["recorded","refused","unavailable","unconfirmed","attempted"]){
                preview=prepare(definition);if(!first)print(",");first=false;
                print("{\"profile\":"+quoted("publication_"+status)+",\"text\":"+quoted(result(preview,choice,status))+"}");}
            if(i==0){local profiles=[];
                if(personal){local d=N.PersonalLives.descriptor({nativeEvent=preview.Event});
                    if(d.Stage=="Finale")profiles=d.ID=="sapper" ? ["Inspect","Pay","Refuse"]:d.ID=="bailiff" ? ["Hear","Restitution","Dismiss"]:["Share","Details","End"];
                }else{local stage=N.CompanyLives.key(preview.Context);
                    profiles=stage=="Intro" ? ["undead_hunters","beast_slayers","greenskin_fighters","caravan_guards","border_wardens","siege_veterans","pathfinders","disciplined_generalists"]:
                        stage=="Change" ? ["base","dead","escaped","unknown","successor"]:["base","successor_recovery","destroyed","disbanded"];}
                foreach(profile in profiles){preview=prepare(definition,profile);if(!first)print(",");first=false;
                    print("{\"profile\":"+quoted("prompt_"+profile)+",\"text\":"+quoted(preview.Prompt)+"}");
                    if(!personal){if(!first)print(",");first=false;
                        print("{\"profile\":"+quoted("result_"+profile)+",\"text\":"+quoted(result(preview,choice))+"}");}
                }
            }
            print("]}");
        }
        print("]}");
    }
    if(count!=12)throw "Expected exactly twelve compiled personal/company scenes";
    print("]\n");return;
}
print("[");
foreach(index,definition in ::NarrativeExpansion.Registry.Definitions){
    if(index>0)print(",");
    local event={m={NEDefinition=null,NEActors=null,NEChoiceApplied=null,ID="",Title="",Cooldown=0,Screens=[]}};
    ::NarrativeExpansion.Runner.configure(event,definition);
    if(definition.ID=="event.ne_ninth_court")event.m.Screens[0].Text=courtPreview(event);
    print("{\"id\":"+quoted(definition.ID)+",\"title\":"+quoted(event.m.Title)+",\"prompt\":"+quoted(pilotText(event.m.Screens[0].Text,definition))+",\"choices\":[");
    foreach(i,choice in definition.Choices){
        if(i>0)print(",");
        print("{\"id\":"+quoted(choice.ID)+",\"label\":"+quoted(::NarrativeExpansion.Runner.option(choice).Text)+",\"text\":"+quoted(pilotText(event.m.Screens[i+1].Text,definition))+",\"close\":"+quoted(event.m.Screens[i+1].Options[0].Text)+",\"from\":"+quoted("From" in choice ? choice.From:"A")+",\"next\":"+("Next" in choice && choice.Next ? "true":"false")+",\"variants\":[");
        local first=true;
        if(definition.ID.find("event.ne_rival_")==0 && ["Introduce","Confirm","Give"].find(choice.ID)!=null){
            foreach(status in ["recorded","refused","unavailable","unconfirmed","attempted"]){
                if(!first)print(",");first=false;
                local body=rivalResult(pilotText(choice.Text,definition),definition.Scene.Schedule.key,choice.ID,status);
                print("{\"profile\":"+quoted(status)+",\"text\":"+quoted(body)+"}");
            }
            if(choice.ID=="Give")foreach(status in ["verified","unknown","refused"]){
                if(!first)print(",");first=false;
                print("{\"profile\":"+quoted("interrupted_"+status)+",\"text\":"+quoted(rivalFailure(status))+"}");
            }
        }
        if(definition.ID.find("event.ne_pilot_")==0) {
            local key=definition.Scene.Schedule.key,positive=key=="timber_account" ? "Pay":key=="name_on_roll" ? "Keep":key=="defeated_banner" ? "Record":"Return";
            if(choice.ID==positive)foreach(status in key=="survey_book" ? ["reserved","collected","refused","absent","unconfirmed"]:["recorded","refused","absent","unavailable","unconfirmed"]) {
                if(!first)print(",");first=false;
                local addition=pilotResult(key,status),body=pilotText(choice.Text,definition)+(addition=="" ? "":"\n\n"+addition);
                print("{\"profile\":"+quoted(status)+",\"text\":"+quoted(body)+"}");
            }
        }
        if("Personality" in choice)foreach(name,variant in choice.Personality){
            if(!first)print(",");first=false;
            print("{\"profile\":"+quoted(name)+",\"text\":"+quoted(variant.Text)+"}");
        }
        if("Check" in choice)foreach(name in ["Success","Failure"]){
            if(!first)print(",");first=false;print("{\"profile\":"+quoted(name)+",\"text\":"+quoted(choice[name].Text)+"}");
        }
        print("]}");
    }
    print("]}");
}
dofile(project+"/mod/narrative_expansion_stage1/content/encounters/third_witness.nut");
foreach(id,screen in ::NarrativeExpansion.MirrorText.Screens){
    local prose="[img]"+::NarrativeExpansion.MirrorText.Art[screen.Art]+"[/img]"+screen.Text;
    print(",{\"id\":"+quoted("event.ne_third_witness_enter."+id)+",\"title\":\"House of the Third Witness\",\"prompt\":"+quoted(prose)+",\"choices\":[");
    foreach(i,option in screen.Options){
        if(i>0)print(",");
        print("{\"id\":"+quoted(option.ID)+",\"label\":"+quoted(option.Label)+",\"text\":"+quoted(prose)+",\"close\":\"Return outside.\",\"from\":\"A\",\"next\":false,\"variants\":[");
        if("PendingHelmText" in screen)print("{\"profile\":\"helm_pending\",\"text\":"+quoted("[img]"+::NarrativeExpansion.MirrorText.Art[screen.Art]+"[/img]"+screen.PendingHelmText)+"}");
        print("]}");
    }
    print("]}");
}
dofile(project+"/mod/narrative_expansion_stage1/content/encounters/old_craft.nut");
dofile(project+"/mod/narrative_expansion_stage1/core/old_craft_ledger.nut");
dofile(project+"/mod/narrative_expansion_stage1/integration/old_craft.nut");
::World <- {Flags={function get(key){return key=="NE090.Staters" ? 6:false;}}};
::NarrativeExpansion.OldCraftTreatments <- {function mutations(bro){return [];}};
local displayBro={
    function getNameOnly(){return "Albrecht of the Old Crossing";},
    function getSkills(){return {function hasSkill(id){return false;}};}
};
local displayEvent={m={NEActors={brother=displayBro,subject=displayBro}}};
foreach(id,screen in ::NarrativeExpansion.OldCraftText.Screens){
    local prose="[img]"+::NarrativeExpansion.OldCraftText.Art[screen.Art]+"[/img]"+::NarrativeExpansion.OldCraft.render(screen.Text,displayEvent);
    print(",{\"id\":"+quoted("event.ne_old_craft_enter."+id)+",\"title\":"+quoted(screen.Title)+",\"prompt\":"+quoted(prose)+",\"choices\":[");
    foreach(i,option in screen.Options){if(i>0)print(",");
        print("{\"id\":"+quoted(option.ID)+",\"label\":"+quoted(option.Label)+",\"text\":"+quoted(prose)+",\"close\":\"Leave.\",\"from\":\"A\",\"next\":false,\"variants\":[]}");
    }print("]}");
}
if(withVignettes)::loadfile(project+"/tests/browser-vignettes.nut").call(getroottable(),project);
print("]\n");
