local root=vargv[0],passed=0;
function check(ok,label){if(!ok)throw label;passed++;}
function rejects(fn){try{fn();return false;}catch(e){return true;}}
::NarrativeExpansion <- {};
::Math <- {max=function(a,b){return a>b ? a:b;},min=function(a,b){return a<b ? a:b;},floor=::floor};
dofile(root+"/mod/narrative_expansion_stage1/core/ninth_ledger.nut");
local L=::NarrativeExpansion.NinthLedger;
function row(uid,level,days,resolve=50){local r={UID=uid,Name="Brother "+uid,Level=level,Days=days,XP=0,Pending=0,Background="background.militia",Family="war",Critical=false,Stats=[60,100,resolve,90,80,40,20,-1],Stars=[0,0,0,0,0,0,0,0]};return r;}
local rows=[],v=row(1,1,0);rows.push(v);
for(local i=0;i<11;i++)rows.push(row(10+i,7+i,30+i));
rows.push(row(100,20,100));rows.top().Critical=true;
rows.push(row(101,6,100));rows.push(row(102,10,29));
local donors=L.offerings(rows);check(donors.len()==8 && donors[0].UID==20 && donors[7].UID==13,"oldest eight legal veterans, critical/low-level/short-service excluded");
check(L.vessel(rows,200).UID==1,"new level-one recruit qualifies without service");
local rival=row(2,1,0,60);rows.push(rival);check(L.vessel(rows,200).UID==2,"highest permanent resolve vessel");
rival.Stats[2]=50;rival.Days=1;check(L.vessel(rows,200).UID==2,"service breaks resolve tie");rival.Days=0;check(L.vessel(rows,200).UID==1,"UID breaks vessel tie");
v.XP=200;check(L.vessel(rows,200).UID==2,"banked level-two XP rejected");v.XP=0;v.Pending=1;check(L.vessel(rows,200).UID==2,"unprocessed earned level rejected");v.Pending=0;
local a=row(200,8,50),b=row(201,9,50),c=row(199,9,50),ties=[a,b,c];check(L.offerings(ties)[0].UID==199 && L.offerings(ties)[1].UID==201,"offering level then UID tie-breaks");
donors=[];for(local i=0;i<8;i++){donors.push(row(10+i,7+i,30));donors[i].Stars[i]=i%4;}
v.Stars[2]=3;donors[7].Stats[0]=79;
local calls=[],reward=L.reward(v,donors,function(lo,hi){calls.push([lo,hi]);return hi;});
check(reward.Bonus[0]==24 && reward.Bonus[1]==40 && reward.Bonus[2]==20 && reward.Bonus[3]==36 && reward.Bonus[4]==32 && reward.Bonus[5]==16 && reward.Bonus[6]==8 && reward.Bonus[7]==0,"all eight independent sums, floor once and negative defence clamp");
check(reward.Stars[2]==3 && reward.Stars[3]==3 && reward.Stars[7]==3,"per-attribute best stars, no downgrade");
check(reward.Memories[0]==17 && reward.Memories[1]==16 && calls[0][1]==84 && calls[1][1]==70,"two level-weighted draws without replacement");
local flags={Values={},has=function(k){return k in this.Values;},get=function(k){return k in this.Values ? this.Values[k]:null;},set=function(k,v){this.Values[k] <- v;}};
L.save(flags,v,donors,reward);local copy=clone flags.Values,saved=L.read(flags);
check(saved.Vessel.UID==1 && saved.Donors[7].UID==17 && saved.Memories[0]==17,"scalar snapshot round trip");
donors[0].Stats[4]=999;check(saved.Donors[0].Stats[4]==80 && flags.Values[L.Prefix+"Row1.Stats4"]==80,"no mutable donor aliases retained");
flags.Values=copy;check(L.read(flags).Bonus[0]==24,"save rollback retains disclosed reward");
check(L.same(saved.Vessel,v),"identical inheritance inputs admitted");v.XP++;check(!L.same(saved.Vessel,v),"stale XP rejected");v.XP--;v.Stats[0]++;check(!L.same(saved.Vessel,v),"stale trained stats rejected");v.Stats[0]--;v.Stars[0]++;check(!L.same(saved.Vessel,v),"stale stars rejected");
local count=0,seen={};foreach(family,names in L.Families)foreach(name in names){check(!(name in seen),"unique explicit background mapping: "+name);seen[name] <- true;check(L.family("background."+name)==family,"explicit background family: "+name);count++;}
check(count>=100 && L.family("background.unknown")==null,"complete reviewed IDs and no inferred fallback");
local denied=false;try{L.save(flags,v,donors,reward);}catch(e){denied=true;}check(denied,"prepared rewards never redrawn");
foreach(change in [function(){flags.Values[L.Prefix+"Bonus0"]++;},function(){flags.Values[L.Prefix+"Stars0"]=3;},function(){flags.Values[L.Prefix+"Memory1"]=flags.Values[L.Prefix+"Memory0"];},function(){flags.Values[L.Prefix+"Memory0"]=1;},function(){flags.Values[L.Prefix+"Row1.UID"]=1;},function(){delete flags.Values[L.Prefix+"Row1.Level"];},function(){flags.Values[L.Prefix+"Row0.Background"]="background.unknown";}]){
    flags.Values=clone copy;change();check(rejects(function(){L.read(flags);}),"corrupted or inconsistent fixed offer rejected before payment");
}
// Actual new background IDs follow the same Court admission and scalar
// snapshot paths as native brothers; their native baseline does not pick the
// family (the former bailiff deliberately differs from Messenger).
function backgroundRow(uid,level,days,id){local r=row(uid,level,days);r.Background=id;r.Family=::NarrativeExpansion.NinthLedger.family(id);return r;}
foreach(id,family in {ne_siege_sapper="labour",ne_disgraced_bailiff="counsel",ne_broken_banner_veteran="war"}) {
    local background="background."+id,senior=backgroundRow(300,7,30,background),novice=backgroundRow(301,1,0,background);
    check(senior.Family==family && L.offerings([senior]).len()==1 && L.offerings([senior])[0].UID==300,
        "actual personal background can be an offering at the existing level/service boundary: "+id);
    senior.Level=6;check(L.offerings([senior]).len()==0,"new background cannot bypass offering level: "+id);senior.Level=7;
    senior.Days=29;check(L.offerings([senior]).len()==0,"new background cannot bypass offering service: "+id);senior.Days=30;
    senior.Critical=true;check(L.offerings([senior]).len()==0,"critical new-background actor cannot be offered: "+id);senior.Critical=false;
    check(L.vessel([novice],200)==novice,"new level-one personal background can be the vessel without prior service: "+id);
    novice.XP=200;check(L.vessel([novice],200)==null,"new vessel cannot bank a second level: "+id);novice.XP=0;
    novice.Pending=1;check(L.vessel([novice],200)==null,"new vessel cannot retain a pending level: "+id);novice.Pending=0;
    novice.Level=2;check(L.vessel([novice],200)==null,"experienced personal brother cannot become a fresh vessel: "+id);novice.Level=1;
    local group=[senior];for(local i=0;i<7;i++)group.push(row(310+i,7,30));
    local inherited=L.reward(novice,group,function(lo,hi){return lo;}),snapshot=clone flags;snapshot.Values={};
    L.save(snapshot,novice,group,inherited);local restored=L.read(snapshot);
    check(restored.Vessel.Background==background && restored.Vessel.Family==family
        && restored.Donors[0].Background==background && restored.Donors[0].Family==family && restored.Memories[0]==senior.UID,
        "fixed Court snapshot retains actual new IDs and their selected memory family: "+id);
    snapshot.Values[L.Prefix+"Row1.Family"]=family=="war" ? "labour":"war";
    check(rejects(function(){L.read(snapshot);}),"changed personal soul family cannot reinterpret an accepted offer: "+id);
}
local unknown=backgroundRow(400,7,30,"background.ne_siege_sapper_unknown");
check(unknown.Family==null && L.offerings([unknown]).len()==0,"a lookalike unknown background has no inferred offering family");
unknown.Level=1;check(L.vessel([unknown],200)==null,"unknown background cannot be used as a vessel");
check(L.family("background.messenger")=="labour" && L.family("background.ne_disgraced_bailiff")=="counsel",
    "new explicit office-based family does not rewrite its native baseline's family");
print("PASS "+passed+" ninth075 ledger\n");
