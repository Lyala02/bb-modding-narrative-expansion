// DCD 0.6 extension consumer. Never read provider internals.
local N=::NarrativeExpansion;
if(!("getExtension" in ::Dossier) || typeof ::Dossier.getExtension!="function" || !::Dossier.hasCapability("extension_interface_v1"))
    throw "NE 0.6.0 requires DCD extension_interface_v1";
N.Extension <- ::Dossier.getExtension(N.ID,1);
if(typeof N.Extension!="table" || N.Extension.ExtensionVersion!=1)throw "NE 0.6.0 requires DCD extension 1";
foreach(capability in ["safe_actor_handles_v1","ready_campaign_v1","presentation_rows_v1","teaching_v1","lifecycle_notifications_v1"])
    if(!N.Extension.hasCapability(capability))throw "NE 0.6.0 requires DCD extension capability: "+capability;
foreach(cap in ["recruitment_origin_v1","observed_departure_v1"])if(!N.Extension.hasCapability(cap))throw "NE 0.8.1 requires DCD "+cap;
if(!N.Extension.hasCapability("narrative_preflight_v1") || !("canRecordOutcomes" in N.Extension))throw "NE 0.8.0 requires DCD narrative_preflight_v1";
N.Extension.registerPresentation(N.ID+":training","training");
N.Modules <- {
    Settings={},Pending=true,Epoch=0,ReadyEpoch=null,Status=null,LastStatus="",Retry=false,
    function settled(){return ::NarrativeExpansion.Reactions.settled();},
    function reset(){this.Epoch++;this.ReadyEpoch=null;this.Pending=true;},
    function ready(packet){this.ReadyEpoch=packet.Epoch;this.Pending=true;},
    function canWrite(handle){return handle!=null && this.ReadyEpoch!=null && handle.Epoch==this.ReadyEpoch && ::NarrativeExpansion.Extension.isReady();},
    function changed(pack,value){::NarrativeExpansion.Packs.request(pack,value);this.Pending=true;this.showStatus();},
    function showStatus(){
        local message=this.Retry ? "Technique synchronization pending: waiting for DCD on the world map."
            : ::NarrativeExpansion.Packs.Pending ? "Technique change pending: applies on the world map after combat." : "Content switches applied.";
        if(this.Status==null || this.LastStatus==message)return;
        this.LastStatus=message;
        try{this.Status.unlock();this.Status.set(message,true,false,false,true,false);this.Status.lock("Read-only pack status");}
        catch(error){this.Status.lock("Read-only pack status");::NarrativeExpansion.BB.log("PACK_STATUS unavailable="+error);}
    },
    function synchronize(){
        if(!this.settled())return false;
        if(!this.Pending)return true;
        try{
            // Known provider unready states are checked before applying a
            // combat-setting change or editing any saved presentation status.
            foreach(candidate in ::World.getPlayerRoster().getAll()){
                local bro=::NarrativeExpansion.SceneSafety.unwrap(candidate);if(!::NarrativeExpansion.SceneSafety.active(bro))continue;
                local row=::NarrativeExpansion.TechniqueLedger.read(bro.getFlags());
                if(row!=null && row.Status=="earned" && row.PresentationEnabled!=::NarrativeExpansion.Packs.Requested.Techniques){
                    local handle=::NarrativeExpansion.Extension.capture(bro);
                    if(!this.canWrite(handle) || ::NarrativeExpansion.Extension.resolve(handle)!=bro){this.Retry=true;this.showStatus();return false;}
                }
            }
            ::NarrativeExpansion.Packs.settle();
            if("Ninth" in ::NarrativeExpansion)::NarrativeExpansion.Ninth.finishCommitted();
            if("Backgrounds" in ::NarrativeExpansion)::NarrativeExpansion.Backgrounds.settlePools();
            foreach(candidate in ::World.getPlayerRoster().getAll()){
                local bro=::NarrativeExpansion.SceneSafety.unwrap(candidate);
                if(::NarrativeExpansion.SceneSafety.active(bro)){::NarrativeExpansion.Techniques.restore(bro);
                    if("Ninth" in ::NarrativeExpansion)::NarrativeExpansion.Ninth.restore(bro);
                    if("Echoes" in ::NarrativeExpansion && ::NarrativeExpansion.Echoes.restoreMaster(bro))bro.getSkills().update();}
            }
            this.Pending=false;this.Retry=false;this.showStatus();return true;
        }catch(error){
            this.Pending=true;this.Retry=true;this.showStatus();::NarrativeExpansion.BB.log("PACK_SYNC pending="+error);return false;
        }
    }
};
if("MSU" in getroottable()){
    if(!("SettingsMod" in N))N.SettingsMod <- ::MSU.Class.Mod(N.ID,N.Version,"Narrative Expansion");
    local page=N.SettingsMod.ModSettings.addPage("ContentPacks","Content");
    N.Modules.Status=page.addStringSetting("PackStatus","Content switches applied.","Pack status","Technique changes during combat apply at the next settled world boundary.");
    N.Modules.Status.setPersistence(false);N.Modules.Status.lock("Read-only pack status");
    foreach(pack in N.Packs.Names){
        local selected=pack,label=pack=="Techniques" ? "Earned Techniques" : pack;
        local description=pack=="Backgrounds" ? "Enable new recruits and recruitment encounters. Existing brothers retain their background."
            : pack=="Techniques" ? "Enable instruction and earned technique effects. Combat changes wait until the company returns to the world map; earned ownership is preserved."
            : "Enable ordinary camp stories. Recruitment and instruction use their own switches.";
        local setting=page.addBooleanSetting(pack,true,label,description);
        N.Modules.Settings[pack] <- setting;
        setting.addBeforeChangeCallback(function(value){::NarrativeExpansion.Modules.changed(selected,value);});
        N.Packs.request(pack,setting.getValue());
    }
}
N.Extension.subscribe("campaignReady",function(packet){::NarrativeExpansion.Modules.ready(packet);});
N.Extension.subscribe("campaignReset",function(packet){::NarrativeExpansion.Modules.reset();});
N.Extension.subscribe("battleSettled",function(packet){::NarrativeExpansion.Modules.Pending=true;});
