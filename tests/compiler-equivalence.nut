// Frozen Stage 2A sources are an independent oracle for this compiler migration.
local project = vargv[0];
::NarrativeExpansion <- {TestMode=false, Conditions={}, Effects={}, Registry={Definition=null, function register(d) {this.Definition=d;}}};
local primitive = function(name) {return function(...) {return {Type=name, Args=vargv};};};
foreach (name in ["Once","MinimumDay","Unpaused","Travelling","CompanyPresent","NotOrigin","Medicine","RosterRoom","HasActor","StashRoom"])
    ::NarrativeExpansion.Conditions[name] <- primitive(name);
foreach (name in ["SpendMedicine","AddCrowns","Recruit","AddTrait","CharacterFlag","AddItem","RenameItem"])
    ::NarrativeExpansion.Effects[name] <- primitive(name);
dofile(project + "/mod/narrative_expansion_stage1/custom/event_hooks.nut");
local same = null;
same = function(a,b) {
    if (typeof a != typeof b) return false;
    if (typeof a == "table" || typeof a == "array") {
        if (a.len()!=b.len()) return false;
        foreach (key,value in a) if (!(key in b) || !same(value,b[key])) return false;
        return true;
    }
    return a==b;
};
local observations = function(d) {
    local out={};
    foreach (key in ["ID","StatePrefix","Title","Text","Weight","Conditions","Choices"]) out[key] <- d[key];
    out.TestOnly <- "TestOnly" in d ? d.TestOnly : false;
    local ctx={
        records=[], actors={learner="learner",blade="blade"},
        company={function firstWithoutTrait(id,fallback=false) {return {Trait=id,Fallback=fallback};}},
        characters={function name(actor) {return "Test Brother";}}
    };
    ctx.log <- function(message) {this.records.push(message);};
    ctx.state <- {function item(actor) {return {function set(key,value) {ctx.records.push({Actor=actor,Key=key,Value=value});}};}};
    out.Actors <- [];
    foreach (actor in d.Actors) out.Actors.push({ID=actor.ID,Selected=actor.select(ctx)});
    if ("onEnter" in d) d.onEnter(ctx);
    if ("onChoice" in d) foreach (choice in d.Choices) d.onChoice(ctx,choice.ID);
    out.Custom <- ctx.records;
    // Stranger's illustration and 0.9.2 prose have intentionally changed since
    // this frozen compiler-migration oracle. Compare its original mechanics;
    // current authored text is checked by JSON/compiler equivalence and browser
    // rendering. Keep the old source fixture intact.
    if(d.ID=="event.ne_stage1_stranger_by_the_road") {
        out.Text="<versioned Stranger prose>";out.Choices=[];
        foreach(choice in d.Choices){local c=clone choice;c.Text="<versioned Stranger prose>";out.Choices.push(c);}
    }
    // Native stat icons intentionally replace the old literal stat label.
    // Normalize only that exact authored presentation change; retain the
    // frozen oracle for every effect, selector and saved outcome.
    if(d.ID=="event.ne_stage2a_resolve_drill") {
        out.Choices=[];
        foreach(choice in d.Choices) {
            local c=clone choice;
            if(c.ID=="Train" && c.Label=="Train him. Give him Ruthless (+5 [img]gfx/ui/icons/bravery.png[/img]).")
                c.Label="Train him. Give him Ruthless (+5 Resolve).";
            out.Choices.push(c);
        }
    }
    return out;
};
try {
    local checks=0;
    foreach (name in ["01_stranger","02_resolve_drill","03_keepsake_blade"]) {
        dofile(project + "/tests/fixtures/stage2a/" + name + ".nut");
        local before=observations(::NarrativeExpansion.Registry.Definition);
        dofile(project + "/mod/narrative_expansion_stage1/content/events/" + name + ".nut");
        local after=observations(::NarrativeExpansion.Registry.Definition);
        if (!same(before,after)) throw "Compiled definition differs from accepted Stage 2A: " + name;
        checks++;
    }
    print("PASS " + checks + " compiler migration comparisons (metadata, text, conditions, effects, selectors, callbacks).\n");
} catch (error) {print("FAIL compiler migration: " + error + "\n");}
