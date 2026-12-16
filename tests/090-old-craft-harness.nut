local root=vargv[0],passed=0;
dofile(vargv[1]+"/scripts/tools/weak_table_ref.nut");
function check(v,label){if(!v)throw label;passed++;}
function rejects(fn){try{fn();return false;}catch(e){return true;}}
function flags(){return {Rows={},function get(k){return k in this.Rows ? this.Rows[k]:false;},function set(k,v){this.Rows[k] <- v;},function getAsInt(k){local v=this.get(k);return typeof v=="integer" ? v:0;}};}
::Const <- {SkillType={Injury=12,PermanentInjury=8,StatusEffect=16},ItemSlot={Mainhand=0,Offhand=1},World={TerrainType={Hills=1,Forest=2,Plains=3,COUNT=5}}};
::Math <- {function rand(a,b){return a;},function minf(a,b){return a<b ? a:b;}};
local members=[],money=50000,tools=200,food=500,day=150,location=null,stash=[],capacity=30;
::Tactical <- {State=null};
local origin={function getID(){return "scenario.early_access";},function onUpdateDraftList(list){}};
::World <- {Flags=flags(),Contracts={function getActiveContract(){return null;}},
    State={function getCombatStartTime(){return 0;},function getLastLocation(){return location;},function getEscortedEntity(){return null;}},
    Assets={function getMoney(){return money;},function addMoney(v){money+=v;},function getArmorParts(){return tools;},function addArmorParts(v){tools+=v;},function getFood(){return food;},
        function getOrigin(){return origin;},function getBrothersMax(){return 20;},
        function getStash(){return {function hasEmptySlot(){return stash.len()<capacity;},function add(item){stash.push(item);},function getItems(){return stash;},function remove(item){stash.remove(stash.find(item));}};},
        function getFoodItems(){return [{function getAmount(){return food;},function setAmount(v){food=v;}}];},function updateFood(){}},
    function getTime(){return {Days=day};},function getPlayerRoster(){return {function getAll(){return members;},function getSize(){return members.len();}};},
    function getTemporaryRoster(){return {function getAll(){return [];}};}
};
::NarrativeExpansion <- {ID="mod_narrative_expansion_stage1",HasDossier=false};
foreach(name in ["core/old_craft_ledger","integration/scene_safety","content/encounters/old_craft","integration/old_craft_history","integration/old_craft_treatments","integration/old_craft"])
    dofile(root+"/mod/narrative_expansion_stage1/"+name+".nut");
local N=::NarrativeExpansion,L=N.OldCraftLedger,C=N.OldCraft,T=N.OldCraftTreatments;
function bro(id){local f=flags(),skills={Rows={},function hasSkill(id){return id in this.Rows;},function getSkillByID(id){return this.Rows[id];},
        function getAllSkillsOfType(type){local out=[];foreach(id,row in this.Rows)if((row.Type&type)!=0)out.push(row);return out;},
        function removeByType(type){local ids=[];foreach(id,row in this.Rows)if((row.Type&type)!=0)ids.push(id);foreach(id in ids)delete this.Rows[id];},
        function removeByID(id){if(id in this.Rows)delete this.Rows[id];},function add(row){this.Rows[row.ID] <- row;},function update(){}};
    return {ID=id,Alive=true,Flags=f,Skills=skills,HP=50,Dirty=false,
        function getID(){return this.ID;},function getFlags(){return this.Flags;},function getNameOnly(){return "Brother "+this.ID;},function isAlive(){return this.Alive;},function isGuest(){return false;},
        function getBackground(){return {function getID(){return "background.farmhand";}};},function getSkills(){return this.Skills;},function getHitpoints(){return this.HP;},function getHitpointsMax(){return 60;},
        function setHitpoints(v){this.HP=v;},function getSprite(id){return {Visible=true,function resetBrush(){}};},function setDirty(v){this.Dirty=v;},function updateInjuryVisuals(v){},
        function getItems(){return {function getItemAtSlot(slot){return null;},function getAllItems(){return [];}};}
    };
}
function injury(id,type=8){return {ID=id,Type=type,function getID(){return this.ID;},function getName(){return this.ID;}};}
::new <- function(path){if(path=="scripts/skills/effects/ne_foundation_effect")return injury("effects.ne_foundation",16);
    if(path=="scripts/items/misc/ne_foundation_preparation_item")return {Kind=null,Source=null,Hidden=false,function configure(k,s,h){this.Kind=k;this.Source=s;this.Hidden=h;}};
    if(path.find("scripts/items/accessory/")==0)return {function getValue(){return 100;}};
    if(path=="scripts/items/armor_upgrades/ne_pearlshell_plates_upgrade")return {Kind="plates"};throw "Unexpected native fixture construction: "+path;};
