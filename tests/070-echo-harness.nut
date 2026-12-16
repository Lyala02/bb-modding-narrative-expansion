// Independent AP oracles exercise the actual installed native perk callbacks.
local root=vargv[0],reference=vargv[1],msuReference=vargv[2],passed=0,hooks={};
function check(value,message){if(!value)throw message;passed++;}
::Math <- {max=function(a,b){return a>b?a:b;},min=function(a,b){return a<b?a:b;},abs=function(a){return a<0 ? -a : a;}};
::inherit <- function(path,definition){return definition;};
::Time <- {getRealTimeF=function(){return 0.0;}};
::Const <- {Tactical={TerrainType={Impassable=0}}};
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",Packs={enabled=function(pack){return true;}},
    EchoMarkers={remember=function(actor){},forget=function(actor){}},
    MH={hook=function(path,callback){local q={m={},update=null,isBusy=null,use=null,payForAction=null,buildPropertiesForUse=null,hasZoneOfControl=null,onTurnStart=null,onMovementStep=null,onUpdate=null,onTargetKilled=null,onAdded=null};callback(q);hooks[path] <- q;}}};
// Production balance is authored in code, even when MSU settings are available.
::NarrativeExpansion.SettingsMod <- {ModSettings={addPage=function(id,name=null){throw "Ashen Oath must not create a player tuning page";}}};
dofile(root+"/mod/narrative_expansion_stage1/core/echo_ledger.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/echoes.nut");
local N=::NarrativeExpansion,L=N.EchoLedger,state=L.newState(),effect={m={State=state,Config=N.SwordBalance.snapshot(),InBattle=true,NextAt=0.0}};
local owner={AP=9,Max=9,Dirty=false,getActionPoints=function(){return this.AP;},getActionPointsMax=function(){return this.Max;},setActionPoints=function(ap){this.AP=ap;},
    getID=function(){return 1;},isAlliedWith=function(target){return target.Ally;},setDirty=function(dirty){this.Dirty=dirty;},
    getSkills=function(){return {getSkillByID=function(id){return id=="effects.ne_echo" ? effect : null;},update=function(){}};}};
