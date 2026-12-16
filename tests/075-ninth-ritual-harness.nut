// Strong/weak background owners model fresh creation versus native deserialization.
// The onSkillsUpdated name read is an explicit reentrant observer fixture, not attribution
// of the native failure callback. No old background table is retained outside its container.
// Real native obituary/level-roll methods and DCD's public-envelope validators.
// Engine/native archive transport is verified separately by the game batch.
local root=vargv[0],reference=vargv[1],dcd=vargv[2],passed=0,day=103,night=true,terrain=7,roster=[],stash=[],fallen=[],archives={},outcomes={},awards=[],randoms=0,failUID=0,failAfterArchive=0,providerReady=true,fullUID=0;
function check(value,label){if(!value)throw label;passed++;}
function rejects(fn){try{fn();return false;}catch(e){return true;}}
function flags(){return {Values={},has=function(k){return k in this.Values;},get=function(k){return k in this.Values ? this.Values[k]:null;},set=function(k,v){this.Values[k] <- v;}};}
::Math <- {floor=::floor,min=function(a,b){return a<b ? a:b;},max=function(a,b){return a>b ? a:b;},rand=function(a,b){randoms++;return a;},round=function(v){return ::floor(v+0.5).tointeger();},pow=::pow};
::Math.minf <- ::Math.min;

local loadedPath=vargv.len()>3 && vargv[3]=="loaded",observeGap=true;
dofile(reference+"/scripts/tools/weak_table_ref.nut");
::Const <- {ProjectileType={None=0},FatalityType={None=0,Devoured=1,Kraken=2,Suicide=3,Decapitated=4,Disemboweled=5},
    MoraleCheckType={Default=0},
    SkillType={None=0,Trait=1,Background=2,StatusEffect=4,Special=8,Active=16,PermanentInjury=32},SkillOrder={Any=0,VeryLast=100,NonTargeted=50,Trait=10,Background=1},
    Bodies={AllMale=[]},Strings={CharacterNames=[]},World={TerrainType={Mountains=7}}};
dofile(root+"/artifacts/reference/ninth075/attributes.nut");
::World <- {Flags=flags(),State={getCombatStartTime=function(){return 0;},getPlayer=function(){return {getTile=function(){return {Type=terrain};}};}},
    getTime=function(){return {Days=day,IsDaytime=!night};},getPlayerRoster=function(){return {getAll=function(){return roster;},remove=function(bro){local at=roster.find(bro);if(at==null)throw "Absent native sacrifice";roster.remove(at);}};},
    Assets={Capacity=200,getOrigin=function(){return null;},getStash=function(){return {getItems=function(){return stash;},getNumberOfEmptySlots=function(){return ::World.Assets.Capacity-stash.len();},add=function(item){stash.push(item);return item;}};}},
    Statistics={addFallen=function(row){fallen.push(row);local uid=row.FixtureUID;archives[uid] <- {UID=uid,Name=row.Name,Day=row.Time,Outcomes=clone outcomes[uid]};if(uid==failAfterArchive){failAfterArchive=0;throw "Controlled post-archive interruption";}}}};
