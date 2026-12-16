this.ne_disgraced_bailiff_background <- this.inherit("scripts/skills/backgrounds/messenger_background",{
    m={NEAudienceBonus=null,NEAudienceProperties=null},
    function create(){
        this.messenger_background.create();this.m.ID="background.ne_disgraced_bailiff";this.m.Name="Disgraced Bailiff";
        this.m.Icon="ui/backgrounds/ne_disgraced_bailiff.png";this.m.HiringCost=350;this.m.DailyCost=10;
        this.m.BackgroundDescription="Without his badge he still knocks as though the door owes him an answer. He knows which words make a room listen, and has begun discovering what happens when the room laughs. People remember his old orders with an accuracy he finds inconvenient. He is careful now about giving his name before asking for theirs.";
        this.m.GoodEnding="%name% found work carrying messages after leaving the %companyname%. At the first closed door he gave his name and waited. Years later he could still tell you which households made him wait longest. He carried their letters as well.";
        this.m.BadEnding="After the %companyname% dissolved, %name% applied for another office. The clerk made him wait outside with the petitioners. By noon he was explaining the queue to the men behind him. Nobody had asked, but several listened.";
    },
    function onBuildDescription(){return this.m.BackgroundDescription;},
    function onUpdate(p){this.messenger_background.onUpdate(p);local bonus=::NarrativeExpansion.PersonalLives.audience(this.getContainer().getActor());
        this.m.NEAudienceBonus=bonus;this.m.NEAudienceProperties=p;p.Bravery+=bonus;},
    function getTooltip(){local rows=this.messenger_background.getTooltip();rows.push({id=21,type="text",icon="ui/icons/bravery.png",
        text="Adjacent company brothers: 2+ gives +5 Resolve; none gives -5. Combat only; guests and animals excluded."});return rows;}
});
