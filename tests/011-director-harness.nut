// Extend the real native scheduler harness; public-provider fixtures are explicitly synthetic.
local root=vargv[0];::loadfile(root+"/tests/010-director-harness.nut").call(getroottable(),root);
local N=::NarrativeExpansion,D=N.Director,V=N.VignetteRuntime,C=N.StoryContext,L=N.DirectorRules,checks=0;
local check=function(ok,message){if(!ok)throw message;checks++;};
local refused=function(f,message){local failed=false;try{f();}catch(e){failed=true;}check(failed,message);};
::World.Flags=::makeFlags();::World.Flags.has <- function(k){return k in this.values;};N.SceneSafety.advanceEpoch();
::World.roster.brothers=[::FirstBro,::SecondBro];::World.clock.Days=120;
::Const.SkillType.PermanentInjury <- 8;::Const.SkillType.StatusEffect <- 16;::Const.SkillType.None <- 0;
::Const.SkillOrder.VeryLast <- 100;::Const.SkillOrder.Any <- 0;::Const.ProjectileType <- {None=0};
::Const.ItemSlot <- {Mainhand=0,Offhand=1};::Const.Items <- {ItemType={MeleeWeapon=1,RangedWeapon=2,Shield=4}};
foreach(bro in ::World.roster.brothers) {
    bro.skills.entries.clear();bro.skills.injuries <- [];
    bro.skills.getAllSkillsOfType <- function(type){return this.injuries;};bro.skills.update <- function(){};
    bro.getItems=function(){return {function getItemAtSlot(slot){return null;}};};
}
::FirstBro.background.id="background.farmhand";::SecondBro.background.id="background.apprentice";
::FirstBro.skills.entries["trait.dexterous"] <- true;
::FirstBro.skills.injuries=[{}];
local ctx=C.begin(),selector={id="one",query="any",backgrounds=["background.farmhand"],traits_all=["trait.dexterous"],traits_none=["trait.cruel"],equipment="unarmed"};
check(C.matches(ctx,::FirstBro,selector),"background, traits and equipment positive context");
check(!C.matches(ctx,::SecondBro,selector),"wrong background/trait refuses");
check(C.matches(ctx,::FirstBro,{query="permanent_injury"}),"current permanent injury positive");
check(!C.matches(ctx,::SecondBro,{query="permanent_injury"}),"lifetime history is not a current injury");
check(!C.matches(ctx,::FirstBro,{query="any",traits_none=["trait.dexterous"]}),"excluded trait refuses");
check(!C.matches(ctx,::FirstBro,{query="any",equipment="melee"}),"missing weapon refuses");
check(C.matches(ctx,::FirstBro,{query="injured"}),"current hitpoint injury positive");
local scarcity={participants=[{id="broad",query="any"},{id="scarce",query="any",backgrounds=["background.farmhand"]}],selector_keys={broad="broad",scarce="scarce"}};
local selected=C.select(C.begin(),scarcity);
check(selected.broad==::SecondBro && selected.scarce==::FirstBro,"distinct assignment does not greedily consume a scarce role");
local impossible=clone scarcity;impossible.participants=[{id="a",query="any",backgrounds=["background.farmhand"]},{id="b",query="any",backgrounds=["background.farmhand"]}];impossible.selector_keys={a="same",b="same"};
check(C.select(C.begin(),impossible)==null,"one native actor cannot fill two roles");
local r={minimum_day=5,minimum_roster=1,terrain="road",time="day",origins=["scenario.southern_mercenaries"],dlcs=["Desert"]};
check(C.requirements(C.begin(),r)=="dlc","missing DLC blocks before expensive facts");::Const.DLC.Desert=true;
check(C.requirements(C.begin(),r)=="eligible","origin and DLC positive");r.origins=["scenario.militia"];
check(C.requirements(C.begin(),r)=="origin","wrong origin refuses");r.origins=["scenario.southern_mercenaries"];
::World.clock.IsDaytime=false;check(C.requirements(C.begin(),r)=="time","night refuses a daylight scene");::World.clock.IsDaytime=true;
r.recent_battle_days <- 5;check(C.requirements(C.begin(),r)=="recent_battle","missing date never invents an earlier battle");
::World.Flags.set("NE010.LastBattleDay",117);check(C.requirements(C.begin(),r)=="eligible","observed recent battle qualifies");
::World.Flags.set("NE010.LastBattleDay",110);check(C.requirements(C.begin(),r)=="recent_battle","old battle is not fresh");
::World.Flags.set("NE010.LastBattleDay",121);refused(function(){C.recentBattle(C.begin(),5);},"future battle date refuses");::World.Flags.set("NE010.LastBattleDay",117);
// Characterized native crisis names, including CivilWar (not NobleWar).
dofile("C:/path/to/.../reference/vanilla/scripts/factions/faction_manager.nut");
::World.FactionManager <- clone ::faction_manager;::World.FactionManager.setdelegate(getroottable());
::World.FactionManager.m=clone ::faction_manager.m;::World.FactionManager.m.GreaterEvil=clone ::faction_manager.m.GreaterEvil;
::Const.World.GreaterEvilPhase <- {Live=2};::World.FactionManager.m.GreaterEvil.Type=1;::World.FactionManager.m.GreaterEvil.Phase=2;
delete r.recent_battle_days;r.crisis <- "noble";
check(C.requirements(C.begin(),r)=="eligible","actual native CivilWar method admits the noble crisis");r.crisis="holy";
check(C.requirements(C.begin(),r)=="crisis","different crisis refuses");
local tile={HasRoad=true,Type=1,function isSameTileAs(other){return this==other;}};::World.State.player.getTile=function(){return tile;};
::World.EntityManager <- {Towns=[],function getSettlements(){return this.Towns;}};
delete r.crisis;r.location <- "settlement";
check(C.requirements(C.begin(),r)=="location","a last-visited town does not imply current settlement presence");
::World.EntityManager.Towns=[{function getTile(){return tile;}}];
check(C.requirements(C.begin(),r)=="eligible","actual shared native tile qualifies a settlement");
// Public DCD fixtures keep observed/future/imported/importance negative controls separate.
::Dossier <- {Calls=0,Fact={Eligible=true,Observed=true,Day=115},Memory={Type="champion_kill",Day=115,Importance=1,Data={}},
    function getCounter(bro,key){this.Calls++;return bro.battles;},
    function get(bro){this.Calls++;return {UID=bro.getID()+100,History=[this.Memory]};},
    function getEligibility(bro,id){this.Calls++;return this.Fact;}};N.HasDossier=true;
