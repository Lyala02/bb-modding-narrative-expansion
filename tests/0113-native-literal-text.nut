// Actual installed event.setScreen/buildText; native world/template primitive
// edges reuse the declared fixture already independently observed in game.
loadfile(vargv[0]+"/tests/0112-scene-native-text.nut").call(getroottable(),vargv[0],vargv[1],vargv[2]);
local root=vargv[0],N=::NarrativeExpansion,before=::Road.Passed;
N.HasDossier <- false;
foreach(name in ["core/old_craft_ledger","content/encounters/old_craft","integration/old_craft_history","integration/old_craft"])
    dofile(root+"/mod/narrative_expansion_stage1/"+name+".nut");
N.OldCraftTreatments <- {function mutations(bro){return [];}};
dofile(root+"/mod/scripts/events/ne_old_craft_event.nut");
::Road.Roster[0].Name="Name %companyname%";
local e=clone ::ne_old_craft_event;e.event <- ::event;e.m=clone e.m;e.m.Screens=[];e.create();
foreach(screen in e.m.Screens)screen.setdelegate(getroottable());
e.m.NEActors={brother=::Road.Roster[0],subject=::Road.Roster[1]};N.SceneSafety.capture(e);
e.setScreen(e.getScreen("Toll"));
check(e.m.ActiveScreen.Text.find("Name %companyname% finds")!=null,"actual Old Craft prompt preserves the brother name");
check(e.buildText("%brother% travels for %companyname%.")=="Name %companyname% travels for THE COMPANY.","Old Craft still formats authored native tokens");
e.setScreen(e.getScreen("TollTaken"));
check(e.m.ActiveScreen.Text.find("Name %companyname% wraps")!=null,"actual Old Craft result preserves the brother name");
check(N.OldCraft.render("%brother%",e)=="Name %companyname%","plain Old Craft provenance renderer remains unchanged");
::Road.Roster[0].Name="Name %subject%";::Road.Roster[1].Name="Subject %companyname%";
check(e.buildText("%brother% and %subject%.")=="Name %subject% and Subject %companyname%.","Old Craft names cannot recursively expand another captured role");
e.m.OCDoneReceipt={Generation=e.m.OCGeneration,Title="Done",Text="%subject% returns for %companyname%.",Art="toll"};
e.setScreen(e.getScreen("Done"));
check(e.m.ActiveScreen.Text.find("Subject %companyname% returns for THE COMPANY.")!=null,"custom Done receipts cross the same literal boundary");
local scenes=N.Scenes;delete N.Scenes;
check(e.buildText("%brother% works.")=="Name %subject% works.","Old Craft display does not require the DCD-only Scene module");N.Scenes <- scenes;
local legacy=clone ::ne_narrative_event;legacy.event <- ::event;legacy.m=clone legacy.m;
legacy.m.NEDefinition={};legacy.m.NEActors=e.m.NEActors;
check(legacy.buildText("%brother% meets %subject% for %companyname%.")=="Name %subject% meets Subject %companyname% for THE COMPANY.","schema1 owned actor variables remain literal regardless of native variable order");
legacy.m.NELiteralNames <- {captured="Saved %companyname%"};
check(legacy.buildText("%captured% visits %companyname%.")=="Saved %companyname% visits THE COMPANY.","schema1 owned dynamic values remain literal with authored native substitution");
dofile(root+"/mod/narrative_expansion_stage1/core/ninth_ledger.nut");
dofile(root+"/mod/narrative_expansion_stage1/integration/ninth.nut");
local saved={Vessel={UID=1,Name="Vessel %companyname%"},Donors=[{UID=2,Name="Donor %brother%"}]};
N.Ninth.check=function(event,inputs){return saved;};N.Ninth.actor=function(uid){return ::Road.Roster[0];};
legacy.m.NEDefinition={Text="The Court serves %companyname%.",Chain={Stage="court"}};
legacy.m.Screens=[{ID="A",Text="",Image="",List=[],Characters=[],Options=[{Text="Leave.",function getResult(event){return 0;}}],
    function start(event){::NarrativeExpansion.Ninth.prompt(event,this);}}];
legacy.m.Screens[0].setdelegate(getroottable());legacy.setScreen(legacy.getScreen("A"));
local expected="The Court serves THE COMPANY.\n\nThe eight places have drawn Donor %brother%. Vessel %companyname% waits by the seat without a back.";
check(legacy.m.ActiveScreen.Text==expected,"actual Court prompt preserves disclosed participant names after native setScreen");
legacy.setScreen(legacy.getScreen("A"));check(legacy.m.ActiveScreen.Text==expected && legacy.m.ActiveScreen.Characters.len()==1,"repeated native Court prompt remains literal and does not append disclosures");
legacy.onClear();check(legacy.m.NELiteralNames.len()==0,"native clear releases captured dynamic display values");
foreach(name in ["core/mirror_ledger","content/encounters/third_witness","integration/mirror"])
    dofile(root+"/mod/narrative_expansion_stage1/"+name+".nut");
dofile(root+"/mod/scripts/events/ne_third_witness_enter_event.nut");
local rows=[];for(local i=0;i<8;i++)rows.push({UID=901+i,Name="Lost %companyname% "+i});N.MirrorLedger.freeze(::World.Flags,rows,::Road.Day);
local mirror=clone ::ne_third_witness_enter_event;mirror.event <- ::event;mirror.m=clone mirror.m;mirror.m.Screens=[];mirror.create();
foreach(screen in mirror.m.Screens)screen.setdelegate(getroottable());
mirror.setScreen(mirror.getScreen("Defeat"));local aftermath=mirror.m.ActiveScreen.Text;
check(aftermath.find("The missing names do not answer: Lost %companyname% 0")!=null,"actual Mirror casualty result preserves frozen participant names");
mirror.setScreen(mirror.getScreen("Defeat"));check(mirror.m.ActiveScreen.Text==aftermath,"repeated native Mirror result preserves literal names without appending text");
mirror.onClear();check(mirror.m.NELiteralNames.len()==0,"Mirror clear releases captured casualty display values");
print("PASS "+(::Road.Passed-before)+" whole-mod native literal text0113 checks; existing scene checks retained\n");
