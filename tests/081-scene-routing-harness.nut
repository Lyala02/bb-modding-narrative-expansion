loadfile(vargv[0]+"/tests/081-company-fixture.nut").call(getroottable(),vargv[0],vargv[1],vargv[2]);
for(local i=3;i<vargv.len();i++)dofile(vargv[i]);
::DynamicCharacterDossier.Extensions.Frozen=true;
local N=::NarrativeExpansion,scenes=0,routes=0;
function choose(e,id){for(local i=0;i<e.m.ActiveScreen.Options.len();i++)if(e.m.ActiveScreen.Options[i].getResult(e)==id){check(e.processInput(i),"native input "+id);return;}
    throw "Missing option "+id+" at "+e.m.ActiveScreen.ID;}
foreach(def in N.Registry.Definitions){
    if(def.ID.find("event.ne_081_")!=0)continue;scenes++;
    foreach(c in def.Choices){if(c.Next)continue;
        foreach(random in [0,1]){
            roadFresh(def,random);local e=roadEvent(def);e.onUpdateScore();check(e.getScore()>0,"eligible "+def.ID);e.fire();
            local saved=::DynamicCharacterDossier.Store.copy(::World.Flags.Values),resumed=roadEvent(def);N.Runner.prepare(resumed);
            foreach(k,v in saved)check(::World.Flags.get(k)==v,"same-build reprepare retains "+k);
            if(c.From!="A")choose(e,c.From);choose(e,c.ID);
            check(::Road.Errors.len()==0,def.ID+" "+c.ID+" "+(::Road.Errors.len()>0 ? ::Road.Errors[0]:""));
            check(::World.Flags.get(def.StatePrefix+".ChoiceStatus")=="completed","completed outcome "+c.ID);
            local money=::World.Assets.Money,count=::Road.Roster.len(),daily=0.0;foreach(b in ::Road.Roster)daily+=b.getDailyCost();
            e.setScreen(e.getScreen(c.ID));local again=0.0;foreach(b in ::Road.Roster)again+=b.getDailyCost();
            check(money==::World.Assets.Money && count==::Road.Roster.len() && daily==again,"result replay cannot charge/recruit/raise twice");
            check(::Road.Errors.len()==0,"repeated native result remains valid");
            if(c.ID.find("Hire")==0){local b=::Road.Roster.top();check(b.getLevel()==1,"specialist keeps ordinary level-one progression");
                check(b.m.DCDData.Recruitment.Kind=="event" && b.m.DCDData.Recruitment.Region=="The Black Fens","specialist joining source recorded");}
            if(def.Scene.Schedule.key=="different_pay" && c.ID=="Refuse")check(::Road.Roster.len()==8 && ::DynamicCharacterDossier.FormerArchive.count(::Road.Former)==2,"both real departures retain Former dossiers");
            routes++;
        }
    }
}
check(scenes==20,"all twenty authored scenes routed");
print("PASS "+::Road.Passed+" company081 scene checks, "+scenes+" scenes, "+routes+" terminal routes\n");
