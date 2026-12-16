// Layout-only long-name fixtures from the actual two compiled definitions.
local root=vargv[0],savedPrint=::print;
::print=function(value){};
try{::loadfile(root+"/tests/browser-event-catalogue.nut").acall([getroottable(),root,
    root+"/mod/narrative_expansion_stage1/content/events/69_brawl.nut",
    root+"/mod/narrative_expansion_stage1/content/events/90_19_different_pay.nut"]);}
catch(error){::print=savedPrint;throw error;}
::print=savedPrint;
local names={first="Jürgen of the Northern Crossing",second="Albrecht of the Old Stone Bridge",high="Bertram the Company's Quartermaster",
    low="Alwin of the Northern Crossing",leave0="Jürgen of the Northern Crossing",leave1="Albrecht of the Old Stone Bridge",
    high_pay="240.0",low_pay="120.0",old_bill="1200.0",new_bill="1560.0",bonus_cost="6000"};
function quoted(value){local out="\"";for(local i=0;i<value.len();i++){local c=value.slice(i,i+1);
    out+=c=="\\"?"\\\\":c=="\""?"\\\"":c=="\n"?"\\n":c=="\r"?"\\r":c=="\t"?"\\t":c;}return out+"\"";}
local N=::NarrativeExpansion,count=0;print("[");
foreach(def in N.Registry.Definitions){
    if(["event.ne_road_brawl","event.ne_081_different_pay"].find(def.ID)==null)continue;
    if(count++)print(",");local e={m={NEDefinition=null,NEActors=null,NEChoiceApplied=null,ID="",Title="",Cooldown=0,Screens=[]}};
    N.Runner.configure(e,def);
    print("{\"id\":"+quoted(def.ID)+",\"title\":"+quoted(e.m.Title)+",\"prompt\":"+quoted(N.Scenes.renderNames(e.m.Screens[0].Text,names))+",\"choices\":[");
    foreach(i,choice in def.Choices){if(i)print(",");local result=e.m.Screens[i+1];
        print("{\"id\":"+quoted(choice.ID)+",\"label\":"+quoted(N.Scenes.renderNames(N.Runner.option(choice).Text,names))
            +",\"text\":"+quoted(N.Scenes.renderNames(result.Text,names))+",\"close\":"+quoted(result.Options[0].Text)
            +",\"from\":"+quoted("From" in choice ? choice.From:"A")+",\"next\":"+("Next" in choice && choice.Next ? "true":"false")+",\"variants\":[]}");
    }print("]}");
}
if(count!=2)throw "Expected exactly two production long-name label fixtures";
print("]\n");
