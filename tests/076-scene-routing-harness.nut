// Every authored terminal choice and both captured check outcomes through
// vanilla event.fire/processInput. Native services are supplied by the fixture.
loadfile(vargv[0]+"/tests/076-road-fixture.nut").call(getroottable(),vargv[0],vargv[1],vargv[2]);
for(local i=3;i<vargv.len();i++)dofile(vargv[i]);
::DynamicCharacterDossier.Extensions.Frozen=true;
local N=::NarrativeExpansion,scenes=0,routes=0;
function choose(event,id){
    for(local i=0;i<event.m.ActiveScreen.Options.len();i++){
        if(event.m.ActiveScreen.Options[i].getResult(event)==id){check(event.processInput(i),"native route to "+id);return;}
    }
    throw "Missing native option "+id+" at "+event.m.ActiveScreen.ID;
}
foreach(def in N.Registry.Definitions){
    if(!("Scene" in def))continue;scenes++;
    foreach(choice in def.Choices){if(choice.Next)continue;
        foreach(random in [0,1]){
            roadFresh(def,random);local event=roadEvent(def);event.onUpdateScore();check(event.getScore()>0,"eligible "+def.ID);
            event.fire();check(event.m.ActiveScreen.ID=="A","native prompt");
            local rolls=::World.Flags.Values.len(),prefix=def.StatePrefix+".";
            // Repreparing a disclosed scene does not reroll, consume an occurrence,
            // or replace participant identity, including across a reconstructed event.
            local frozen=::DynamicCharacterDossier.Store.copy(::World.Flags.Values);local resumed=roadEvent(def);N.Runner.prepare(resumed);
            check(frozen.len()==::World.Flags.Values.len(),"pending scene resume retains flags");
            foreach(key,value in frozen)check(::World.Flags.get(key)==value,"pending scene resume is stable: "+key);
            if(choice.From!="A")choose(event,choice.From);choose(event,choice.ID);
            check(::Road.Errors.len()==0,def.ID+" "+choice.ID+" "+(::Road.Errors.len()>0 ? ::Road.Errors[0]:""));
            check(::World.Flags.get(prefix+"ChoiceStatus")=="completed" && ::World.Flags.get(prefix+"Pending")==false,"completed terminal receipt "+choice.ID);
            local crowns=::World.Assets.Money,food=::Road.Food,count=::Road.Roster.len(),outcome=::World.Flags.get(prefix+"Outcome");
            event.setScreen(event.getScreen(choice.ID));check(::World.Assets.Money==crowns && ::Road.Food==food && ::Road.Roster.len()==count && ::World.Flags.get(prefix+"Outcome")==outcome,"duplicate screen has no second effect");
            check(::Road.Errors.len()==0,"repeated result does not read removed actor names");
            if(choice.ID=="Hire"){
                local w=::Road.Roster.top();check(w.m.Level==2 && w.m.PerkPoints==0,"Watchman ordinary level-two point spent once");
                check(w.m.Talents[1]==3 && w.m.Talents[2]==2 && w.m.Talents[4]==2 && w.m.Attributes.len()==8 && w.m.Attributes[1].len()==10,"Watchman fixed talents and native future rolls");
            }
            if(choice.ID=="Shoot")check(::Road.Roster.len()==8 && ::Road.Fallen.len()==2 && ::Road.Archives.len()==2 && ::Road.Stash.len()==2,"two native archives, removals and recovered equipment");
            if(food<100)check(::World.Assets.FoodUpdates==1,"native food cache refreshed once");
            routes++;
        }
    }
}
check(scenes==20,"complete twenty-scene catalogue");
// Commit-time qualification and interruption cannot reopen a partial outcome.
local swim=N.Registry.Definitions[0];roadFresh(swim);local e=roadEvent(swim);e.fire();
local role=swim.Scene.Contest.actors[0];e.m.NEActors[role].HP=1;
choose(e,swim.Choices[0].ID);
foreach(c in swim.Choices)if(c.From==swim.Choices[0].ID){choose(e,c.ID);break;}
check(::World.Assets.Money==1000 && ::Road.Errors.len()==1,"injured contestant refused before payment");
roadFresh(swim);e=roadEvent(swim);e.fire();local ctx=N.Runner.context(e);ctx.sceneEvent <- e;N.SceneSafety.started(ctx,swim.Choices[0]);N.SceneSafety.interrupted(ctx);
check(::World.Flags.get(swim.StatePrefix+".Pending")==false,"interrupted scene closes pending receipt");
check(N.Scenes.renderNames("%bro% saw %other%",{bro="%other%",other="Alrik"})=="%other% saw Alrik","names containing tokens are not recursively expanded");
// A full second recipient must be refused before either native death.
local brawl=null;foreach(def in N.Registry.Definitions)if(def.ID=="event.ne_road_brawl")brawl=def;
roadFresh(brawl);e=roadEvent(brawl);e.fire();local second=e.m.NEActors.second.m.DCDData;
for(local i=0;i<64;i++)::DynamicCharacterDossier.Narrative.record(N.ID,second,{Event=N.ID+":capacity",Choice=N.ID+":fill",Instance=N.ID+":capacity_"+i,Title="Earlier memory",Text="An earlier company memory.",Participants=[],Item=""},100);
choose(e,"Watch");choose(e,"Shoot");
check(::Road.Roster.len()==10 && ::Road.Fallen.len()==0 && ::Road.Archives.len()==0,"both sentence memories preflight before the first irreversible native death");
check(::Road.Errors.len()==1,"full second-victim memory capacity gives a closeable refusal");
print("PASS "+::Road.Passed+" road076 scene checks, "+scenes+" scenes, "+routes+" terminal routes\n");