local active=owner;
::Tactical <- {TurnSequenceBar={getActiveEntity=function(){return active;}}};
dofile(reference+"/scripts/skills/perks/perk_berserk.nut");
dofile(reference+"/scripts/skills/traits/glorious_quickness_trait.nut");
local berserk=clone ::perk_berserk;berserk.m=clone ::perk_berserk.m;
local viper=clone ::glorious_quickness_trait;viper.m=clone ::glorious_quickness_trait.m;
foreach(perk in [berserk,viper]){perk.m.Container <- {getActor=function(){return owner;}};perk.getContainer <- function(){return this.m.Container;};perk.spawnIcon <- function(icon,tile){};}
owner.getTile <- function(){return {};};
local nativeBerserk=berserk.onTargetKilled,nativeViper=viper.onTargetKilled;
berserk.onTargetKilled=hooks["scripts/skills/perks/perk_berserk"].onTargetKilled(nativeBerserk);
viper.onTargetKilled=hooks["scripts/skills/traits/glorious_quickness_trait"].onTargetKilled(nativeViper);
local enemy={Ally=false},ally={Ally=true};
nativeBerserk.call(berserk,enemy,null);nativeViper.call(viper,enemy,null);
check(owner.AP==9 && berserk.m.IsSpent,"unmodified native perks cap their refunds at maximum AP");
berserk.onTurnStart();state.Replaying=true;berserk.onTargetKilled(enemy,null);
check(owner.AP==13 && berserk.m.IsSpent,"Echo Berserk immediately grants four AP above the maximum and consumes its native use");
viper.onTargetKilled(enemy,null);check(owner.AP==14,"Echo Quickness immediately adds its one AP to existing overflow");
berserk.onTargetKilled(enemy,null);check(owner.AP==14,"a second Echo kill cannot spend Berserk twice");
viper.onTargetKilled(enemy,null);check(owner.AP==15,"Quickness still qualifies for each Echo kill");
state.Replaying=false;viper.onTargetKilled(enemy,null);
check(owner.AP==16,"a later ordinary Quickness callback cannot erase already earned overflow");
berserk.onTurnStart();berserk.onTargetKilled(enemy,null);
check(owner.AP==20 && berserk.m.IsSpent,"an ordinary eligible Berserk refund also preserves existing overflow");
berserk.onTurnStart();state.Replaying=true;owner.AP=6;berserk.onTargetKilled(enemy,null);viper.onTargetKilled(enemy,null);
check(owner.AP==11,"partial AP receives exactly four plus one without double credit or a deferred release");
local before=owner.AP;berserk.onTurnStart();berserk.onTargetKilled(ally,null);viper.onTargetKilled(ally,null);
check(!berserk.m.IsSpent && owner.AP==before,"allied kills do not qualify");
active=null;berserk.onTargetKilled(enemy,null);viper.onTargetKilled(enemy,null);
check(owner.AP==before && !berserk.m.IsSpent,"inactive owner cannot receive an Echo refund");
active=owner;state.Replaying=false;owner.AP=3;berserk.onTargetKilled(enemy,null);viper.onTargetKilled(enemy,null);
check(owner.AP==8,"ordinary native kill refunds below the maximum stay unchanged");
berserk.onTurnStart();owner.AP=8;berserk.onTargetKilled(enemy,null);viper.onTargetKilled(enemy,null);
check(owner.AP==9,"ordinary native refunds do not invent overflow");
berserk.onTurnStart();effect.m.InBattle=false;state.Replaying=true;berserk.onTargetKilled(enemy,null);
check(owner.AP==9 && berserk.m.IsSpent,"the overflow adjustment is restricted to an active battle");effect.m.InBattle=true;state.Replaying=false;
state.Active=true;state.Recording=true;local coords=[{X=2,Y=3},{X=2,Y=4},{X=3,Y=4}];
check(L.record(state,"actives.swing",coords),"Swing action records once");coords[0].X=99;
check(state.Records[0].Coords.len()==3 && state.Records[0].Coords[0].X==2,"immutable three-hex recording");
check(L.record(state,"actives.swing",[{X=2,Y=3},{X=2,Y=4},{X=3,Y=4}]) && state.Records.len()==2,"overlapping Swings stay separate");
check(L.record(state,"actives.overhead_strike",[{X=2,Y=3}]) && state.Records[2].Coords.len()==1,"single target never widened");
check(L.record(state,"actives.split",[{X=2,Y=3},{X=2,Y=4}]) && state.Records[3].Coords.len()==2,"Split keeps two hexes");
state.Replaying=true;check(!L.record(state,"actives.swing",coords),"echo recursion excluded");state.Replaying=false;
L.endTurn(state);check(!L.record(state,"actives.swing",coords),"recording closes at turn boundary");
state.Spent=1;owner.AP=14;L.breakStance(state);check(state.Spent==1 && !state.Active && state.Records.len()==0 && owner.AP==14,"stance break preserves spent activation and immediately earned AP");
L.cleanup(state);check(!state.Pending && owner.AP==14 && !("Bank" in state),"cleanup drops the queue without a second AP wallet");
local config=N.SwordBalance.snapshot();
check(!("Settings" in N.SwordBalance),"fixed sword balance has no player setting registry");
N.SwordBalance.Settings <- {OwnerDamage={getValue=function(){return 200;}},OwnerDamageMin={getValue=function(){return 200;}}};
check(N.SwordBalance.snapshot().OwnerDamageMin==25 && N.SwordBalance.snapshot().OwnerDamageMax==30,"stale tuning values cannot override the authored balance");
delete N.SwordBalance.Settings;
N.SwordBalance.Defaults.OwnerDamageMin=20;
check(config.OwnerDamageMin==25 && N.SwordBalance.snapshot().OwnerDamageMin==20,"battle balance copy stays frozen");
N.SwordBalance.Defaults.OwnerDamageMin=25;
check(!("BankRefunds" in config),"the removed bank has no setting or battle snapshot state");
// Terrain adapters independently assert native Split/Swing strike order.
local tiles=[],origin={SquareCoords={X=1,Y=1},Level=0,getDirectionTo=function(tile){return 2;},hasNextTile=function(dir){return true;},getNextTile=function(dir){return tiles[dir];}};
for(local i=0;i<6;i++)tiles.push({SquareCoords={X=i,Y=0},Level=0,Type=1,IsEmpty=true,IsOccupiedByActor=false,hasNextTile=function(dir){return true;},getNextTile=function(dir){return {SquareCoords={X=2,Y=2},Level=0,Type=1,IsEmpty=true,IsOccupiedByActor=false};}});
local actor={getTile=function(){return origin;}};
local swing=N.Echoes.footprint(actor,tiles[2],"actives.swing"),split=N.Echoes.footprint(actor,tiles[2],"actives.split");
check(swing.len()==3 && swing[0].X==2 && swing[1].X==1 && swing[2].X==0,"native primary, previous direction, previous direction footprint");
check(split.len()==2 && split[1].Y==2,"native forward Split footprint");
tiles[1].Level=2;check(N.Echoes.footprint(actor,tiles[2],"actives.swing").len()==2,"native height restriction retained");
tiles[1].Level=0;tiles[1].IsEmpty=false;
check(N.Echoes.footprint(actor,tiles[2],"actives.swing").len()==2,"natural obstacle omitted from affected arc");
tiles[1].IsOccupiedByActor=true;check(N.Echoes.footprint(actor,tiles[2],"actives.swing").len()==3,"occupied actor hex remains recordable");
tiles[1].Type=0;check(N.Echoes.footprint(actor,tiles[2],"actives.swing").len()==2,"impassable terrain omitted even if malformed actor occupancy");
tiles[2].Level=2;check(N.Echoes.footprint(actor,tiles[2],"actives.overhead_strike").len()==0,"primary height is checked too");
local empty=L.newState();empty.Active=true;empty.Recording=true;
check(!L.record(empty,"actives.swing",[]) && empty.Records.len()==0,"empty filtered actions cannot create a replay cursor with no coordinate");
// Native child m tables delegate to inherited defaults. Action metadata must
// shadow those defaults rather than mutate a sibling's inherited values.
local defaults=clone hooks["scripts/skills/skill"].m,child={},sibling={};child.setdelegate(defaults);sibling.setdelegate(defaults);
owner.getFatigue <- function(){return 0;};
local scoped={m=child,getContainer=function(){return {getActor=function(){return owner;}};},getID=function(){return "actives.fixture";},getActionPointCost=function(){return 0;}};
scoped.use <- hooks["scripts/skills/skill"].use(function(tile,free=false){
    check(this.m.NEDirectUse && "NEDirectUse" in this.m && "NETargetCoords" in this.m,"direct action owns its native metadata slots");
    check(!sibling.NEDirectUse && sibling.NETargetCoords==null,"sibling defaults are untouched during action");return true;});