for(local i=0;i<6;i++)members.push(bro(i+1));
local f=flags();check(L.balance(f)==0,"fresh zero Staters");local total=0;
foreach(source,amount in L.Sources){check(L.grant(f,source),"new source");total+=amount;check(!L.grant(f,source),"duplicate source refused");}
check(total==9 && L.balance(f)==9,"finite chapter budget");check(rejects(function(){L.grant(f,"shop");}),"no invented currency source");
check(L.spend(f,"experiment","c1") && L.balance(f)==7,"exact cost");check(!L.spend(f,"experiment","c1") && L.balance(f)==7,"replayed receipt");
local loaded=flags();loaded.Rows=clone f.Rows;check(!L.spend(loaded,"experiment","c1") && L.balance(loaded)==7,"serialized receipt");
f.set(L.Prefix+"Staters",-1);check(rejects(function(){L.balance(f);}),"corrupt underflow fails");f.set(L.Prefix+"Staters",10);check(rejects(function(){L.balance(f);}),"supply overflow fails");
local combined=L.combine(L.combine([0,0,0],"renewal"),"spring");check(combined[0]==20 && combined[1]==15 && combined[2]==10,"per-attribute maximum");
check(L.combine(combined,"wholeness")[0]==20,"weaker treatments cannot stack or reduce");
local subject=members[0];subject.Skills.add(injury("injury.missing_eye"));subject.Skills.add(injury("trait.old",1));
check(T.apply(subject,"wholeness","c1"),"actual adapter heals injury");check(!subject.Skills.hasSkill("injury.missing_eye") && subject.Skills.hasSkill("trait.old"),"Wholeness preserves Old");
check(T.current(subject)[0]==10 && subject.Dirty,"physical carrier receipt");check(!T.apply(subject,"wholeness","c1"),"replayed treatment refused");
check(T.apply(subject,"spring","c2") && !subject.Skills.hasSkill("trait.old") && subject.Flags.get("IsRejuvinated")==true,"native rejuvenation convention");
subject.Skills.add(injury("injury.missing_eye"));check(T.apply(subject,"wholeness","c3") && T.current(subject)[0]==10,"real reinjury recovers without stat farming");
foreach(row in N.OldCraftText.Mutations)subject.Skills.add(injury(row.ID,16));subject.Flags.set("ActiveMutations",34);
subject.Skills.add(injury("effects.ne_divine_gift",16));subject.Skills.add(injury("perk.student",2));
local plan=T.plan(subject,"apex");check(plan.Mutations.len()==34,"exact native mutation map");
check(C.render("%mutations%",{m={NEActors={subject=subject}}}).find(N.OldCraftText.Mutations[0].ID)!=null,"native status effects expose getName, not permanent-injury-only getNameOnly");
subject.Skills.add(injury("injury.broken_ribs",4));check(!T.apply(subject,"apex","apex",null,plan.Signature),"changed subject plan refuses before mutation");
check(subject.Skills.hasSkill(N.OldCraftText.Mutations[0].ID),"consent failure preserves mutations");
check(T.apply(subject,"apex","apex"),"actual apex adapter");check(T.mutations(subject).len()==0 && subject.Flags.getAsInt("ActiveMutations")==0,"native mutation counter reconciles");
check(subject.Skills.hasSkill("effects.ne_divine_gift") && subject.Skills.hasSkill("perk.student"),"foreign status and learned perk preserved");
check(T.current(subject)[0]==20 && T.current(subject)[1]==15 && T.current(subject)[2]==10,"apex maxima");
subject.Flags.set("ActiveMutations",2);check(T.plan(subject,"apex")==null,"unknown/contradictory mutations refused");subject.Flags.set("ActiveMutations",0);
location={function getTypeID(){return "location.ne_oldcraft_retort";}};
function event(){local e={m={Title="",OCMode="enter",OCLocation=null,OCGeneration=0,OCCurrent="",OCAllowed={},NEActors={}}};C.prepare(e);return e;}
function screen(e,id){local s={ID=id,Text="",Options=[],List=[],Characters=[]};C.start(e,s);return s;}
function choose(e,s,id){local generation=e.m.OCGeneration;foreach(o in s.Options)if(o.ID==id)return C.choose(e,id,o.Generation);throw "Fixture option absent: "+id;}
::World.Flags=flags();foreach(source,amount in L.Sources)if(source!="letter")L.grant(::World.Flags,source);
C.set("Recognized",true);C.set("RecognitionDay",35);C.set("DeliveredA",true);C.set("DeliveredB",true);
local e=event(),s=screen(e,"Work"),before=money;local gen=e.m.OCGeneration;
check(choose(e,s,"Experiment")=="Commissioned" && money==before-2000 && L.balance(::World.Flags)==6,"commission cost and state");
check(C.choose(e,"Experiment",gen)=="Blocked" && money==before-2000,"old native button cannot charge twice");
check(!C.allowed(e,"Collect"),"one ordinary day of work required");day++;
e=event();s=screen(e,"Work");check(choose(e,s,"Collect")=="Collect" && stash.len()==1,"one delivery");check(stash[0].Hidden && stash[0].Kind=="wholeness","hidden item outcome frozen");
check(!C.allowed(e,"Collect"),"no duplicate item claim");
C.set("CommissionPending",true);C.set("CommissionPaid",false);check(!C.allowed(e,"Collect"),"interrupted unpaid work cannot be claimed");C.set("CommissionPending",false);
C.set("HabitatStarted",true);C.set("HabitatStartDay",100);check(!C.allowed(e,"CompleteHabitat"),"unpaid habitat cannot complete");C.set("HabitatPaid",true);
s=screen(e,"Channel");check(choose(e,s,"CompleteHabitat")=="HabitatFinished" && C.has("DeadShell"),"one completed habitat");check(!C.allowed(e,"CompleteHabitat"),"habitat completion idempotent");
check(!C.allowed(e,"Fish"),"ecological follow-up waits 30 days");day+=30;check(C.allowed(e,"Fish"),"follow-up available after delay");
capacity=stash.len();check(!C.allowed(e,"MakePlates"),"full stash refuses payment");capacity=30;
before=money;s=screen(e,"Plates");check(choose(e,s,"MakePlates")=="PlateMade" && money==before-2500,"unique native attachment delivery");check(!C.allowed(e,"MakePlates"),"no duplicate plates");
local beforeRows=clone ::World.Flags.Rows;
e=event();s=screen(e,"Store");check(choose(e,s,"BuyAntidote")=="Store","first ordinary purchase");s=screen(e,"Store");check(choose(e,s,"BuyBandage")=="Store","second purchase");check(!C.allowed(e,"BuyAntidote"),"ordinary stock capped");
day+=20;check(C.allowed(e,"BuyAntidote"),"stock recovers after fixed window");
e=event();s=screen(e,"Work");N.SceneSafety.advanceEpoch();before=money;check(rejects(function(){choose(e,s,"Renewal");}) && money==before,"pre-load native button cannot mutate campaign");
e=event();s=screen(e,"Work");members.remove(0);before=money;check(rejects(function(){choose(e,s,"Renewal");}) && money==before,"removed witness cannot mutate another brother");
location=null;e=event();e.m.OCMode="road";e.m.OCLocation=null;s=screen(e,"Recognized");check(!e.m.OCAllowed.rawin("Retort"),"roadside dialogue cannot teleport into Retort services");
foreach(id,row in N.OldCraftText.Screens){e=event();location=null;e.m.OCLocation=null;s=screen(e,id);check(s.Options.len()>0,"every authored screen has an exit: "+id);}
// Faults at the optional-provider boundary must not touch a replaced world.
local target=members[0],ready=N.OldCraftHistory.ready;
local bottleFlags=flags(),bottle={function getFlags(){return bottleFlags;}};
bottleFlags.set("NE090.Result","renewal");bottleFlags.set("NE090.Source","c4");
check(!T.use(bottle,target) && bottleFlags.get("NE090.Used")==false,"an unowned bottle cannot grant a treatment");
stash.push(bottle);
N.OldCraftHistory.ready=function(b,k,t,x){stash.remove(stash.find(bottle));return true;};
check(!T.use(bottle,target) && !L.has(target.Flags,"Treatment.c4"),"lost bottle ownership refuses before treatment");
stash.push(bottle);
N.OldCraftHistory.ready=function(b,k,t,x){bottleFlags.set("NE090.Result","spring");return true;};
check(!T.use(bottle,target) && !L.has(target.Flags,"Treatment.c4"),"changed bottle contents refuse before treatment");
bottleFlags.set("NE090.Result","renewal");
N.OldCraftHistory.ready=function(b,k,t,x){N.SceneSafety.advanceEpoch();return true;};
check(!T.use(bottle,target) && !L.has(target.Flags,"Treatment.c4"),"reentrant epoch refuses before treatment");
check(bottleFlags.get("NE090.Used")==false,"unapplied bottle remains usable");
N.OldCraftHistory.ready=ready;
target.Skills.update=function(){throw "Injected native property callback failure";};
check(rejects(function(){T.use(bottle,target);}),"partial native failure is reported");
check(bottleFlags.get("NE090.Used")==true && L.has(target.Flags,"Treatment.c4"),"partial operation retains exact bottle and subject receipts");
check(!T.use(bottle,target),"partial bottle cannot be replayed");
// Reproduce the stash callback: a native WeakTableRef crosses into a Dossier
// extension that returns its resolved actor table.
local outcomes={},distinctions=[];
N.HasDossier=true;
N.Extension <- {
    function capture(b){return {Actor=N.SceneSafety.unwrap(b)};},
    function resolve(h){return h.Actor;},
    function canRecordOutcomes(h,rows){return h.Actor!=null && rows.len()==1;},
    function recordOutcome(h,o){outcomes[o.Instance] <- h.Actor;return true;},
    function awardStoryDistinction(h,id,proof){distinctions.push({Actor=h.Actor,ID=id});}
};
function preparation(source,kind){local f=flags();f.set("NE090.Source",source);f.set("NE090.Result",kind);
    local item={function getFlags(){return f;}};stash.push(item);return item;}
