// Rendering fixture only: execute the production disclosure formatter against
// fixed named people. Selection, rewards and deaths have separate native tests.
local project=vargv[0];
::NarrativeExpansion.ID <- "mod_narrative_expansion_stage1";
::NarrativeExpansion.Extension <- {registerStoryDistinction=function(id,definition){}};
dofile(project+"/mod/narrative_expansion_stage1/core/ninth_ledger.nut");
dofile(project+"/mod/narrative_expansion_stage1/integration/ninth.nut");
function courtPreview(event){local N=::NarrativeExpansion,saved={Vessel={UID=1,Name="Albrecht the Younger"},Donors=[],Bonus=[24,40,20,36,32,16,8,2],Stars=[3,3,3,3,3,3,3,3],Memories=[10,11]};
    local names=["Bertram of the Old Road","Dietrich the Mason","Eckbert the Patient","Falk the Grey","Gunnar the Hunter","Hartwig the Scarred","Ivar of the Ford","Konrad the Last Hand"];
    foreach(i,name in names)saved.Donors.push({UID=10+i,Name=name,Family=i==1 ? "hunt":"war"});
    N.Ninth.check=function(event,inputs){return saved;};N.Ninth.actor=function(uid){return {getImagePath=function(){return "fixture-portrait";}};};
    local screen={Text=event.m.Screens[0].Text,Characters=[],List=[]};N.Ninth.prompt(event,screen);return N.Scenes.renderNames(screen.Text,event.m.NELiteralNames);
}