check(scoped.use(null),"delegated native action completes");
check(!scoped.m.NEDirectUse && scoped.m.NETargetCoords==null && !defaults.NEDirectUse,"action scope restores without mutating defaults");
local busyDefaults=clone hooks["scripts/skills/skill_container"].m,firstM={},secondM={};firstM.setdelegate(busyDefaults);secondM.setdelegate(busyDefaults);
state.Pending=true;state.Replaying=false;
local first={m=firstM,getActor=function(){return owner;}},second={m=secondM,getActor=function(){return owner;}};
first.isBusy <- hooks["scripts/skills/skill_container"].isBusy(function(){return false;});
second.isBusy <- hooks["scripts/skills/skill_container"].isBusy(function(){return true;});
check(first.isBusy() && "NENativeBusy" in first.m && !first.m.NENativeBusy,"pending echo masks input but stores native idle in an owned slot");
check(second.isBusy() && second.m.NENativeBusy && !first.m.NENativeBusy && !busyDefaults.NENativeBusy,"another container cannot replace the replay owner's native busy state");
// Exercise the enclosing native dispatch and property refresh, not isolated
// perk callbacks: update() caps AP after every kill and many other actions.
dofile(reference+"/scripts/skills/skill_container.nut");
local container=clone ::skill_container;container.m=clone ::skill_container.m;container.m.Actor=owner;container.m.Skills=[];container.m.SkillsToAdd=[];container.Math <- ::Math;
local properties={ActionPoints=9,getClone=function(){return clone this;}};
owner.Alive <- true;owner.isAlive <- function(){return this.Alive;};owner.getHitpointsMax <- function(){return 0;};
owner.getBaseProperties <- function(){return properties;};owner.setCurrentProperties <- function(p){this.Max=p.ActionPoints;};
owner.setFatigue <- function(value){};owner.getFatigueMax <- function(){return 100;};owner.onSkillsUpdated <- function(){};owner.updateOverlay <- function(){};
local nativeLookup=container.getSkillByID;
container.getSkillByID=function(id){return id=="effects.ne_echo" ? effect : nativeLookup.call(this,id);};
owner.getSkills=function(){return container;};
foreach(perk in [berserk,viper]){perk.m.Container=container;perk.isGarbage <- function(){return false;};perk.getID <- function(){return this==berserk ? "perk.berserk" : "trait.glorious";};
    foreach(name in ["onUpdate","onAfterUpdate","onWaitTurn","onResumeTurn","onNewRound"])perk[name] <- function(...){};}