local patient=members[1],wrapped=::WeakTableRef(patient);
check(wrapped!=patient && wrapped.get()==patient,"native stash recipient and resolved actor require normalization before equality");
patient.Skills.add(injury("injury.missing_eye"));
local wholeness=preparation("c1","wholeness");
check(!T.use(wholeness,::WeakTableRef(null)) && wholeness.getFlags().get("NE090.Used")==false,
    "expired native stash recipient preserves the bottle");
check(T.use(wholeness,wrapped) && wholeness.getFlags().get("NE090.Used")==true && !patient.Skills.hasSkill("injury.missing_eye")
    && outcomes[N.ID+":treatment_c1"]==patient && distinctions.len()==1 && distinctions[0].Actor==patient,
    "native stash Wholeness restores the original brother and records it through the extension");
local sealed=preparation("c4","wholeness");
check(!T.use(sealed,wrapped) && sealed.getFlags().get("NE090.Used")==false && outcomes.len()==1,
    "redundant Wholeness through a wrapped actor preserves the sealed bottle and writes no duplicate outcome");
local older=members[2];older.Skills.add(injury("trait.old",1));
check(T.use(preparation("c2","spring"),::WeakTableRef(older)) && !older.Skills.hasSkill("trait.old")
    && outcomes[N.ID+":treatment_c2"]==older,"native stash Second Spring removes Old and records the recipient");
