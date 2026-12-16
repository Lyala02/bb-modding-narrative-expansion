loadfile(vargv[0]+"/tests/076-road-fixture.nut").call(getroottable(),vargv[0],vargv[1],vargv[2]);
for(local i=3;i<vargv.len();i++)dofile(vargv[i]);
::DynamicCharacterDossier.Extensions.Frozen=true;
local N=::NarrativeExpansion,scenes=0,routes=0;
foreach(def in N.Registry.Definitions){scenes++;
    check(def.Actors.len()==0 && def.Scene.Schedule.maximum_occurrences==1 && def.Scene.Schedule.cooldown_days==365,"rumor is actorless once-only adventure");
    foreach(choice in def.Choices){
        roadFresh(def);local e=roadEvent(def);e.onUpdateScore();check(e.getScore()>0,"rumor naturally eligible");e.fire();
        local index=-1;foreach(i,option in e.m.ActiveScreen.Options)if(option.getResult(e)==choice.ID)index=i;
        check(index>=0 && e.processInput(index),"native choice route");
        check(::Road.Errors.len()==0 && ::Road.Roster.len()==10 && ::Road.Fallen.len()==0,"no hidden harm, recruitment or actor requirement");
        local money=::World.Assets.Money,food=::Road.Food;e.setScreen(e.getScreen(choice.ID));
        check(::World.Assets.Money==money && ::Road.Food==food,"resource charge not repeated on refresh");
        foreach(bro in ::Road.Roster)check(bro.m.DCDData.StoryData.Outcomes.len()==0 && bro.Mood==0 && bro.Skills.Entries.len()==0,"hearing folklore alone grants no personal memory, trait or mood effect");
        local state=N.SceneLedger.available(::World.Flags,N.Scenes.prefix(e),def.Scene.Schedule,::Road.Day+400);check(!state,"rumor remains consumed after a year");routes++;
    }
}
check(scenes==6 && routes==12,"all six rumors and twelve choices executed");
print("PASS "+::Road.Passed+" rumors080 checks across "+routes+" native choice routes\n");