local nativeUpdate=container.update;
owner.AP=13;nativeUpdate.call(container);check(owner.AP==9,"actual native container refresh reproduces the overflow clamp");
container.update=hooks["scripts/skills/skill_container"].update(nativeUpdate);
state= L.newState();effect.m.State=state;state.Replaying=true;owner.AP=9;berserk.onTurnStart();container.m.Skills=[berserk];
container.onTargetKilled(enemy,null);check(owner.AP==13 && berserk.m.IsSpent,"actual native kill dispatch retains the isolated Berserk refund after its final property update");
container.m.Skills.push(viper);container.update();check(owner.AP==13,"adding a second perk and refreshing properties retains already earned AP");
container.onTargetKilled(enemy,null);check(owner.AP==14,"actual next native kill adds Quickness without spending Berserk twice");
state.Replaying=false;container.onTargetKilled(enemy,null);check(owner.AP==15,"ordinary native kill dispatch and its update preserve the subsequent Quickness point");
state.Replaying=true;owner.AP=6;berserk.onTurnStart();container.onTargetKilled(enemy,null);check(owner.AP==11,"native complete partial-AP kill dispatch grants exactly four plus one");
container.onTargetKilled(enemy,null);check(owner.AP==12,"native subsequent kill preserves partial-case overflow and native Berserk consumption");
state.Replaying=false;owner.AP=14;properties.ActionPoints=7;container.update();check(owner.AP==7 && owner.Max==7,"a changed native AP maximum still clamps overflow");
properties.ActionPoints=0;container.update();owner.AP=14;container.update();check(owner.AP==0 && owner.Max==0,"a zero native AP maximum cannot retain overflow");
properties.ActionPoints=9;container.update();effect.m.InBattle=false;owner.AP=14;container.update();check(owner.AP==9,"property refresh outside battle retains the native cap");
effect.m.InBattle=true;owner.AP=8;container.update();check(owner.AP==8,"native property update never grants AP below the maximum");
owner.AP=14;container.m.IsUpdating=true;container.update();check(owner.AP==14,"nested native update early return adds no AP");container.m.IsUpdating=false;
owner.Alive=false;container.update();check(owner.AP==14,"dead actor refresh retains its native early return");owner.Alive=true;
local noActor={getActor=function(){return null;},update=hooks["scripts/skills/skill_container"].update(function(){return "native-null";})};
check(noActor.update()=="native-null","the wrapper leaves null actor handling to its original callback");
// Apply the installed MSU wrappers as Modern Hooks does, around the actual
// native update. No copied framework implementation or replacement clamp.
local msuHooks=null;
::Hooks <- {getMod=function(id){return {getVersion=function(){return 2;}};},SQClass={ModVersion=function(version){return 1;}}};
::MSU <- {MH={hook=function(path,callback){check(path=="scripts/skills/skill_container","installed MSU reference targets the native container");
    msuHooks=clone ::skill_container;msuHooks.m=clone ::skill_container.m;callback(msuHooks);}}};
