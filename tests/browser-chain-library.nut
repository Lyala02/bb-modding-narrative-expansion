// Browser data only. Actual production selectors, prompt, option admission and
// literal-text boundary run with declared native-service fixtures. Choice effects
// do not execute; results are the actual configured Runner result-screen text.
local project=vargv[0];
::ChainBrowser <- {Day=100,Roster=[],Flags=null};
function tags(){return {Values={},Writes=0,
    has=function(key){return key in this.Values;},
    get=function(key){return key in this.Values ? this.Values[key]:false;},
    set=function(key,value){this.Writes++;this.Values[key] <- value;}};}
function actor(uid,name){return {UID=uid,Name=name,Flags=tags(),
    isAlive=function(){return true;},getName=function(){return this.Name;},getNameOnly=function(){return this.Name;},
    getFlags=function(){return this.Flags;},getSkills=function(){return {hasSkill=function(id){return false;}};}};}
::World <- {Flags=tags(),Assets={getName=function(){return "The Long Road";}},
    State={getCombatStartTime=function(){return 0;},isPaused=function(){return false;},getPlayer=function(){return {hasPath=function(){return true;}};}},
    getTime=function(){return {Days=::ChainBrowser.Day};},
    getPlayerRoster=function(){return {getAll=function(){return ::ChainBrowser.Roster;},getSize=function(){return ::ChainBrowser.Roster.len();}};}};
::Tactical <- {State=null};
::Dossier <- {get=function(bro){return {UID=bro.UID};}};
::logInfo <- function(text){};
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",HasDossier=true,TestMode=false,PromptTests=false,
    Extension={hasCapability=function(id){return true;},registerStoryDistinction=function(id,definition){},isReady=function(){return true;},
        capture=function(bro){return {UID=bro.UID};},resolve=function(handle){foreach(bro in ::ChainBrowser.Roster)if(bro.UID==handle.UID)return bro;return null;}}};
foreach(module in ["core/state_store","core/conditions","core/effects","core/story_ledger","core/event_registry",
    "integration/battle_brothers","integration/scene_safety","integration/stories","custom/event_hooks","core/event_runner"])
    dofile(project+"/mod/narrative_expansion_stage1/"+module+".nut");
