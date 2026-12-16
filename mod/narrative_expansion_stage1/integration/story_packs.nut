// External story packs supply only validated data. The Director owns gameplay.
local N = ::NarrativeExpansion;
local Registry = {
    Open = true, Owners = {},
    function externalID(id) {
        return typeof id == "string" && regexp(@"^event\.ne_pack\.mod_[a-z][a-z0-9_]*\.[a-z][a-z0-9_]*$").match(id);
    },
    function shape(row, keys) {
        if(typeof row != "table" || row.len() != keys.len())return false;
        foreach(key in keys)if(!row.rawin(key))return false;
        return true;
    },
    function identifier(value, maximum) {
        return typeof value == "string" && value.len() <= maximum && regexp("^[a-z][a-z0-9_]*$").match(value);
    },
    function integer(value, minimum, maximum) {
        return typeof value == "integer" && value >= minimum && value <= maximum;
    },
    function plain(value, maximum, hasBrother) {
        if(typeof value != "string" || value.len() == 0 || value.len() > maximum)return false;
        local at = 0, roles = 0, visible = false;
        while(at < value.len()) {
            local ch = value[at];
            if(ch == '{' && hasBrother && value.slice(at, at + 9 > value.len() ? value.len() : at + 9) == "{brother}") {
                if(++roles > 4)return false;
                at += 9;
                visible = true;
                continue;
            }
            if(ch < 32 && ch != '\n' && ch != '\r' || ch == 127 || "%[]<>{}&".find(value.slice(at, at + 1)) != null)return false;
            if(ch != ' ' && ch != '\n' && ch != '\r')visible = true;
            at++;
        }
        return visible;
    },
    function normalize(owner, row) {
        if(!this.shape(row, ["id","title","body","brother","day","terrain","time","cooldown","occurrences","rarity","choices","revision"])
            || !this.identifier(row.id,24) || typeof row.brother != "bool"
            || !this.plain(row.title,120,false) || !this.plain(row.body,2048,row.brother)
            || !this.integer(row.day,1,1000) || !this.integer(row.cooldown,7,365) || !this.integer(row.occurrences,1,3)
            || ["any","road","forest","mountains","marsh"].find(row.terrain) == null
            || ["any","day","night"].find(row.time) == null || ["uncommon","rare","very_rare"].find(row.rarity) == null
            || typeof row.choices != "array" || row.choices.len() < 1 || row.choices.len() > 3
            || typeof row.revision != "string" || row.revision.len() != 64 || !regexp("^[a-f0-9]+$").match(row.revision))
            return null;

        local choices = [], ids = {}, freeExit = false, revision = row.revision + (row.brother ? ":brother" : ":company");
        foreach(choice in row.choices) {
            if(!this.shape(choice,["id","label","text","effect"]) || !this.identifier(choice.id,24)
                || ids.rawin(choice.id) || !this.plain(choice.label,160,row.brother) || !this.plain(choice.text,1024,row.brother)
                || typeof choice.effect != "string" || !N.VignetteRuntime.Effects.rawin(choice.effect))return null;
            local group = N.VignetteRuntime.Effects[choice.effect][0];
            local usesBrother = ["mood","xp","temporary"].find(group) != null;
            if(usesBrother && !row.brother)return null;
            local effect = {id=choice.effect};
            if(usesBrother)effect.actor <- "brother";
            freeExit = freeExit || choice.effect == "no_effect";
            ids[choice.id] <- true;
            revision += ":" + choice.id + "=" + choice.effect;
            choices.push({id=choice.id,label=choice.label,text=choice.text,effects=choice.effect == "no_effect" ? [] : [effect]});
        }
        if(!freeExit)return null;
        local id = "event.ne_pack."+owner+"."+row.id;
        local meta = {id=id,bucket="vignette",authority=1,provider="compositional",rarity=row.rarity,family="external_vignette",
            template="external_vignette",length="short",tags=["camp"],requires_dcd=false,requires_company=false,test_only=false,
            external_revision=revision};
        local def = clone meta;
        def.title <- row.title;
        def.image <- "gfx/ui/events/ne_count_the_packs.png";
        def.cooldown_days <- row.cooldown;
        def.maximum_occurrences <- row.occurrences;
        def.requirements <- {minimum_day=row.day,minimum_roster=row.brother ? 1 : 0,terrain=row.terrain,time=row.time};
        def.participants <- row.brother ? [{id="brother",query="any"}] : [];
        def.selector_keys <- row.brother ? {brother="external_any_brother"} : {};
        def.selection_key <- row.brother ? "external_one_brother" : "external_no_participants";
        def.requirement_key <- id;
        def.sections <- [{id="opening",variants=[{id="original",text=row.body}]}];
        def.choices <- choices;
        return {Meta=meta,Definition=def};
    },
    function register(handle, pack) {
        if(!this.Open)return {OK=false,Code="registration_closed"};
        if(!this.shape(pack,["schema","owner","stories"]) || typeof pack.schema != "integer" || pack.schema != 1
            || !this.identifier(pack.owner,28) || !regexp("^mod_[a-z][a-z0-9_]*$").match(pack.owner)
            || pack.owner == N.ID || typeof pack.stories != "array" || pack.stories.len() < 1 || pack.stories.len() > 4)
            return {OK=false,Code="invalid_pack"};
        if(typeof handle != "instance" || !::Hooks.hasMod(pack.owner) || ::Hooks.getMod(pack.owner) != handle)return {OK=false,Code="invalid_owner"};
        if(this.Owners.rawin(pack.owner))return {OK=false,Code="duplicate_owner"};
        if(this.Owners.len() >= 8)return {OK=false,Code="pack_limit"};

        local prepared = [], ids = {};
        foreach(row in pack.stories) {
            local entry = this.normalize(pack.owner,row);
            if(entry == null)return {OK=false,Code="invalid_story"};
            local id = entry.Meta.id;
            if(ids.rawin(id) || id in N.Director.Index || id in N.Director.Vignettes || N.Director.definition(id) != null)
                return {OK=false,Code="duplicate_story"};
            ids[id] <- true;
            prepared.push(entry);
        }
        foreach(entry in prepared) {
            local meta = entry.Meta;
            N.Director.Index[meta.id] <- meta;
            N.Director.Vignettes[meta.id] <- entry.Definition;
            N.Director.Buckets.vignette.push(meta);
        }
        this.Owners[pack.owner] <- true;
        return {OK=true,Code="registered",Count=prepared.len()};
    }
};
N.StoryPackRegistry <- Registry;
N.StoryPacks <- {
    APIVersion = 1,
    function registerVignettes(owner, pack) {return Registry.register(owner,pack);}
};
