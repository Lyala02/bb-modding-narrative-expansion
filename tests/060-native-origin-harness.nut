// Installed native origins/background constructors and the native hiring handler.
// Roster/world services are fixtures; no native game or save acceptance claim.
local project=vargv[0],reference=vargv.len()>1?vargv[1]:"C:/path/to/.../reference/vanilla",checks=0;
local expect=function(ok,message){if(!ok)throw "FAIL "+message;checks++;};
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1"};
dofile(project+"/mod/narrative_expansion_stage1/core/packs.nut");
::Math <- {function rand(a,b){return a;},function ceil(value){return ::ceil(value);}};
::Const <- {Faces={AllMale=[],SmartMale=[]},Hair={CommonMale=[],TidyMale=[],UntidyMale=[]},HairColors={All=[],Young=[],Old=[]},Beards={All=[],Tidy=[],Untidy=[]},Bodies={Skinny=[],Muscular=[]},UI={Error={RosterEntryNotFound=1,NotEnoughMoney=2,NotEnoughRosterSpace=3}}};
::character_background <- {m={ID="",Name="",Icon="",BackgroundDescription="",GoodEnding="",BadEnding="",HiringCost=0,DailyCost=0,Excluded=[],Faces=[],Hairs=[],HairColors=[],Beards=[],Bodies=[],IsLowborn=false,IsNew=true,IsCombatBackground=false,Level=1,Titles=[],IsScenarioOnly=false},function onChangeAttributes(){return {};},function create(){},function getID(){return this.m.ID;},function getName(){return this.m.Name;},function isLowborn(){return this.m.IsLowborn;},function isCombatBackground(){return this.m.IsCombatBackground;}};
::character_background.setdelegate(getroottable());
::ui_module <- {m={RosterID=1,Parent=null}};::ui_module.setdelegate(getroottable());
::inherit <- function(path,body){
    local segments=split(path,"/"),name=segments[segments.len()-1],parent=name in getroottable() ? getroottable()[name] : ::ui_module;
    local own=body.m;body.m=clone parent.m;foreach(k,v in own)body.m[k] <- v;
    body.setdelegate(parent);local alias=clone parent;alias.m=body.m;body[name] <- alias;return body;
};
dofile(reference+"/scripts/scenarios/world/starting_scenario.nut");::starting_scenario.setdelegate(getroottable());
local originNames=["starting","anatomists","beast_hunters","cultists","deserters","early_access","gladiators","lone_wolf","manhunters","militia","paladins","raiders","random","rangers","southern_quickstart","trader","tutorial"];
foreach(name in originNames)if(name!="starting")dofile(reference+"/scripts/scenarios/world/"+name+"_scenario.nut");
foreach(name in ["gravedigger","fisherman","militia","minstrel","juggler","miner","messenger","retired_soldier"]){dofile(reference+"/scripts/skills/backgrounds/"+name+"_background.nut");}
foreach(name in ["corpse_carter","tollboat_hand","disbanded_levy","last_watchman","uncounted","company_cantor","caravan_ropewalker","siege_sapper","disgraced_bailiff","broken_banner_veteran"]){dofile(project+"/mod/scripts/skills/backgrounds/ne_"+name+"_background.nut");}
local makeBackground=function(name){local background=clone getroottable()[name];background.m=clone background.m;
    local baseName=name=="ne_company_cantor_background" ? "minstrel_background":name=="ne_caravan_ropewalker_background" ? "juggler_background":["ne_corpse_carter_background","ne_last_watchman_background"].find(name)!=null?"gravedigger_background":name=="ne_tollboat_hand_background"?"fisherman_background":"militia_background";
    local personal={ne_siege_sapper_background="miner_background",ne_disgraced_bailiff_background="messenger_background",ne_broken_banner_veteran_background="retired_soldier_background"};if(name in personal)baseName=personal[name];
    local alias=clone getroottable()[baseName];alias.m=background.m;background[baseName] <- alias;background.create();return background;};