ctx=C.begin();check(C.fact(ctx,::FirstBro,{id="champions_bane",within_days=20}),"observed deed freshness positive");
check(C.fact(ctx,::FirstBro,{id="champions_bane",within_days=20}) && ::Dossier.Calls==1,"public factual reads cached within one sweep");
::Dossier.Fact.Observed=false;check(!C.fact(C.begin(),::FirstBro,{id="champions_bane",within_days=20}),"unobserved imported progress is not witnessed history");
::Dossier.Fact.Observed=true;::Dossier.Fact.Day=121;
check(!C.fact(C.begin(),::FirstBro,{id="champions_bane",within_days=20}),"future deed refuses");::Dossier.Fact.Day=20;
check(!C.fact(C.begin(),::FirstBro,{id="champions_bane",within_days=20}),"old deed does not receive freshness");
local memory={types=["champion_kill"],within_days=20,minimum_importance=1};
check(C.memory(C.begin(),::FirstBro,memory),"recent notable public memory qualifies");
::Dossier.Memory.Importance=0;check(!C.memory(C.begin(),::FirstBro,memory),"ordinary memory cannot claim notable importance");
::Dossier.Memory.Importance=1;::Dossier.Memory.Data.imported <- true;
check(!C.memory(C.begin(),::FirstBro,memory),"imported memory cannot supply witnessed context");delete ::Dossier.Memory.Data.imported;
::Dossier.Memory.Day=121;check(!C.memory(C.begin(),::FirstBro,memory),"future memory refuses");::Dossier.Memory.Day=115;
ctx=C.begin();C.counter(ctx,::FirstBro,"battles");C.counter(ctx,::FirstBro,"battles");check(ctx.Queries==1,"same counter is queried once per sweep");
::World.clock.Days=121;refused(function(){C.counter(ctx,::FirstBro,"battles");},"cached context cannot cross days");::World.clock.Days=120;
ctx=C.begin();N.SceneSafety.advanceEpoch();refused(function(){C.check(ctx);},"same-flags load epoch invalidates context");
// Company integration consumes only the published facade and Dossier identities.
check(C.company(C.begin())==null,"absent company provider stays optional");
::CompanyProfile <- {APIVersion=1,Epoch=7,Available=true,
    function hasCapability(id){return id=="company_history_v1";},
    function getSummary(){return this.Available ? {Epoch=this.Epoch,Day=::World.clock.Days,Counters={victories=12},Recent=[{Owner="native",Kind="battles",Day=118,Participants=[{DossierUID=101},{DossierUID=102}]}]}:null;}};
