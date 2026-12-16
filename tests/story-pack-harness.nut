// Use the existing native event/manager fixture, then load the generated companion.
local root = vargv[0];
::loadfile(root + "/tests/010-director-harness.nut").call(getroottable(),root);
local N=::NarrativeExpansion,D=N.Director,V=N.VignetteRuntime,checks=0;
local check=function(ok,message){if(!ok)throw message;checks++;};
local refuses=function(action,message){local failed=false;try{action();}catch(error){failed=true;}check(failed,message);};
N.ID <- "mod_narrative_expansion_stage1";
local id="event.ne_pack.mod_ne_roadside_example.loose_peg";
local ownerID="mod_ne_roadside_example";
local indexSize=D.Index.len(),vignetteSize=D.Vignettes.len();
check(!(id in D.Index),"the default director has no external content");
::StoryPackFixtureMod <- class {
    ID=null;Queued=null;
    constructor(_id){this.ID=_id;}
    function require(expression){if(expression!="mod_narrative_expansion_stage1 >= 0.18.1")throw "wrong example dependency";}
    function queue(order,callback){if(order!=">mod_narrative_expansion_stage1")throw "wrong example load order";this.Queued=callback;}
};
::Hooks <- {
    Mods={},
    function register(id,version,name){local mod=::StoryPackFixtureMod(id);this.Mods[id] <- mod;return mod;},
    function hasMod(id){return id in this.Mods;},
    function getMod(id){return this.Mods[id];}
};
dofile(root+"/mod/narrative_expansion_stage1/integration/story_packs.nut");
local API=N.StoryPacks,original=API.registerVignettes;
local incoming=null,owner=null,result=null;
API.registerVignettes=function(handle,pack){owner=handle;incoming=pack;return {OK=true};};
dofile(root+"/modder/story-pack/mod/scripts/!mods_preload/mod_ne_roadside_example.nut");
::Hooks.getMod(ownerID).Queued();
API.registerVignettes=original;
check(owner==::Hooks.getMod(ownerID) && incoming.owner==ownerID,"generated companion queues its real registered handle");
check(!API.registerVignettes(::StoryPackFixtureMod(ownerID),incoming).OK,"different handle cannot claim the registered owner");
local absent=clone incoming;absent.owner="mod_missing_example";
check(API.registerVignettes(owner,absent).Code=="invalid_owner","unregistered owners are refused without querying the missing Mod");
local valid=clone incoming.stories[0],bad=clone valid;
bad.id="bad";bad.body="%randombrother%";
local all=clone incoming;all.stories=[valid,bad];
check(API.registerVignettes(owner,all).Code=="invalid_story" && D.Index.len()==indexSize,"invalid batch inserts no prefix");
bad.body="A spare peg.";bad.choices=[{id="up",label="Do it.",text="Done.",effect="unexpected_function"}];
check(API.registerVignettes(owner,all).Code=="invalid_story","arbitrary effects are refused");
bad.choices=[{id="up",label="Do it.",text="Done.",effect="lose_tools_small"}];
check(API.registerVignettes(owner,all).Code=="invalid_story","at least one effect-free exit is required");
bad.choices=valid.choices;bad.id=valid.id;
check(API.registerVignettes(owner,all).Code=="duplicate_story","duplicate story IDs are rejected before insertion");
::Hooks.getMod(ownerID).Queued();
check(D.Index.len()==indexSize+1 && D.Vignettes.len()==vignetteSize+1 && id in D.Index,"exactly one external vignette appears");
incoming.stories[0].body="Mutated";
incoming.stories[0].choices[0].effect="gain_crowns_small";
check(D.Vignettes[id].sections[0].variants[0].text!="Mutated" && D.Vignettes[id].choices[0].effects[0].id=="lose_tools_small","provider cannot mutate admitted definition");
check(API.registerVignettes(owner,incoming).Code=="duplicate_owner","an owner registers exactly once");
::World.Events.m.Events=[];::World.Events.m.SpecialEvents=[];::World.Events.m.ActiveEvent=null;
::World.Events.create();
check(API.registerVignettes(owner,incoming).Code=="registration_closed","native event manager closes registration");
check(::World.Events.m.Events.len()==6,"pack adds no native gateway");
local rows=D.Buckets.vignette,meta=D.Index[id],definition=D.Vignettes[id];
D.Buckets.vignette=[meta];
local reset=function(saved=null){
    ::World.Flags=::makeFlags();
    if(saved!=null)::World.Flags.values=clone saved;
    else foreach(bro in ::World.roster.brothers)bro.getFlags().set("NE010.ParticipantUID",false);
    N.SceneSafety.advanceEpoch();
    ::World.Events.m.ActiveEvent=null;
};
local fire=function(){
    local gateway=::World.Events.getEvent("event.ne_gateway_vignette");
    gateway.onUpdateScore();
    check(gateway.getScore()==6,"external stories retain the existing gateway score");
    gateway.fire();
    local evt=::World.Events.m.ActiveEvent;
    check(evt.getID()==id && evt.m.ActiveScreen!=null,"native gateway did not show the external story; active="+evt.getID()+", failure="+(D.LastFailure==null ? "none" : D.LastFailure));
    return evt;
};
reset();
::World.clock.Days=6;
check(D.score("vignette",::World.Events)==0,"minimum day gates external eligibility");
::World.clock.Days=120;
::World.Assets.parts=10;::World.Assets.m.ArmorParts=10;
local active=fire(),before=clone ::World.Flags.values,body=::World.Flags.get("NE010.Body");
check(::World.Flags.get("NE010.Count."+id)==1 && body.find("{brother}")==null,"one occurrence and resolved role are saved");
reset(before);active=fire();
check(::World.Flags.get("NE010.Body")==body && ::World.Flags.get("NE010.Count."+id)==1,"prepared restoration keeps exact prose and count");
local payment=active.m.NEVignette.choices[0];
V.choose(active,0,payment,{List=[]});
V.choose(active,0,payment,{List=[]});
check(::World.Assets.parts==9 && ::World.Flags.get("NE010.Status")=="completed","repeated existing transaction charges once");
local completed=clone ::World.Flags.values;
reset(completed);active=fire();
V.choose(active,0,active.m.NEVignette.choices[0],{List=[]});
check(::World.Assets.parts==9,"restored completed result does not charge again");
D.closed(active,::World.Flags,N.SceneSafety.Epoch);
::World.clock.Days=160;
check(D.explain(id).Reason=="occurrence_limit","paid and closed story cannot repeat even after cooldown");
reset(before);
::World.Flags.set("NE010.ExternalRevision","different");
D.reconcile();
check(D.pending()==null && ::World.Flags.get("NE010.Status")=="abandoned" && ::World.Flags.get("NE010.Count."+id)==1,"changed definition retires pending occurrence");
reset(before);
::World.Flags.set("NE010.Status","started");
delete D.Vignettes[id];delete D.Index[id];D.Buckets.vignette=[];
D.reconcile();
check(D.pending()==null && ::World.Flags.get("NE010.Status")=="interrupted","removed provider retires an in-flight answer without replay");
reset(completed);D.reconcile();
check(D.pending()==null && ::World.Flags.get("NE010.Status")=="completed" && ::World.Assets.parts==9,"completed removal preserves effects and terminal receipt");
reset();
::World.Flags.set("NE010.PendingID","event.ne_vignette_unknown");
refuses(function(){D.reconcile();},"unknown built-in IDs still fail closed");
D.Vignettes[id] <- definition;D.Index[id] <- meta;D.Buckets.vignette=rows;
print("PASS "+checks+" external story pack contracts\n");