dofile(msuReference);
container.m.ScheduledChangesSkills <- [];container.m.IsPreviewing <- false;
container.callSkillsFunction <- msuHooks.callSkillsFunction;container.callSkillsFunctionWhenAlive <- msuHooks.callSkillsFunctionWhenAlive;
foreach(name in ["onTargetKilled","onWaitTurn","onResumeTurn","onNewRound"])container[name]=msuHooks[name]();
foreach(perk in [berserk,viper])perk.softReset <- function(){};
local msuUpdate=msuHooks.update(nativeUpdate);container.update=msuUpdate;
owner.AP=13;container.update();check(owner.AP==9,"installed MSU wrapper still reaches the native property-update clamp");
container.update=hooks["scripts/skills/skill_container"].update(msuUpdate);
state.Replaying=true;owner.AP=9;berserk.onTurnStart();container.m.Skills=[berserk];container.onTargetKilled(enemy,null);
check(owner.AP==13 && berserk.m.IsSpent,"installed MSU nested native kill/update retains isolated Berserk 13/9 AP");
container.m.Skills.push(viper);container.update();container.onTargetKilled(enemy,null);
check(owner.AP==14,"installed MSU next-kill/update retains Quickness 14/9 AP");
owner.AP=6;berserk.onTurnStart();container.onTargetKilled(enemy,null);check(owner.AP==11,"installed MSU partial kill/update grants exactly 6 to 11 AP");
container.onTargetKilled(enemy,null);check(owner.AP==12,"installed MSU second partial kill/update grants exactly 12 AP");
state.Replaying=false;container.onTargetKilled(enemy,null);check(owner.AP==13,"installed MSU ordinary Quickness callback preserves earned overflow");
// Already granted points are ordinary AP: actual native inventory costs spend
// them directly. No payment hook, release timer or second credit is required.
::Const <- {Tactical={Settings={SwitchItemAPCost=4,SwitchTwoHanderAPCost=4,SwitchShieldAPCost=4}}};
::createColor <- function(value){return value;};
dofile(reference+"/scripts/items/item_container.nut");
local inventory=clone ::item_container;inventory.m=clone ::item_container.m;inventory.m.Actor=owner;inventory.Math <- ::Math;
inventory.getActionCost=function(items){return items[0];};
check(!("scripts/items/item_container" in hooks),"Echoes do not hook native inventory payment");
owner.AP=14;inventory.payForAction([4]);check(owner.AP==10,"actual native inventory costs directly spend overflow AP");
inventory.payForAction([0]);check(owner.AP==10,"a free inventory action grants no extra AP");
inventory.payForAction([2]);check(owner.AP==8,"later native costs simply consume the remaining AP");
// Compare each Echo's visual against its actual native onUse, while asserting
// that replay still makes only one native damage call per saved coordinate.
::Const <- {Tactical={Settings={AttackEffectFadeInDuration=150,AttackEffectStayDuration=0,AttackEffectFadeOutDuration=150},TerrainType={Impassable=0},AttackEffectBash="native-overhead",AttackEffectSplit="native-split",AttackEffectSwing="native-swing"},MoraleState={Fleeing=1}};
local visualCalls=0,attackCalls=0,nativeVisual=null,currentSkill=null;
local replayTarget={Ally=false,isAlive=function(){return true;},isAttackable=function(){return true;}};
local replayTile={SquareCoords={X=2,Y=2},Level=0,Type=1,IsEmpty=false,IsOccupiedByActor=true,getEntity=function(){return replayTarget;}};
local replayContainer={m={},isBusy=function(){return false;},getSkillByID=function(id){return id=="effects.ne_echo" ? effect : currentSkill;}};
local savedSkills=owner.getSkills,savedValid=N.Echoes.valid;
owner.getSkills=function(){return replayContainer;};owner.getTile=function(){return origin;};
owner.getCurrentProperties <- function(){return {IsStunned=false};};owner.getMoraleState <- function(){return 0;};
N.Echoes.valid=function(actor,effect){return true;};
::Tactical.getNavigator <- function(){return {isTravelling=function(actor){return false;}};};
::Tactical.getMapSize <- function(){return {X=10,Y=10};};::Tactical.getTileSquare <- function(x,y){return replayTile;};
foreach(name in ["overhead_strike","split","swing"]) {
    dofile(reference+"/scripts/skills/actives/"+name+".nut");local nativeSkill=getroottable()[name];nativeSkill.Const <- ::Const;
    nativeSkill.spawnAttackEffect <- function(tile,visual){nativeVisual=visual;};nativeSkill.attackEntity <- function(user,target){return false;};
    nativeSkill.onUse({isAlive=function(){return false;},getTile=function(){return origin;}},replayTile);
    currentSkill={isUsable=function(){return true;},spawnAttackEffect=function(tile,visual){check(tile==replayTile && visual==nativeVisual,"Echo uses the same effect as native "+name);visualCalls++;},
        attackEntity=function(user,target){check(user==owner && target==replayTarget,"Echo retains its owner and current hostile occupant");attackCalls++;}};
    state=L.newState();state.Pending=true;state.Records=[{Skill="actives."+name,Coords=[{X=2,Y=2}]}];effect.m.State=state;effect.m.NextAt=0.0;
    N.Echoes.tick(owner);
    check(!state.Replaying && state.Record==1,"native "+name+" replay consumes exactly one saved coordinate");
}
check(visualCalls==3 && attackCalls==3,"Split and Swing replay do not re-expand their areas");
check(effect.m.NextAt==::Time.getRealTimeF()+0.5,"native 300ms FX uses a half-second floor, never a 300-second anchor");
::Const.Tactical.Settings.AttackEffectStayDuration=800;
state=L.newState();state.Pending=true;state.Records=[{Skill="actives.swing",Coords=[{X=2,Y=2}]}];effect.m.State=state;effect.m.NextAt=0.0;N.Echoes.tick(owner);
check(::Math.abs(effect.m.NextAt-::Time.getRealTimeF()-1.1)<0.00001,"1100ms extended native FX delays release by 1.1 seconds");
::Const.Tactical.Settings.AttackEffectStayDuration=0;
// Recorded ground still receives its sword effect after the occupant leaves.
// Empty/allied ground never reaches native damage or target-only shield code.
::Const.Tactical.AttackEffectSplitShield <- "native-shield";
local emptyVisuals=[],emptyDamage=0;
currentSkill={isUsable=function(){return true;},spawnAttackEffect=function(tile,visual){emptyVisuals.push(visual);},
    attackEntity=function(user,target){emptyDamage++;},onVerifyTarget=function(origin,tile){throw "target-only verification on empty ground";},
    onUse=function(user,tile){throw "target-only use on empty ground";}};