for(local i=1;i<vargv.len();i++)dofile(vargv[i]);
// Inheritance and the C++ formatter are explicit service edges. The latter is a
// sequential token-replacement model, not a claim to execute the game engine.
::inherit <- function(path,definition){if(path!="scripts/events/event")throw "Unexpected browser base";return definition;};
dofile(project+"/mod/scripts/events/ne_narrative_event.nut");
function replaceAll(text,token,value){local out="",cursor=0;
    while(cursor<text.len()){
        local at=text.find(token,cursor);
        if(at==null){out+=text.slice(cursor);break;}
        out+=text.slice(cursor,at)+value;cursor=at+token.len();
    }
    return out;
}
local nativeBase={buildText=function(text){return replaceAll(text,"%companyname%",::World.Assets.getName());}};
function quoted(value){local out="\"";for(local i=0;i<value.len();i++){local c=value.slice(i,i+1);
    out+=c=="\\" ? "\\\\":c=="\"" ? "\\\"":c=="\n" ? "\\n":c=="\r" ? "\\r":c=="\t" ? "\\t":c;}
    return out+"\"";
}
function json(value){local t=typeof value;if(t=="null")return "null";if(t=="string")return quoted(value);
    if(t=="bool" || t=="integer" || t=="float")return value.tostring();local out=[],join=function(rows,left,right){local s=left;foreach(i,row in rows)s+=(i ? ",":"")+row;return s+right;};
    if(t=="array"){foreach(v in value)out.push(json(v));return join(out,"[","]");}
    if(t=="table"){foreach(k,v in value)out.push(quoted(k)+":"+json(v));return join(out,"{","}");}
    throw "Plain browser JSON values only";
}
local N=::NarrativeExpansion,R=N.Runner,L=N.StoryLedger,rows=[],checks=0;
foreach(definition in N.Registry.Definitions){
    if(!("Chain" in definition) || ["posted_account","waystone_mark","later_oath"].find(definition.Chain.ID)==null)throw "Only the ten new chain definitions may be exported";
    local profiles=[{Name="default",Outcome="awakened",Present=true,Variation="unknown"}];
    if(definition.Chain.ID=="later_oath"){
        profiles=[];foreach(outcome in ["awakened","oathscarred"])foreach(present in [true,false])
            profiles.push({Name=outcome+(present ? "_present":"_absent"),Outcome=outcome,Present=present,Variation="unknown"});
    }else if(definition.Chain.ID=="waystone_mark" && definition.Chain.Stage=="pour"){
        profiles=[];foreach(variation in ["upper_run","flow_stopped","survey_requested"])
            profiles.push({Name=variation,Outcome="awakened",Present=true,Variation=variation});
    }
    foreach(profile in profiles){
        ::World.Flags=tags();N.SceneSafety.advanceEpoch();
        ::ChainBrowser.Roster=[actor(1,"Friedrich of the Old Stone Crossing")];
        if(profile.Present)::ChainBrowser.Roster.push(actor(2,"Bertram of the Narrow Road"));
        local historical={Stage="trial",Status=profile.Outcome=="awakened" ? "success":"failure",Day=60,Recipient=2,RecipientName="Bertram of the Narrow Road",Variation=profile.Outcome};
        L.write(::World.Flags,"ashen_oath",historical);
        L.write(::World.Flags,definition.Chain.ID,{Stage=definition.Chain.Stage,Status="waiting",Day=80,Recipient=0,RecipientName="",Variation=profile.Variation});
        local event=clone ::ne_narrative_event;
        event.m={NEDefinition=null,NEActors={},NEChoiceApplied=null,ID="",Title="",Cooldown=0,CooldownUntil=0.0,Screens=[]};event.event <- nativeBase;
        R.configure(event,definition);
        if(R.blockReason(event)!="eligible")throw "Declared browser profile is not production-eligible: "+definition.ID+" / "+profile.Name;
        R.prepare(event);local writes=::World.Flags.Writes;
        local prompt=event.m.Screens[0];R.enterPrompt(event,prompt);
        local visible={},choices=[],authored=[];
        foreach(option in prompt.Options)visible[option.getResult(event)] <- true;
        foreach(choice in definition.Choices){
            authored.push({id=choice.ID,label=choice.Label,text=choice.Text,close=choice.Close});
            if(!(choice.ID in visible))continue;
            if(choice.Effects.len()!=0 || "onResult" in definition)throw "This text-only exporter must not simulate dynamic effects/results";
            local result=R.resultScreen(choice);
            choices.push({id=choice.ID,label=event.buildText(R.option(choice).Text),text=event.buildText(result.Text),
                close=event.buildText(result.Options[0].Text),from="A",next=false,variants=[]});
        }
        local text=event.buildText(prompt.Text);
        if(choices.len()==0 || ::World.Flags.Writes!=writes)throw "Prompt and result presentation must be read-only and closeable";
        // A captured name containing a native token must remain literal after
        // the same production event.buildText boundary used for the export.
        local witness=event.m.NEActors.witness,oldName=witness.Name;witness.Name="Literal %companyname%";
        if(event.buildText("%witness% / %companyname%")!="Literal %companyname% / The Long Road")throw "Production literal name boundary failed";
        witness.Name=oldName;checks++;
        local literal={};foreach(k,v in event.m.NELiteralNames)literal[k] <- v;
        rows.push({id=definition.ID+"."+profile.Name,source_event=definition.ID,chain=definition.Chain.ID,stage=definition.Chain.Stage,
            profile=profile.Name,recipient_present=profile.Present,ashen_result=profile.Outcome,literals=literal,
            title=event.m.Title,prompt=text,source_prompt=definition.Text,authored_choices=authored,choices=choices,
            preview_scope="Production selectors/Runner prompt/option admission/ne_narrative_event.buildText; synthetic world and named actors; configured result text without executing effects."});
    }
}
print(json({schema=1,native_gameplay_accepted=false,human_taste_accepted=false,literal_boundary_checks=checks,events=rows})+"\n");
