// Export production rendering with synthetic named participants and compatible
// unconditional components. This visual fixture does not admit runtime actor or
// world guards; production scheduler fixtures test those factual conditions.
// Called inside browser-event-catalogue's JSON array; no effects or game world run.
local project=vargv[0];
// Browser export registers lifecycle hooks without executing a game world.
::NarrativeExpansion.MH <- {function hook(path,callback){}};
dofile(project+"/mod/narrative_expansion_stage1/content/story_director.nut");
dofile(project+"/mod/narrative_expansion_stage1/integration/vignettes.nut");
local V=::NarrativeExpansion.VignetteRuntime;
foreach(def in ::NarrativeExpansion.DirectorContent.Vignettes) {
    local names={};
    foreach(i,role in def.participants)names[role.id] <- i==0 ? "Albrecht of the Old Crossing":"Bertram of the Narrow Road";
    local body="",tokens={};
    foreach(section in def.sections){local selected=null;foreach(variant in section.variants)
        if(!("when" in variant) && V.compatible(variant,tokens))selected=variant;
        if(selected==null)throw "No unconditional compatible browser preview for "+def.id+" / "+section.id;
        if("provides_tokens" in selected)foreach(token in selected.provides_tokens)tokens[token] <- true;
        body+=(body.len()>0 ? "\n\n":"")+V.render(selected.text,names);}
    print(",{\"id\":"+quoted(def.id)+",\"preview_scope\":\"synthetic participants; compatible unconditional components; runtime eligibility not tested\",\"title\":"+quoted(def.title)+",\"prompt\":"+quoted("[img]"+def.image+"[/img]"+body)+",\"choices\":[");
    foreach(i,choice in def.choices){if(i>0)print(",");
        print("{\"id\":"+quoted(choice.id)+",\"label\":"+quoted(V.render(choice.label,names))+",\"text\":"+quoted("[img]"+def.image+"[/img]"+V.render(choice.text,names))+",\"close\":\"Back to the road.\",\"from\":\"A\",\"next\":false,\"variants\":[]}");}
    print("]}");
}