::Tactical <- {State=null};
::inherit <- function(path,definition){return definition;};
dofile(reference+"/scripts/entity/tactical/player.nut");
dofile(reference+"/scripts/skills/skill.nut");
dofile(reference+"/scripts/skills/skill_container.nut");
dofile(root+"/artifacts/reference/ninth075/scripts/skills/traits/character_trait.nut");
dofile(root+"/artifacts/reference/ninth075/scripts/skills/traits/tough_trait.nut");
dofile(root+"/artifacts/reference/ninth075/scripts/skills/traits/cultist_chosen_trait.nut");
dofile(reference+"/scripts/skills/backgrounds/character_background.nut");
::DynamicCharacterDossier <- {};
foreach(name in ["store","milestones","extensions","narrative"])dofile(dcd+"/mod/dynamic_character_dossier/core/"+name+".nut");
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",Modules={Pending=false},BB={log=function(text){}},Reactions={settled=function(){return true;}}};
local N=::NarrativeExpansion;
::Dossier <- {get=function(bro){return {UID=bro.UID};},getMilestones=function(bro){return awards.find(bro.UID)!=null ? [{ID=::NarrativeExpansion.ID+":ninth_seat"}]:[];}};
N.Extension <- {hasCapability=function(id){return true;},isReady=function(){return providerReady;},
    registerStoryDistinction=function(id,definition){::DynamicCharacterDossier.Narrative.validateDefinition(::NarrativeExpansion.ID,id,definition);},
    capture=function(bro){return roster.find(bro)==null ? null:{UID=bro.UID,Actor=bro,Epoch=::NarrativeExpansion.SceneSafety.Epoch};},
    resolve=function(handle){return handle!=null && handle.Epoch==::NarrativeExpansion.SceneSafety.Epoch && roster.find(handle.Actor)!=null ? handle.Actor:null;},
    canRecordOutcomes=function(handle,rows){foreach(row in rows)::DynamicCharacterDossier.Narrative.validateOutcome(::NarrativeExpansion.ID,row);return handle.UID!=fullUID;},
    recordOutcome=function(handle,row){::DynamicCharacterDossier.Narrative.validateOutcome(::NarrativeExpansion.ID,row);if(!(handle.UID in outcomes))outcomes[handle.UID] <- [];
        foreach(old in outcomes[handle.UID])if(old.Outcome.Choice==row.Choice)return false;
        outcomes[handle.UID].push({Outcome=row,Day=day});return true;},
    getOutcomes=function(handle){return handle.UID in outcomes ? outcomes[handle.UID]:[];},
    awardStoryDistinction=function(handle,id,proof){if(awards.find(handle.UID)!=null)return false;awards.push(handle.UID);return true;},
    getArchivedNarrative=function(kind,uid){return uid in archives ? archives[uid]:null;}};
foreach(name in ["core/story_ledger","core/ninth_ledger","integration/scene_safety","integration/stories","integration/ninth"])dofile(root+"/mod/narrative_expansion_stage1/"+name+".nut");
foreach(name in ["traits/ne_ninth_trait","traits/ne_unquiet_sleep_trait","effects/ne_ninth_offering_effect","effects/ne_eight_keep_watch_effect","actives/ne_lend_a_heartbeat","effects/ne_soul_memory_effect","backgrounds/ne_ninth_background"])dofile(root+"/mod/scripts/skills/"+name+".nut");
::new <- function(path){local parts=split(path,"/"),name=parts.top(),definition=getroottable()[name],prototype=name=="ne_ninth_background" ? ::character_background : path.find("/traits/")!=null ? ::character_trait : ::skill,result=clone ::skill;
    result.m=clone ::skill.m;foreach(k,v in prototype)if(k=="m")foreach(key,value in v)result.m[key] <- value;else result[k] <- v;
    foreach(k,v in definition)if(k=="m")foreach(key,value in v)result.m[key] <- value;else result[k] <- v;
    result.setdelegate(getroottable());result.character_trait <- {create=function(){::character_trait.create.call(result);}};
    result.character_background <- {create=function(){::character_background.create.call(result);},onUpdate=function(properties){::character_background.onUpdate.call(result,properties);}};
    if(!("buildDescription" in definition))result.buildDescription <- function(force=false){this.m.RawDescription <- this.onBuildDescription();};result.create();return result;};