ctx=C.begin();check(C.sharedBattle(ctx,::FirstBro,::SecondBro,5),"observed shared battle pair qualifies without inventing friendship");
check(!C.sharedBattle(C.begin(),::FirstBro,::SecondBro,1),"old shared battle is not fresh");
::CompanyProfile.Epoch++;refused(function(){C.check(ctx,true);},"provider epoch change rejects retained context");
::CompanyProfile.Available=false;check(!C.sharedBattle(C.begin(),::FirstBro,::SecondBro,5),"unready provider never fabricates a relationship");::CompanyProfile.Available=true;
N.HasDossier=false;check(!C.sharedBattle(C.begin(),::FirstBro,::SecondBro,5),"names are not a substitute for public actor identity");N.HasDossier=true;
local pair={participants=[{id="a",query="any"},{id="b",query="any",shared_battle_with={actor="a",within_days=5}}],selector_keys={a="any",b="any"}};
check(C.select(C.begin(),pair)!=null,"typed shared-battle selector finds a distinct real pair");
pair.selection_key <- "pair";ctx=C.begin();for(local i=0;i<5000;i++)C.select(ctx,pair,false);C.check(ctx,true);
check(ctx.Queries==4 && ctx.Selections.len()==1,"5000 identical pair selectors make only two identity and two company reads");
local summary=::CompanyProfile.getSummary;ctx=C.begin();C.company(ctx);::CompanyProfile.getSummary=function(){return null;};
refused(function(){C.check(ctx,true);},"provider readiness loss refuses stale context");::CompanyProfile.getSummary=summary;
delete ::CompanyProfile;delete ::Dossier;N.HasDossier=false;
// Actual proof scene: immutable conditional choices and typed component compatibility.
check(!V.compatible({requires_tokens=["mundane_account"]},{}),"incompatible ending refuses");
check(V.compatible({requires_tokens=["mundane_account"]},{mundane_account=true}),"compatible ending qualifies");
check(!V.compatible({excludes_tokens=["long_service"]},{long_service=true}),"mutually exclusive insert refuses");
::World.Flags=::makeFlags();::World.Flags.has <- function(k){return k in this.values;};N.SceneSafety.advanceEpoch();
::FirstBro.flags=::makeFlags();::SecondBro.flags=::makeFlags();
local def=D.Vignettes["event.ne_vignette_quiet_work"];D.reserve(D.Index[def.id]);
local event=::new("scripts/events/ne_vignette_event");event.configure(def);event.fire();
check(event.m.ActiveScreen.Options.len()==2,"patient brother receives the conditional rest choice");
local rest=def.choices[1],flags=::World.Flags;delete ::FirstBro.skills.entries["trait.dexterous"];
local accepted=clone flags.values;flags.set("NE010.Body",false);refused(function(){V.validateSaved(def);},"corrupt saved prose refuses instead of rerolling");flags.values=clone accepted;
delete flags.values["NE010.ChoiceAvailable.1"];refused(function(){V.validateSaved(def);},"missing saved choice availability refuses");flags.values=clone accepted;
flags.set("NE010.Choice","rest");refused(function(){V.validateSaved(def);},"prepared status cannot already contain an answer");flags.values=clone accepted;
V.preflight(event,rest);check(flags.get("NE010.ChoiceAvailable.1")==true,"offered dialogue remains fixed after a trait change");
check(::FirstBro.flags.get("NE010.LastStoryDay")==120,"selected participant receives a bounded repetition date");
local actorUID=::FirstBro.flags.get("NE010.ParticipantUID");
// Real native skill base, with a minimal native container fixture.
dofile("C:/path/to/.../reference/vanilla/scripts/skills/skill.nut");
local inherit=::inherit;::inherit=function(path,body){if(path!="scripts/skills/skill")return inherit(path,body);
    local out=clone body;out.setdelegate(::skill);out.m=clone ::skill.m;return out;};