local roster=function(){return {brothers=[],function getAll(){return clone this.brothers;},function getSize(){return this.brothers.len();},function add(bro){this.brothers.push(bro);},function remove(bro){local i=this.brothers.find(bro);if(i!=null)this.brothers.remove(i);}};};
::NativePlayerRoster <- roster();::NativeHiringRoster <- roster();
::World <- {Flags={},Assets={origin=null,m={HiringCostMult=1.0},money=1000,maximum=20,function getOrigin(){return this.origin;},function getMoney(){return this.money;},function addMoney(amount){this.money+=amount;},function getFood(){return 0;},function getBrothersMax(){return this.maximum;}},
    EntityManager={settlements=[],function getSettlements(){return this.settlements;}},function getRoster(id){return ::NativeHiringRoster;},function getPlayerRoster(){return ::NativePlayerRoster;},
    Statistics={flags={count=0,function increment(id){this.count++;}},function getFlags(){return this.flags;}}};
::NarrativeExpansion.SceneSafety <- {Epoch=1,function active(bro){return bro!=null && ::NativePlayerRoster.brothers.find(bro)!=null;},function unwrap(bro){return bro;}};
::NarrativeExpansion.Reactions <- {function settled(){return true;}};
::BGHooks <- {};
::NarrativeExpansion.MH <- {function hook(path,callback){local q={m={},updateRoster=null,queryHireInformation=null,onHireRosterEntry=null};callback(q);::BGHooks[path] <- q;},function hookTree(path,callback){local q={onUpdateDraftList=null};callback(q);::BGHooks[path] <- q;}};
::RecordedHires <- [];
::HireProvenanceFailure <- null;::HireProvenanceLogs <- [];
::NarrativeExpansion.BB <- {function log(message){::HireProvenanceLogs.push(message);}};
::Dossier <- {function record(bro,kind,payload,options){if(::HireProvenanceFailure=="denied")return false;if(::HireProvenanceFailure=="throw")throw "Native hire record fixture failure";::RecordedHires.push({Bro=bro,Kind=kind,Payload=payload,Options=options});return true;},function has(...){return false;}};
dofile(project+"/mod/narrative_expansion_stage1/integration/backgrounds.nut");
local B=::NarrativeExpansion.Backgrounds,P=::NarrativeExpansion.Packs;
local actualBackgrounds=[];
foreach(def in B.Definitions){local background=makeBackground(def.Script);actualBackgrounds.push(background);
    expect(background.getID()==def.ID && background.isLowborn()==(["minstrel_background","juggler_background","messenger_background","retired_soldier_background"].find(def.Base)==null),"actual new constructor retains its unique identity and native lowborn property");
    local native=getroottable()[def.Base];expect((background.onChangeAttributes==native.onChangeAttributes)==(["ne_last_watchman_background","ne_uncounted_background"].find(def.Script)==null),"ordinary backgrounds inherit native ranges; the event-only Watchman supplies his own profile");}
