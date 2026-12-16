// Extend the production context/native scheduler fixtures with this wave's exact guards.
local root=vargv[0];::loadfile(root+"/tests/011-director-harness.nut").call(getroottable(),root);
local N=::NarrativeExpansion,C=N.StoryContext,D=N.Director,checks=0;
function expect(ok,label){if(!ok)throw "LIBRARY0115: "+label;checks++;}
::World.Flags=::makeFlags();::World.clock.Days=120;::World.clock.IsDaytime=true;
local third=clone ::FirstBro;third.id=3;third.flags=::makeFlags();
::World.roster.brothers=[::FirstBro,::SecondBro,third];N.SceneSafety.advanceEpoch();
local here={HasRoad=true,Type=1,function isSameTileAs(other){return this==other;}};
local elsewhere={};::World.State.player.getTile=function(){return here;};
::World.EntityManager.Towns=[{function getTile(){return elsewhere;}}];
foreach(key in ["shoe_nails","market_witness","quiet_roof","oven_door","practice_audience","stall_ambition"]){
    local row=D.Vignettes["event.ne_vignette_"+key];
    expect(C.requirements(C.begin(),row.requirements)=="location","near/last town cannot qualify "+key);
    ::World.EntityManager.Towns=[{function getTile(){return here;}}];
    expect(C.requirements(C.begin(),row.requirements)=="eligible","exact current settlement tile qualifies "+key);
    ::World.EntityManager.Towns=[{function getTile(){return elsewhere;}}];
}
local stall=D.Vignettes["event.ne_vignette_stall_ambition"].participants[0];
::FirstBro.service=13;expect(!C.matches(C.begin(),::FirstBro,stall),"stall speaker cannot imply service before fourteen days");
::FirstBro.service=14;expect(C.matches(C.begin(),::FirstBro,stall),"fourteen actual service days qualify");
local withdrawal=D.Vignettes["event.ne_vignette_withdrawal_orders"],speaker=withdrawal.participants[0],listener=withdrawal.participants[1];
N.HasDossier=true;
::Dossier <- {Fact=null,function getEligibility(bro,id){if(id!="company_retreats")throw "Unexpected fact";return this.Fact;}};
foreach(kind in ["fresh","old","future","imported","incomplete"]){
    ::Dossier.Fact={Eligible=kind!="incomplete",Observed=kind!="imported",Day=kind=="old" ? 112:kind=="future" ? 121:113};
    expect(C.matches(C.begin(),::FirstBro,speaker)==(kind=="fresh"),"withdrawal uses genuine recent observed completed distinction "+kind);
    expect(C.matches(C.begin(),::SecondBro,listener),"listener need not have attended the withdrawal "+kind);
}
N.HasDossier=false;expect(!C.matches(C.begin(),::FirstBro,speaker),"withdrawal is unavailable without DCD");N.HasDossier=true;
// A failed preparation keeps its ordinary admission consumed, while the active
// choice's When hook remains independent of that Director counter.
D.ready=function(){return true;};
foreach(key in ["spacing","account","bandage"]){
    local id="event.ne_rival_"+key,meta=D.Index[id];
    ::World.Flags=::makeFlags();::World.Flags.set("NE010.Count."+id,1);
    expect(D.reason(meta,::World.Events)=="observed_rival_admission_used","one ordinary admission remains consumed "+key);
}
print("PASS "+checks+" library0115 actual context/admission checks\n");
