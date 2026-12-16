local project=vargv[0],checks=0;
::NarrativeExpansion <- {};
dofile(project+"/mod/narrative_expansion_stage1/core/packs.nut");
dofile(project+"/mod/narrative_expansion_stage1/core/technique_ledger.nut");
local P=::NarrativeExpansion.Packs,L=::NarrativeExpansion.TechniqueLedger;
local check=function(ok,msg){if(!ok)throw "FAIL "+msg;checks++;};
local rejects=function(callback){try{callback();return false;}catch(error){return true;}};
local flags=function(){return {values={},function get(key){return key in this.values ? this.values[key] : false;},function set(key,value){this.values[key] <- value;}};};
for(local mask=0;mask<8;mask++){
    foreach(index,pack in P.Names)P.request(pack,(mask & (1<<index))!=0);
    check(P.enabled("Stories")==((mask&1)!=0) && P.enabled("Backgrounds")==((mask&2)!=0),"ordinary packs apply independently");
    local old=P.enabled("Techniques");check(P.Pending==(old!=((mask&4)!=0)),"technique change exposes pending indication");
    P.settle();check(P.enabled("Techniques")==((mask&4)!=0) && !P.Pending,"settled boundary applies requested technique state");
}
check(rejects(function(){P.request("Everything",true);}) && rejects(function(){P.request("Stories",1);}),"unknown pack and nonboolean setting rejected");
local f=flags();check(L.read(f)==null,"fresh actor owns no technique");
foreach(id in ["shield_drill","bow_routine"]){
    f=flags();L.begin(f,id,10,7,"mod_narrative_expansion_stage1:"+id);
    check(L.read(f).Status=="started","started grant is persisted before external effects");
    check(L.reduction(L.read(f),L.definition(id).Skill,true)==0,"unfinished grant has no gameplay effect");
    L.finish(f);local row=L.read(f);
    check(row.ID==id && row.Day==10 && row.TeacherUID==7,"exact source/date/teacher ownership retained");
    check(L.reduction(row,L.definition(id).Skill,true)==L.definition(id).Reduction,"owned technique reduces exact skill only");
    check(L.reduction(row,"actives.fake",true)==0 && L.reduction(row,L.definition(id).Skill,false)==0,"unrelated skills and disabled effects stay unchanged");
    check(rejects(function(){L.begin(f,id=="shield_drill" ? "bow_routine" : "shield_drill",11,8,"other:source");}),"one technique cap rejects replacement and duplicate grants");
    local copied=flags();foreach(k,v in f.values)copied.set(k,v);
    check(L.read(copied).ID==id && L.read(copied).Day==10,"scalar save/load roundtrip preserves exact award");
    check(L.read(flags())==null,"earlier save without grant restores unearned ownership");
}
f=flags();L.begin(f,"shield_drill",1,1,"mod_narrative_expansion_stage1:shield_drill");L.interrupt(f);
check(L.read(f).Status=="interrupted" && L.reduction(L.read(f),"actives.knock_back",true)==0,"interrupted ownership remains terminal without effect");
check(rejects(function(){L.begin(f,"bow_routine",2,2,"mod_narrative_expansion_stage1:bow_routine");}),"interrupted grant is not recharged or retried");
foreach(change in ["future","missing_id","bad_day","bad_teacher","negative_teacher","zero_teacher","string_teacher","overflow_teacher","bad_source","foreign_source","other_technique_source","bad_enabled"]){
    f=flags();L.begin(f,"shield_drill",1,1,"mod_narrative_expansion_stage1:shield_drill");L.finish(f);
    if(change=="future")f.set(L.Prefix+"Version",2);
    else if(change=="missing_id")f.set(L.Prefix+"ID",false);
    else if(change=="bad_day")f.set(L.Prefix+"Day",0);
    else if(change=="bad_teacher")f.set(L.Prefix+"TeacherUID",{});
    else if(change=="negative_teacher")f.set(L.Prefix+"TeacherUID",-1);
    else if(change=="zero_teacher")f.set(L.Prefix+"TeacherUID",0);
    else if(change=="string_teacher")f.set(L.Prefix+"TeacherUID","1");
    else if(change=="overflow_teacher")f.set(L.Prefix+"TeacherUID",2147483648);
    else if(change=="bad_source")f.set(L.Prefix+"Source","");
    else if(change=="foreign_source")f.set(L.Prefix+"Source","other:shield_drill");
    else if(change=="other_technique_source")f.set(L.Prefix+"Source","mod_narrative_expansion_stage1:bow_routine");
    else f.set(L.Prefix+"PresentationEnabled",1);
    local bad=f;check(rejects(function(){L.read(bad);}),"malformed/future ledger is explicitly refused: "+change);
}
f=flags();f.set(L.Prefix+"ID","shield_drill");check(rejects(function(){L.read(f);}),"partial ownership is not silently treated as a new actor");
foreach(teacher in [-1,0,"1",2147483648]){local badFlags=flags();check(rejects(function(){L.begin(badFlags,"shield_drill",1,teacher,"mod_narrative_expansion_stage1:shield_drill");}) && badFlags.values.len()==0,"invalid teacher is refused before new ledger writes");}
foreach(source in ["other:shield_drill","mod_narrative_expansion_stage1:bow_routine"]){local badFlags=flags();check(rejects(function(){L.begin(badFlags,"shield_drill",1,1,source);}) && badFlags.values.len()==0,"foreign or mismatched provenance is refused before new ledger writes");}
print("PASS "+checks+" NE0.6 pack and technique ledger checks\n");
