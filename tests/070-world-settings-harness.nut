local root=vargv[0],checks=0,nativeCalls=0,syncCalls=0,worldHook=null,paused=true,settled=true;
function check(value,message){if(!value)throw message;checks++;}
::NarrativeExpansion <- {MH={hook=function(path,callback){if(path!="scripts/states/world_state")return;local q={m={},onShow=function(){},onUpdate=function(){},onInit=function(){},onSerialize=function(stream){},onDeserialize=function(stream){}};callback(q);worldHook=q;}}};
::NarrativeExpansion.Modules <- {Pending=true,synchronize=function(){syncCalls++;check(nativeCalls>0,"world update must run before synchronization");if(settled)this.Pending=false;}};
dofile(root+"/mod/narrative_expansion_stage1/integration/hooks.nut");
check(worldHook!=null && "onUpdate" in worldHook,"production world update hook registered");
local update=worldHook.onUpdate(function(){nativeCalls++;check(paused,"fixture intentionally leaves the native world paused");return 73;});
check(update()==73 && !::NarrativeExpansion.Modules.Pending && syncCalls==1,"paused world settles pending MSU changes without invoking event scheduler");
::NarrativeExpansion.Modules.Pending=true;settled=false;
check(update()==73 && ::NarrativeExpansion.Modules.Pending,"loading/combat boundary remains deferred by production synchronization guard");
settled=true;check(update()==73 && !::NarrativeExpansion.Modules.Pending,"first settled paused frame applies deferred changes");
local shown=0,observed=0;
::NarrativeExpansion.CrossModPilots <- {function observeClaim(){check(shown==1,"native show precedes claim observation");observed++;}};
local show=worldHook.onShow(function(){shown++;return 79;});
check(show()==79 && observed==1,"world show preserves native result and observes one settled claim");
print("PASS "+checks+" paused world settings070\n");