local wounded=members[3];wounded.Skills.add(injury("injury.missing_eye"));
check(T.use(preparation("c3","renewal"),::WeakTableRef(wounded)) && wounded.Skills.hasSkill("injury.missing_eye")
    && T.current(wounded)[0]==20 && outcomes[N.ID+":treatment_c3"]==wounded,
    "native stash Deep Renewal preserves permanent injuries and records the recipient");
local other=members[4];other.Skills.add(injury("injury.missing_eye"));
check(T.use(sealed,::WeakTableRef(other)) && !other.Skills.hasSkill("injury.missing_eye") && outcomes[N.ID+":treatment_c4"]==other
    && outcomes.len()==4,"the original sealed preparation works exactly once on an eligible recipient");
N.HasDossier=false;
local nativeNew=::new,placed=[],owner={},searchOwner=null;
::Const.FactionType <- {Bandits=1};
::World.FactionManager <- {function getFactionOfType(type){return owner;}};
::World.EntityManager <- {function getLocations(){return placed;}};
::World.spawnLocation <- function(path,coords){check(path==C.SiteScripts.retort,"explicit location class");local l={
    function onSpawned(){},function setDiscovered(v){},function setVisibleInFogOfWar(v){},function setVisited(v){},
    function getTypeID(){return "location.ne_oldcraft_retort";}};placed.push(l);return l;};
::new=function(path){if(path!="scripts/factions/actions/build_unique_locations_action")return nativeNew(path);
    return {function setFaction(v){searchOwner=v;},function getTileToSpawnLocation(...){check(searchOwner==owner,"native placement search has its real faction owner");return {Coords={X=10,Y=10}};}};};
