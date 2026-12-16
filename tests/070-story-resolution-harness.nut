// Run the actual two-scene story adapter; public DCD writes are bounded stubs.
local root=vargv[0],passed=0,roster=[],items=[],outcomes=[],awards=[],effects=[],deny=false,refuseStash=false;
function check(value,message){if(!value)throw message;passed++;}
function flags(){return {Values={},has=function(key){return key in this.Values;},get=function(key){return key in this.Values ? this.Values[key] : null;},set=function(key,value){this.Values[key] <- value;}};}
::Math <- {floor=function(v){return v.tointeger();},rand=function(a,b){return a;}};
::Const <- {SkillType={Trait=1,PermanentInjury=2},World={TerrainType={Mountains=7}},UI={Color={NegativeValue="#f00"}}};
local stash={hasEmptySlot=function(){return items.len()==0;},add=function(item){if(refuseStash)return null;effects.push("sword");items.push(item);return 0;},getItems=function(){return items;}};
::World <- {Flags=null,getPlayerRoster=function(){return {getAll=function(){return roster;}};},getTime=function(){return {Days=20};},
    State={getPlayer=function(){return {getTile=function(){return {Type=7};}};}},
    Assets={getStash=function(){return stash;}}};
::Dossier <- {get=function(actor){return {UID=actor.UID};}};
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",Echoes={restoreMaster=function(bro){effects.push("echo");}},
    SceneSafety={active=function(bro){return roster.find(bro)!=null;},checkCampaign=function(event){},postflight=function(ctx){},checkActor=function(ctx,key){}},
    Extension={hasCapability=function(id){return true;},registerStoryDistinction=function(id,def){},isReady=function(){return true;},
        capture=function(bro){return {UID=bro.UID,Actor=bro};},resolve=function(handle){return roster.find(handle.Actor)!=null ? handle.Actor : null;},
        canRecordOutcomes=function(handle,rows){return !deny;},
        recordOutcome=function(handle,outcome){if(deny)return false;effects.push("outcome");outcomes.push({UID=handle.UID,Outcome=outcome});return true;},
        getOutcomes=function(handle){return [];},awardStoryDistinction=function(handle,id,proof){effects.push("award");awards.push({UID=handle.UID,Proof=proof});return true;}}};
::inherit <- function(path,definition){definition.character_trait <- {create=function(){}};definition.Const <- ::Const;return definition;};
dofile(root+"/mod/scripts/skills/traits/ne_oathscarred_trait.nut");
dofile(root+"/mod/scripts/skills/traits/ne_bladebound_trait.nut");
::new <- function(path){
    if(path=="scripts/items/weapons/ne_ashen_oath")return {Flags=flags(),Master=null,getFlags=function(){return this.Flags;},
        bindMaster=function(uid,name){this.Master=uid;this.Flags.set("NE070.MasterUID",uid);},getIcon=function(){return "weapons/melee/ne_ashen_oath_70x70.png";}};
    local result=clone (path=="scripts/skills/traits/ne_bladebound_trait" ? ::ne_bladebound_trait : ::ne_oathscarred_trait);
    result.m={ID="",Name="",Icon="",Description=""};result.create();return result;
};
dofile(root+"/mod/narrative_expansion_stage1/core/story_ledger.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/stories.nut");
function brother(uid,melee,resolve){local bro={UID=uid,Melee=melee,Resolve=resolve,Flags=flags(),Skills=[],Mood=0.0,Alive=true,
    isAlive=function(){return this.Alive;},getFlags=function(){return this.Flags;},getNameOnly=function(){return "Brother "+this.UID;},getImagePath=function(){return "portrait";},
    getItems=function(){return {getAllItems=function(){return [];}};},
    getBaseProperties=function(){local actor=this;return {getClone=function(){return {MeleeSkill=actor.Melee,Bravery=actor.Resolve,MeleeSkillMult=1.0,BraveryMult=1.0};}};},
    worsenMood=function(amount,reason){effects.push("mood");this.Mood-=amount;},
    getSkills=function(){local actor=this;return {getAllSkillsOfType=function(mask){return actor.Skills;},hasSkill=function(id){foreach(skill in actor.Skills)if(skill.m.ID==id)return true;return false;},
        add=function(skill){effects.push("trait");actor.Skills.push(skill);},update=function(){}};}};return bro;}
function context(bro){local event={m={NEDefinition={Chain={ID="ashen_oath",Stage="trial"}},NEStoryHandles={}}};
    local ctx={event={ID="event.ne_ashen_trial"},actors={candidate1=bro},sceneEvent=event,sceneScreen={Text="",List=[],Characters=[]}};
    event.m.NEStoryHandles.candidate1 <- ::NarrativeExpansion.Extension.capture(bro);return ctx;}
function fresh(bro){::World.Flags=flags();roster=[bro];items=[];outcomes=[];awards=[];effects=[];
    ::NarrativeExpansion.StoryLedger.write(::World.Flags,"ashen_oath",{Stage="trial",Status="executing",Day=19,Recipient=0,RecipientName="",Variation="unknown"});}
