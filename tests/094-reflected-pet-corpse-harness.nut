local root=vargv[0],reference=vargv[1],passed=0,hooks={};
function check(value,label){if(!value)throw label;passed++;}
::inherit <- function(path,definition){return definition;};
::Const <- {Corpse={Items="unsafe",IsConsumable=true,IsResurrectable=true,Value=1.0,Hitpoints=1.0,CorpseName="",IsHeadAttached=true,Tile=null},FatalityType={Decapitated=1}};
::NarrativeExpansion <- {MH={hook=function(path,fn){local q={};foreach(name in ["create","onExecute","onDeserialize","gatherLoot","onActorDied","onUse","generateCorpse"])q[name] <- null;fn(q);hooks[path] <- q;}}};
dofile(root+"/mod/narrative_expansion_stage1/integration/mirror_hooks.nut");
foreach(kind in ["wardog","warhound"]){
    dofile(reference+"/scripts/entity/tactical/"+kind+".nut");
    local native=getroottable()[kind].generateCorpse,wrapped=hooks["scripts/entity/tactical/"+kind].generateCorpse(native),calls=0;
    local actor={Reflected=false,getFlags=function(){local owner=this;return {get=function(key){return key=="NE080.ReflectedAnimal" && owner.Reflected;}};},getName=function(){return "Actual native dog";},
        getItems=function(){return {prepareItemsForCorpse=function(killer){calls++;return "native possessions";}};}};
    foreach(marked in [false,true])foreach(tile in [null,{ID=7}])foreach(fatality in [0,1]){
        actor.Reflected=marked;local before=calls,c=wrapped.call(actor,tile,fatality,null);
        check(calls==before+1,"native corpse callback runs exactly once");
        check(c.CorpseName==actor.getName() && c.Tile==tile && c.IsHeadAttached==(fatality!=1),"native corpse identity, tile and fatality retained");
        if(marked)check(c.Items==null && !c.IsConsumable && !c.IsResurrectable && c.Value==0.0 && c.Hitpoints==0.0,"reflected pet has no food, revival, value or copied items");
        else check(c.Items=="native possessions" && c.IsConsumable && !c.IsResurrectable && c.Value==1.0 && c.Hitpoints==1.0,"ordinary pet corpse unchanged");
    }
}
check(hooks.len()==9,"both native pet families hooked through Modern Hooks");
print("PASS "+passed+" native reflected pet corpse checks\n");
