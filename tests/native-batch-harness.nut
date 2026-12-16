// Optional receipt wrapper preserves actual scene return/throw semantics.
local root=vargv[0],checks=0,rows=[],mode="normal",calls=0,diagnosticFailure=false;
seterrorhandler(function(error){}); // deliberate propagated-refusal fixture
function expect(value,message){if(!value)throw "FAIL "+message;checks++;}
::logWarning <- function(message){};
::World <- {Assets={getMoney=function(){return 500;}}};
::Dossier <- {hasCapability=function(id){return id=="native_batch_observer_v1";},
    reportTestObservation=function(check,status,detail){if(diagnosticFailure)throw "diagnostic fault";rows.push([check,status,detail]);}};
local ctx={state={event={get=function(key){return false;}}}};
::NarrativeExpansion <- {TestMode=true,Runner={context=function(event,screen){return ctx;},
    enterPrompt=function(event,screen){screen.Options.push({});return 17;},
    enterChoice=function(event,option,screen){calls++;if(mode=="refuse")throw "native refusal";return 23;}}};
dofile(root+"/mod/narrative_expansion_stage1/integration/native_batch.nut");
local event={m={NEDefinition={ID="event.ne.test"},NEActors={}}},screen={Options=[]},option={ID="accept",Outcome="accepted"},R=::NarrativeExpansion.Runner;
expect(R.enterPrompt(event,screen)==17 && screen.Options.len()==1,"prompt return/choices preserved");
expect(rows.top()[0]=="ne-prompt" && rows.top()[1]=="INFO","prompt observation cannot claim native pass");
expect(R.enterChoice(event,option,screen)==23 && calls==1,"choice run once and return preserved");
expect(rows.top()[1]=="INFO" && rows.top()[2].find("human_native")!=null,"real outcome receipt still requires confirmation");
mode="refuse";local refused=false;try{R.enterChoice(event,option,screen);}catch(e){refused=e=="native refusal";}
expect(refused && calls==2 && rows.top()[1]=="FAIL","original refusal propagates unchanged");
diagnosticFailure=true;mode="normal";
expect(R.enterChoice(event,option,screen)==23 && calls==3,"diagnostic error cannot change reward path");
print("PASS NE native batch observer "+checks+" checks\n");