foreach(name in originNames){
    local native=clone getroottable()[name+"_scenario"];native.m=clone native.m;::World.Assets.origin=native;
    if(name!="starting")native.create();
    foreach(coast in [false,true]){
        B.CurrentSettlement={coast=coast,function isCoastal(){return this.coast;}};
        local draft=["gravedigger_background","fisherman_background","militia_background"];
        local wrapped=::BGHooks["scripts/scenarios/world/starting_scenario"].onUpdateDraftList(native.onUpdateDraftList.bindenv(native));wrapped(draft);
        foreach(def in B.Definitions)expect((draft.find(def.Script)!=null)==(!("EventOnly" in def) && (!def.Coastal||coast)),"actual origin preserves pool eligibility, coastal restriction and event-only exclusion: "+name);
        foreach(def in B.Definitions)expect(B.allowed(def.Script)==(name!="militia" || ["minstrel_background","juggler_background","messenger_background","retired_soldier_background"].find(def.Base)==null),"actual origin permits only equivalent baseline event recruits: "+name);
        local candidates=roster();foreach(background in actualBackgrounds)candidates.add({bg=background,function getBackground(){return this.bg;}});
        native.onUpdateHiringRoster(candidates);expect(candidates.getSize()==B.Definitions.len()-(name=="militia" ? 4:0),"actual native hiring filter agrees with event admission: "+name);
        foreach(bro in candidates.getAll())expect(bro.getBackground().getID().find("background.ne_")==0,"origin integration never rewrites background identity");
    }
}
// Militia rejects an actual non-lowborn control through its native filter.
local reject=roster();reject.add({function getBackground(){return {function isLowborn(){return false;}};}});::militia_scenario.onUpdateHiringRoster(reject);expect(reject.getSize()==0,"native origin control proves rejection filter executes");
B.CurrentSettlement={function isCoastal(){return true;}};local excluded=["militia_background"];B.addFiltered(excluded);
expect(excluded.find("ne_corpse_carter_background")==null && excluded.find("ne_tollboat_hand_background")==null,"pool injection never reintroduces excluded baselines");
local originals=[];
foreach(background in actualBackgrounds){local bro={bg=background,flags={},hired=false,function getFlags(){return this.flags;},function getBackground(){return this.bg;},function getHiringCost(){return this.bg.m.HiringCost;},function onHired(){this.hired=true;}};originals.push(bro);::NativeHiringRoster.add(bro);}
::NativePlayerRoster.add(originals[0]);
P.request("Backgrounds",false);local untouched=["gravedigger_background"];B.addFiltered(untouched);expect(untouched.len()==1,"disabled background pack adds no future pool entries");
expect(!B.allowed("ne_corpse_carter_background"),"disabled background pack rejects future event recruits");
::World.EntityManager.settlements=[{function getID(){return 1;}}];B.settlePools();expect(::NativeHiringRoster.getSize()==0 && ::NativePlayerRoster.getSize()==1 && originals[0].getBackground().getID()=="background.ne_corpse_carter","settled cleanup removes unhired recruits but preserves hired identity");
// Use the actual native paid hire handler under the production pack/record wrapper.
dofile(reference+"/scripts/ui/screens/world/modules/world_town_screen/town_hire_dialog_module.nut");
local dialog=clone ::town_hire_dialog_module;dialog.m=clone dialog.m;dialog.m.RosterID=1;dialog.m.Parent={function queryAssetsInformation(){return {};},function getMainDialogModule(){return {function reload(){}};}};
dialog.findEntityWithinRoster <- function(id){foreach(bro in ::NativeHiringRoster.getAll())if(bro==id)return bro;return null;};
local wrapper=::BGHooks["scripts/ui/screens/world/modules/world_town_screen/town_hire_dialog_module"].onHireRosterEntry(::town_hire_dialog_module.onHireRosterEntry.bindenv(dialog));
::NativePlayerRoster.brothers=[];::NativeHiringRoster.add(originals[1]);
local before=::World.Assets.money;
expect(wrapper.call(dialog,originals[1]).Result==::Const.UI.Error.RosterEntryNotFound && ::World.Assets.money==before && ::NativePlayerRoster.getSize()==0,"pack disabled after opening hiring dialog rejects before native cost/transfer");
P.request("Backgrounds",true);::World.Assets.money=0;
expect(wrapper.call(dialog,originals[1]).Result==::Const.UI.Error.NotEnoughMoney && ::RecordedHires.len()==0,"native poor hire grants no dossier provenance");
::World.Assets.money=1000;::World.Assets.maximum=0;
expect(wrapper.call(dialog,originals[1]).Result==::Const.UI.Error.NotEnoughRosterSpace && ::RecordedHires.len()==0,"native roster cap grants no provenance");
::World.Assets.maximum=20;
expect(wrapper.call(dialog,originals[1]).Result==0 && ::World.Assets.money==1000-originals[1].getHiringCost() && originals[1].hired && ::NativePlayerRoster.getSize()==1,"native successful hire transfers and charges its own cost once");
expect(::RecordedHires.len()==1 && ::RecordedHires[0].Bro==originals[1] && ::RecordedHires[0].Payload.event=="event.ne_hiring_pool","one public Dossier fact records actual successful hiring path");
expect(wrapper.call(dialog,originals[1]).Result==::Const.UI.Error.RosterEntryNotFound && ::RecordedHires.len()==1,"duplicate native hire cannot repeat charge or fact");
foreach(i,failure in ["denied","throw"]){local bro=originals[i==0?0:2];::NativePlayerRoster.brothers=[];::NativeHiringRoster.add(bro);::HireProvenanceFailure=failure;local money=::World.Assets.money;
    expect(wrapper.call(dialog,bro).Result==0 && ::World.Assets.money==money-bro.getHiringCost() && ::NativePlayerRoster.brothers.find(bro)!=null,"late provenance "+failure+" preserves the completed native hire/fee/UI result");
    expect(::RecordedHires.len()==1 && ::HireProvenanceLogs.len()==i+1 && ::HireProvenanceLogs.top().find("HIRING_PROVENANCE unavailable=")==0,"late provenance failure is logged without a fabricated public fact");
}
print("PASS "+checks+" NE0.6 installed origin/background/native hiring checks across "+originNames.len()+" native origins\n");