replayTile.IsEmpty=true;replayTile.IsOccupiedByActor=false;
local nativeEntity=replayTile.getEntity;
replayTile.getEntity=function(){throw "empty ground has no entity";};
foreach(id in ["overhead_strike","split","swing","split_shield"]) {
    state=L.newState();state.Pending=true;state.Records=[{Skill="actives."+id,Coords=[{X=2,Y=2}]}];effect.m.State=state;effect.m.NextAt=0.0;
    N.Echoes.tick(owner);check(state.Record==1 && !state.Replaying,"empty replay advances exactly once without retaining replay state");
}
check(emptyVisuals.len()==4 && emptyVisuals[0]=="native-overhead" && emptyVisuals[1]=="native-split"
    && emptyVisuals[2]=="native-swing" && emptyVisuals[3]=="native-shield" && emptyDamage==0,"every supported empty footprint shows its native sword effect without damage");
replayTile.getEntity=nativeEntity;replayTile.IsEmpty=false;replayTile.IsOccupiedByActor=true;replayTarget.Ally=true;
state=L.newState();state.Pending=true;state.Records=[{Skill="actives.swing",Coords=[{X=2,Y=2}]}];effect.m.State=state;effect.m.NextAt=0.0;
N.Echoes.tick(owner);check(emptyVisuals.len()==5 && emptyDamage==0,"allies retain the footprint visual without friendly damage");
replayTarget.Ally=false;replayTile.IsOccupiedByActor=false;
state=L.newState();state.Pending=true;state.Records=[{Skill="actives.swing",Coords=[{X=2,Y=2}]}];effect.m.State=state;effect.m.NextAt=0.0;
N.Echoes.tick(owner);check(emptyVisuals.len()==5 && emptyDamage==0,"new natural obstacles receive neither visual nor damage");
replayTile.IsEmpty=true;replayTile.Level=2;
state=L.newState();state.Pending=true;state.Records=[{Skill="actives.swing",Coords=[{X=2,Y=2}]}];effect.m.State=state;effect.m.NextAt=0.0;
N.Echoes.tick(owner);check(emptyVisuals.len()==5 && emptyDamage==0,"unreachable elevation receives neither visual nor damage");
owner.getSkills=savedSkills;N.Echoes.valid=savedValid;
// Damage still uses native kill dispatch; Killing Frenzy needs no Echo hook.
dofile(reference+"/scripts/skills/perks/perk_killing_frenzy.nut");
local frenzy=clone ::perk_killing_frenzy,granted=null,frenzyResets=0;
local frenzyContainer={getActor=function(){return owner;},getSkillByID=function(id){return id=="effects.killing_frenzy" ? granted : effect;},add=function(fx){granted=fx;}};
frenzy.getContainer <- function(){return frenzyContainer;};frenzy.new <- function(path){return {reset=function(){frenzyResets++;}};};
owner.getSkills=function(){return frenzyContainer;};enemy.isAlliedWith <- function(actor){return false;};ally.isAlliedWith <- function(actor){return true;};
frenzy.onTargetKilled(enemy,currentSkill);check(granted!=null,"the unchanged native Killing Frenzy callback grants its effect");
frenzy.onTargetKilled(enemy,currentSkill);check(frenzyResets==1,"a later native hostile kill refreshes Killing Frenzy");
frenzy.onTargetKilled(ally,currentSkill);check(frenzyResets==1,"an allied kill cannot refresh Killing Frenzy");
owner.getSkills=savedSkills;
// The actual native AP setter accepts overflow. Its Wait/resume path preserves
// that counter, and the next native round resets it without any NE expiry code.
::Const <- {BloodType={None=0},MoraleState={Steady=0,Confident=1},MoraleCheckType={Default=0},FatalityType={None=0},DefaultMovementAPCost=[],DefaultMovementFatigueCost=[],
    Movement={LevelDifferenceActionPointCost=0,LevelDifferenceFatigueCost=0},Tactical={MovementType={Default=0}},ShakeCharacterLayers=[]};
