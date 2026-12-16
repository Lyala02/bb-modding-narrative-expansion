this.ne_uncounted_background <- this.inherit("scripts/skills/backgrounds/character_background",{
    m={},
    function create(){this.character_background.create();this.m.ID="background.ne_uncounted";this.m.Name="The Uncounted";this.m.Icon="ui/backgrounds/ne_uncounted.png";
        this.m.Faces=this.Const.Faces.AllMale;this.m.Hairs=this.Const.Hair.CommonMale;this.m.HairColors=this.Const.HairColors.All;this.m.Beards=this.Const.Beards.All;
        this.m.HiringCost=0;this.m.DailyCost=30;this.m.IsScenarioOnly=false;this.m.IsNew=false;this.m.IsCombatBackground=true;this.m.IsLowborn=true;
        this.m.BackgroundDescription="Konrad says he was hired to count men through a doorway. He cannot name the hirer, but corrects anyone who calls the work simple. He waits for others to answer the roll before finding his place. Somehow he still gets there early. Asked how long he has done this, he asks which doorway you mean.";
        this.m.GoodEnding="%name% took a gatekeeper's stool after leaving the %companyname%. The town paid him for years before a clerk asked who had hired him. Three officials remembered doing it. Each named a predecessor already in the ground. His counts were correct, so the clerk let the matter rest.";
        this.m.BadEnding="A traveller later described %name% sitting before a polished plate in a roofless house. He asked how many men the traveller had brought. Told that he was alone, he moved along the bench to make room. The traveller did not stay to see for whom.";},
    function buildDescription(final=false){this.m.RawDescription=this.m.BackgroundDescription;this.m.Description=this.m.RawDescription;},
    function onBuildDescription(){return this.m.BackgroundDescription;},
    function onUpdate(p){this.m.DailyCost=30;this.character_background.onUpdate(p);p.DailyWage=30+this.getContainer().getActor().getBaseProperties().DailyWage;p.ActionPoints+=1;},
    function getTooltip(){local rows=this.character_background.getTooltip();rows.push({id=20,type="text",icon="ui/icons/action_points.png",text="+1 maximum"});return rows;}
});
