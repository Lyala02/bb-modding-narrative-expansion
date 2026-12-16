// Exercise every shipped story definition through Dossier's owner registry.
local root=vargv[0],dossier=vargv[1],owner="mod_narrative_expansion_stage1",checks=0;
local check=function(ok,description){if(!ok)throw description;checks++;};
::DynamicCharacterDossier <- {
    Store={Maximum=2147483647,copy=function(value){return clone value;}},
    Milestones={definition=function(id){return null;}}
};
local D=::DynamicCharacterDossier;
dofile(dossier+"/mod/dynamic_character_dossier/core/extensions.nut");
dofile(dossier+"/mod/dynamic_character_dossier/core/narrative.nut");
local E=D.Extensions,realSymbols="registerMilestoneSymbol" in E;
local expected={
    red_reader=["Notable",0,"ui/skills/ne_red_reader.png","the Red Reader",false],
    measured=["Notable",0,"ui/skills/ne_measured.png","the Measured",false],
    bellkeeper=["Notable",0,"ui/skills/ne_bellkeeper.png","the Bellkeeper",false],
    smoke_breather=["Notable",0,"ui/skills/ne_smoke_breather.png","the Smoke-Breather",false],
    twice_tested=["Renowned",12,"ui/skills/ne_twice_tested.png","the Twice-Tested",false],
    made_whole=["Legendary",13,"ui/skills/ne_made_whole.png","the Restored",false],
    remembered_form=["Mythical",13,"ui/skills/ne_remembered_form.png","the Recalled",false],
    stillwater_keeper=["Renowned",12,"ui/skills/ne_stillwater_keeper.png","of Stillwater",false],
    ninth_seat=["Legendary",13,"ui/traits/ne_ninth.png","the Ninth",true],
    ashen_master=["Legendary",10,"ui/traits/ne_bladebound.png","the Bladebound",true]
};
local legacy={};
foreach(mode in ["legacy","unadvertised","symbols"]){
    D.Narrative.Definitions={};E.Providers={};
    if(realSymbols)E.MilestoneSymbols={};
    local received={},api={
        hasCapability=function(key){return key!="milestone_symbol_icons_v1" || mode=="symbols";},
        registerStoryReward=function(id,row){},
        registerStoryDistinction=function(id,row){return D.Narrative.register(owner,id,row);}
    };
    if(mode!="legacy")api.registerMilestoneSymbol <- function(id,symbol){
        check(id in D.Narrative.Definitions && !(id in received),"symbol admission follows one owned story definition");
        received[id] <- clone symbol;
        if(realSymbols)E.registerMilestoneSymbol(owner,id,symbol);
    };
    ::NarrativeExpansion <- {ID=owner,HasDossier=true,Extension=api};
    foreach(path in ["content/rewards","integration/ninth","integration/stories","integration/old_craft_history"])
        dofile(root+"/mod/narrative_expansion_stage1/"+path+".nut");
    check(D.Narrative.Definitions.len()==10,"exactly ten story medals register in "+mode);
    check(received.len()==(mode=="symbols" ? 10 : 0),"optional API is never used without advertised support");
    foreach(key,row in expected) {
        local id=owner+":"+key,def=D.Narrative.Definitions[id].Definition;
        check(def.Tier==row[0] && def.Icon==row[2] && def.Title==row[3] && def.Hidden==row[4],"existing ID, tier, title and icon stay intact for "+key);
        if(mode=="legacy")legacy[id] <- clone def;
        else foreach(field,value in legacy[id])check(def[field]==value,"the optional lane cannot alter existing definition "+key+" "+field);
        if(mode=="symbols")check(received[id].Tier==def.Tier && received[id].Inset==row[1],"expected crop policy for "+key);
    }
    if(realSymbols) {
        // The exact approved story definition lives in the saved award. The UI
        // overlay may use host art metadata without altering the stored snapshot.
        local id=owner+":ashen_master",saved=D.Narrative.newData(),def=D.Narrative.Definitions[id].Definition;
        local outcome={Title="Test outcome",Text="Test result.",Item="",Event=owner+":event",Choice=owner+":choice",Instance=owner+":instance",Participants=[]};
        saved.Outcomes.push({Owner=owner,Day=1,Outcome=outcome});
        saved.Awards[id] <- {Owner=owner,Day=1,Definition=clone def,Proof=D.Narrative.key(outcome)};
        local view=D.Narrative.list({StoryData=saved})[0];
        check(view.Icon==def.Icon && !("IconFrame" in saved.Awards[id].Definition),"art overlay does not touch the recorded award icon or schema");
        check(mode=="symbols" ? view.IconFrame=="ui/milestones/dcd_tier/legendary.png" && view.IconInset==10 : !("IconFrame" in view),"old Bladebound award receives the Legendary display only with the provider opt-in");
        E.Providers={};view=D.Narrative.list({StoryData=saved})[0];
        check(!view.ProviderAvailable && !("IconFrame" in view) && view.Icon==def.Icon,"an unavailable provider retains saved metadata without an active symbol override");
    }
}
::NarrativeExpansion <- {ID=owner,HasDossier=false,Extension=null};
dofile(root+"/mod/narrative_expansion_stage1/integration/old_craft_history.nut");
check(::NarrativeExpansion.OldCraftHistory.api()==null,"standalone Old Craft never calls Dossier art registration");
print("PASS "+checks+" NE story medal registration checks; paired symbol registry="+realSymbols+"\n");
