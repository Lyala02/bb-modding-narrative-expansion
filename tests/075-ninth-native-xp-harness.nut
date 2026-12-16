// Actual production NinthLedger methods; local flag-store fixture only. No native game calls.
::NarrativeExpansion <- {};
::Math <- {max=function(a,b){return a>b ? a:b;},min=function(a,b){return a<b ? a:b;},floor=::floor};
dofile(vargv[0]+"/mod/narrative_expansion_stage1/core/ninth_ledger.nut");
local L=::NarrativeExpansion.NinthLedger,checks=0,roundtrips=0,refusals=0;
function check(ok,label){if(!ok)throw "REGRESSION_FAILED "+label;checks++;}
function values(){return {Values={},has=function(k){return k in this.Values;},get=function(k){return k in this.Values ? this.Values[k]:null;},set=function(k,v){this.Values[k] <- v;}};}
function row(uid,level,xp){return {UID=uid,Name="QA Native Witness "+uid,Level=level,Days=109,XP=xp,Pending=level==1 ? 0:5,Background="background.farmhand",Family="labour",Critical=false,
 Stats=[60+uid,100+uid,30+uid,90+uid,50+uid,30+uid,uid,uid-2],Stars=[uid%4,0,2,0,3,1,0,2]};}
function group(vesselXP,donorXP){local donors=[];for(local i=1;i<=8;i++)donors.push(row(i,7,donorXP));return {Vessel=row(9,1,vesselXP),Donors=donors};}
function saveGroup(g){local store=values(),reward=L.reward(g.Vessel,g.Donors,function(a,b){return a;});L.save(store,g.Vessel,g.Donors,reward);return store;}
function sameRow(expected,actual,label){
 foreach(key in ["UID","Name","Level","Days","XP","Pending","Background","Family"])
  check(typeof expected[key]==typeof actual[key] && expected[key]==actual[key],label+" exact value/type "+key);
 foreach(key in ["Stats","Stars"])for(local i=0;i<8;i++)
  check(typeof expected[key][i]==typeof actual[key][i] && expected[key][i]==actual[key][i],label+" exact "+key+i);
}
function roundtrip(vesselXP,donorXP,label){
 local g=group(vesselXP,donorXP),store=saveGroup(g),saved=L.read(store);
 sameRow(g.Vessel,saved.Vessel,label+" vessel");check(saved.Donors.len()==8,label+" exactly eight donors");
 for(local i=0;i<8;i++)sameRow(g.Donors[i],saved.Donors[i],label+" donor"+i);
 local memoryUIDs={};foreach(uid in saved.Memories)memoryUIDs[uid] <- true;
 check(saved.Memories.len()==2 && saved.Memories[0]==1 && saved.Memories[1]==2 && memoryUIDs.len()==2,label+" exact distinct native-source memories");
 for(local i=0;i<8;i++){
  local sum=0,best=g.Vessel.Stars[i];foreach(d in g.Donors){sum+=d.Stats[i];if(d.Stars[i]>best)best=d.Stars[i];}
  check(saved.Bonus[i]==::Math.max(0,(sum/20.0).tointeger()),label+" independent inherited bonus"+i);
  check(saved.Stars[i]==best,label+" independent inherited stars"+i);
 }
 check(L.same(g.Vessel,saved.Vessel),label+" fixed vessel matches original actual XP");
 local first=saved.Vessel.XP;saved=L.read(store);check(typeof saved.Vessel.XP==typeof first && saved.Vessel.XP==first,label+" repeat read never truncates XP");
 print("ROUNDTRIP "+label+" vesselXP="+vesselXP+"/"+typeof vesselXP+" donorXP="+donorXP+"/"+typeof donorXP+" witnesses=9\n");roundtrips++;
 return store;
}
// Integral float values reproduce actual N07 engine progression. The first must fail on original source.
roundtrip(30,5031,"integer control");
roundtrip(30.0,5031.0,"actual native integral float XP");
roundtrip(30.5,5031.75,"fractional float XP preserved");
roundtrip(30,5031.5,"integer vessel fractional donors");
roundtrip(30.5,5031,"fractional vessel integer donors");
roundtrip(0.0,0.0,"float zero boundary");
local baseline=roundtrip(0,0,"integer zero boundary"),original=clone baseline.Values;
function reject(index,key,value,label){
 baseline.Values=clone original;baseline.Values[L.Prefix+"Row"+index+"."+key]=value;
 local rejected=false;try{L.read(baseline);}catch(e){rejected=e=="Invalid Ninth progression snapshot";}
 check(rejected,label+" must reject through actual full read progression guard");refusals++;
}
// Every vessel/donor slot is checked, not only Row0 before the first exception.
for(local index=0;index<=8;index++){
 foreach(test in [
  {Value=-1,Name="negative integer"},{Value=-0.5,Name="negative float"},
  {Value=true,Name="true"},{Value=false,Name="false"},{Value="30",Name="string"},
  {Value=null,Name="null"},{Value=[],Name="array"},{Value={},Name="table"},
  {Value=0.0/0.0,Name="NaN"},{Value=1.0/0.0,Name="positive infinity"},{Value=-1.0/0.0,Name="negative infinity"}
 ])reject(index,"XP",test.Value,"row"+index+" XP "+test.Name);
 foreach(key in ["Level","Days","Pending"]){
  foreach(value in [1.0,true,false,"1",null,[],{}])reject(index,key,value,"row"+index+" strict integer "+key+" type="+typeof value);
  reject(index,key,-1,"row"+index+" negative "+key);
 }
 reject(index,"Level",0,"row"+index+" zero Level");
}
print("PASS ninth075 native-XP regression checks="+checks+" roundtrips="+roundtrips+" invalid_refusals="+refusals+" witnesses_per_roundtrip=9\n");
