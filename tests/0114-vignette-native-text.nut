// Complete native screen formatting, with the established explicit engine fixture.
loadfile(vargv[0]+"/tests/0113-native-literal-text.nut").call(getroottable(),vargv[0],vargv[1],vargv[2]);
local root=vargv[0],N=::NarrativeExpansion,before=::Road.Passed;
N.MH <- {function hook(path,callback){}};
dofile(root+"/mod/narrative_expansion_stage1/integration/vignettes.nut");
dofile(root+"/mod/scripts/events/ne_vignette_event.nut");
local bro={getNameOnly=function(){return "Name %companyname% [img]x[/img] & <b>";}};
local literal=N.VignetteRuntime.name(bro),expected="Name %companyname% &#91;img&#93;x&#91;/img&#93; &amp; &lt;b&gt;";
check(literal==expected,"vignette name preserves visible punctuation while escaping BBCode and HTML");
local e=clone ::ne_vignette_event;e.event <- ::event;e.m=clone e.m;e.m.Screens=[];
e.m.Screens.push({ID="A",Text="[img]gfx/ui/events/ne_road_letter.png[/img]"+literal,List=[],Characters=[],Options=[],
    function start(event){this.Options.push({Text=literal,function getResult(event){return "Done";}});}});
e.m.Screens.push({ID="Done",Text=literal+" returns.",List=[],Characters=[],Options=[],function start(event){}});
foreach(screen in e.m.Screens)screen.setdelegate(getroottable());
e.setScreen(e.getScreen("A"));
check(e.m.ActiveScreen.Text.find(expected)!=null,"native vignette prompt leaves captured percent tokens literal");
check(e.m.ActiveScreen.Options[0].Text==expected,"native vignette option leaves captured percent tokens literal");
e.setScreen(e.getScreen("Done"));
check(e.m.ActiveScreen.Text==expected+" returns.","native vignette result leaves captured percent tokens literal");
local longName="";for(local i=0;i<79;i++)longName+="x";longName+="é";
bro.getNameOnly=function(){return longName;};
check(N.VignetteRuntime.name(bro)==longName,"bounded story text retains a complete native UTF8 name without silent clipping");
e.setScreen(e.getScreen("Done"));check(e.m.ActiveScreen.Text==expected+" returns.","retained composed result does not reread a renamed actor");
print("PASS "+(::Road.Passed-before)+" vignette native text0114 checks\n");