dofile(root+"/mod/scripts/skills/effects/ne_vignette_rested_effect.nut");::inherit=inherit;
local factory=getroottable()["new"];getroottable()["new"]=function(path){if(path!="scripts/skills/effects/ne_vignette_rested_effect")return factory(path);
    local out=clone ::ne_vignette_rested_effect;out.m=clone ::skill.m;out.create();out.m.Container={function getActor(){return ::FirstBro;}};return out;};
V.choose(event,1,rest,{List=[]});local skill=::FirstBro.skills.entries["effects.ne_vignette_rested"],p={FatigueRecoveryRate=15};skill.onUpdate(p);
check(p.FatigueRecoveryRate==16 && flags.get("NE010.Status")=="completed","fixed one-day rest gives exactly one recovery point");
V.choose(event,1,rest,{List=[]});check(::FirstBro.flags.get("NE010.RestedUntil")==121,"duplicate answer cannot extend rest");
::World.clock.Days=121;p.FatigueRecoveryRate=15;skill.onUpdate(p);check(p.FatigueRecoveryRate==15,"rest expires without permanent stats");
local removed=false;skill.removeSelf <- function(){removed=true;};skill.onNewDay();check(removed,"expired rest removes its native skill");
removed=false;::MSU.Serialization.IsLoading=true;skill.onNewDay();check(!removed,"rest cleanup cannot remove a skill during native load");::MSU.Serialization.IsLoading=false;
local scans=0,removals=0;
local refreshes=0,cachedRecovery=15;
::FirstBro.skills.update=function(){refreshes++;local p={FatigueRecoveryRate=15};this.entries["effects.ne_vignette_rested"].onUpdate(p);cachedRecovery=p.FatigueRecoveryRate;};
::FirstBro.skills.getSkillByID <- function(id){scans++;return this.entries[id];};
::FirstBro.skills.removeByID <- function(id){removals++;delete this.entries[id];};
::World.clock.Days=120;V.expireRest();check(removals==0,"calendar cleanup keeps a live rest before midnight");
check(refreshes==1 && cachedRecovery==16,"first settled sweep restores a loading-suppressed active bonus");
cachedRecovery=15;N.SceneSafety.advanceEpoch();V.expireRest();
check(refreshes==2 && cachedRecovery==16,"same-day reload refreshes retained rest without a companion mod");
local sameDayScans=scans;V.expireRest();check(scans==sameDayScans,"settled calendar sweep is bounded to one per epoch/day");
::World.clock.Days=121;::MSU.Serialization.IsLoading=true;V.expireRest();check(removals==0,"calendar cleanup does not mutate a loading roster");
::MSU.Serialization.IsLoading=false;V.expireRest();check(removals==1,"calendar expiry removes rest before native morning payroll");
V.expireRest();check(removals==1,"same settled day never removes the same skill twice");
::FirstBro.skills.entries["effects.ne_vignette_rested"] <- skill;N.SceneSafety.advanceEpoch();V.expireRest();
check(removals==2,"same-day load epoch invalidates the calendar sweep cache");
::FirstBro.skills.entries["effects.ne_vignette_rested"] <- skill;::World.clock.Days=122;
::MSU.Serialization.IsSaving=true;V.expireRest();check(removals==2,"calendar cleanup does not mutate a saving roster");
::MSU.Serialization.IsSaving=false;V.expireRest();check(removals==3,"deferred calendar cleanup runs after serialization");
::World.clock.Days=120;getroottable()["new"]=factory;
// Length/family/template/tag/participant penalties and bounded saved history.
flags=::makeFlags();::World.Flags=flags;N.SceneSafety.advanceEpoch();
local meta=clone D.Index[def.id];meta.length="long";D.reserve(meta);
check(flags.get("NE010.QuietUntil")==126,"long story produces six days of quiet");
check(D.penalty(meta,{brother=::FirstBro})==24,"combined repetition penalty is capped");
check(flags.get("NE010.Template."+meta.template)==120 && flags.get("NE010.Tag.camp")==120,"template and tag dates persist");
flags.set("NE010.PendingID",false);check(D.explain(def.id).Reason=="global_cooldown","long-story quiet blocks ordinary stories");
for(local i=0;i<30;i++){flags.set("NE010.PendingID",false);D.reserve(meta);}
local recent=0;foreach(key,value in flags.values)if(key.find("NE010.RecentID.")==0)recent++;
check(recent==12,"diagnostic history uses a fixed twelve-slot ring");
// Explicit chain windows do not bypass original chain order or expiry.
flags=::makeFlags();flags.has <- function(k){return k in this.values;};::World.Flags=flags;
dofile(root+"/mod/narrative_expansion_stage1/core/story_ledger.nut");
local finiteExpected={
    ["event.ne_013_sapper_measure"]="sapper:Follow",["event.ne_013_sapper_finale"]="sapper:Finale",
    ["event.ne_013_bailiff_accuse"]="bailiff:Follow",["event.ne_013_bailiff_finale"]="bailiff:Finale",
    ["event.ne_013_veteran_rear"]="veteran:Follow",["event.ne_013_veteran_finale"]="veteran:Finale",
    ["event.ne_013_company_change"]="company:Change",["event.ne_013_company_end"]="company:End"
},finiteCount=0;
foreach(id,row in D.Index)if("personal_life" in row || "company_life" in row){
    local route="personal_life" in row ? row.personal_life+":"+row.personal_stage:"company:"+row.company_life;
    check(id in finiteExpected && finiteExpected[id]==route && row.bucket=="continuation" && !("chain" in row),"exact finite continuation route retains its own receipt: "+id);finiteCount++;
}
check(finiteCount==finiteExpected.len(),"all eight finite continuation routes are registered separately from legacy chains");
local chainMeta=null;foreach(id,row in D.Index)if(row.bucket=="continuation" && "chain" in row && row.chain=="ashen_oath"){chainMeta=clone row;break;}
check(chainMeta!=null,"legacy Ashen chain remains registered alongside finite personal/company routes");
N.StoryLedger.write(flags,"ashen_oath",{Stage=chainMeta.chain_stage,Status="waiting",Day=100,Recipient=0,RecipientName="",Variation="unknown"});
chainMeta.earliest_after_days=21;check(D.chainReason(chainMeta)=="chain_earliest","explicit earliest window refuses early continuation");
chainMeta.earliest_after_days=1;chainMeta.expires_after_days <- 19;
check(D.chainReason(chainMeta)=="chain_expired","declared hard expiry refuses without rewriting a chain ledger");
delete chainMeta.expires_after_days;check(D.chainReason(chainMeta)=="eligible","unexpired matching stage remains possible");
local row=N.StoryLedger.read(flags,"ashen_oath");row.Stage="discovery";N.StoryLedger.write(flags,"ashen_oath",row);
check(D.chainReason(chainMeta)=="chain_stage","urgency cannot activate an unrelated chain step");
local timing={bucket="continuation",earliest_after_days=5,preferred_after_days=26};
check(L.urgency(timing,104,100)==0 && L.urgency(timing,105,100)==1,"urgency starts only at the earliest date");
check(L.urgency(timing,116,100)==3 && L.urgency(timing,126,100)==5,"urgency ramps before the preferred date");
check(L.gateway("continuation","default","default",5)==400 && L.gateway("continuation","high","default",5)==400,"late urgency is capped below native special admission");
local oldCraft=N.OldCraft;
N.OldCraft={function settled(){return true;},function road(){return "Fish";},function number(key){return 80;}};
local craft=D.metadata(D.Index["event.ne_old_craft_road"]);
check(craft.bucket=="continuation" && D.chainDay(craft)==80,"Old Craft letter is classified as a continuation from its actual habitat date");
check(D.score("major",::World.Events)==0 && D.score("continuation",::World.Events)>0,"Old Craft follow-up enters only its continuation gateway");N.OldCraft=oldCraft;
// Large library: ordinary score exits at first eligible definition; expensive predicates share pools.
local oldRows=D.Buckets.vignette,oldVignettes=D.Vignettes,source=D.Index[def.id],synthetic=[],map=clone oldVignettes;
for(local i=0;i<5000;i++){local m=clone source;m.id="fixture_scale_"+i;synthetic.push(m);local v=clone def;v.id=m.id;map[m.id] <- v;}
D.Buckets.vignette=synthetic;D.Vignettes=map;::World.Flags=::makeFlags();N.SceneSafety.advanceEpoch();
check(D.score("vignette",::World.Events)==6 && D.Diagnostics.Evaluated==1,"5000 stories do not require 5000 expensive score evaluations");
local rows=D.eligible("vignette",::World.Events);check(rows.len()==5000 && D.Diagnostics.SelectorPools==1,"full internal raffle shares one selector pool across 5000 definitions");
check(D.Context==null,"selection never retains native context after the draw");D.Buckets.vignette=oldRows;D.Vignettes=oldVignettes;
refused(function(){D.debugSimulate("vignette",10);},"static simulation remains Test-only");
N.TestMode=true;local before=::World.Flags.values.len(),simulation=D.debugSimulate("vignette",20);N.TestMode=false;
check(simulation.Draws==20 && !simulation.ConsumesOccurrences && ::World.Flags.values.len()==before,"debug simulation consumes no story occurrences");
check(D.explicit("event.ne_old_craft_enter") && ::World.Flags.get("NE010.QuietUntil")==126,"explicit long location scenes also give the player quiet time");
refused(function(){D.explicit("event.vanilla_fixture");},"director cannot assign pacing to vanilla events");
::AgentBridge <- {Actions={},function register(name,callback,scope="world"){this.Actions[name] <- {Callback=callback,Scope=scope};}};
dofile(root+"/tests/agent_bridge/director.nut");
check(::AgentBridge.Actions["director.snapshot"].Scope=="owned" && ::AgentBridge.Actions["director.repeat"].Scope=="owned","bridge inspections admit the owned active event");
refused(function(){::NEDirectorAudit.test(function(){throw "fixture failure";});},"native consumer restores Test mode on failure");
check(!N.TestMode,"normal runtime remains Test-off after consumer failure");
local take=D.take,prepare=V.prepare,gateway=::new("scripts/events/ne_story_gateway");gateway.configure("vignette");gateway.m.Score=6;
D.take=function(bucket,manager){return null;};gateway.fire();
check(::World.Events.m.ActiveEvent==gateway && gateway.m.ActiveScreen.Options.len()==1,"empty selection produces a genuinely closeable native fallback");
::World.Events.processInput(0);check(::World.Events.m.ActiveEvent==null,"native input closes the empty-selection fallback");
local failedEvent=null;
D.take=function(bucket,manager){local meta=D.Index["event.ne_vignette_quiet_work"];D.reserve(meta);
    failedEvent=::new("scripts/events/ne_vignette_event");failedEvent.configure(D.Vignettes[meta.id]);return failedEvent;};
V.prepare=function(event){throw "fixture prepare failure";};gateway.fire();
check(D.pending()==null && ::World.Flags.get("NE010.Status")=="abandoned" && failedEvent.m.NESceneWorld==null,"prepare failure retires its reservation and actor ownership");
check(::World.Flags.get("NE010.Count.event.ne_vignette_quiet_work")==1,"failed preparation consumes its reservation without replay");
::World.Events.processInput(0);check(::World.Events.m.ActiveEvent==null,"native input closes the exception fallback");
local previousFailure=D.LastFailure;
D.take=function(bucket,manager){::World.Flags=::makeFlags();N.SceneSafety.advanceEpoch();throw "fixture replacement during selection";};gateway.fire();
check(::World.Flags.values.len()==0 && D.LastFailure==previousFailure,"aborted old gateway does not alter a replacement campaign");D.take=take;V.prepare=prepare;
print("PASS "+checks+" director011 context/composition/pacing checks\n");
