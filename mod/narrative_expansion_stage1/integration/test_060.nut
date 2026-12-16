// Test-package-only quick native routes. Never grants a technique automatically.
local N=::NarrativeExpansion;
if(!N.TestMode)throw "NE0.6 fixtures require a Test package";
N.Test060 <- {
    Acknowledged=false,Pending=null,Target=null,Running=null,Generation=0,
    function reset(){
        // A targeted route must not become a general test prompt after load.
        if(this.Target!=null || this.Pending!=null || this.Running!=null)::NarrativeExpansion.PromptTests=false;
        this.Generation++;this.Acknowledged=false;this.Pending=null;this.Target=null;this.Running=null;
    },
    function request(target){
        if(!this.Acknowledged){::NarrativeExpansion.BB.log("TEST060_REFUSED acknowledge_disposable_non_ironman");return;}
        if(!::NarrativeExpansion.Reactions.settled() || ::World.Assets.isIronman())throw "NE0.6 fixtures need a disposable non-Ironman company";
        if(["event.ne_tools_for_the_dead","event.ne_shield_and_door","event.ne_ten_breaths_before_shot"].find(target)==null)throw "Unknown NE0.6 fixture route";
        this.Generation++;this.Pending=target;
    },
    function checkOwner(owner){
        local settled=::NarrativeExpansion.Reactions.settled(),ironman=::World.Assets.isIronman();
        local roster=::World.getPlayerRoster(),temporary=::World.getTemporaryRoster();
        if(!settled || ironman || !this.Acknowledged || this.Generation!=owner.Generation || ::World.Flags!=owner.Flags
            || ::NarrativeExpansion.SceneSafety.Epoch!=owner.Epoch || ::World.State!=owner.State || ::World.Assets!=owner.Assets
            || ::World.Events!=owner.Events
            || !::NarrativeExpansion.SceneSafety.sameRosterOwner(owner.RosterOwner,::NarrativeExpansion.SceneSafety.rosterOwner(roster,::World.getPlayerRoster))
            || !::NarrativeExpansion.SceneSafety.sameRosterOwner(owner.TemporaryOwner,::NarrativeExpansion.SceneSafety.rosterOwner(temporary,::World.getTemporaryRoster)))
            throw "NE0.6 fixture authorization or campaign changed";
    },
    function find(role){
        foreach(candidate in ::World.getPlayerRoster().getAll()){
            local bro=::NarrativeExpansion.SceneSafety.unwrap(candidate);
            if(::NarrativeExpansion.SceneSafety.active(bro) && bro.getFlags().get("NE.Test060.Role")==role)return bro;
        }return null;
    },
    function create(role,owner){
        this.checkOwner(owner);local temporary=::World.getTemporaryRoster(),bro=null;
        if(temporary.getAll().len()!=0)throw "NE0.6 fixture temporary roster became occupied";
        try{
        bro=temporary.create("scripts/entity/tactical/player");this.checkOwner(owner);
        bro.setStartValuesEx(["militia_background"]);this.checkOwner(owner);
        bro.setName(role=="teacher" ? "NE Test Mentor" : "NE Test Learner "+role);this.checkOwner(owner);
        bro.setTitle("the Disposable Fixture");this.checkOwner(owner);
        bro.getFlags().set("NE.Test060.Role",role);this.checkOwner(owner);
        ::World.Assets.getOrigin().onUpdateHiringRoster(temporary);
        this.checkOwner(owner);
        if(temporary.getAll().find(bro)==null)throw "Native origin rejected the disposable fixture";
        ::World.getPlayerRoster().add(bro);this.checkOwner(owner);
        ::NarrativeExpansion.BB.releaseTemporaryRecruit(temporary,bro,owner.Flags,owner.Epoch,owner.TemporaryOwner);this.checkOwner(owner);
        bro.onHired();this.checkOwner(owner);return bro;
        }catch(error){
            try{::NarrativeExpansion.BB.releaseTemporaryRecruit(temporary,bro,owner.Flags,owner.Epoch,owner.TemporaryOwner);}
            catch(cleanup){::NarrativeExpansion.BB.log("TEST060_CLEANUP unavailable="+cleanup);}
            throw error;
        }
    },
    function equip(bro,bow,owner){
        this.checkOwner(owner);
        local items=bro.getItems();
        foreach(slot in [::Const.ItemSlot.Mainhand,::Const.ItemSlot.Offhand,::Const.ItemSlot.Ammo]){
            local item=items.getItemAtSlot(slot);this.checkOwner(owner);if(item!=null){items.unequip(item);this.checkOwner(owner);}
        }
        local weapon=::new(bow ? "scripts/items/weapons/short_bow" : "scripts/items/weapons/wooden_stick");this.checkOwner(owner);items.equip(weapon);this.checkOwner(owner);
        local offhand=::new(bow ? "scripts/items/ammo/quiver_of_arrows" : "scripts/items/shields/buckler_shield");this.checkOwner(owner);items.equip(offhand);this.checkOwner(owner);
        bro.getSkills().update();this.checkOwner(owner);
    },
    function update(){
        if(this.Pending==null || !::NarrativeExpansion.Reactions.settled() || ::World.State.isPaused())return;
        local target=this.Pending;this.Pending=null;
        if(!this.Acknowledged || ::World.Assets.isIronman())throw "NE0.6 fixture acknowledgement changed";
        local owner={Flags=::World.Flags,Epoch=::NarrativeExpansion.SceneSafety.Epoch,Generation=this.Generation,
            State=::World.State,Assets=::World.Assets,Events=::World.Events,Roster=::World.getPlayerRoster(),Temporary=::World.getTemporaryRoster()};
        owner.RosterOwner <- ::NarrativeExpansion.SceneSafety.rosterOwner(owner.Roster,::World.getPlayerRoster);
        owner.TemporaryOwner <- ::NarrativeExpansion.SceneSafety.rosterOwner(owner.Temporary,::World.getTemporaryRoster);this.checkOwner(owner);
        local missing=0;foreach(role in ["teacher","1","2","3"])if(this.find(role)==null)missing++;
        if(::World.getPlayerRoster().getSize()+missing>::World.Assets.getBrothersMax())throw "Four NE0.6 fixture roles need roster room";
        if(::World.getTemporaryRoster().getAll().len()!=0)throw "NE0.6 fixtures require an empty native temporary roster";
        this.Running=target;
        try{
        foreach(role in ["teacher","1","2","3"]){this.checkOwner(owner);local bro=this.find(role);if(bro==null)bro=this.create(role,owner);this.equip(bro,target=="event.ne_ten_breaths_before_shot",owner);}
        local teacher=this.find("teacher");
        // Explicitly labelled synthetic eligibility; this is no natural-balance proof.
        ::Dossier.addMilestone(teacher,"veteran",{fixture="NE0.6 disposable instruction"});
        this.checkOwner(owner);
        ::Dossier.addMilestone(teacher,"grave_walker",{fixture="NE0.6 disposable recruitment"});
        this.checkOwner(owner);
        local day=::World.getTime().Days;this.checkOwner(owner);
        local event=owner.Events.getEvent(target);this.checkOwner(owner);if(event==null)throw "Prepared feature event is missing";
        local time=::Time.getVirtualTimeF();this.checkOwner(owner);
        owner.Flags.set(::NarrativeExpansion.Techniques.LastDayKey,day-::NarrativeExpansion.Techniques.SpacingDays);
        event.m.CooldownUntil=0.0;
        // Prompt the chosen route without waiting the ordinary random-event spacing.
        owner.Events.m.LastEventTime=time-::Const.Events.GlobalMinDelay-1;
        this.Target=target;::NarrativeExpansion.PromptTests=true;
        ::NarrativeExpansion.BB.log("TEST060_READY target="+target+" synthetic_qualification=true original_brothers_unchanged=true company_money_unchanged=true");
        this.Running=null;
        }catch(error){this.Running=null;throw error;}
    }
};
local page=N.SettingsMod.ModSettings.getPage("Testing");
local ack=page.addBooleanSetting("Disposable060",false,"Acknowledge disposable 0.6 company","Use a new disposable non-Ironman campaign with a clean Before save. Creates four isolated recruits with labelled synthetic medal eligibility. Original brothers and company money are unchanged until you choose a paid event answer.");
ack.setPersistence(false);ack.addBeforeChangeCallback(function(value){::NarrativeExpansion.Test060.Generation++;::NarrativeExpansion.Test060.Acknowledged=value;});
foreach(option in [
    {ID="Prepare060Recruitment",Target="event.ne_tools_for_the_dead",Title="Prepare 0.6 recruitment"},
    {ID="Prepare060Shield",Target="event.ne_shield_and_door",Title="Prepare Shield Drill instruction"},
    {ID="Prepare060Bow",Target="event.ne_ten_breaths_before_shot",Title="Prepare Bow Routine instruction"}
]){
    local target=option.Target,button=page.addButtonSetting(option.ID,null,option.Title,"Close all menus and travel unpaused. The selected native event prompts promptly. No technique is awarded until you choose and pay; only new fixture brothers receive test equipment and synthetic eligibility.");
    button.setPersistence(false);button.addBeforeChangeCallback(function(){::NarrativeExpansion.Test060.request(target);});
}
local stop=page.addButtonSetting("Stop060Prompt",null,"Stop 0.6 prompt","Stops feature prompting. Completed choices remain; roll back to Before to remove test recruits and consequences.");
stop.setPersistence(false);stop.addBeforeChangeCallback(function(){::NarrativeExpansion.Test060.Generation++;::NarrativeExpansion.Test060.Pending=null;::NarrativeExpansion.Test060.Target=null;::NarrativeExpansion.PromptTests=false;});
