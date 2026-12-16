// Actual native event.fire/setScreen/buildText ordering and production NE paths.
// Native world services are fixtures; the C++ template primitive is a declared
// sequential-replacement model, independently observed in the native game.
loadfile(vargv[0]+"/tests/076-road-fixture.nut").call(getroottable(),vargv[0],vargv[1],vargv[2]);
local root=vargv[0],N=::NarrativeExpansion,calls=0,choices=0;
function replaceAll(text,token,value) {
    local result="",cursor=0;
    while(cursor<text.len()) {
        local at=text.find(token,cursor);if(at==null){result+=text.slice(cursor);break;}
        result+=text.slice(cursor,at)+value;cursor=at+token.len();
    }
    return result;
}
::buildTextFromTemplate <- function(text,variables){calls++;foreach(row in variables)text=replaceAll(text,"%"+row[0]+"%",row[1]);return text;};
::isKindOf <- function(value,type){return false;};
::Const.FactionType <- {NobleHouse=1};::Const.Strings <- {CharacterNames=["Native random"],KnightNames=["Native noble"]};
::Const.World.TerrainTacticalType <- {DesertHills=1};
::World.Assets.getName <- function(){return "THE COMPANY";};
::World.FactionManager <- {getFactionsOfType=function(type){return [{getName=function(){return "Native house";}}];}};
::World.EntityManager.getSettlements=function(){return [{getNameOnly=function(){return "Native town";}}];};
dofile(root+"/mod/narrative_expansion_stage1/integration/cross_mod_pilots.nut");
local def={ID="event.ne_pilot_name_on_roll",Title="Literal names",StatePrefix="NE.NativeText",Weight=1,Pack="Stories",
    Text="%witness% met %rival_company% for %companyname%.",
    Scene={Schedule={key="name_on_roll",family="company",minimum_day=10,cooldown_days=30,maximum_occurrences=1},Setting={terrain="any",time="any",minimum_roster=2},Contest=null},
    Conditions=[],Actors=[{ID="witness",Optional=false,select=function(ctx){return ::Road.Roster[0];},qualified=function(ctx,bro){return true;}}],
    onEnter=function(ctx){ctx.nativeEvent.m.NESceneNames.rival_company <- "Rival %witness%";},
    onChoice=function(ctx,id){choices++;::World.Flags.set(::NarrativeExpansion.CrossModPilots.prefix("name_on_roll")+"Decision",id);
        ::World.Flags.set(::NarrativeExpansion.CrossModPilots.prefix("name_on_roll")+"Publication","refused");},
    onResult=function(ctx,id){::NarrativeExpansion.CrossModPilots.render(ctx,id);},
    Choices=[{ID="Keep",Label="Ask %witness% about %companyname%.",Text="%witness% kept %rival_company%; %companyname% continues.",Close="Back to %companyname%.",Outcome="keep",From="A",Next=false,Requires=[],Effects=[],Records=[]}]};
roadFresh(def);::Road.Roster[0].Name="Name %companyname%";
local tile=::World.State.getPlayer().getTile();tile.TacticalType <- 0;
::World.State.getPlayer=function(){return {hasPath=function(){return true;},getTile=function(){return tile;}};};
local e=clone ::ne_narrative_event;e.m=clone e.m;e.event <- ::event;e.create();e.configure(def);
foreach(screen in e.m.Screens)screen.setdelegate(getroottable());
e.fire();
check(e.m.ActiveScreen.Text=="Name %companyname% met Rival %witness% for THE COMPANY.","actual native screen order preserves literal captured actor/company names and authored native token");
check(e.m.ActiveScreen.Options[0].Text=="Ask Name %companyname% about THE COMPANY.","native option formatting preserves literal captured names");
check(calls==2,"each native prompt/option formats exactly once");
check(e.processInput(0) && choices==1,"actual native choice reaches production Runner once");
local expected="Name %companyname% kept Rival %witness%; THE COMPANY continues.\n\nYour decision stands. No new Chronicle entry was added.";
check(e.m.ActiveScreen.Text==expected,"result body and actual pilot status pass through one native formatting boundary");
check(e.m.ActiveScreen.Options[0].Text=="Back to THE COMPANY.","authored native close-option token remains supported");
e.setScreen(e.getScreen("Keep"));check(e.m.ActiveScreen.Text==expected && choices==1,"duplicate native result preserves literal names/status without replay");
check(calls==6,"prompt and two result displays each format body/options once");
check(N.Scenes.renderNames("%witness%",e.m.NESceneNames)=="Name %companyname%","plain provenance renderer remains unchanged");
local body=e.buildText("literal @NE_LITERAL_0@; %witness%.");
check(body=="literal @NE_LITERAL_0@; Name %companyname%.","marker selection avoids collision in authored text");
e.m.NESceneNames.witness="@NE_LITERAL_0@ Name %companyname%";
check(e.buildText("%witness% for %companyname%.")=="@NE_LITERAL_0@ Name %companyname% for THE COMPANY.","marker selection avoids collision in captured value");
local before=calls,exhausted="";for(local i=0;i<64;i++)exhausted+="@NE_LITERAL_"+i+"@ ";
check(rejects(function(){e.buildText(exhausted+"%witness%");}) && calls==before,"collision search has a strict bound before native formatting");
local text="";for(local i=0;i<257;i++)text+="%witness% ";
check(rejects(function(){e.buildText(text);}) && calls==before,"substitution count is bounded before native formatting");
local fake={m={NESceneNames={witness="Literal %companyname%"}}};
check(rejects(function(){N.Scenes.displayText(fake,"%witness%",function(text){return "";});}),"lost native marker refuses rather than discarding a name");
check(rejects(function(){N.Scenes.displayText(fake,"%witness%",function(text){return text+text;});}),"duplicate native marker refuses rather than corrupting names");
local savedDef=e.m.NEDefinition;e.m.NEDefinition={};
check(e.buildText("Legacy %companyname%.")=="Legacy THE COMPANY.","schema1 native formatting retains the unmodified base path");e.m.NEDefinition=savedDef;
check(::Road.Errors.len()==0,"no native result failure or interrupted effect");
print("PASS "+::Road.Passed+" scene native text0112 checks; actual event lifecycle with declared sequential C++ formatter model\n");
