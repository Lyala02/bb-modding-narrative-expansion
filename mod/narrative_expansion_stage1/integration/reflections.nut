// A projection of ordinary training/equipment, never a clone of campaign identity.
::NarrativeExpansion.Reflections <- {
    Marker="NE080.Reflection",
    Physical={
        ["weapon.ne_ashen_oath"]="scripts/items/weapons/greatsword",
        ["weapon.ne_last_yew"]="scripts/items/weapons/war_bow",
        ["weapon.lightbringer_sword"]="scripts/items/weapons/arming_sword",
        ["weapon.miasma_flail"]="scripts/items/weapons/three_headed_flail",
        ["weapon.obsidian_dagger"]="scripts/items/weapons/rondel_dagger",
        ["shield.gilders_embrace"]="scripts/items/shields/heater_shield",
        ["armor.body.armor_of_davkul"]="scripts/items/armor/coat_of_plates",
        ["armor.body.emperors_armor"]="scripts/items/armor/coat_of_plates",
        ["armor.body.ijirok_armor"]="scripts/items/armor/coat_of_plates",
        ["armor.head.emperors_countenance"]="scripts/items/helmets/full_helm",
        ["armor.head.fangshire"]="scripts/items/helmets/closed_mail_coif",
        ["armor.head.ijirok_helmet"]="scripts/items/helmets/full_helm",
        ["armor.head.mask_of_davkul"]="scripts/items/helmets/full_helm",
        ["accessory.cursed_crystal_skull"]="scripts/items/accessory/accessory"
    },
    ItemFields=["ShowOnCharacter","HideCharacterHead","HideCorpseHead","HideHair","HideBeard","ReplaceSprite","ArmamentIconBloody","IsBloodied","Name","Description","Icon","IconLarge","ArmamentIcon","ShowArmamentIcon","ShowQuiver","Variant","Condition","ConditionMax","StaminaModifier","Value","RegularDamage","RegularDamageMax","ArmorDamageMult","DirectDamageMult","DirectDamageAdd","ShieldDamage","ChanceToHitHead","AdditionalAccuracy","FatigueOnSkillUse","AmmoCost","RangeMaxBonus","ConditionModifier","SpriteFront","SpriteBack","SpriteDamagedFront","SpriteDamagedBack","SpriteCorpseFront","SpriteCorpseBack","ArmorScript","Script","RangeMin","RangeMax","RangeIdeal","Ammo","AmmoMax","Armor","MeleeDefense","RangedDefense","Vision","ImpactSound","InventorySound","Sprite","SpriteDamaged","SpriteCorpse","UpgradeSprite","UpgradeSpriteDamaged","UpgradeSpriteCorpse"],
    function script(value){return ::IO.scriptFilenameByHash(value.ClassNameHash);},
    function starts(value,prefix){return value.len()>=prefix.len() && value.slice(0,prefix.len())==prefix;},
    function mark(item){item.getFlags().set(this.Marker,true);item.m.IsDroppedAsLoot=false;return item;},
    function item(source){
        local id=source.getID(),script=this.script(source),physical=id in this.Physical;
        if(script=="scripts/items/ammo/legendary/quiver_of_coated_arrows"){script="scripts/items/ammo/quiver_of_arrows";physical=true;}
        else if(physical)script=this.Physical[id];
        else if(script.find("/legendary/")!=null)throw "Unmapped legendary reflection equipment: "+id;
        if(!this.starts(script,"scripts/items/"))throw "Unsupported reflected item";
        local copy=this.mark(::new(script));
        local mundaneBowRange=id=="weapon.ne_last_yew" ? {Max=copy.m.RangeMax,Ideal=copy.m.RangeIdeal}:null;
        foreach(key in this.ItemFields)if(key in source.m && key in copy.m){
            local value=source.m[key];if(typeof value=="array")copy.m[key]=clone value;
            else if(typeof value!="table" && typeof value!="function" && typeof value!="instance")copy.m[key]=value;
        }
        // Ordinary class callbacks create ordinary attacks; no original flags,
        // deity callbacks, master bindings or magic attachment class survive.
        if("SpriteColor" in source.m && "SpriteColor" in copy.m)copy.m.SpriteColor=source.m.SpriteColor;
        if(id=="weapon.ne_ashen_oath"){
            copy.m.Icon="weapons/melee/ne_ashen_oath_70x70.png";copy.m.IconLarge="weapons/melee/ne_ashen_oath.png";copy.m.ArmamentIcon="ne_ashen_oath_armament";
        }
        if(mundaneBowRange!=null){
            // Keep the physical bow, including its named-quality damage and
            // appearance. Its legendary reach and owned Aimed Shot stay out.
            copy.m.RangeMax=mundaneBowRange.Max;copy.m.RangeIdeal=mundaneBowRange.Ideal;
        }
        if("getUpgrade" in source && source.getUpgrade()!=null){
            local original=source.getUpgrade(),upgrade=this.item(original);
            if(upgrade!=null){copy.m.ConditionMax=original.m.PreviousCondition;copy.m.Condition=source.getCondition()-original.m.ConditionModifier;copy.m.StaminaModifier=original.m.PreviousStamina;copy.setUpgrade(upgrade);}
        }
        copy.m.Name=source.getName();return this.mark(copy);
    },
    function pet(item){
        if(item.getFlags().get(this.Marker)!=true || item.m.Entity==null)return;
        local entity=item.m.Entity;entity.setFaction(::Const.Faction.Enemy);entity.getFlags().set("NE080.ReflectedAnimal",true);
        foreach(gear in entity.getItems().getAllItems())if(gear!=null && gear!=-1)this.mark(gear);
    },
    function skillAllowed(script){
        return this.starts(script,"scripts/skills/perks/"+"perk_") || this.starts(script,"scripts/skills/traits/") && !this.starts(script,"scripts/skills/traits/"+"ne_")
            || this.starts(script,"scripts/skills/injury/") || this.starts(script,"scripts/skills/injury_permanent/")
            || ["scripts/skills/effects_world/drunk_effect","scripts/skills/effects/iron_will_effect","scripts/skills/effects/antidote_effect","scripts/skills/special/night_effect"].find(script)!=null;
    },
    function snapshot(bro){
        local row={Name=bro.getName(),Properties=bro.getBaseProperties().getClone(),HP=bro.getHitpoints(),Skills=[],Items=[],Appearance=[],Lessons=[],Body=bro.m.Body,Ethnicity=bro.m.Ethnicity,
            MoodState=bro.getMoodState(),Level=bro.getLevel(),NativeFlags={}};
        // Only mundane trait context crosses the boundary. Never copy campaign
        // identity, story ownership or the source actor's flags wholesale.
        foreach(key in ["PotionLastUsed","ArenaFights","ArenaFightsWon"])
            if(bro.getFlags().has(key))row.NativeFlags[key] <- bro.getFlags().get(key);
        foreach(skill in bro.getSkills().m.Skills){
            if(skill.isGarbage())continue;local script=this.script(skill);
            if(this.skillAllowed(script)){
                local state={};if(this.starts(script,"scripts/skills/injury/") || this.starts(script,"scripts/skills/injury_permanent/") || this.starts(script,"scripts/skills/effects/") || this.starts(script,"scripts/skills/effects_world/"))
                    foreach(key,value in skill.m)if(["integer","float","bool","string"].find(typeof value)!=null)state[key] <- value;
                // Gifted's stat rolls are already in the source base properties.
                // Its native onAdded must not try to grant player level-ups again.
                if(script=="scripts/skills/perks/perk_gifted")state.IsApplied <- true;
                row.Skills.push({Script=script,State=state});
            }
        }
        foreach(id in ["red_anatomy","close_measure","last_lantern","banked_breath"])if(bro.getSkills().hasSkill("perk.ne_"+id))row.Lessons.push(id);
        foreach(id in ["oathscarred","grave_quiet","unquiet_sleep"])if(bro.getSkills().hasSkill("trait.ne_"+id))row.Skills.push({Script="scripts/skills/traits/"+"ne_"+id+"_trait",State={}});
        foreach(item in bro.getItems().getAllItems())if(item!=null && item!=-1)row.Items.push({Item=this.item(item),Slot=item.getCurrentSlotType(),Condition=item.m.Condition});
        foreach(name in ["body","head","hair","beard","beard_top","tattoo_body","tattoo_head","scar_body","scar_head"]){
            local sprite=bro.getSprite(name);if(sprite.HasBrush)row.Appearance.push({Name=name,Brush=sprite.getBrush().Name,Color=sprite.Color,Saturation=sprite.Saturation});
        }
        return row;
    },
    function apply(actor,row){
        actor.setName(row.Name);actor.m.BaseProperties=row.Properties.getClone();actor.getFlags().set(this.Marker,true);actor.m.Body=row.Body;actor.m.Ethnicity=row.Ethnicity;
        actor.m.ReflectionMoodState=row.MoodState;actor.m.ReflectionLevel=row.Level;
        foreach(key,value in row.NativeFlags)actor.getFlags().set(key,value);
        foreach(entry in row.Skills){local skill=::new(entry.Script);foreach(key,value in entry.State)if(key in skill.m)skill.m[key]=value;
            if(!actor.getSkills().hasSkill(skill.getID()))actor.getSkills().add(skill);}
        local effect=::new("scripts/skills/effects/ne_reflection_training_effect");effect.m.Lessons=clone row.Lessons;actor.getSkills().add(effect);
        foreach(entry in row.Items){local item=entry.Item;if(item==null)continue;
            local admitted=entry.Slot==::Const.ItemSlot.Bag ? actor.getItems().addToBag(item):actor.getItems().equip(item);
            if(!admitted)throw "Reflection could not equip a copied item";
            item.setCondition(entry.Condition);this.mark(item);
        }
        foreach(entry in row.Appearance){local sprite=actor.getSprite(entry.Name);sprite.setBrush(entry.Brush);sprite.Color=entry.Color;sprite.Saturation=entry.Saturation;}
        local weapon=actor.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand),ranged=weapon!=null && weapon.isItemType(::Const.Items.ItemType.RangedWeapon);
        actor.m.AIAgent=::new("scripts/ai/tactical/agents/"+(ranged ? "bounty_hunter_ranged_agent":"bounty_hunter_melee_agent"));actor.m.AIAgent.setActor(actor);
        if(actor.getSkills().hasSkill("actives.rally_the_troops"))actor.getAIAgent().addBehavior(::new("scripts/ai/tactical/behaviors/ai_rally"));
        actor.getSkills().update();actor.setHitpoints(::Math.min(row.HP,actor.getHitpointsMax()));
    }
};