function bro(uid,level=7,days=40,background="background.militia"){
    local f=flags(),properties={Hitpoints=60,Stamina=100,Bravery=50,Initiative=90,MeleeSkill=80,RangedSkill=40,MeleeDefense=20,RangedDefense=5,
        FatigueRecoveryRate=15,DamageArmorMult=1.0,XPGainMult=1.0,DailyWage=0,IsAffectedByDyingAllies=true,IsAffectedByLosingHitpoints=true,IsAffectedByFreshInjuries=true,
        HitpointsMult=1.0,StaminaMult=1.0,BraveryMult=1.0,InitiativeMult=1.0,MeleeSkillMult=1.0,RangedSkillMult=1.0,MeleeDefenseMult=1.0,RangedDefenseMult=1.0,
        getClone=function(){return clone this;}};
    local result={UID=uid,Days=days,Base=properties,Flags=f,HP=45,Fatigue=9,Gear=["equipment "+uid,"backpack "+uid],Mood=0.0,
        // Native addXP retains floor-valued floats; integer-only mocks hid the Court preparation failure.
        m={Level=level,XP=(level==1 ? 10 : ::Const.LevelXP[level-1]).tofloat(),LevelUps=0,PerkPoints=0,Attributes=[],Talents=[0,1,0,0,0,0,0,0],LifetimeStats={Kills=30,Battles=12}},
        getBaseProperties=function(){return this.Base;},getFlags=function(){return this.Flags;},getNameOnly=function(){return "Brother "+this.UID;},getName=function(){return this.getNameOnly();},
        getHitpoints=function(){return this.HP;},setHitpoints=function(value){this.HP=::Math.round(value);},getFatigue=function(){return this.Fatigue;},setFatigue=function(value){this.Fatigue=value;},
        Current=clone properties,getHitpointsMax=function(){return ::Math.floor(this.Current.Hitpoints*this.Current.HitpointsMult);},getHitpointsPct=function(){return ::Math.minf(1.0,this.HP/this.getHitpointsMax().tofloat());},setHitpointsPct=function(value){this.setHitpoints(this.getHitpointsMax()*value);},
        setCurrentProperties=function(value){this.Current=value;},getActionPoints=function(){return 9;},setActionPoints=function(value){},getActionPointsMax=function(){return 9;},getFatigueMax=function(){return this.Current.Stamina;},onSkillsUpdated=function(){if(observeGap)this.getBackground().getName();},updateOverlay=function(){},
        getImagePath=function(){return "portrait "+this.UID;},getDaysWithCompany=function(){return this.Days;},isAlive=function(){return true;},isGuest=function(){return false;},
        getBackground=function(){return this.m.Background;},getSkills=function(){return this.m.Skills;},getLifetimeStats=function(){return this.m.LifetimeStats;},
        getItems=function(){local owner=this;return {getAllItems=function(){return owner.Gear;},transferToStash=function(target){foreach(item in owner.Gear)target.add(item);owner.Gear=[];}};},
        worsenMood=function(amount,reason){this.Mood-=amount;},updateAchievement=function(a,b,c){}};
    result.setdelegate(getroottable());foreach(name in ["getLevel","getXP","getLevelUps","getTalents","fillAttributeLevelUpValues","updateLevel"])result[name] <- ::player[name];
    result.getObituaryInfo <- function(skill,killer,fatality){if(this.UID==failUID){failUID=0;throw "Controlled pre-obituary interruption";}
        check(this.UID in outcomes && outcomes[this.UID][0].Outcome.Choice==::NarrativeExpansion.ID+":offering","truthful offering recorded before native obituary");
        local row=::player.getObituaryInfo.call(this,skill,killer,fatality);row.FixtureUID <- this.UID;return row;};
    result.m.Skills <- {Actor=result,Items=[],getActor=function(){return this.Actor;},getAllSkillsOfType=function(mask){local rows=[];foreach(skill in this.Items)if(skill.isType(mask))rows.push(skill);return rows;},
        hasSkill=function(id){return this.getSkillByID(id)!=null;},getSkillByID=function(id){foreach(skill in this.Items)if(skill.getID()==id)return skill;return null;},
        add=function(skill){skill.m.Container=this;this.Items.push(skill);skill.onAdded();this.update();},removeByID=function(id){local owner=this,native={m={Skills=this.Items,SkillsToAdd=[],IsUpdating=false},update=function(){owner.update();}};::skill_container.removeByID.call(native,id);},
        update=function(){local native={m={Actor=this.Actor,Skills=this.Items,IsUpdating=false},collectGarbage=function(force){}};native.setdelegate(getroottable());::skill_container.update.call(native);}};
    result.m.Background <- {m={ID=background,DailyCost=9,DailyCostMult=1.1,IsLowborn=true,IsNoble=false,IsCombatBackground=true,IsOffendedByViolence=false,Ethnicity=0},getID=function(){return this.m.ID;},getName=function(){return "Background: Militia";},getNameOnly=function(){return "Militia";},isType=function(mask){return (mask & ::Const.SkillType.Background)!=0;},onUpdate=function(p){},onAfterUpdate=function(p){}};
    result.m.Background.m.Container <- result.m.Skills;
    result.m.Background.getContainer <- function(){return this.m.Container;};
    result.m.Background.setContainer <- function(value){this.m.Container=value;};
    result.m.Background.isGarbage <- function(){return false;};
    result.m.Background.isHidden <- function(){return false;};
    result.m.Background.onRemoved <- function(){};
    result.m.Skills.Items.push(result.m.Background);
    if(loadedPath){local nativeQuery={m={Skills=result.m.Skills.Items},WeakTableRef=::WeakTableRef};result.m.Background=::skill_container.query.call(nativeQuery,::Const.SkillType.Background)[0];}
    result.fillAttributeLevelUpValues(10);return result;
}
local court={ID="ninth_seat",Stage="court",DelayDays=3,Repeat=false},rumor={ID="ninth_seat",Stage="discovery",DelayDays=0,Repeat=false};
function fresh(){::World.Flags=flags();roster=[];stash=[];fallen=[];archives={};outcomes={};awards=[];failUID=0;failAfterArchive=0;fullUID=0;day=103;night=true;terrain=7;::World.Assets.Capacity=200;
    ::NarrativeExpansion.SceneSafety.advanceEpoch();for(local i=0;i<8;i++){local person=bro(10+i,7+i,30+i,i==1 ? "background.hunter":"background.militia");person.m.Talents[i]=3;roster.push(person);}
    local vessel=bro(1,1,0);roster.push(vessel);local extra=bro(2,2,50);roster.push(extra);
    ::NarrativeExpansion.StoryLedger.write(::World.Flags,"ninth_seat",{Stage="court",Status="waiting",Day=100,Recipient=0,RecipientName="",Variation="unknown"});return vessel;}