local N=::NarrativeExpansion,trial={ID="ashen_oath",Stage="trial",DelayDays=1,Repeat=false};
local chosen=brother(11,101,71);fresh(chosen);local ctx=context(chosen);N.Stories.choice(ctx,"Candidate1");N.Stories.finish(trial,{Stage="trial",Status="success"});
check(items.len()==1 && items[0].Master==11 && items[0].Flags.get("NE070.StoryInstance")==N.ID+":ashen_oath","success grants one original sword bound to exactly the selected UID");
check(chosen.getSkills().hasSkill("trait.ne_bladebound") && !chosen.getSkills().hasSkill("trait.ne_oathscarred"),"qualified selected brother receives Bladebound without failure penalty");
check(outcomes.len()==1 && outcomes[0].UID==11 && outcomes[0].Outcome.Text.find("mountain stone")!=null && outcomes[0].Outcome.Participants[0].Role=="master","successful human Chronicle outcome belongs to the actual selected master");
check(effects[0]=="sword" && effects[1]=="outcome" && awards.len()==1 && awards[0].UID==11,"confirmed slot-zero delivery precedes the success record and trait");
check(N.Stories.read("ashen_oath").Status=="success" && !N.StoryLedger.begin(::World.Flags,trial,100),"successful mountain scene cannot repeat");
check(ctx.sceneScreen.Text.find("ne_ashen_oath_draw.png")!=null && chosen.Mood==0.0,"success paints the extraction and carries no failure mood loss");
foreach(stats in [{Melee=100,Resolve=71},{Melee=101,Resolve=70}]) {
    chosen=brother(12,stats.Melee,stats.Resolve);fresh(chosen);ctx=context(chosen);N.Stories.choice(ctx,"Candidate1");N.Stories.finish(trial,{Stage="trial",Status="success"});
    check(items.len()==0 && awards.len()==0 && !chosen.Flags.has("NE070.Bladebound"),"either exact threshold fails without creating or binding a sword");
    check(chosen.getSkills().hasSkill("trait.ne_oathscarred") && !chosen.getSkills().hasSkill("trait.ne_bladebound"),"failed selected brother gains the distinct negative trait");
    check(N.Stories.permanent(chosen).Resolve==stats.Resolve-15 && chosen.Mood==-0.5,"actual Oathscarred onUpdate subtracts exactly fifteen permanent Resolve and failure lowers mood");
    check(outcomes.len()==1 && outcomes[0].UID==12 && outcomes[0].Outcome.Text.find("Nobody spoke a judgment")!=null && effects[0]=="outcome","failure has its own human accepted Chronicle entry before any penalty");
    check(N.Stories.read("ashen_oath").Status=="failure" && N.Stories.read("ashen_oath").Recipient==12 && !N.StoryLedger.begin(::World.Flags,trial,100),"failure permanently consumes the campaign opportunity without recipient substitution");
    check(ctx.sceneScreen.Text.find("ne_ashen_oath_unworthy.png")!=null && ctx.sceneScreen.List[0].text.find("-15 Resolve")!=null,"failure paints the refused trial and plainly states the trait consequence");
}
chosen=brother(13,101,71);fresh(chosen);ctx=context(chosen);deny=true;local refused=false;try{N.Stories.choice(ctx,"Candidate1");}catch(error){refused=true;}
check(refused && effects.len()==0 && items.len()==0 && chosen.Skills.len()==0,"denied public provenance grants no sword, trait or penalty");
deny=false;
chosen=brother(14,101,71);fresh(chosen);ctx=context(chosen);refuseStash=true;refused=false;
try{N.Stories.choice(ctx,"Candidate1");}catch(error){refused=true;}
check(refused && items.len()==0 && outcomes.len()==0 && awards.len()==0 && ctx.sceneScreen.List.len()==0
    && !::World.Flags.has("NE070.SwordCreated") && !chosen.Flags.has("NE070.Bladebound"),"a refused insertion does not claim delivery, award mastery or record success");
refuseStash=false;
local finishes=[];
N.Extension.finishLastTale <- function(handle,instance,status,proof){finishes.push({UID=handle.UID,Status=status,Proof=proof});return true;};
foreach(choice in ["Reject","BackDown"]) {
    chosen=brother(21,80,60);fresh(chosen);finishes=[];
    N.StoryLedger.write(::World.Flags,"last_tale",{Stage="finale",Status="executing",Day=19,Recipient=21,RecipientName=chosen.getNameOnly(),Variation="unknown"});
    ctx={event={ID="event.ne_tale_finale"},actors={recipient=chosen},sceneEvent={m={NEDefinition={Chain={ID="last_tale",Stage="finale"}},NEStoryHandles={recipient=N.Extension.capture(chosen)}}}};
    N.Stories.choice(ctx,choice);
    local status=choice=="Reject" ? "success" : "abandoned";
    N.Stories.finish({ID="last_tale"},{Stage="aftermath",Status=status});
    check(outcomes.len()==1 && outcomes[0].UID==21 && finishes.len()==1 && finishes[0].UID==21 && finishes[0].Status==status,"either finale records the selected brother and delivers its real status to DCD");
    check(N.Stories.read("last_tale").Recipient==21 && N.Stories.read("last_tale").Status==status && !N.StoryLedger.begin(::World.Flags,{ID="last_tale",Stage="finale",DelayDays=0},100),"a closed finale preserves its recipient and cannot be offered again");
    if(choice=="BackDown") {
        check(outcomes[0].Outcome.Text=="He withdrew from the written ground alive. The unwritten path closed without its reward.","Back Down history describes withdrawal alive rather than accepting the written death");
        check(items.len()==0 && awards.len()==0 && chosen.Skills.len()==0 && chosen.Alive,"Back Down adds no reward, trait or death");
    }
}
print("PASS "+passed+" story resolution070\n");