location=null;e=event();check(C.place(e,"retort") && placed.len()==1,"native placement adapter creates one location");
check(C.place(e,"retort") && placed.len()==1,"revealing existing location does not duplicate it");
::new=nativeNew;
// Leaving through the shop must still start the roadside visit cooldown.
while(members.len()<6)members.push(bro(70+members.len()));
C.set("Recognized",false);location=null;e=event();e.m.OCMode="road";e.m.OCLocation=null;
s=screen(e,"Alchemist");check(C.number("LastAlchemist")==day,"alchemist records a visit before nested shopping");
choose(e,s,"Store");s=screen(e,"Store");choose(e,s,"Close");day+=29;
check(C.road()!="Alchemist","shop exit cannot bypass the 30-day roadside cooldown");
day++;check(C.road()=="Alchemist","unrecognized alchemist can return after the full cooldown");
// Optional history admission may synchronously load another campaign.
::World.Flags=flags();N.OldCraftHistory.ready=ready;location=null;e=event();s=screen(e,"Toll");
local tollWorld=::World.Flags,replacement=flags();
N.OldCraftHistory.ready=function(b,k,t,x){::World.Flags=replacement;N.SceneSafety.advanceEpoch();return true;};
check(rejects(function(){choose(e,s,"TakeToll");}),"history callback load invalidates the prepared toll choice");
check(L.balance(replacement)==0 && !L.has(replacement,"Source.toll") && L.balance(tollWorld)==0,
    "stale choice cannot grant chapter currency to the newly loaded campaign");
::World.Flags=tollWorld;N.OldCraftHistory.ready=ready;
local named={m={NEActors={brother={function getNameOnly(){return "%brother% %staters%";}}}}};
check(C.render("Meet %brother%. %staters% Staters.",named)=="Meet %brother% %staters%. 0 Staters.",
    "player names stay literal without recursion or token injection");
check(C.render("Keep %unknown% and a trailing %",named)=="Keep %unknown% and a trailing %",
    "unknown and unmatched tokens stay literal");
// Hollowed is a trait with its own Great Restoration consent, not an ordinary injury.
local cursed=bro(170),scar=injury("trait.ne_hollowed",1);
members=[cursed];cursed.Skills.add(scar);
check(T.apply(cursed,"wholeness","c1") && cursed.Skills.hasSkill(scar.ID),"Wholeness leaves the scar");
check(T.apply(cursed,"spring","c2") && cursed.Skills.hasSkill(scar.ID),"Second Spring leaves the scar");
check(T.apply(cursed,"renewal","c3") && cursed.Skills.hasSkill(scar.ID),"Deep Renewal leaves the scar");
local scarOnly=T.plan(cursed,"apex");
check(scarOnly!=null && scarOnly.Hollowed && scarOnly.Signature.find(scar.ID)!=null,
    "Hollowed alone makes an already healthy and strengthened brother eligible");
check(T.memory("apex",scarOnly).find("the Last Due")!=null,"the restoration Chronicle mentions the scar");
cursed.Skills.removeByID(scar.ID);
check(T.plan(cursed,"apex")==null,"a fully treated brother without the scar has no remaining work");
::World.Flags=flags();foreach(source,amount in L.Sources)L.grant(::World.Flags,source);
C.set("Recognized",true);C.set("DeliveredA",true);C.set("DeliveredB",true);
location={function getTypeID(){return "location.ne_oldcraft_retort";}};
e=event();s=screen(e,"Apex");
check(C.render(s.Text,e).find("Hollowed will be removed")==null,"confirmation omits the scar for an unaffected brother");
cursed.HP=50;cursed.Skills.add(scar);
e=event();s=screen(e,"Apex");
check(C.render(s.Text,e).find("Hollowed will be removed")!=null && C.allowed(e,"RestoreApex"),
    "native confirmation lists the scar and offers the restoration");
local initialStaters=L.balance(::World.Flags);before=money;
cursed.Skills.removeByID(scar.ID);
check(T.plan(cursed,"apex")!=null && !C.allowed(e,"RestoreApex"),"changed scar invalidates consent even when other work remains");
check(choose(e,s,"RestoreApex")=="Blocked" && money==before && L.balance(::World.Flags)==initialStaters,
    "stale consent cannot charge for the restored subject");
cursed.Skills.add(scar);local remove=cursed.Skills.removeByID,scarRemovals=0;
cursed.Skills.removeByID=function(id){if(id==scar.ID)scarRemovals++;remove.call(this,id);};
e=event();s=screen(e,"Apex");gen=e.m.OCGeneration;
check(choose(e,s,"RestoreApex")=="Restored" && !cursed.Skills.hasSkill(scar.ID) && scarRemovals==1,
    "actual Great Restoration clears Hollowed exactly once");
check(money==before-6000 && L.balance(::World.Flags)==initialStaters-4,
    "Great Restoration keeps its ordinary costs when curing the scar");
check(C.choose(e,"RestoreApex",gen)=="Blocked" && scarRemovals==1,"the old response cannot cure or charge again");
print("PASS "+passed+" Old Craft ledger, treatment and native-screen checks\n");