function prepared(){local event={m={NEActors={},NEDefinition={Chain=court,Text="The Court."}}};N.SceneSafety.capture(event);N.Stories.freeze(event);return event;}
function accept(event){local ctx={sceneEvent=event,sceneScreen={Characters=[],Text="",List=[]}};N.Ninth.preflight(event,{ID="Accept"},ctx);
    check(N.Stories.begin(court),"court starts exactly once");N.Ninth.choice(ctx,"Accept");N.Stories.finish(court,{Stage="court",Status="success"});return ctx;}
local disclosure={Bonus=[1,2,3,4,5,6,7,8],Stars=[0,1,2,0,0,0,0,0],Memories=[10,11],Donors=[{UID=10,Name="Bertram",Family="war"},{UID=11,Name="Dietrich",Family="hunt"}]};
local disclosureText=N.Ninth.resultReport(disclosure);
check(disclosureText.find("maximum Fatigue 2, Resolve 1")!=null,"native talent order differs from training-stat order");
check(disclosureText.find("Melee Skill +5")!=null && disclosureText.find("at level 4")!=null && disclosureText.find("at level 8")!=null,"successful result discloses actual training and future memories");
check(disclosureText.find("-5 Resolve and -5 maximum Fatigue")!=null && disclosureText.find("+5 Ranged Skill")!=null,"successful result discloses survivor penalty and remembered trade effect");
local trainingProbe=bro(900);trainingProbe.getSkills().add(::new("scripts/skills/traits/tough_trait"));trainingProbe.getSkills().add(::new("scripts/skills/traits/cultist_chosen_trait"));
local learned=::new("scripts/skills/traits/ne_ninth_trait");learned.m.ID="trait.ne_fixture_reward";learned.onUpdate <- function(p){p.Hitpoints+=1000;p.MeleeSkill+=1000;};trainingProbe.getSkills().add(learned);
check(N.Ninth.trained(trainingProbe)[0]==70 && N.Ninth.trained(trainingProbe)[4]==80,"actual native Tough retained; actual earned cultist and NE supernatural trait boosts excluded");
trainingProbe.Base.HitpointsMult=1.1;check(N.Ninth.trained(trainingProbe)[0]==77,"permanent native multiplier included after innate trait update");
local vessel=fresh();check(N.Stories.eligible(court),"mountain/night/three-day court eligibility");night=false;check(!N.Stories.eligible(court),"daytime excludes court");night=true;terrain=2;check(!N.Stories.eligible(court),"non-mountain excludes court");terrain=7;day=102;check(!N.Stories.eligible(court),"three-day delay enforced");day=103;
local event=prepared(),saved=N.NinthLedger.read(::World.Flags),at=randoms;N.Ninth.freeze(event);check(randoms==at,"repreparing never redraws disclosed memories");
check(typeof saved.Vessel.XP=="float" && saved.Vessel.XP==vessel.getXP(),"actual native getter float XP survives Court freeze without truncation");
foreach(donor in saved.Donors)check(typeof donor.XP=="float" && donor.XP==N.Ninth.actor(donor.UID).getXP(),"each fixed donor retains exact native getter float XP");
local screen={Text="The Court.",Characters=[],List=[]};N.Ninth.prompt(event,screen);
local promptText=screen.Text;N.Ninth.prompt(event,screen);check(screen.Text==promptText && screen.Characters.len()==1 && screen.List.len()==1 && screen.List[0].text.find("may be lost")!=null,"native prompt refresh keeps one warning and one portrait");
local shown=screen.Text;foreach(key,value in event.m.NELiteralNames){local at=shown.find("%"+key+"%");if(at!=null)shown=shown.slice(0,at)+value+shown.slice(at+key.len()+2);}
foreach(uid in [1,10,11,12,13,14,15,16,17])check(shown.find("Brother "+uid)!=null,"preview names all nine actual participants");
check(screen.Text.find("Melee Skill +32")==null && screen.Text.find("3 stars")==null && screen.Text.find("At level 4")==null,"unknown ritual does not disclose numeric inheritance");
fullUID=2;check(rejects(function(){N.Ninth.preflight(event,{ID="Accept"},{});}) && fallen.len()==0 && outcomes.len()==0,"reserve Chronicle capacity blocks before any death or record");fullUID=1;
check(rejects(function(){N.Ninth.preflight(event,{ID="Accept"},{});}) && fallen.len()==0,"vessel aggregate capacity blocks before any death");fullUID=0;
::World.Assets.Capacity=1;check(rejects(function(){N.Ninth.preflight(event,{ID="Accept"},{});}) && fallen.len()==0,"full stash blocks before any payment");::World.Assets.Capacity=200;
::World.Assets.Capacity=1;check(!N.Stories.eligible(court),"full stash prevents a naturally scheduled Court offer");::World.Assets.Capacity=200;
vessel.Base.MeleeSkill++;check(rejects(function(){N.Ninth.preflight(event,{ID="Accept"},{});}) && fallen.len()==0,"changed inheritance inputs reject without deaths");vessel.Base.MeleeSkill--;
local xp=vessel.m.XP,hp=vessel.HP,oldXP=::Const.LevelXP[1];local result=accept(event);
check(fallen.len()==8 && roster.len()==2 && stash.len()==16,"exactly eight native sacrifices and all equipped/backpack items recovered");
foreach(row in fallen)check(row.Battles==12 && row.Kills==30 && row.Time==103 && row.KilledBy=="Sacrificed at the Court of Nine","native noncombat obituary has exact counters, date and cause");
check(archives.len()==8 && outcomes[1].len()==2 && awards.len()==1,"eight archives and the beneficiary's accepted/returned Chronicle plus one distinction");
foreach(uid,archive in archives)check(archive.Outcomes[0].Outcome.Participants.len()==8 && archive.Outcomes[0].Outcome.Text.find("Took a seat")!=null,"offering Chronicle remains truthful and links the other eight people");
check(vessel.m.Level==1 && vessel.m.XP==xp && vessel.m.PerkPoints==0 && vessel.HP==hp && vessel.Fatigue==9 && vessel.Gear.len()==2,"same level-one actor keeps XP, perk points, current HP/Fatigue and gear");
local ninthBackground=vessel.getBackground();
check(ninthBackground.isLowborn() && !ninthBackground.isNoble() && ninthBackground.isCombatBackground(),"earned conversion retains the vessel's native social and combat classification");
check(!ninthBackground.m.IsScenarioOnly && !ninthBackground.m.IsNew,"earned background remains visible without replaying recruitment wages");
check(ninthBackground.m.DailyCost==9 && ninthBackground.m.DailyCostMult==1.1 && vessel.Current.DailyWage==10,"native background onAdded wage increment is removed before native property calculation");
check(ninthBackground.getDescription().find("eight companions")!=null && ninthBackground.getDescription().find("Militia")!=null,"scenario-only earned background builds its actual native Description and former-profession biography");
local biography=ninthBackground.getDescription();ninthBackground.buildDescription(true);check(ninthBackground.getDescription()==biography,"final biography rebuild never blanks or rerolls the earned text");
ninthBackground.m.DailyCost=0;ninthBackground.m.DailyCostMult=1.0;vessel.getSkills().update();
check(ninthBackground.m.DailyCost==9 && ninthBackground.m.DailyCostMult==1.1 && vessel.Current.DailyWage==10,"native property refresh reconstructs the saved wage inputs after constructor/reset");
check(vessel.HP==hp && vessel.Fatigue==9,"subsequent native wage refresh does not heal or refill the vessel");
ninthBackground.m.IsLowborn=false;ninthBackground.m.IsNoble=true;ninthBackground.m.IsCombatBackground=false;
check(ninthBackground.isLowborn() && !ninthBackground.isNoble() && ninthBackground.isCombatBackground(),"saved actor flags restore classification before a native world tick");
check(vessel.Base.MeleeSkill==112 && vessel.Base.MeleeDefense==28 && vessel.Base.Hitpoints==84,"fixed inherited vector applied once to original base stats");
check(vessel.getBackground().getID()=="background.ne_ninth" && vessel.getBackground().m.DailyCost==9 && vessel.getBackground().m.DailyCostMult==1.1,"actual background conversion preserves profession wage inputs");
check(!vessel.getSkills().hasSkill("trait.ne_ninth") && vessel.getSkills().hasSkill("actives.ne_lend_a_heartbeat") && vessel.getSkills().hasSkill("effects.ne_eight_keep_watch"),"neutral background and NE entitlement restore both powers");
check(roster[1].Mood==-2.0 && vessel.Mood==-2.0,"every original survivor including Ninth gets exactly one severe grief debit");
foreach(survivor in roster)check(survivor.getSkills().hasSkill("trait.ne_unquiet_sleep") && survivor.Current.Bravery==survivor.Base.Bravery-5 && survivor.Current.Stamina==survivor.Base.Stamina-5,"permanent nonstacking grief penalties affect both survivors");
check(outcomes[2].len()==1 && outcomes[2][0].Outcome.Participants.len()==8,"reserve grief records eight factual lost companions");
for(local i=0;i<8;i++){check(vessel.m.Talents[i]==3 && vessel.m.Attributes[i].len()==10,"best stars and all ten unearned roll rows regenerated");foreach(value in vessel.m.Attributes[i])check(value>=::Const.AttributesLevelUp[i].Min+2 && value<=::Const.AttributesLevelUp[i].Max+1,"real native new-star roll range");}
local rolls=vessel.m.Attributes,randBefore=randoms;N.Ninth.reward(vessel,saved,event);check(vessel.Base.MeleeSkill==112 && vessel.m.Attributes==rolls && randoms==randBefore,"duplicate reward cannot stack stats or reroll native queue");
check(rejects(function(){N.Ninth.accept({sceneEvent=event,sceneScreen={Characters=[]}});}) && fallen.len()==8,"duplicate accept never charges again");
::World.Flags.set(N.Ninth.prefix()+"Complete",false);N.Ninth.finishCommitted();
check(fallen.len()==8 && awards.len()==1 && ::World.Flags.get(N.Ninth.prefix()+"Complete")==true,"accepted public distinction proves recovery after its own receipt interruption");
vessel.m.XP=::Const.LevelXP[3];vessel.updateLevel();N.Ninth.restore(vessel);local count=outcomes[1].len();check(count==3,"first actual level-four gift has dated Chronicle");
N.Ninth.restore(vessel);check(outcomes[1].len()==count,"memory unlock receipt is idempotent");
vessel.m.XP=::Const.LevelXP[7];vessel.updateLevel();N.Ninth.restore(vessel);check(outcomes[1].len()==4,"level-eight second gift admitted after actual skill");
check(vessel.getSkills().getSkillByID("effects.ne_memory_war").m.Rank==2,"same-family second donor becomes rank II, capped at two");
// A safe pre-obituary interruption after the first exact death can complete
// only unpaid exact UIDs. Recovered receipts never repeat the first death.
vessel=fresh();event=prepared();failUID=16;check(N.Stories.begin(court),"fresh interrupted court begins");
check(rejects(function(){N.Ninth.accept({sceneEvent=event,sceneScreen={Characters=[]}});}) && fallen.len()==1,"controlled failure preserves the first factual death only");
N.Stories.interrupt("ninth_seat");providerReady=false;N.Ninth.finishCommitted();check(fallen.len()==1 && ::World.Flags.get(N.Ninth.prefix()+"Stopped")==null,"temporarily unready DCD defers recovery without closing a valid partial instance");
providerReady=true;N.Ninth.finishCommitted();check(fallen.len()==8 && N.Stories.read("ninth_seat").Status=="success" && N.Ninth.owned(vessel),"verified partial sequence completes exact remaining seven without duplicate cost");
vessel=fresh();event=prepared();failAfterArchive=17;check(N.Stories.begin(court),"post-archive interruption begins");
check(rejects(function(){N.Ninth.accept({sceneEvent=event,sceneScreen={Characters=[]}});}) && fallen.len()==1 && roster.len()==10,"native obituary can complete before transport throws");
N.Stories.interrupt("ninth_seat");N.Ninth.finishCommitted();check(fallen.len()==8 && roster.len()==2 && N.Ninth.owned(vessel),"public archived offering proves completed insertion; recovery never inserts it twice");
vessel=fresh();event=prepared();failUID=16;check(N.Stories.begin(court),"missing-vessel interruption begins");
check(rejects(function(){N.Ninth.accept({sceneEvent=event,sceneScreen={Characters=[]}});}),"fixed group partially charged before missing-vessel probe");
roster.remove(roster.find(vessel));N.Ninth.finishCommitted();N.Ninth.finishCommitted();check(fallen.len()==1 && ::World.Flags.get(N.Ninth.prefix()+"Stopped")==true,"missing vessel closes partial instance without substitutions or further deaths");
vessel=fresh();event=prepared();N.Ninth.choice({sceneEvent=event},"Leave");check(fallen.len()==0 && stash.len()==0 && !N.Ninth.owned(vessel),"leave causes no death/payment/transformation");
// Rumor may precede recruitment of the level-one vessel.
vessel=fresh();vessel.getBackground().m.IsLowborn=false;vessel.getBackground().m.IsNoble=true;vessel.getBackground().m.IsOffendedByViolence=true;vessel.getBackground().m.Ethnicity=1;
event=prepared();accept(event);local noble=vessel.getBackground();
check(!noble.isLowborn() && noble.isNoble() && noble.isOffendedByViolence() && noble.getEthnicity()==1,"noble vessel keeps birth, violence sensitivity and ethnicity instead of adopting a generic class");
vessel=fresh();roster.remove(roster.find(vessel));N.StoryLedger.write(::World.Flags,"ninth_seat",{Stage="discovery",Status="waiting",Day=0,Recipient=0,RecipientName="",Variation="unknown"});
check(N.Stories.eligible(rumor),"rumor needs eight veterans, no vessel yet");day=99;check(!N.Stories.eligible(rumor),"day-100 campaign gate");

foreach(kind in ["null","wrong_owner"]){
    vessel=fresh();event=prepared();local fixed=N.Ninth.ledger().read(::World.Flags),old=N.SceneSafety.unwrap(vessel.getBackground()),items=vessel.getSkills().Items.len();
    if(kind=="null")vessel.m.Background=null;else old.getContainer=function(){return {};};
    local refused=false;try{N.Ninth.reward(vessel,fixed,event);}catch(error){refused=error=="The ritual vessel background is no longer current";}
    check(refused,"Candidate refuses null/wrong native background owner");
    check(vessel.getSkills().Items.len()==items && vessel.getSkills().Items.find(old)!=null,"Invalid owner refusal precedes native old-background removal");
    check(vessel.getFlags().get(N.Ninth.prefix()+"Background")!=true,"Invalid background is not marked replaced");
}
print("PASS "+passed+" ninth075 ritual "+(loadedPath ? "loaded":"fresh")+"\n");
