// Game API boundary. Content/core never access World/Assets/new directly.
::NarrativeExpansion.BB <- {
    function log(_message) { ::logInfo("[NE] " + _message); },
    function repairCheckClock(_manager) {
        if ("State" in ::Tactical && ::Tactical.State != null) return;
        local now = ::Time.getVirtualTimeF();
        // Vanilla does not serialize/reset LastCheckTime when loading an earlier save.
        if (_manager.m.LastCheckTime > now) {
            this.log("SCHEDULER_CLOCK_REPAIRED previous=" + _manager.m.LastCheckTime + " now=" + now);
            _manager.m.LastCheckTime = now;
        }
    },
    function schedulerSnapshot(_manager, _phase) {
        local eligible = 0; local score = 0;
        foreach (event in _manager.m.Events) if (event.getScore() > 0) {eligible++; score += event.getScore();}
        this.log("SCHEDULER " + _phase + " now=" + ::Time.getVirtualTimeF()
            + " last_event=" + _manager.m.LastEventTime + " last_check=" + _manager.m.LastCheckTime
            + " last_battle=" + _manager.m.LastBattleTime + " min_delay=" + ::Const.Events.GlobalMinDelay
            + " check_interval=" + ::World.getTime().SecondsPerHour * 2 + " speed=" + ::World.getSpeedMult()
            + " thread=" + typeof _manager.m.Thread + " active=" + (_manager.m.ActiveEvent == null ? "none" : _manager.m.ActiveEvent.getID())
            + " eligible=" + eligible + " score=" + score + " news=" + ::World.Statistics.isNewsReady());
    },
    function onceCooldown() { return 99999.0 * ::World.getTime().SecondsPerDay; },
    function trainingCooldown() { return ::NarrativeExpansion.Techniques.SpacingDays * ::World.getTime().SecondsPerDay; },
    function releaseTemporaryRecruit(temporary,bro,world,epoch,temporaryOwner=null){
        local safety=::NarrativeExpansion.SceneSafety;
        if(temporaryOwner==null)temporaryOwner=safety.rosterOwner(temporary,::World.getTemporaryRoster);
        if(bro==null || ::World.Flags!=world || safety.Epoch!=epoch
            || !safety.sameRosterOwner(temporaryOwner,safety.rosterOwner(::World.getTemporaryRoster(),::World.getTemporaryRoster)))return;
        foreach(candidate in temporary.getAll())if(::NarrativeExpansion.SceneSafety.unwrap(candidate)==::NarrativeExpansion.SceneSafety.unwrap(bro)){
            temporary.remove(candidate);return;
        }
    },
    function actorVariables(event,vars){
        foreach(key,value in event.m.NEActors){local bro=::NarrativeExpansion.SceneSafety.unwrap(value);if(bro!=null)vars.push([key,bro.getName()]);}
    },
    function literalText(event,text,names,nativeFormatter) {
        // Native event.setScreen formats text after start(). Captured values
        // must enter only after that pass, including names containing %tokens%.
        local prefix=null;
        if(typeof text!="string" || text.len()>65536 || typeof names!="table" || names.len()>32)throw "Narrative display text exceeds its bound";
        for(local attempt=0;attempt<64;attempt++) {
            local candidate="@NE_LITERAL_"+attempt+"@",collision=text.find(candidate)!=null;
            foreach(key,value in names) {
                if(typeof value!="string" || value.len()>8192)throw "Invalid captured narrative display value";
                if(value.find(candidate)!=null)collision=true;
            }
            if(!collision){prefix=candidate;break;}
        }
        if(prefix==null)throw "No unambiguous narrative display marker";
        local masked="",cursor=0,values=[];
        while(cursor<text.len()) {
            local start=text.find("%",cursor);if(start==null){masked+=text.slice(cursor);break;}
            local end=text.find("%",start+1);if(end==null){masked+=text.slice(cursor);break;}
            masked+=text.slice(cursor,start);local key=text.slice(start+1,end);
            if(key in names) {
                if(values.len()>=256)throw "Too many captured narrative display substitutions";
                masked+=prefix+values.len()+"@";values.push(names[key]);
            }else masked+=text.slice(start,end+1);
            cursor=end+1;
        }
        local formatted=nativeFormatter.call(event,masked),result="",seen={},restored=0;cursor=0;
        while(cursor<formatted.len()) {
            local start=formatted.find(prefix,cursor);if(start==null){result+=formatted.slice(cursor);break;}
            result+=formatted.slice(cursor,start);local end=formatted.find("@",start+prefix.len());
            if(end==null)throw "Native formatting changed a narrative display marker";
            local raw=formatted.slice(start+prefix.len(),end),index=raw.tointeger();
            if(index<0 || index>=values.len() || index.tostring()!=raw || index in seen)throw "Ambiguous narrative display marker";
            result+=values[index];seen[index] <- true;restored++;cursor=end+1;
        }
        if(restored!=values.len())throw "Native formatting lost a narrative display value";
        return result;
    },
    function itemName(_item, _fallback) {
        local flags = _item.getFlags();
        local name = flags == null ? false : flags.get("NarrativeExpansion.DisplayName");
        return typeof name == "string" ? name : _fallback;
    },
    function context(_event, _screen = null) {
        local definition = _event.m.NEDefinition;
        local statePrefix=definition.StatePrefix,eventFlags=::World.Flags;
        // At most two instruction-route receipts per learner, stored on that
        // actor rather than accumulating campaign flags across departed recruits.
        if("Training" in definition && "learner" in _event.m.NEActors && _event.m.NEActors.learner!=null)
            eventFlags=_event.m.NEActors.learner.getFlags();
        return {
            techniques="Techniques" in ::NarrativeExpansion ? ::NarrativeExpansion.Techniques : null,
            backgrounds="Backgrounds" in ::NarrativeExpansion ? ::NarrativeExpansion.Backgrounds : null,
            event = {ID = definition.ID}, nativeEvent = _event, actors = _event.m.NEActors,
            world = {
                function day() { return ::World.getTime().Days; },
                function paused() { return ::World.State.isPaused(); },
                function travelling() { return ::World.State.getPlayer().hasPath(); }
            },
            company = {
                function size() { return ::World.getPlayerRoster().getSize(); },
                function origin() { return ::World.Assets.getOrigin().getID(); },
                function medicine() { return ::World.Assets.getMedicine(); },
                function rosterRoom() { return this.size() < ::World.Assets.getBrothersMax(); },
                function stashRoom() { return ::World.Assets.getStash().hasEmptySlot(); },
                function rosterSlots() { local free=::World.Assets.getBrothersMax()-this.size();return free>0 ? free : 0; },
                function stashSlots() { return ::World.Assets.getStash().getNumberOfEmptySlots(); },
                function temporaryRosterReady(){return ::World.getTemporaryRoster().getAll().len()==0;},
                function spendMedicine(_amount) {
                    if (_amount < 0 || this.medicine() < _amount) throw "Insufficient medicine";
                    local before = this.medicine(); ::World.Assets.addMedicine(-_amount);
                    ::NarrativeExpansion.BB.notice(_screen, "ui/icons/asset_medicine.png", "You lose " + _amount + " medicine");
                    ::NarrativeExpansion.BB.log("MEDICINE before=" + before + " after=" + this.medicine());
                },
                function addCrowns(_amount) {
                    local money={Money=::World.Assets.getMoney()};::NarrativeExpansion.SceneSafety.checkMoney(money,_amount);
                    local before = ::World.Assets.getMoney(); ::World.Assets.addMoney(_amount);
                    ::NarrativeExpansion.SceneSafety.checkCampaign(_event);
                    if(::World.Assets.getMoney()!=money.Money)throw "Narrative crowns were not delivered exactly";
                    ::NarrativeExpansion.BB.notice(_screen, "ui/icons/asset_money.png", "You gain " + _amount + " crowns");
                    ::NarrativeExpansion.BB.log("CROWNS before=" + before + " after=" + ::World.Assets.getMoney());
                },
                function firstWithoutTrait(_id, _fallback = false) {
                    local brothers = ::World.getPlayerRoster().getAll();
                    local first=null;
                    foreach(bro in brothers)if(::NarrativeExpansion.SceneSafety.active(bro)) {
                        if(first==null)first=bro;
                        if(!bro.getSkills().hasSkill(_id))return bro;
                    }
                    return _fallback ? first : null;
                },
                function recruit(_background, _name, _title) {
                    if (!this.rosterRoom()) throw "Full roster";
                    if(!this.temporaryRosterReady())throw "Narrative temporary roster is occupied";
                    if("Backgrounds" in ::NarrativeExpansion && !::NarrativeExpansion.Backgrounds.allowed(_background))throw "Native origin excludes this background";
                    local temporary = ::World.getTemporaryRoster();
                    local temporaryOwner=::NarrativeExpansion.SceneSafety.rosterOwner(temporary,::World.getTemporaryRoster);
                    local world=::World.Flags,epoch=::NarrativeExpansion.SceneSafety.Epoch,bro=null;
                    try{
                    bro = temporary.create("scripts/entity/tactical/player");
                    ::NarrativeExpansion.SceneSafety.checkCampaign(_event);
                    bro.setStartValuesEx([_background]);
                    ::NarrativeExpansion.SceneSafety.checkCampaign(_event);
                    bro.setName(_name);
                    ::NarrativeExpansion.SceneSafety.checkCampaign(_event);
                    bro.setTitle(_title);
                    ::NarrativeExpansion.SceneSafety.checkCampaign(_event);
                    bro.getBackground().buildDescription(true);
                    ::NarrativeExpansion.SceneSafety.checkCampaign(_event);
                    ::NarrativeExpansion.SceneSafety.checkOrigin(_event);
                    if(!this.rosterRoom())throw "Full roster";
                    if("Backgrounds" in ::NarrativeExpansion){
                        ::World.Assets.getOrigin().onUpdateHiringRoster(temporary);
                        ::NarrativeExpansion.SceneSafety.checkCampaign(_event);
                        if(temporary.getAll().find(bro)==null)throw "Native origin rejected the recruit";
                    }
                    ::World.getPlayerRoster().add(bro);
                    ::NarrativeExpansion.SceneSafety.checkCampaign(_event);
                    ::NarrativeExpansion.BB.releaseTemporaryRecruit(temporary,bro,world,epoch,temporaryOwner);
                    ::NarrativeExpansion.SceneSafety.checkCampaign(_event);
                    if(!::NarrativeExpansion.SceneSafety.active(bro))throw "Narrative recruit left the company before hiring";
                    bro.onHired();
                    ::NarrativeExpansion.SceneSafety.checkCampaign(_event);
                    if("CompanySupport" in ::NarrativeExpansion)::NarrativeExpansion.CompanySupport.recruited(bro,_event);
                    if (_screen != null) _screen.Characters.push(bro.getImagePath());
                    ::NarrativeExpansion.BB.notice(_screen, bro.getBackground().getIcon(), bro.getName() + " joins the company");
                    return bro;
                    }catch(error){
                        // Never clear the shared roster or touch a loaded owner.
                        try{::NarrativeExpansion.BB.releaseTemporaryRecruit(temporary,bro,world,epoch,temporaryOwner);}
                        catch(cleanup){::NarrativeExpansion.BB.log("RECRUIT_CLEANUP unavailable="+cleanup);}
                        throw error;
                    }
                },
                function addItem(_script) {
                    if (!this.stashRoom()) throw "Full stash";
                    local item = ::new(_script);
                    ::NarrativeExpansion.SceneSafety.checkCampaign(_event);
                    if (::World.Assets.getStash().add(item) == null) throw "Item could not be added to stash";
                    ::NarrativeExpansion.BB.notice(_screen, "ui/items/" + item.getIcon(), "You receive " + item.getName());
                    return item;
                }
            },
            characters = {
                function portrait(bro){return bro.getImagePath();},
                function name(_bro) { return _bro.getName(); },
                function addTrait(_bro, _id, _script, _actor) {
                    if (_bro == null) throw "Trait target is missing";
                    if (_bro.getSkills().hasSkill(_id)) return;
                    local trait = ::new(_script);
                    ::NarrativeExpansion.SceneSafety.checkPreparedActor(_event,_actor);
                    _bro.getSkills().add(trait);
                    if (_screen != null) _screen.Characters.push(_bro.getImagePath());
                    ::NarrativeExpansion.BB.notice(_screen, trait.getIcon(), _bro.getName() + " gains " + trait.getName());
                    ::NarrativeExpansion.BB.log("TRAIT actor=" + _bro.getName() + " id=" + _id);
                }
            },
            state = {
                company = ::NarrativeExpansion.StateStore.scope(::World.Flags),
                event = ::NarrativeExpansion.StateStore.scope(eventFlags, statePrefix + "."),
                function character(_actor) { return ::NarrativeExpansion.StateStore.scope(_actor.getFlags()); },
                function item(_item) { return ::NarrativeExpansion.StateStore.scope(_item.getFlags()); }
            },
            function log(_message) { ::NarrativeExpansion.BB.log("event=" + definition.ID + " " + _message); }
        };
    },
    function resultIcon(_kind, _bro=null) {
        if (_kind=="mood") return ::Const.MoodStateIcon[_bro.getMoodState()];
        local icons={crowns="ui/icons/asset_money.png",medicine="ui/icons/asset_medicine.png",
            tools="ui/icons/asset_supplies.png",ammo="ui/icons/asset_ammo.png",
            food="ui/icons/asset_food.png",provisions="ui/icons/asset_food.png",
            xp="ui/icons/xp_received.png",temporary="ui/icons/fatigue.png"};
        return icons[_kind];
    },
    function notice(_screen, _icon, _text) {
        if (_screen != null) _screen.List.push({id = 10 + _screen.List.len(), icon = _icon, text = _text});
    },
    function snapshot(_phase) {
        foreach (definition in ::NarrativeExpansion.Registry.active()) {
            local state = ::NarrativeExpansion.StateStore.scope(::World.Flags, definition.StatePrefix + ".");
            this.log(_phase + " STATE event=" + definition.ID + " completed=" + state.get("Completed")
                + " outcome=" + state.get("Outcome") + " day=" + state.get("Day"));
        }
        local ruthless = 0; local strangers = 0; local taggedItems = 0;
        foreach (bro in ::World.getPlayerRoster().getAll()) {
            local hasTrait = bro.getSkills().hasSkill("trait.ne_stage1_ruthless");
            if (hasTrait) ruthless++;
            if (hasTrait || bro.getFlags().get("NEStage2A.Drilled"))
                this.log(_phase + " CHARACTER name=" + bro.getName() + " ruthless=" + hasTrait
                    + " robbed=" + bro.getFlags().get("NEStage1.RobbedStranger")
                    + " drilled=" + bro.getFlags().get("NEStage2A.Drilled"));
            if (bro.getBackground().getID() == "background.ne_stage1_roadside_stranger") {
                strangers++;
                this.log(_phase + " STRANGER name=" + bro.getName() + " rescued=" + bro.getFlags().get("NEStage1.Rescued"));
            }
        }
        local items = clone ::World.Assets.getStash().getItems();
        foreach (bro in ::World.getPlayerRoster().getAll())
            foreach (item in bro.getItems().getAllItems()) items.push(item);
        foreach (item in items) if (item != null && item.getFlags().get("NEStage2A.Keepsake")) {
            taggedItems++; this.log(_phase + " ITEM id=" + item.getID() + " name=" + item.getName());
        }
        this.log(_phase + " COMPANY roster=" + ::World.getPlayerRoster().getSize() + " strangers=" + strangers
            + " ruthless=" + ruthless + " keepsakes=" + taggedItems + " crowns=" + ::World.Assets.getMoney()
            + " medicine=" + ::World.Assets.getMedicine());
    }
};
