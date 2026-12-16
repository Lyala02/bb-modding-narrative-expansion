// Native event renderer, with detached authored text and no gameplay effects.
this.release_review_gallery_event <- this.inherit("scripts/events/event",{
    m={ReviewPages=[],ReviewIndex=0},
    function create(){
        this.m.ID="event.release_review_gallery";this.m.Title="Story preview";this.m.Cooldown=0.0;
        this.m.Screens=[{ID="A",Text="",Image="",List=[],Characters=[],
            Options=[
                {Text="Previous page",function getResult(event){event.m.ReviewIndex=::Math.max(0,event.m.ReviewIndex-1);return "A";}},
                {Text="Next page",function getResult(event){event.m.ReviewIndex=::Math.min(event.m.ReviewPages.len()-1,event.m.ReviewIndex+1);return "A";}},
                {Text="Close preview",function getResult(event){return 0;}}
            ],
            function start(event){
                if(event.m.ReviewPages.len()==0)throw "No review pages prepared";
                local page=event.m.ReviewPages[event.m.ReviewIndex];
                this.Text="Visual preview. Supplied names; no costs or rewards.\n\nPage "+(event.m.ReviewIndex+1)+" / "+event.m.ReviewPages.len()+": "+page.Label+"\n\n"+page.Text;
            }
        }];
    },
    function onUpdateScore(){this.m.Score=0;},
    function onPrepare(){},
    function onPrepareVariables(vars){},
    function onClear(){this.m.ReviewPages=[];this.m.ReviewIndex=0;}
});