::createVec <- function(x,y){return {X=x,Y=y};};::Math.round <- function(value){return value.tointeger();};::Math.floor <- function(value){return value.tointeger();};
dofile(reference+"/scripts/entity/tactical/actor.nut");
local nativeActor=clone ::actor;nativeActor.m=clone ::actor.m;nativeActor.Math <- ::Math;
properties.ActionPointsMult <- 1.0;properties.getVision <- function(){return 1;};
nativeActor.m.CurrentProperties=clone properties;
nativeActor.m.Items={onNewRound=function(){}};nativeActor.m.Skills=container;container.m.Actor=nativeActor;
nativeActor.isAlive <- function(){return true;};nativeActor.getID <- function(){return 1;};nativeActor.getTile <- function(){return {};};nativeActor.getFaction <- function(){return 0;};
nativeActor.showArrow <- function(value){};nativeActor.updateVisibility <- function(tile,vision,faction){};
nativeActor.getHitpointsMax <- function(){return 0;};nativeActor.getBaseProperties <- function(){return properties;};
nativeActor.setFatigue <- function(value){};nativeActor.getFatigueMax <- function(){return 100;};nativeActor.onSkillsUpdated <- function(){};nativeActor.updateOverlay <- function(){};
::Tactical.TurnSequenceBar.updateEntity <- function(id){};
nativeActor.setActionPoints(14);
check(nativeActor.getActionPoints()==14 && nativeActor.m.PreviewActionPoints==14,"native AP setter and preview retain earned overflow");
nativeActor.wait();check(nativeActor.m.IsWaitActionSpent && nativeActor.getActionPoints()==14,"actual native Wait dispatch and its property update preserve earned overflow");
nativeActor.onTurnResumed();check(nativeActor.getActionPoints()==14,"actual native resume dispatch and its property update preserve earned overflow");
nativeActor.onRoundStart();check(nativeActor.getActionPoints()==9 && nativeActor.m.PreviewActionPoints==9,"native round initialization resets overflow normally");
berserk.m.IsSpent=true;berserk.onTurnStart();check(!berserk.m.IsSpent,"the actual native next-turn callback restores Berserk availability");
::Const <- {SkillType={Active=1},SkillOrder={NonTargeted=2}};
dofile(root+"/mod/scripts/skills/actives/ne_remembered_cut.nut");
local nativeActive=::ne_remembered_cut;nativeActive.Const <- ::Const;
foreach(key in ["ID","Name","Description","Icon","IconDisabled","Overlay","Type","Order","IsActive","IsTargeted","ActionPointCost","FatigueCost","IsSerialized"])nativeActive.m[key] <- null;
nativeActive.create();
check(nativeActive.m.Order==2 && nativeActive.m.IsSerialized==false && nativeActive.m.ActionPointCost==0 && nativeActive.m.FatigueCost==15,"native stance constructor completes with real NonTargeted order and transient state");
print("PASS "+passed+" echo070\n");
