# Narrative Expansion wiki

Version 0.18.1

Narrative Expansion adds camp life, road encounters, recruits with personal histories, earned lessons, rare weapons and long supernatural chapters to Battle Brothers. Ordinary problems share the road with stories that may outlive the men who tell them. Choices can spend real supplies, change morale, recruit or lose brothers, and leave permanent consequences.

This guide covers the complete player content: **101 authored event definitions, 100 camp vignettes, eleven artifact recoveries, two location chapters, nineteen equipment rewards and thirteen background classes**. These are different kinds of content, not a count of independent long stories or possible text combinations. The event, vignette and chapter appendices contain spoilers.

## Contents

- [Installation and optional mods](#installation-and-optional-mods)
- [Story pacing and settings](#story-pacing-and-settings)
- [The Ashen Oath](#the-ashen-oath)
- [The Last Yew](#the-last-yew)
- [All equipment and artifact recoveries](#all-equipment-and-artifact-recoveries)
- [Backgrounds and recruits](#backgrounds-and-recruits)
- [Company life and personal stories](#company-life-and-personal-stories)
- [Traits and earned lessons](#traits-and-earned-lessons)
- [Beyond the Last Tale](#beyond-the-last-tale)
- [The Court of Nine](#the-court-of-nine)
- [The House of the Third Witness](#the-house-of-the-third-witness)
- [The Old Craft](#the-old-craft)
- [Optional company and Exchange connections](#optional-company-and-exchange-connections)
- [Every authored event](#every-authored-event)
- [Every camp vignette](#every-camp-vignette)
- [Location chapter screens](#location-chapter-screens)
- [Images and source reference](#images-and-source-reference)

## Installation and optional mods

Install one current `mod_narrative_expansion_stage1` ZIP in the game's `data` directory without unpacking it. Remove older copies of the same mod. Required frameworks are **Modern Hooks 0.6.0 or newer** and **MSU 1.9.0 or newer**. Standalone legacy Script Hooks is not required. Start a **new campaign** with the intended mod set and keep exact-build saves; cross-version migrations and removing custom content from an existing campaign are unsupported.

**Dynamic Character Dossier is optional for the installation, but required for character stories, curated recruitment, earned techniques and the rare persistent chapters that use its story records.** Without it, Old Craft, ordinary settlement backgrounds and eligible camp vignettes remain available. History-dependent vignettes wait for their real providers. Do not expect every listed chapter in the standalone configuration.

**Dynamic Company Profile** supplies optional company identities, reports and history. **Tallies and Measures** can hold one finite story parcel. Neither is required for NE's basic operation. Required native DLC and origin rules still apply to content that uses those native backgrounds or skills. Overhaul compatibility is not promised. Ordinary play needs no developer review or Bridge package.

## Story pacing and settings

The Story Director shares five kinds of opportunity with the native event system: major chapters, continuations, adventures, character scenes and vignettes. A large catalogue does not make every scene eligible every day. It checks the day, landscape, time, company size, selected brothers, earlier choices, recent deeds and each scene's repeat limit.

At default pacing, the general NE spacing is three days. Category cooldowns are eight days for major chapters, two for continuations, six for adventures, four for character scenes and five for vignettes. Individual and family rules can require longer. Long scenes leave more quiet time. Eligible delayed continuations gain scheduling weight, rather than a guaranteed appointment on their earliest day.

| MSU option | What it changes |
| --- | --- |
| Stories | Enables character stories and their related active rewards, including Ashen Oath powers |
| Backgrounds | Enables recruitment encounters and added ordinary recruitment pools; existing brothers keep their background |
| Earned Techniques | Enables teaching and earned technique effects; combat changes settle when the company returns to the world map |
| Story frequency | Low, default or high opportunity weight for NE events |
| Camp stories | Sparse, default or frequent vignette opportunity weight |
| Varied camp stories | Includes or excludes the larger compositional vignette pool |
| Pack status | Read-only feedback about applied or pending content changes |

These are functional content and pacing choices. **Weapons and artifacts have one authored configuration. There are no Ashen Oath stat or ability sliders.** Old saved tuning values do not override the sword's current rules. Earned ownership is preserved when a content switch temporarily disables its effect.

Camp vignettes draw from one hundred authored scenes with controlled text variants and real participant conditions. Their selected words and participants are saved for that occurrence. Reopening a prompt does not reroll it. Most choices change only the scene; the few fixed effects are listed in the vignette appendix. One quiet rest grants +1 Fatigue recovery until the next day, without stacking.

## The Ashen Oath

![The Ashen Oath in its mountain stone](assets/gfx__ui__events__ne_ashen_oath_stone.png)

A travelling historian describes a blade above the mountain springs and competing tales about the Lady of the First Water. Pursuing his account opens the later mountain trial. The story leaves the Lady's nature uncertain; it does not establish every NE relic as the work of one pantheon.

The trial needs a free stash slot and at least three eligible living brothers. At least one must have **more than 100 permanent melee skill and more than 70 permanent Resolve**. Permanent qualification includes innate traits and lasting injuries, while equipment, morale, temporary effects and earned reward effects do not qualify him. Three candidates are offered in shuffled order, including at least one qualified man. Choosing an unqualified candidate fails the trial: he becomes **Oathscarred**, losing 15 Resolve permanently and 0.5 mood. The story closes; another brother cannot simply retry for the reward.

Successful drawing binds one original sword to that brother permanently and grants **Bladebound**. In his hands, with Stories enabled, the sword has **110–130 damage, 41% armor penetration, 100% armor damage, 101 durability and −12 equipment Fatigue**, plus **+5 Resolve**. It uses an upper named-greatsword damage-and-penetration combination. It does not maximize every possible named affix at once.

Bladebound adds **+3 Resolve and +2 melee skill** only while that original master wields that original sword. The combined equipped bonus is **+8 Resolve/+2 melee skill**. In another man's hands, or with the powers disabled, it is dormant: **85–100 damage and 25% penetration**, retaining the physical blade's 101 durability. Copying the weapon does not copy its master's entitlement.

### Remembered Cut

**0 AP, 15 Fatigue, once per battle.** Activate the stance, then make ordinary paid attacks with the greatsword during that turn. On the master's following true turn, their recorded hexes are struck again with fresh normal attack rolls and normal damage, without paying those attacks' AP or Fatigue again. The remembered attacks do not automatically hit or follow a moving target. Empty saved hexes remain empty strikes. Split and Swing repeat their saved footprints once rather than multiplying the whole area for each target.

While the stance lasts, its master is anchored, immune to stun and does not exert a zone of control. Ordinary movement, Footwork, Rotation and displacement attempts cannot be used to carry the queued strikes elsewhere. A genuine forced displacement, fleeing, accepted disarm, death, lost sword or invalid master state ends the queue. Waiting is not a new true turn. Native Berserk and Glorious Quickness refunds from remembered kills can produce AP above the ordinary maximum; the weapon does not impose a second cap.

## The Last Yew

![The old northern bow and the Far Hunter tradition](assets/gfx__ui__events__ne_artifact_last_yew.png)

The Last Yew is a legendary northern bow associated with **the Far Hunter**, an original local woodland tradition among hunters and foresters who speak of the Old Gods. Different witnesses call him a god or a mortal hunter. Their accounts disagree; the narrator does not certify a new named deity as vanilla canon.

From **day 60**, a forester's account can begin its recovery. After at least one day, Marta supplies the investigation. The trail leads to the **Far Hunter's Lodge**, a real forest site held by **nine Bandit Raiders, two Bandit Marksmen and one Bandit Leader**. Choosing to fight enters native combat. Withdrawal or defeat closes this recovery permanently.

Victory leads to the later reward scene, at least one day afterward. Keeping the bow requires a free stash slot; either return is available even with a full stash. Keep the bow, return it for **1,200 crowns**, or return it without payment. The three endings are exclusive. At least seven days after keeping it, a camp recollection can occur if the original earned bow remains with the company. It recalls the disputed story once and gives no second reward.

The bow has **65–91 damage, 60% armor damage, 35% penetration, 100 durability and −6 equipment Fatigue**. Its ordinary War Bow attack costs, accuracy, arrow use and mastery behavior remain. Its unique benefit is range:

| Attack | Without Bow Mastery | With Bow Mastery |
| --- | --- | --- |
| Quick Shot | 7 tiles | 8 tiles |
| Aimed Shot | 9 tiles | 10 tiles |

The item itself has range 8, one above a native War Bow, and its own Aimed Shot adds one more tile. Native elevation bonuses still apply. It grants no additional Vision: visibility, night, cover, engagement restrictions and ordinary hit penalties still determine which shots are useful or legal. Other bows' Aimed Shot is unchanged.


## Three road weapons

These three encounters are part of the authored event list. They register only when Dynamic Character Dossier is installed. The knife's combat rule still loads without it, but the meeting that hands over the knife does not.

### The Last Due

From day 90, a carter at a burnt farmhouse can offer the buried sword. The choices are “Wrap it up. We'll take it.” and “Put the stone back.” Taking it needs room in the stash. One company can resolve this once.

The sword deals **220–260 damage**, ignores body armor and helmets, and has **0% armor damage**. It has one point of durability. Its card does not list shield damage, and its only attack is Swing. Once you commit to Swing, the sword is gone, even if you miss. The wielder becomes Hollowed: maximum hit points −30, maximum Fatigue −30, and Resolve −20, but never below 5 hit points, 1 Fatigue, or 1 Resolve. Great Restoration can clear Hollowed. Ordinary loot rules still apply after a kill.

Source: [The Last Due event](../../content/events/96_last_due.json) and [the sword](../../mod/scripts/items/weapons/ne_last_due.nut).

### The Blacksmith's Hammer

From day 45, a smith at a burned smithy can offer the hammer. The choices are “We'll take it.” and “Best leave it here.” Taking it needs room in the stash. One company can resolve this once.

It uses the native warhammer profile: **30–40 damage, 225% armor damage, 50% armor penetration, −8 Fatigue, and 100 durability**. After Batter lands on a surviving enemy, both fighters lose the same amount of body armor, up to 80 each. That loss counts for Mournmail. A miss or a killing blow does not make the exchange.

Source: [The Blacksmith's Hammer event](../../content/events/97_blacksmiths_hammer.json) and [the hammer](../../mod/scripts/items/weapons/ne_blacksmiths_hammer.nut).

### The Coffin Knife

From day 60, a gravedigger can offer the knife. The choices are “It might do some good in living hands.” and “Leave the dead their knife.” Taking it needs room in the stash. One company can resolve this once.

It uses the native dagger profile: **15–35 damage, 60% armor damage, and 40 durability**. A killing Stab or Puncture with this knife in hand keeps an ordinary corpse from rising as a Wiedergänger. Fallen Heroes are unchanged. Carrying the knife does not affect a corpse killed by another weapon.

Source: [The Coffin Knife event](../../content/events/98_coffin_knife.json) and [the knife](../../mod/scripts/items/weapons/ne_coffin_knife.nut).

## All equipment and artifact recoveries

There are **nineteen equipment rewards**. Eleven belong to the shared artifact-recovery pool; the sword, two ordinary authored rewards, the Third Face and Pearlshell Plates come from other chapters.

Artifact recoveries require at least **six deployed brothers**, Stories enabled and a ready compatible Dossier. Only **one recovery can be active**. The pool has a **45-day gap between starts**, shared by all eleven items. Each has a minimum day, but that does not guarantee the rumor on that day. The sequence is a rumor, investigation, real occupied site and battle, then a reward decision. Refusal, withdrawal and defeat have recorded terminal outcomes. A recovered artifact is not awarded repeatedly by revisiting the site.

Equipment Fatigue below is the reduction to maximum Fatigue while equipped. Armor damage and penetration are separate properties. Active attack skills, mastery and native combat rules can modify the displayed weapon body. Artifact effects belong to the equipped item and their exact battle conditions; dropping or swapping an item is not a free reset.

### The Ashen Oath

![The Ashen Oath inventory art](assets/gfx__ui__items__weapons__melee__ne_ashen_oath_70x70.png)

**awakened damage 110–130; dormant damage 85–100; armor damage 100%; penetration bound 41%; penetration dormant 25%; equipment Fatigue −12; durability 101; +5 Resolve for the master.**

Original-master awakening, Bladebound and Remembered Cut are detailed above. No player tuning menu.

[Item definition](../../mod/scripts/items/weapons/ne_ashen_oath.nut)

### The Road Warden's Sword

![The Road Warden's Sword inventory art](assets/gfx__ui__items__weapons__melee__ne_road_warden_sword_70x70.png)

**damage 45–50; armor damage 80%; penetration 20%; equipment Fatigue −6; durability 76.**

A sound ordinary sword from A Sword for the Wrong Grave, available from day 30. No special combat ability.

[Item definition](../../mod/scripts/items/weapons/ne_road_warden_sword.nut)

### Nine Notches

![Nine Notches inventory art](assets/gfx__ui__items__weapons__melee__ne_nine_notches_70x70.png)

**damage 45–65; armor damage 100%; penetration 25%; equipment Fatigue −8; durability 72.**

+2% damage for each ten points of accumulated Fatigue, including the paid attack cost, capped at +20%. A paid attack that kills an enemy recovers three Fatigue once for that attack. Free reactions do not earn that refund.

Recovery from **day 50**: **The Deserters' Hearing Ground**, forest country, occupied by deserters. The executioner has retired badly.

[Complete recovery account](../../content/artifact_stories.json) · [Item definition](../../mod/scripts/items/weapons/ne_nine_notches.nut)

**Investigation:** A charcoal burner saw the thieves establish a camp beside an unused weighing platform. | **Recovered evidence:** The broad blade is lying beneath the platform when the fighting ends. | **Decision:** keep the artifact or leave it.

### Last Man's Falchion

![Last Man's Falchion inventory art](assets/gfx__ui__items__weapons__melee__ne_last_man_falchion_70x70.png)

**damage 45–55; armor damage 80%; penetration 20%; equipment Fatigue −8; durability 64.**

+8 melee skill with the sword and +8 melee defense while no living ally is adjacent. Guests and allied animals count as allies; adjacency matters rather than an empty deployment slot.

Recovery from **day 45**: **The Deserted Stair Tower**, hills country, occupied by brigands. The shepherd wants a ruling on soldiers.

[Complete recovery account](../../content/artifact_stories.json) · [Item definition](../../mod/scripts/items/weapons/ne_last_man_falchion.nut)

**Investigation:** The stoneworker has brought two sheets. | **Recovered evidence:** The tower store contains a short, broad sword wrapped in a rotted watch coat. | **Decision:** keep the artifact or leave it.

### Bridgekeeper's Spear

![Bridgekeeper's Spear inventory art](assets/gfx__ui__items__weapons__melee__ne_bridgekeeper_spear_70x70.png)

**damage 40–50; armor damage 100%; penetration 25%; equipment Fatigue −11; durability 72.**

At the start of a true turn, each adjacent living enemy grants +5 melee skill with this spear and +3 melee defense, up to three enemies (+15/+9). At three enemies, Thrust and Spearwall cost one less Fatigue. The snapshot lasts until the next turn; waiting adds nothing and unequipping clears it.

Recovery from **day 55**: **The Keeper's Crossing**, plains country, occupied by goblins. The carrier drops bent nails on your table.

[Complete recovery account](../../content/artifact_stories.json) · [Item definition](../../mod/scripts/items/weapons/ne_bridgekeeper_spear.nut)

**Investigation:** The mason's plan puts a broad working bank below the narrow bridge. | **Recovered evidence:** The workroom's maintenance chest has survived under a collapsed shelf. | **Decision:** keep the artifact or leave it.

### Ashglass Crossbow

![Ashglass Crossbow inventory art](assets/gfx__ui__items__weapons__ranged__ne_ashglass_crossbow_70x70.png)

**damage 50–70; armor damage 85%; penetration base 50%; penetration with crossbow mastery 70%; equipment Fatigue −10; durability 64.**

A normal paid shot that misses its intended enemy builds +8 ranged skill and +5 percentage points penetration, up to three misses. A hit or weapon swap clears the correction. Normal hit limits remain. Native Crossbow Mastery supplies 70% base attack penetration, so three corrections can reach 85%, rather than adding another mastery bonus to a fictitious lower value.

Recovery from **day 60**: **The Roofless Observatory**, hills country, occupied by Ancient Dead. The instrument-maker asks to borrow a window.

[Complete recovery account](../../content/artifact_stories.json) · [Item definition](../../mod/scripts/items/weapons/ne_ashglass_crossbow.nut)

**Investigation:** The observatory is on a ridge. | **Recovered evidence:** The instrument mount lies on its side, its bronze fittings twisted around a heap of opaque glass. | **Decision:** keep the artifact or leave it.

### The Late Bell

![The Late Bell inventory art](assets/gfx__ui__items__weapons__melee__ne_late_bell_70x70.png)

**damage 40–60; armor damage 110%; penetration 40%; equipment Fatigue −10; durability 80.**

−8 Initiative. Against an enemy that finished its turn this round without being stunned or fleeing, gain +10 melee skill and +15% damage with this mace. Waiting alone does not qualify the target; its next action clears the opening.

Recovery from **day 55**: **The Abandoned Bell Foundry**, hills country, occupied by brigands. The carter insists that the foundry bell rings after sunset.

[Complete recovery account](../../content/artifact_stories.json) · [Item definition](../../mod/scripts/items/weapons/ne_late_bell.nut)

**Investigation:** The moulder draws the cart gate large enough for you to understand what can pass through it, then makes the stair to the pattern room very small. | **Recovered evidence:** In the pattern room a cracked ceremonial bell rests on its side above a closed cupboard. | **Decision:** keep the artifact or leave it.

### Mournmail

![Mournmail inventory art](assets/gfx__ui__items__armor__ne_mournmail_70x70.png)

**armor 250; equipment Fatigue −24.**

For each 20% of starting armor lost this battle, gain +3 melee skill and +3 Resolve, up to four steps (+12/+12). This uses battle damage, not simply entering combat with previously damaged armor. Changing wearers ends the effect.

Recovery from **day 60**: **The Ashen Family Crypt**, hills country, occupied by deserters. The innkeeper brings you two letters with the same seal.

[Complete recovery account](../../content/artifact_stories.json) · [Item definition](../../mod/scripts/items/armor/ne_mournmail.nut)

**Investigation:** The former rent clerk spreads the estate plan across an upturned barrel. | **Recovered evidence:** Beyond the occupied passage you find a burial chamber opened from inside. | **Decision:** keep the artifact or leave it. Mournmail also offers Berold's **600 crowns** in exchange for the mail and copied marks.

### Pilgrim's Coat

![Pilgrim's Coat inventory art](assets/gfx__ui__items__armor__ne_pilgrims_coat_70x70.png)

**armor 120; equipment Fatigue −10.**

Each current permanent injury grants +5 Resolve and +3 melee defense, up to three injuries (+15/+9). The injuries retain their real penalties; old injury history without a current injury does not qualify.

Recovery from **day 50**: **The Broken Road Hospice**, forest country, occupied by undead. A wagoner has three pairs of shoes and no owners to claim them.

[Complete recovery account](../../content/artifact_stories.json) · [Item definition](../../mod/scripts/items/armor/ne_pilgrims_coat.nut)

**Investigation:** A woman who once carried flour to the hospice describes a side gate beside its herb beds. | **Recovered evidence:** In a pantry behind a bolted door you find a living caretaker with a pot of rainwater. | **Decision:** keep the artifact or leave it.

### The Tollkeeper's Coat

![The Tollkeeper's Coat inventory art](assets/gfx__ui__items__armor__ne_tollkeeper_coat_70x70.png)

**armor 143; equipment Fatigue −14.**

An ordinary authored armor reward from The Seamstress at the Tollhouse. No hidden combat proc.

[Item definition](../../mod/scripts/items/armor/ne_tollkeeper_coat.nut)

### The Third Face

![The Third Face inventory art](assets/gfx__ui__items__helmets__ne_third_face.png)

**armor 360; equipment Fatigue −12; Vision −2.**

Reward from the House of the Third Witness. Strong helmet protection with a two-point Vision penalty; its power is in its equipment stats.

[Item definition](../../mod/scripts/items/helmets/ne_third_face.nut)

### The Hollow King's Buckler

![The Hollow King's Buckler inventory art](assets/gfx__ui__items__shields__ne_hollow_kings_buckler_70x70.png)

**melee defense 12; ranged defense 8; durability 28; equipment Fatigue −5.**

When enemy damage actually breaks this equipped shield, gain +15 melee skill, +15 Resolve and +10% damage until battle end. Dropping it is not a break. Its 28 durability is deliberate.

Recovery from **day 65**: **The Small King's Barrow**, hills country, occupied by Ancient Dead. The antiquarian wants to show you a king who could afford almost no shield.

[Complete recovery account](../../content/artifact_stories.json) · [Item definition](../../mod/scripts/items/shields/ne_hollow_kings_buckler.nut)

**Investigation:** The dealer's notes identify a low barrow beside a collapsed stone boundary. | **Recovered evidence:** The little buckler is fixed to the inside of a broken stone lid. | **Decision:** keep the artifact or leave it.

### Watchman's Token

![Watchman's Token inventory art](assets/gfx__ui__items__accessory__ne_watchmans_token_70x70.png)

**Accessory; no permanent flat equipment bonus. Its power is the conditional effect below.**

End an unstunned, non-fleeing true turn with at least four AP to gain +10 melee defense and +10 ranged defense until the next true turn. Waiting grants nothing; unequipping clears the defense.

Recovery from **day 40**: **The Silent Toll Fort**, plains country, occupied by undead. The tax driver has empty chests and a cousin missing from the toll fort.

[Complete recovery account](../../content/artifact_stories.json) · [Item definition](../../mod/scripts/items/accessory/ne_watchmans_token.nut)

**Investigation:** The oil carrier remembers the captain paying in the yard. | **Recovered evidence:** The captain is among the dead in the inner watch room. | **Decision:** keep the artifact or leave it.

### Saint's Rib

![Saint's Rib inventory art](assets/gfx__ui__items__accessory__ne_saints_rib_70x70.png)

**Accessory; no permanent flat equipment bonus. Its power is the conditional effect below.**

Once per battle, survive a lethal enemy attack at one HP after native rescue effects get their opportunity. On the next turn gain +4 AP, +20 Resolve and +15% damage, followed by +30 accumulated Fatigue. Ongoing damage is not protected. Unequipping cannot reset the rescue or avoid its cost.

Recovery from **day 80**: **The Surgeon's Ossuary**, hills country, occupied by undead. The grave robber has three finger bones for sale.

[Complete recovery account](../../content/artifact_stories.json) · [Item definition](../../mod/scripts/items/accessory/ne_saints_rib.nut)

**Investigation:** The former army surgeon identifies a dressing station where the robber saw a saint's chamber. | **Recovered evidence:** The lower room contains enough relics for several saints. | **Decision:** keep the artifact or leave it.

### Pearlshell Plates

![Pearlshell Plates inventory art](assets/gfx__ui__items__armor_upgrades__ne_pearlshell_plates.png)

**+40 body armor; equipment Fatigue −3.**

+40 body armor and −3 maximum Fatigue. Armor-ignoring damage from other combatants' body hits is multiplied by 0.8; self-hits and damage without an attacker do not qualify. Uses the native armor attachment slot. Made from a naturally dead shell through Old Craft.

[Item definition](../../mod/scripts/items/armor_upgrades/ne_pearlshell_plates_upgrade.nut)

### The Last Yew

![The Last Yew inventory art](assets/gfx__ui__items__weapons__ranged__ne_last_yew_70x70.png)

**damage 65–91; armor damage 60%; penetration 35%; equipment Fatigue −6; durability 100.**

Quick Shot gains one tile over the native War Bow, and Aimed Shot gains two. Exact ranges, ordinary costs and sight restrictions are detailed above.

Recovery from **day 60**: **The Far Hunter's Lodge**, forest country, occupied by deserters. An old forester sits down at your table without being invited.

[Complete recovery account](../../content/artifact_stories.json) · [Item definition](../../mod/scripts/items/weapons/ne_last_yew.nut)

## Backgrounds and recruits

Three backgrounds enter ordinary settlement recruitment pools; nine are event recruits; The Ninth replaces an existing brother's profession after its ritual. A name or a distinctive description does not imply a free combat bonus. Wages below are each background's starting daily-cost field, before native level, trait, origin and other wage adjustments.

| Background | Image | Starting daily cost | Acquisition and abilities |
| --- | --- | --- | --- |
| [Corpse Carter](../../mod/scripts/skills/backgrounds/ne_corpse_carter_background.nut) | ![Corpse Carter background icon](assets/gfx__ui__backgrounds__ne_corpse_carter.png) | 7 | Ordinary hiring-pool recruit. Native Gravedigger rolls, talents and equipment; no extra combat bonus. Admitted where the origin admits Gravediggers. |
| [Tollboat Hand](../../mod/scripts/skills/backgrounds/ne_tollboat_hand_background.nut) | ![Tollboat Hand background icon](assets/gfx__ui__backgrounds__ne_tollboat_hand.png) | 8 | Ordinary coastal hiring-pool recruit. Native Fisherman rolls, talents and equipment; no extra combat bonus. Requires coastal settlement and native origin admission. |
| [Disbanded Levy](../../mod/scripts/skills/backgrounds/ne_disbanded_levy_background.nut) | ![Disbanded Levy background icon](assets/gfx__ui__backgrounds__ne_disbanded_levy.png) | 11 | Ordinary hiring-pool recruit. Native Militia rolls, talents and equipment; no extra combat bonus. Admitted where the origin admits Militia. |
| [Roadside Stranger](../../mod/scripts/skills/backgrounds/ne_stage1_roadside_stranger_background.nut) |  | 6 | Rescue Anselm beside the road for two medicine. Native Vagabond baseline with no additional combat bonus; no ordinary hiring-pool entry. |
| [Last Watchman](../../mod/scripts/skills/backgrounds/ne_last_watchman_background.nut) | ![Last Watchman background icon](assets/gfx__ui__backgrounds__ne_last_watchman.png) | 11 | Rare event recruit with a deliberately high-Resolve, lower-Initiative profile. Relative to generic background adjustments: +5 HP, +20 Resolve, −10 Initiative, melee-skill adjustments +5/+1, ranged-skill −2/−4, melee-defense 0/−1 and ranged-defense 0/−2 to the two native roll bounds. Not an ordinary Gravedigger reskin or settlement recruit. |
| [Company Cantor](../../mod/scripts/skills/backgrounds/ne_company_cantor_background.nut) | ![Company Cantor background icon](assets/gfx__ui__backgrounds__ne_company_cantor.png) | 12 | Event recruit with native Minstrel baseline. Stars: two Fatigue, one Initiative, two ranged skill. One surviving Cantor provides post-battle company mood support, including from reserve; duplicates do not stack. His songs have a personal event pool. |
| [Caravan Ropewalker](../../mod/scripts/skills/backgrounds/ne_caravan_ropewalker_background.nut) | ![Caravan Ropewalker background icon](assets/gfx__ui__backgrounds__ne_caravan_ropewalker.png) | 10 | Event recruit with native Juggler baseline. Stars: three Initiative, one ranged skill, two melee defense. +3% company world-map movement speed, including from reserve; duplicates do not stack. |
| [Siege Sapper](../../mod/scripts/skills/backgrounds/ne_siege_sapper_background.nut) | ![Siege Sapper background icon](assets/gfx__ui__backgrounds__ne_siege_sapper.png) | 12 | Balthasar, an event recruit with native Miner rolls. +10% armor damage for direct melee axe/hammer attacks; −5 Initiative. Three personal chapters. Hire for 450 crowns or 350 crowns and four tools. |
| [Disgraced Bailiff](../../mod/scripts/skills/backgrounds/ne_disgraced_bailiff_background.nut) | ![Disgraced Bailiff background icon](assets/gfx__ui__backgrounds__ne_disgraced_bailiff.png) | 10 | Event recruit with native Messenger rolls. +5 Resolve beside two or more living ordinary company brothers; −5 while beside none; no change beside exactly one. Three personal chapters. Hire for 350 crowns, or 400 to settle the dispute. |
| [Broken Banner Veteran](../../mod/scripts/skills/backgrounds/ne_broken_banner_veteran_background.nut) | ![Broken Banner Veteran background icon](assets/gfx__ui__backgrounds__ne_broken_banner_veteran.png) | 20 | Hagen of the Copper Rooks. Native Retired Soldier rolls/equipment; +2 Fatigue recovery each turn and −5 maximum Fatigue. Three personal chapters from day 20. Hire for 650 crowns, or 600 crowns and ten food. |
| [Restored Apprentice](../../mod/scripts/skills/backgrounds/ne_restored_apprentice_background.nut) | ![Restored Apprentice background icon](assets/gfx__ui__backgrounds__ne_restored_apprentice.png) | 14 | Otmar, recruited through Old Craft for 600 crowns after recognition, twenty days and two trust sources. Native Apprentice roll bounds gain +18 HP, −5 maximum Fatigue and −5 Initiative; +25% injury-receiving threshold. Stars: three HP, one Fatigue, two melee skill. Personal follow-up after seven service days. |
| [The Uncounted](../../mod/scripts/skills/backgrounds/ne_uncounted_background.nut) | ![The Uncounted background icon](assets/gfx__ui__backgrounds__ne_uncounted.png) | 30 | Konrad, offered after the House of the Third Witness. +1 maximum AP. Starts at level three: 68 HP, 100 maximum Fatigue, 60 Resolve, 115 Initiative, 65 melee skill, 40 ranged skill, 10 melee defense and five ranged defense. Stars: two Resolve, two melee skill, three melee defense. Optional recruitment; the helmet is a separate reward. |
| [The Ninth](../../mod/scripts/skills/backgrounds/ne_ninth_background.nut) | ![The Ninth background icon](assets/gfx__ui__backgrounds__ne_ninth.png) | Former wage retained | Permanent transformation of the existing level-one Court vessel. Keeps former wage/class and body, gains eight-donor inheritance, best stars and exactly two memories at levels four/eight. Eight Keep Watch and Lend a Heartbeat are detailed in the Court chapter. Never an ordinary hired or temporary summoned recruit. |

Corpse Carter follows the native Gravedigger, Tollboat Hand the Fisherman, and Disbanded Levy the Militia baseline. Their pools respect the corresponding native background's origin admission; Tollboat Hands are coastal. Existing brothers keep their background if recruitment is switched off.

The Cantor's reserve support and the Ropewalker's travel benefit are company capabilities, not learned perks. Duplicate providers do not stack. Otmar retains native apprenticeship lesson opportunities, including the supported martial, Anatomist and Oathtaker selectors. Konrad's +1 maximum AP and curated starting attributes are already a legendary recruitment reward; he does not receive the vessel's Court inheritance.

## Company life and personal stories

The Cantor can join after a roadside performance and later sing about worn boots, an unfinished song, names, refrains and the company's reputation. A surviving Cantor gives living company brothers **+0.15 mood after victory** or **+0.10 after defeat/retreat**, including reserves. Arena fights are excluded; the Deserters origin's waived retreat penalty receives no additional retreat relief. One current Ropewalker grants **+3% company world-map movement speed**, including from reserve, without stacking a second provider.

Three recruits have finite three-chapter lives. Follow-ups need the same living recruit, enough service and at least seven days since the previous stage. Paying for a sympathetic ending changes the story and its record; it does not secretly add another legendary stat package.

| Recruit | Hire | First follow-up | Finale and choices |
| --- | --- | --- | --- |
| Balthasar, Siege Sapper | 450 crowns, or 350 crowns and four tools | Ten service days; inspect with four tools, fund work with 120 crowns, or refuse | Thirty service days: brace the work for 100 crowns and six tools, prop it with two tools, or leave |
| Disgraced Bailiff | 350 crowns, or 400 to settle the dispute | Twelve service days; hear the account, contribute 90 crowns in restitution, or dismiss it | Thirty-five service days: fund witnesses for 150 crowns, have him testify without that funding, or let him decline |
| Hagen, Broken Banner Veteran | From day 20: 650 crowns, or 600 and ten food | Twelve service days; share eight food, ask for details, or end the discussion | Thirty-five service days: fund a 120-crown remembrance, keep the names privately, or put the pennon away |

Camp competitions, drinking, arguments, letters, medical care, wages and gifts use real current brothers and resources. Contests can depend on selected actors' attributes and a saved roll. Some violent routes injure or permanently kill participants; descriptive competitions are not separate tactical battles. The event appendix records every offered route and its authored costs/effects.

### Unequal pay and the hundred-day promise

A pay dispute requires at least eight brothers, six paid entries and a same-level comparison where the highest-paid eligible veteran earns more than twice another's pay. The comparison requires ten service days. The Paymaster follower and Manhunters origin exclude this dispute.

Negotiation offers 0%, 10%, 20% or 30% raises, with **15%, 45%, 80% or 100%** success respectively. The quoted roll and participants are saved. Raises become native flat wage adjustments, rounded upward from the affected wage basis. Failed negotiation grants the full **30% raise** and **−0.5 mood**, rather than dismissing the demand. Explicitly refusing the original demand makes the two named low-paid brothers leave and worsens the remaining company's mood; critical player/guest actors are protected from that departure selection.

Paying the optional company bonus costs **five days' current quoted pay**, rounded up, and leaves daily wages unchanged. It schedules another request after a **hundred-day promise**, requiring at least three retained members of the earlier cohort. At the later request, pay another bonus to renew that interval, grant a permanent 10% raise to end the arrangement, or refuse with the recorded mood consequence. This is a payment of crowns, not a new income source. The exact bill is shown before accepting.

## Traits and earned lessons

| Trait | Effect and source |
| --- | --- |
| Bladebound | +3 Resolve/+2 melee skill with the original master's original Ashen Oath, with Stories enabled; otherwise dormant |
| Oathscarred | −15 Resolve after failing the Ashen trial |
| Ruthless | +5 Resolve; can be acquired through the roadside robbery route |
| Unburdened | +3 Resolve after the relevant story resolution |
| Grave Quiet | +5 Resolve/−5 Initiative |
| Unquiet Sleep | −5 Resolve/−5 maximum Fatigue as a lasting story consequence |
| The Ninth | Identity of the Court transformation; its powers are described in that chapter, without an additional flat trait bonus |

**Shield Drill** reduces Knock Back's base Fatigue by **3**. **Bow Routine** reduces Aimed Shot's base Fatigue by **2**. The teacher needs Dossier's Veteran distinction; teacher and learner must be different living brothers with the corresponding native equipment and skill. Each learner can earn one of these techniques. Teaching opportunities share a three-day spacing. They require no perk point. Earned ownership remains when the technique switch temporarily disables its effect. Teaching provides Dossier's Teacher/Learned on the Road proof; three different students can qualify Camp Mentor.

Four other story lessons unlock **ordinary perk purchases**, rather than granting free perks. Finish the relevant accepted story outcome, then spend one normal perk point at the indicated row:

| Perk | Source | Perk row | Effect |
| --- | --- | --- | --- |
| Red Anatomy | The Red Book | 1 | +5% damage; injury-infliction threshold ×0.8; normal injury immunity remains |
| Close Measure | The Man Who Fenced the Rain | 4 | +5 melee skill/+5 melee defense with a one-handed melee weapon and empty offhand |
| The Last Lantern | The Bell Beneath the Earth | 1 | +15 Resolve adjacent to another living company brother; animals do not count |
| Banked Breath | Breath in the Black | 2 | +2 Fatigue recovery each turn/+5 maximum Fatigue |

The associated descriptive distinctions are The Red Reader, A Borrowed Measure, The Last Bell and The Breath Below. The Twice-Tested honor records the reflection-house victory and has no additional combat bonus. Descriptive honours and suggested titles are separate from the equipment or perk that supplies an effect.

## Beyond the Last Tale

This five-stage chapter follows discovery, investigation, commitment, finale and aftermath. A living brother needs all four non-arena Mythical landmark distinctions observed by Dossier: the Kraken, Monolith, Library and Ijirok achievements. A single brother must hold the qualifying set; different brothers' deeds are not pooled into one recipient.

Commitment binds the opportunity to the chosen brother. Rejecting the written ending completes the qualified Dossier Last Tale reward. Backing down abandons the reward while bringing him back alive. Losing that recipient closes the path for him; another actor cannot inherit a replayed payment. The chapter does not make him immortal. The resulting Apocryphal reward follows Dossier's selection and activation rules, documented in its own wiki.

## The Court of Nine

**Major spoilers:** this rite permanently sacrifices eight companions. Its first in-world offer leaves the full price uncertain. The documentation explains it here so players can choose whether to read it before committing.

From **day 100**, the company needs eight noncritical veterans of **level seven or higher**, each with at least **30 company days** and a recognized profession family. The later court requires mountain darkness and a **level-one vessel with no pending level-ups or earned level rolls**. The offer fixes the named participants. The veterans are selected by longest service, then level and stable identity; the eligible vessel is selected by Resolve, then service and identity. Make enough stash room for all eight veterans' equipment before accepting.

Acceptance permanently removes the eight veterans. They receive actual Fallen records and archived Court history, rather than counting as combat kills. Their equipment is recovered. The surviving vessel retains his identity, existing base body, wage and relevant social-class properties, but takes the background **The Ninth**.

For each of eight attributes, the vessel gains **floor(sum of the eight donors' trained attributes ÷ 20)**. The best talent stars across vessel and donors are retained, capped at three; they apply only to wholly unearned level rolls. This is not a transfer of every donor perk or item.

Exactly **two distinct donor memories** are selected, weighted by donor level, and awaken at **levels four and eight**. Two memories from the same profession family produce rank II; two different families produce rank I in each. The Ninth does **not** gain all four families automatically.

| Memory family | Rank I | Rank II |
| --- | --- | --- |
| War, Steel Remembers | +10% armor damage | +20% armor damage |
| Hunt, The Patient Hand | +5 ranged skill/+5 Initiative | +10 ranged skill/+10 Initiative |
| Labour, Hands That Never Rest | +2 Fatigue recovery | +4 Fatigue recovery |
| Counsel, Lessons by Firelight | +10% XP/+5 Resolve | +20% XP/+10 Resolve |

**Eight Keep Watch** halves the first genuine hostile attack to damage the Ninth's armor or HP each true turn. Misses and shield-only hits do not consume it. Ongoing damage bypasses it; waiting does not produce another free trigger.

**Lend a Heartbeat:** 3 AP, no Fatigue, once per battle. Pay **25 HP**, requiring more than 25 HP, to heal another visible company brother by up to 25 HP and relieve up to 25 accumulated Fatigue within two hexes. The full HP price is paid even if the recipient needs less. Normal visibility and the supported line between the brothers are required.

Leaving the rite is terminal and costs no sacrifice. After commitment, changing named participants, their equipment or progression cannot be used to replace the paid offering or reroll memories. An interrupted ritual retains completed consequences and does not replay uncertain effects.

## The House of the Third Witness

![The House of the Third Witness](assets/gfx__ui__events__ne_mirror_approach.png)

A unique hill court opens from **day 100**, with **eight to sixteen deployed ordinary brothers**, no active contract, escort, guest or temporary roster. Its encounter pits the deployed company against **two simultaneous enemy forces reflecting those brothers**.

Reflections copy mundane base attributes, current HP, appearance, equipment and supported native traits, perks, injuries and ordinary NE lessons. They do not inherit a brother's campaign identity, Dossier reward authority or magical item ownership. Legendary equipment uses supported ordinary substitutes. A reflected Last Yew retains its physical damage, condition and appearance, but becomes an ordinary War Bow with native range and native shots; it does not inherit the legendary reach or an artifact effect. Reflected equipment and animals produce no sellable copied loot or resurrectable reward bodies. Their ranged combat uses native NPC ammunition behavior. Your real brothers and their real pets retain normal consequences.

Victory records surviving participants and the descriptive **Against Twice Their Number** honor. Rewards are **the Third Face helmet** and the opportunity to recruit **Konrad, the Uncounted**, whose +1 maximum AP is a background ability. Konrad can be declined without erasing the separate helmet claim. If the roster or stash is full, rewards remain claimable later. Withdrawal is terminal and real casualties remain real.

## The Old Craft

![The travelling scholar of the Old Craft](assets/gfx__ui__events__ne_oldcraft_alchemist.png)

Old Craft is a standalone chapter involving the abandoned tollhouse, a roadside alchemist, the White Retort, recovered formulae and the Stillwater basin. It works without Dossier; when Dossier is present it can also record the accepted story outcomes. The schools are a dispute about knowledge and medicine, not a new spell system. There is no Last Form transformation in this release.

Road introductions require **six living ordinary brothers**, no active contract or escort, and a settled world map. The tollhouse lead can begin from **day 25**; the alchemist from **day 35**. Show him a Stater to gain recognition and the White Retort's location. Later work is finite and paid from the chapter's limited resources.

### Staters and recovered formulae

Staters belong to this chapter. They are not Tallies or a renewable general currency. There are at most **nine**:

| Source | Staters | Requirements |
| --- | --- | --- |
| Abandoned tollhouse | 1 | Keep the intact pale piece |
| First formula | 2 | Recognized; day 60 onward; recover the sealed text |
| Second formula | 2 | First formula delivered; day 85 onward; pay 750 crowns or provide 15 tools to open the cellar |
| Stillwater basin | 3 | Follow the basin lead; take loose pearls without killing the living shells |
| Later letter | 1 | Complete habitat work, then wait at least 30 days for its ecological follow-up |

At most **four Foundation bottle commissions** can be ordered, one pending at a time. The experimental commission is available once. Payment is made when commissioned; collection is due from the following day. A full stash delays delivery rather than manufacturing another bottle. The source and hidden result are fixed; reload and use refusal do not reroll an experiment.

### Foundation treatments

| Treatment | Staters | Crowns | Result and gate |
| --- | --- | --- | --- |
| Experiment | 2 | 2,000 | One concealed fixed result among Wholeness, Second Spring and Deep Renewal; recognized scholar |
| Wholeness | 2 | 2,500 | +10 permanent HP; heal current wounds and remove injuries, including permanent injuries; first formula delivered |
| Second Spring | 2 | 2,500 | +15 maximum Fatigue/+10 Initiative; remove Old, including its bonuses; second formula delivered |
| Deep Renewal | 3 | 3,500 | +20 HP/+10 maximum Fatigue; heal; second formula delivered |
| Great Restoration | 4 | 6,000 | +20 HP/+15 maximum Fatigue/+10 Initiative; heal, remove wounds and Old, remove supported Anatomist mutations; both formulae delivered, day 120 onward; one procedure |

Foundation body bonuses combine by the **maximum per attribute**, never repeated addition. Wholeness followed by Deep Renewal gives +20 HP, not +30. Second Spring followed by Great Restoration still gives +15 maximum Fatigue/+10 Initiative. The stronger HP benefit remains if a later treatment has a lower HP amount. An ineffective capped dose is refused without consuming a usable preparation. Great Restoration removes actual Anatomist mutation benefits as well as resetting their matching native mutation accounting; it does not leave those powers behind for free.

Great Restoration is performed on a selected eligible living ordinary brother at the Retort, not delivered as another portable bottle. The confirmation shows the selected subject and removed mutations. Treatment heals the body but does not erase lifetime company history. Ordinary Foundation bottles can be used only while the company is settled on the world map, not as tactical emergency healing.

### Stillwater, habitat and Pearlshell Plates

The basin contains living Great Pearlshells and loose pearls. The channel, host fish and old shells form a connected habitat. You can inspect the channel, seek the sage's help, and choose whether to fund restoration. Taking loose pearls is distinct from harming the colony.

Habitat work costs **1,000 crowns, 35 tools and 50 food**, or **500 crowns, 20 tools and 30 food** with the sage's assistance. It can be completed from the next day. Completion uncovers a naturally dead shell suitable for **Pearlshell Plates**, commissioned for **2,500 crowns** with stash room. The plate reward does not require killing a living Great Pearlshell. At least thirty days after habitat completion, the returned fish/larval signs and letter provide the final finite Stater. Assistance and conservation choices retain their own outcomes.

### Otmar and the scholar's other work

The **Restored Apprentice**, Otmar, may join for **600 crowns** after recognition, at least twenty days and **two trust sources**. Delivering each formula and assisting habitat work can supply trust. He requires roster room and a clear temporary roster. His personal camp follow-up can occur after seven service days. His restored body is a recruit's background and story, not a copy of the Great Restoration procedure for every brother.

The scholar also sells native antidotes and bandages at their base item values. This modest stock allows two purchases per twenty-day stock period and needs stash room. The Anatomists origin can discuss the schools and their differences without unlocking an additional spell or transformation system.

## Optional company and Exchange connections

With Company Profile, NE can read real company history and regional-company reports for its finite stories. Same Fire, Different Pay and the longer company arc use accepted, dated facts rather than replacing the company's simulation. Observed rival scenes keep foreign company identities separate from your brothers' identities. Delayed or absent providers leave the corresponding history-dependent route unavailable or use its authored independent outcome.

Returning the **survey book** can publish one company-once Tallies order for **two native bandages**, free to collect at an eligible broker meeting. It is a reserved parcel, not a grant of Tallies or an alteration to prices. The story remains satisfiable without the Exchange and cannot generate the parcel again by reopening a scene.

Timber-account, name-on-roll, defeated-banner, survey-book, posted-account, waystone and later-oath decisions each keep their own finite history. They can add acknowledgements, company records or later scenes appropriate to the actual choice. They do not silently award a new repeatable wallet, faction bonus or universal divine background.

## Every authored event

The following **101 production definitions** include individual stages of longer chapters. Minimum days and stage waits are earliest eligibility, not guaranteed firing dates. Actor requirements and recorded choices must still be valid when an option is accepted. Names such as “subject” below mean the brother selected for that occurrence. Full prose and alternative outcomes are linked from each entry.

### The Fallen Gallery

![The Fallen Gallery illustration](assets/gfx__ui__events__ne_013_sapper.png)

The labourers have built a little fence from the timber they mean to burn.

**Eligibility:** from day 15; once per campaign. on a road; during daylight; at least 1 living brother; your origin admits recruitment of Siege Sapper; within 3 world-map tiles of a settlement.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Hire (450 crowns). | 450 crowns | You count out 450 crowns. **-450 crowns; recruit Balthasar (siege sapper).** |
| Hire (350 crowns, 4 tools). | 350 crowns; 4 tools | Four tools go into the work. **-350 crowns; -4 tools; recruit Balthasar (siege sapper).** |
| Move on. | Current scene conditions | Balthasar puts his wedges down again. |

[Complete scene and alternatives](../../content/events/013_01_sapper_recruit.json)

### A Bad Measure

![A Bad Measure illustration](assets/gfx__ui__events__ne_013_sapper.png)

The visitor carries a broken brace beneath one arm.

**Eligibility:** from day 15; once per campaign. during daylight; at least 1 living brother. Requires a Siege Sapper; the same recruit, at least seven days after his previous personal chapter; at least 10 company days.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Examine it: 4 tools. | 4 tools | The joint takes four tools and most of the men's patience. **-4 tools.** |
| Pay 120 crowns. | 120 crowns | You put 120 crowns on the timber. **-120 crowns.** |
| Refuse payment. | Current scene conditions | You refuse payment. |

[Complete scene and alternatives](../../content/events/013_02_sapper_measure.json)

### The Last Wedge

![The Last Wedge illustration](assets/gfx__ui__events__ne_013_sapper.png)

A shelter roof has bowed low enough to rest on a loaded handcart.

**Eligibility:** from day 15; once per campaign. on a road; during daylight; at least 1 living brother. Requires a Siege Sapper; the same recruit, at least seven days after his previous personal chapter; at least 30 company days.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Repair (100 crowns, 6 tools). | 6 tools; 100 crowns | You spend six tools and 100 crowns. **-6 tools; -100 crowns.** |
| Prop it: 2 tools. | 2 tools | Two tools buy a sound foot for the prop. **-2 tools.** |
| Leave the repair. | Current scene conditions | The selected brother chalks the loose brace and makes the owner move the blankets. |

[Complete scene and alternatives](../../content/events/013_03_sapper_finale.json)

### Unbadged

![Unbadged illustration](assets/gfx__ui__events__ne_013_bailiff.png)

The woman has a traveller by the back of his coat.

**Eligibility:** from day 12; once per campaign. during daylight; at least 1 living brother; your origin admits recruitment of Disgraced Bailiff; within 3 world-map tiles of a settlement.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Hire (350 crowns). | 350 crowns | You pay Matthes 350 crowns. **-350 crowns; recruit Matthes (disgraced bailiff).** |
| Settle and hire (400 crowns). | 400 crowns | The woman receives 100 crowns. **-400 crowns; recruit Matthes (disgraced bailiff).** |
| Move on. | Current scene conditions | Matthes calls after you that he knows how to handle difficult people. |

[Complete scene and alternatives](../../content/events/013_04_bailiff_hire.json)

### A Man He Arrested

![A Man He Arrested illustration](assets/gfx__ui__events__ne_013_bailiff.png)

A cooper comes to camp with a length of wrist binding.

**Eligibility:** from day 12; once per campaign. during daylight; at least 1 living brother. Requires a Disgraced Bailiff; the same recruit, at least seven days after his previous personal chapter; at least 12 company days.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Hear both accounts. | Current scene conditions | You ask the selected brother whether he actually saw a blow. |
| Pay 90 crowns. | 90 crowns | The cooper counts the ninety crowns on the barrel. **-90 crowns.** |
| Send him away. | Current scene conditions | You send the visitor away. |

[Complete scene and alternatives](../../content/events/013_05_bailiff_accuse.json)

### Witness Without a Seal

![Witness Without a Seal illustration](assets/gfx__ui__events__ne_013_bailiff.png)

The messenger brings paper, a pen and instructions to wait.

**Eligibility:** from day 12; once per campaign. during daylight; at least 1 living brother. Requires a Disgraced Bailiff; the same recruit, at least seven days after his previous personal chapter; at least 35 company days.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Testify; pay 150 crowns. | 150 crowns | You pay 150 crowns towards the witnesses' costs. **-150 crowns; +0.2 mood for the selected brother.** |
| Give the statement. | Current scene conditions | The selected brother writes slowly. |
| Decline to testify. | Current scene conditions | The selected brother lays the pen down. |

[Complete scene and alternatives](../../content/events/013_06_bailiff_finale.json)

### The Banner in the Sack

![The Banner in the Sack illustration](assets/gfx__ui__events__ne_013_veteran.png)

The cloth comes out of the sack wrapped around a kettle hook.

**Eligibility:** from day 20; once per campaign. on a road; during daylight; at least 1 living brother; your origin admits recruitment of Broken Banner Veteran.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Hire Hagen (650 crowns). | 650 crowns | You pay 650 crowns and tell Hagen where to march. **-650 crowns; recruit Hagen (broken banner veteran).** |
| Hire Hagen (600 crowns, 10 provisions). | 600 crowns; 10 food | Hagen accepts 600 crowns and ten provisions. **-600 crowns; -10 food; recruit Hagen (broken banner veteran).** |
| Move on. | Current scene conditions | Hagen wraps the kettle hook separately this time. |

[Complete scene and alternatives](../../content/events/013_07_veteran_hire.json)

### A Place in the Rear

![A Place in the Rear illustration](assets/gfx__ui__events__ne_013_veteran.png)

The visitor recognizes the copper bird before he recognizes the selected brother.

**Eligibility:** from day 20; once per campaign. at night; at least 1 living brother. Requires a Broken Banner Veteran; the same recruit, at least seven days after his previous personal chapter; at least 12 company days.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Hear them: 8 food. | 8 food | You share eight food. **-8 food.** |
| Ask what they saw. | Current scene conditions | You have each man say where he stood when the cart broke. |
| End the argument. | Current scene conditions | You end the argument before the map in the dust becomes a second battlefield. |

[Complete scene and alternatives](../../content/events/013_08_veteran_rear.json)

### The Names at Supper

![The Names at Supper illustration](assets/gfx__ui__events__ne_013_veteran.png)

The selected brother has brought the pennon out without its sack.

**Eligibility:** from day 20; once per campaign. at night; at least 1 living brother. Requires a Broken Banner Veteran; the same recruit, at least seven days after his previous personal chapter; at least 35 company days.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Remember them (120 crowns). | 120 crowns | You spend 120 crowns on the supper. **-120 crowns; +0.2 mood for the selected brother.** |
| Keep the names. | Current scene conditions | You sit with the selected brother while he puts the list in order. |
| Put it away. | Current scene conditions | The selected brother folds the pennon along its worn creases. |

[Complete scene and alternatives](../../content/events/013_09_veteran_finale.json)

### Names Under the Banner

![Names Under the Banner illustration](assets/gfx__ui__events__ne_081_new_banner.png)

"the visiting captain, of the visiting company." The captain gives his name before offering a place beside the fire.

**Eligibility:** from day 10; once per campaign. in the evening; at least 1 living brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Sit and listen. | Current scene conditions | You sit. |
| Share 6 food. | 6 food | Your six food go to the pot. **-6 food.** |
| Exchange names. Move on. | Current scene conditions | You give your name and thank the visiting captain for the place. |

[Complete scene and alternatives](../../content/events/013_10_company_intro.json)

### The Empty Place

![The Empty Place illustration](assets/gfx__ui__events__ne_081_new_banner.png)

The banner is the same.

**Eligibility:** from day 10; once per campaign. in the evening; at least 1 living brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Hear his account. | Current scene conditions | You let the visiting captain finish before asking your questions. |
| Share our experience. | Current scene conditions | The company experience the visiting captain asks about a part you passed over. |
| Leave it alone. | Current scene conditions | You wish the visiting captain well and step clear of the harness. |

[Complete scene and alternatives](../../content/events/013_11_company_change.json)

### What Remains of the Company

![What Remains of the Company illustration](assets/gfx__ui__events__ne_road_letter.png)

A brother has been reading the newest report with his bowl balanced on one knee.

**Eligibility:** from day 10; once per campaign. at least 1 living brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Keep the report. | Current scene conditions | The company final account Your brother copies the date and source beneath the company name. |
| Keep the names. | Current scene conditions | The company final names Someone asks about the cook. |
| Let it pass. | Current scene conditions | You give the report back. |

[Complete scene and alternatives](../../content/events/013_12_company_end.json)

### The Stranger by the Road

![The Stranger by the Road illustration](assets/gfx__ui__events__ne_stranger.png)

A traveller sits on a stone beside the road, one boot off and a strip of filthy cloth tied around his calf.

**Eligibility:** once per campaign; from day 2; while world time is running; while travelling; living company present; unavailable to the manhunters origin. Requires a brother without ruthless.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Help him. Spend 2 medicine and recruit him. | 2 medicine; a free roster place | You have the old binding cut away and spend two medicine cleaning and dressing the wound. **−2 medicine; recruit Anselm (roadside stranger).** |
| Rob him. Take 150 crowns. | the robber is available | Your man takes the traveller's purse while its owner struggles to stand. **+150 crowns; the robber gains ruthless.** |
| Leave him and continue travelling. | Current scene conditions | You order the company on. |

[Complete scene and alternatives](../../content/events/01_stranger.json)

### A Coin for the Ferryman

![A Coin for the Ferryman illustration](assets/gfx__ui__events__ne_ferryman.png)

The man you carried from the field sits beyond the firelight, turning a broken buckle in his fingers. He says he remembers the dirt against his teeth, and nothing after it. 'Coming back,' he asks, 'does that mean I owe you another death?'

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; the required deed has been recorded. Dossier records the selected brother's survival deed. Requires the brother with the recorded deed, and 2 distinct brothers who meet this condition: a different company witness.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Give him sixty crowns. Spend them while you are alive. | 60 crowns | You put a purse beside him. He counts it twice, then closes his hand around the broken buckle. By morning he has joined the others at the fire. He does not call the money a reward. **−60 crowns; +0.5 mood for the brother.** |
| Sit down. Tell me what you remember. | Current scene conditions | You sit until the fire settles into ash. His account is neither brave nor orderly. You do not tidy it for him. When he runs out of words, he puts the buckle away and asks which road you will take tomorrow. **+0.2 mood for the brother.** |
| Let the men hear how you came back. | Current scene conditions | You bring him to the fire and make a tale of his return. The older hands listen closely. He answers the questions, but the broken buckle disappears into his pocket. Later he sits beyond the light again. **-0.2 mood for the brother; +0.15 mood for the witness one; +0.15 mood for the witness two.** |

[Complete scene and alternatives](../../content/events/04_ferryman.json)

### The Cost of Applause

![The Cost of Applause illustration](assets/gfx__ui__events__ne_applause.png)

An arena promoter catches up with you outside the city. He recognizes your champion and offers a purse for an appearance at a sale. The captive beside him is bound for the sand. 'A familiar face reassures the buyers,' he says. Your man waits for your answer.

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; unavailable to the manhunters origin; the required deed has been recorded. Dossier records the selected brother's arena deed. Requires the brother with the recorded deed.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Take the appearance fee. One hundred crowns. | Current scene conditions | The promoter places your champion beside the captive and raises his voice. The buyers recognize the face from the arena. You leave with the purse. Your man says nothing until the city is behind you, then asks whether his name is part of his wages too. **+100 crowns; -0.35 mood for the brother.** |
| Buy the captive's freedom. Spend one hundred and twenty crowns. | 120 crowns | The promoter complains until the money reaches his hand. Your champion cuts the binding himself. The freed captive leaves without an oath, a weapon or a place in your ranks. Your man watches until the road bends out of sight. **−120 crowns; +0.5 mood for the brother.** |
| He fights for us. Find another ornament. | Current scene conditions | You send the promoter away with his purse still tied. Your champion falls into step beside you. Whatever else his work costs, you have left his name to him. **+0.15 mood for the brother.** |

[Complete scene and alternatives](../../content/events/05_applause.json)

### A Hundred Fires

![A Hundred Fires illustration](assets/gfx__ui__events__ne_hundred_fires.png)

One of the old hands shows you a strip of wood crowded with knife marks. He has counted roughly a hundred days since hiring on. 'I meant to stay until the next payday,' he says. He turns the strip over. There is still room on the back.

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; the required deed has been recorded. Dossier records the selected brother's service deed. Requires the brother with the recorded deed, and 2 distinct brothers who meet this condition: a different company witness.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Sixty crowns for supper. Let the old hands sit together. | 60 crowns | You pay for a better supper and leave the old hands to themselves. They argue over distances, paydays and boots that fell apart too soon. Your veteran cuts another mark into the wood before putting it away. **−60 crowns; +0.35 mood for the brother; +0.15 mood for the witness one; +0.15 mood for the witness two.** |
| Thirty crowns. You have earned something of your own. | 30 crowns | You count thirty crowns into his hand. He puts them in a different pocket from his wages. 'Until the next payday, then,' he says, and finds a place in the marching line. **−30 crowns; +0.5 mood for the brother.** |
| Another payday, then. Keep marching. | Current scene conditions | You tell him to keep his tally if it pleases him. He slips the wood under his belt and follows. The marks on its back will look much like those on the front. **-0.15 mood for the brother.** |

[Complete scene and alternatives](../../content/events/06_hundred_fires.json)

### A Stitch Left Open

![A Stitch Left Open illustration](assets/gfx__ui__events__ne_stitch_left_open.png)

A brother has opened the seam of his cuff again. Since taking his first life he has picked out every dark thread, leaving a hole large enough for two fingers. He asks whether a stain counts as company equipment. The needle waits on his knee.

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; the required deed has been recorded. Dossier records the selected brother's first kill deed. Requires the brother with the recorded deed.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Twenty crowns. Let a tailor deal with the cloth. | 20 crowns | You pay a passing needle-worker to patch the cuff. She asks whether the cloth or the man is more worn out. Your brother offers his sleeve without answering. The patch is a poor match, but he leaves its stitches alone. **−20 crowns; +0.2 mood for the brother.** |
| Give me the needle. Hold the cloth. | Current scene conditions | You sit beside him and make a clumsy beginning. He takes the needle back before you stitch the sleeve shut. Between the two of you the hole becomes a patch. Neither of you finds much to say about the stain. **+0.1 mood for the brother.** |
| It is cloth. Mend it and stop wasting thread. | Current scene conditions | He knots the seam tightly and snaps off the thread with his teeth. The cuff is closed. When you pass him later, his fingers are picking at the knot instead. **-0.15 mood for the brother.** |

[Complete scene and alternatives](../../content/events/07_stitch_left_open.json)

### Count the Packs

![Count the Packs illustration](assets/gfx__ui__events__ne_count_the_packs.png)

A brother lays out three escape bundles: spare straps, dry cloth, scraps he calls indispensable. He has withdrawn with the company often enough to dislike leaving anything behind. His largest bundle is already tied to another man's pack. That man asks when his back became company property.

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; the required deed has been recorded; the witness one is available. Dossier records the selected brother's withdrawals deed. Requires the brother with the recorded deed, and a different company witness.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Twenty-five crowns for proper straps. Carry your own insurance. | 25 crowns | You buy sound straps and make the owner carry his bundles. He spends the evening pulling every knot tight. The other man watches with a satisfaction he makes no effort to conceal. Nothing has become lighter, but the weight has found its owner. **−25 crowns; +0.25 mood for the brother; +0.1 mood for the witness one.** |
| Lay them out. We will decide what is worth carrying. | Current scene conditions | You make both men unpack the bundles. **+0.1 mood for the brother; +0.1 mood for the witness one.** |
| One pack each. Leave the duplicates. | Current scene conditions | The other man drops the spare bundle at your feet before the order is finished. Its owner picks through it one last time, choosing a length of rope to keep. He coils it around his wrist rather than asking anyone else to carry it. **-0.2 mood for the brother; +0.15 mood for the witness one.** |

[Complete scene and alternatives](../../content/events/08_count_the_packs.json)

### The Name Behind the Boast

![The Name Behind the Boast illustration](assets/gfx__ui__events__ne_name_behind_the_boast.png)

At the fire, a brother's victory over a champion has improved in the telling. The opponent has grown another foot and the fight has lost every helping hand. The man who struck the killing blow interrupts to give the champion's name. 'If you are putting it in the account, captain, put the name in too.'

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; the required deed has been recorded. Dossier records the selected brother's champion deed. Requires the brother with the recorded deed, and a different company witness.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| His name, and how it happened. Nothing taller. | Current scene conditions | You put down an honest account. The helping hands remain in it, and so does the name of the opponent. Your champion reads the line twice. The storyteller complains that accuracy is a poor way to end an evening. **+0.2 mood for the brother.** |
| Give the men a story worth hearing. | Current scene conditions | You allow the larger opponent and the lonely hero. The men enjoy the account immensely. The brother who did the killing says the champion's name once more, then lets the shouting cover it. **-0.2 mood for the brother; +0.15 mood for the witness one.** |
| Leave the account. We were there. | Current scene conditions | You close the account before either version becomes ink. The brother sits back down. Someone begins another tale, and for once its hero is not required to approve it. **+0.05 mood for the brother.** |

[Complete scene and alternatives](../../content/events/09_name_behind_the_boast.json)

### The Dry Blanket

![The Dry Blanket illustration](assets/gfx__ui__events__ne_dry_blanket.png)

A veteran has taken the driest blanket without consulting anyone. A newcomer, still learning which boots belong to which men, asks what entitled him to it. 'You could count the battles,' the veteran says. The newcomer turns the wet edge of his own blanket towards the fire. 'Will that dry this one?'

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; the required deed has been recorded; the newcomer is available. Dossier records the selected brother's veteran deed. Requires the brother with the recorded deed, and a newer brother to hear the account.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| He has earned first choice. That does not make your blanket any drier. | Current scene conditions | The veteran folds the dry blanket over his knees. The newcomer finds another place by the fire, where he can hold his wet one without hearing more arithmetic. Your old hand thanks you. The other man does not ask what you think he will have earned tomorrow. **+0.15 mood for the brother; -0.15 mood for the newcomer.** |
| Share the dry bedding. You both need to sleep. | Current scene conditions | You spread both blankets beside the fire and make the men divide the dry bedding. The veteran says the next recruit will be asking for his boots. The newcomer says he would prefer boots without another man's feet in them. Neither receives all he wanted. **-0.15 mood for the brother; +0.2 mood for the newcomer.** |
| Twenty-five crowns. Buy another blanket before you start a war. | 25 crowns | You pay for another blanket and hand it to the newcomer. The veteran keeps his own. Both men inspect the new cloth for damp as though it were enemy steel. It passes. The company has survived another expensive peace. **−25 crowns; +0.1 mood for the brother; +0.25 mood for the newcomer.** |

[Complete scene and alternatives](../../content/events/10_dry_blanket.json)

### Water in the Basin

![Water in the Basin illustration](assets/gfx__ui__events__ne_water_in_the_basin.png)

A brother who survived the victorious fight with the Kraken stops before the washbasin. He asks for a cloth instead. Someone points out that the water is shallow. 'Then you put your face in it,' he says. The basin reflects nothing worse than a tired man and the sky, but he will not lean over it.

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; the required deed has been recorded. Dossier records the selected brother's kraken deed. Requires the brother with the recorded deed, and a different company witness.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Thirty crowns for a bucket and clean cloths. Let him wash his way. | 30 crowns | You buy a sound bucket and cloths, and he sets them where he can reach without leaning over the water. By morning the dirt has come off. He thanks you for the cloths rather than explaining the basin. You accept the difference. **−30 crowns; +0.25 mood for the brother.** |
| Pass the cloth. There is enough dirt for two. | Current scene conditions | You sit with him and take turns wringing out the cloth. He watches your hands until he can stop doing so. When the water is filthy enough to reflect nothing, he empties it on the ground himself. **+0.1 mood for the brother.** |
| The men are watching. Show them there is nothing in it. | Current scene conditions | You call the men over and tip the basin to show its harmless depth. A few laugh with relief. Your brother waits for them to leave, then asks whether the lesson is finished. His face is still dirty. **-0.2 mood for the brother; +0.05 mood for the witness one.** |

[Complete scene and alternatives](../../content/events/11_water_in_the_basin.json)

### Tools for the Dead

![Tools for the Dead illustration](assets/gfx__ui__events__ne_tools_for_the_dead.png)

A burial cart stands beside the road. Its owner wants to discuss your dead. One of the company, who has fought enough things that ought to have stayed buried, asks whether he can handle the living as well. The carter turns his shovel over. 'The living complain more. Seventy-five crowns, and I will try.'

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; the witness is available; your origin admits the corpse carter background. Requires an eligible brother who witnessed the recruitment.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Seventy-five crowns. Take work among the living. | 75 crowns; a free roster place | The carter secures his tools and joins your column. He asks which tent is his, then whether the occupants are breathing. The experienced brother assures him that most of them are. He introduces himself as Gerwin. **−75 crowns; recruit Gerwin (corpse carter).** |
| Give him two medicine. The road will have work for him. | 2 medicine | He accepts the medicine for the men who still come out of his cart alive. He does not join the company, but says he will remember the help. **−2 medicine.** |
| We have enough men and enough graves. | Current scene conditions | The carter nods as though these are quantities that should never be confused. He draws the cart aside and lets the company pass. |

[Complete scene and alternatives](../../content/events/12_tools_for_the_dead.json)

### The Broken Ferry

![The Broken Ferry illustration](assets/gfx__ui__events__ne_broken_ferry.png)

Near a coastal settlement, a man sits on the wreck of a small tollboat. His creditor has taken the sound wood. 'The rotten parts are mine,' he says, lifting a broken oar. He offers strong arms for ninety crowns to clear what remains of the debt.

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; near the coast; your origin admits the tollboat hand background.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Ninety crowns. Carry our loads instead. | 90 crowns; a free roster place | You pay the last debt and the boat hand picks up his bundle. He leaves the broken oar where it lies. Bertram says he can manage ropes, shields and men who insist they weigh less than they do. **−90 crowns; recruit Bertram (tollboat hand).** |
| Twenty crowns towards the debt. Find another boat. | 20 crowns | He counts the twenty crowns once, and again as if they might become a hull. They do not. He thanks you anyway, and remains by the landing. **−20 crowns.** |
| We cannot carry every man ashore. | Current scene conditions | He says this is what his passengers used to tell him about their fares. The company leaves him to the remains of his boat. |

[Complete scene and alternatives](../../content/events/13_broken_ferry.json)

### The Wrong Colours

![The Wrong Colours illustration](assets/gfx__ui__events__ne_wrong_colours.png)

A former levy man asks to join the company. A brother with military experience stops to inspect his faded tabard. Neither man agrees about which colours it once bore. The stranger says he stood where he was told and was sent home without pay. He offers that much of his account without asking you to believe the rest.

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; the witness is available; your origin admits the disbanded levy background. Requires an eligible brother who witnessed the recruitment.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| One hundred and ten crowns. Our pay has no colours. | 110 crowns; a free roster place | The man accepts the terms. Your old soldier tests his shield stance instead of his memory, and finds less to quarrel with. Eberhard joins under the name he gives you. His old lord and old allegiance remain his account alone. **−110 crowns; recruit Eberhard (disbanded levy).** |
| Ten crowns to reach home. Keep the old colours there. | 10 crowns | The stranger folds his tabard and accepts the fare. The military brother watches him leave, still unconvinced. You bought him a road home, not an explanation. **−10 crowns.** |
| We have no place for him. | Current scene conditions | He knots the faded cloth around his bundle and walks on. Your brother starts another explanation of the colours. You let the road interrupt him. |

[Complete scene and alternatives](../../content/events/14_wrong_colours.json)

### The Shield and the Door

![The Shield and the Door illustration](assets/gfx__ui__events__ne_shield_and_door.png)

The practice door hits the ground for the third time.

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; the teacher is available; the learner is available; a qualified teacher and a different learner. Requires a qualified veteran teacher, and a different equipped learner.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Pay 150 crowns. Let him finish the lesson. | 150 crowns | You pay 150 crowns. **−150 crowns; learn shield drill.** |
| End the lesson. We have miles to make. | Current scene conditions | You call the men back to their packs. |

[Complete scene and alternatives](../../content/events/15_shield_and_door.json)

### Ten Breaths Before the Shot

![Ten Breaths Before the Shot illustration](assets/gfx__ui__events__ne_ten_breaths_before_shot.png)

The teacher watches the learner loose a practice arrow, then asks him to draw again.

**Eligibility:** once per campaign; while world time is running; while travelling; living company present; the teacher is available; the learner is available; a qualified teacher and a different learner. Requires a qualified veteran teacher, and a different equipped learner.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Pay 150 crowns. Let him finish the lesson. | 150 crowns | The teacher makes the learner repeat the draw until the corrections stop coming. **−150 crowns; learn bow routine.** |
| End the lesson. We have miles to make. | Current scene conditions | The learner retrieves the practice arrow while the teacher covers the bowstring against the weather. There will be no full lesson today. The instructor makes him lower his shoulder once before letting him return to the column. |

[Complete scene and alternatives](../../content/events/16_ten_breaths_before_shot.json)

### A Blade Above the Clouds

![A Blade Above the Clouds illustration](assets/gfx__ui__events__ne_ashen_oath_rumor.png)

The travelling historian carries his books in a grain sack.

**Eligibility:** while world time is running; while travelling; living company present. beginning from day 10.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Pursue the account. | Current scene conditions | You keep the copy and its uncertain directions. The historian asks that, if the blade is found, someone remember how the water sounded. |
| Leave old iron where it lies. | Current scene conditions | He folds the map without arguing. At the fire a brother says a sword left in a stone was probably left there for a reason. Another says that is true of most things worth taking. |

[Complete scene and alternatives](../../content/events/30_ashen_oath_discovery.json)

### The Ashen Oath

![The Ashen Oath illustration](assets/gfx__ui__events__ne_ashen_oath_stone.png)

The stone stands where a thin spring comes out of the mountain.

**Eligibility:** while world time is running; while travelling; living company present. the trial chapter of Ashen Oath, at least 1 day after the previous stage. Requires 3 distinct brothers who meet this condition: one of the three offered sword candidates.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| The first candidate will draw the sword. | Current scene conditions | The first candidate rubs the damp from his palm and steps over the channel. He puts one hand on the grip, then the other. Behind him the advice stops. He tests where his feet will hold before taking the weight. |
| The second candidate will draw the sword. | Current scene conditions | The second candidate asks the nearest man to stand clear of the channel. He studies the worn hilt once more, closes his hand around it and sets his boots. The spring runs over the toe of one without drawing his attention. |
| The third candidate will draw the sword. | Current scene conditions | The third candidate hands his loose kit to a companion. A buckle rattles; somebody stills it. He takes the grip and looks at you once before turning his whole attention to the blade. |
| Leave the sword for now. | Current scene conditions | The company marks the path and can return. |

The trial shows which brothers are ready. A failed attempt permanently costs 15 Resolve.

[Complete scene and alternatives](../../content/events/33_ashen_oath_trial.json)

### Beyond the Last Tale

![Beyond the Last Tale illustration](assets/gfx__ui__events__ne_hundred_fires.png)

The old man has made himself a desk of a milestone.

**Eligibility:** while world time is running; while travelling; living company present. beginning from day 0.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Follow the account. | Current scene conditions | You reach for the page. |
| We will return to this. | Current scene conditions | You leave the paper beneath its stones. |

[Complete scene and alternatives](../../content/events/40_last_tale_discovery.json)

### Beyond the Last Tale

![Beyond the Last Tale illustration](assets/gfx__ui__events__ne_hundred_fires.png)

The mark on the back of the page brings you to a ruined counting house.

**Eligibility:** while world time is running; while travelling; living company present. the investigation chapter of Last Tale, at least 1 day after the previous stage.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Follow the impossible ink. | Current scene conditions | You hold the old book open while a brother checks the doorway. |
| Leave the account unanswered. | Current scene conditions | You close the book and put the loose page inside it. |

[Complete scene and alternatives](../../content/events/41_last_tale_investigation.json)

### Beyond the Last Tale

![Beyond the Last Tale illustration](assets/gfx__ui__events__ne_hundred_fires.png)

The table is too small for the room.

**Eligibility:** while world time is running; while travelling; living company present. the commitment chapter of Last Tale, at least 0 days after the previous stage. Requires 3 distinct brothers who meet this condition: one of the qualified Last Tale candidates.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Take the page, the first candidate. | the first candidate is available | The first candidate sits down. |
| Take the page, the second candidate. | the second candidate is available | The second candidate sits down. |
| Take the page, the third candidate. | the third candidate is available | The third candidate sits down. |
| Nobody sits here today. | Current scene conditions | You leave the chair empty. The chronicler places the quill across the clean page. He makes no mark as the men file out. One brother asks whether the old man will be here when you return. You tell him to keep walking. For now, no name has been given. |

[Complete scene and alternatives](../../content/events/42_last_tale_commitment.json)

### Beyond the Last Tale

![Beyond the Last Tale illustration](assets/gfx__ui__events__ne_hundred_fires.png)

The room is gone.

**Eligibility:** while world time is running; while travelling; living company present. the finale chapter of Last Tale, at least 1 day after the previous stage. Requires the chosen story recipient.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Reject the written ending. | Current scene conditions | He takes the step. |
| Back down and close the account. | Current scene conditions | You call him back. |

[Complete scene and alternatives](../../content/events/43_last_tale_finale.json)

### Beyond the Last Tale

![Beyond the Last Tale illustration](assets/gfx__ui__events__ne_hundred_fires.png)

A loose sheet blows against the baggage wheel.

**Eligibility:** while world time is running; while travelling; living company present. the one-time aftermath of Last Tale, at least 14 days after the previous stage.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Remember what happened. | Current scene conditions | You write what the company did, without giving the old man another ending to improve. |

[Complete scene and alternatives](../../content/events/44_last_tale_aftermath.json)

### A Rubbing of Nine Chairs

![A Rubbing of Nine Chairs illustration](assets/gfx__ui__events__ne_ninth_rumor.png)

The pilgrim has worn through his boots, but the paper inside his coat is dry.

**Eligibility:** while world time is running; while travelling; living company present. beginning from day 0.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Keep the rubbing. We will see the place. | Current scene conditions | You fold the paper along its old creases. |
| Burn it. We have work enough among the living. | Current scene conditions | The chairs curl inward as the paper blackens. A veteran watches until the ninth place is gone, then asks whether the kettle is ready. By morning ordinary troubles have resumed their proper size. Every voice answers the roll. |

[Complete scene and alternatives](../../content/events/50_ninth_rumor.json)

### The Court of Nine

![The Court of Nine illustration](assets/gfx__ui__events__ne_ninth_court.png)

The mountain path ends in a ring of stone seats.

**Eligibility:** while world time is running; while travelling; living company present. the court chapter of Ninth Seat, at least 3 days after the previous stage.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Begin the rite. All eight may be lost. | Current scene conditions | They sit. |
| Get up. We are leaving. | Current scene conditions | Nobody argues. |

[Complete scene and alternatives](../../content/events/51_ninth_court.json)

### Shirts on the Far Bank

![Shirts on the Far Bank illustration](assets/gfx__ui__events__ne_road_swim.png)

Someone has thrown a shirt across the water.

**Eligibility:** from day 10; at least 30 days between repeats; at most 3 occurrences per campaign. near water; during daylight; at least 3 living brothers. Requires 3 distinct brothers who meet this condition: a brother at 80% HP or more with no temporary/semi-permanent injury.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Thirty crowns for a proper race. Put a rope downstream. | 30 crowns | Two men take a rope downstream while the swimmers agree on the finish tree. |
| Ten crowns for a race. I will judge from dry land. | 10 crowns | The purse is small enough to keep the arguments friendly. **-10 crowns; +0.4 mood for the winner; +0.1 mood for the first brother.** |
| Dress yourselves. We have miles to make. | Current scene conditions | The shirt's owner is allowed to retrieve it, which takes longer than the proposed race would have done. **-0.1 mood for the first brother.** |
| My money is on the first brother. | 30 crowns | The swimmers take their places. |
| My money is on the second brother. | 30 crowns | The swimmers take their places. |
| My money is on the third brother. | 30 crowns | The swimmers take their places. |
| I favour keeping my purse. End the contest. | Current scene conditions | You call an end before anyone enters the water. There are complaints, but no man has yet earned a prize and no money changes hands. The lucky helmet returns to its usual employment. |

[Complete scene and alternatives](../../content/events/60_swim.json)

### King of the Stone

![King of the Stone illustration](assets/gfx__ui__events__ne_road_stone.png)

A boulder beside the mountain track has become the subject of considerable military discussion.

**Eligibility:** from day 10; at least 35 days between repeats; at most 3 occurrences per campaign. in the mountains; at least 3 living brothers. Requires 3 distinct brothers who meet this condition: a brother at 80% HP or more with no temporary/semi-permanent injury.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Twenty crowns for a clean lift. No rolling it downhill. | 20 crowns | A flat patch is cleared. The men inspect each other's hands with the gravity usually reserved for inspecting horses. The stone has no preference, which has already made it the most impartial judge in the company. Choose whose attempt you will encourage. |
| Put your backs into it together. | Current scene conditions | Three pairs of hands find purchase while the rest of the company supply advice. **+0.15 company mood.** |
| Leave it where the gods put it. | Current scene conditions | Your judgement is received with great disappointment and immediate relief. |
| The first brother, show us a clean lift. | 20 crowns | He takes his place. |
| The second brother, show us a clean lift. | 20 crowns | He takes his place. |
| The third brother, show us a clean lift. | 20 crowns | He takes his place. |
| Enough. Save your hands for weapons. | Current scene conditions | The prize is withdrawn before anyone lifts. Grumbling serves the men as a warm-up for carrying their own equipment uphill. The boulder retains its title. |

[Complete scene and alternatives](../../content/events/61_stone.json)

### The Last Onion

![The Last Onion illustration](assets/gfx__ui__events__ne_road_onion.png)

The first brother holds an onion between finger and thumb as though examining a pearl.

**Eligibility:** from day 10; at least 25 days between repeats; at most 3 occurrences per campaign. at least 3 living brothers; 8 food. Requires a brother below full HP, and 2 distinct brothers who meet this condition: a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Use eight provisions. Chop the onion into the common pot. | 8 food | The knife changes hands several times before you assign one man to the work. **-8 food; +0.2 company mood.** |
| Use four provisions for a good bowl for the wounded. | Current scene conditions | The onion goes into a small pot with the best of the ration. **-4 food; +0.4 mood for the wounded.** |
| Store it. We have a longer road than we have food. | Current scene conditions | The onion returns to the baggage under more careful guard than several valuable weapons. **-0.15 mood for the first brother.** |

[Complete scene and alternatives](../../content/events/62_onion.json)

### A Copper on the Post

![A Copper on the Post illustration](assets/gfx__ui__events__ne_road_copper.png)

A copper has been nailed to a fencepost.

**Eligibility:** from day 10; at least 30 days between repeats; at most 3 occurrences per campaign. in open country; during daylight; at least 3 living brothers; 5 ammunition. Requires 3 distinct brothers who meet this condition: a brother at 80% HP or more with no temporary/semi-permanent injury.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Five ammunition for a proper contest. | 5 ammunition | The post is measured, the distance agreed, and the spectators placed well behind the shooters. The copper has acquired more scratches than value. Three brothers step forward; you may back one of them or simply watch the shooting. |
| Spend five ammunition. Let them practise without wagers. | 5 ammunition | The competition becomes a patient exercise in aim and recovery. **-5 ammo; +0.3 mood for the winner.** |
| Collect the arrows. The post has surrendered. | Current scene conditions | The men search the grass. |
| The first brother, take your place. | 5 ammunition | He takes the marked line. |
| The second brother, take your place. | 5 ammunition | He takes the marked line. |
| The third brother, take your place. | 5 ammunition | He takes the marked line. |
| I will watch without backing anyone. | 5 ammunition | You keep your judgement until the final shot. the winner earns the bent copper. The spectators claim to have favoured him all along, although several have just changed sides of the post. **-5 ammo; +0.4 mood for the winner.** |
| Save the ammunition. | Current scene conditions | The marked line is scuffed away. The post remains undefeated until a spectator removes the coin with a knife, a technique the shooters refuse to recognise. |

[Complete scene and alternatives](../../content/events/63_copper.json)

### A Verse Too Many

![A Verse Too Many illustration](assets/gfx__ui__events__ne_road_verse.png)

The marching song has acquired a new verse.

**Eligibility:** from day 10; at least 35 days between repeats; at most 2 occurrences per campaign. on a road; at least 3 living brothers. Requires 2 distinct brothers who meet this condition: a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Sing it properly. I want to know what my purse did. | Current scene conditions | The verse is sung. **+0.2 company mood.** |
| A song deserves an answer. | Current scene conditions | You give them a verse concerning a mercenary whose courage was so great that it had to be carried in a second pair of breeches. |
| Give us an old song. Something worth remembering. | Current scene conditions | The second brother starts a quieter tune. **+0.1 company mood.** |

[Complete scene and alternatives](../../content/events/64_verse.json)

### What the Letter Says

![What the Letter Says illustration](assets/gfx__ui__events__ne_road_letter.png)

The letter begins 'To my beloved wife.' the chosen brother asks whether that sounds too familiar.

**Eligibility:** from day 10; at least 40 days between repeats; at most 2 occurrences per campaign. at night; at least 2 living brothers. Requires a Monk, Anatomist, Apprentice or Restored Apprentice, and a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Tell them enough to sleep. Leave out the pigs. | Current scene conditions | The battle becomes difficult, the company steadfast, and the pay reliable. **+0.3 mood for the chosen brother.** |
| Write what happened. He can decide what to send. | Current scene conditions | The writer produces a fourth account. **+0.2 mood for the chosen brother; +0.1 mood for the writer.** |
| Forty crowns for paper and postage. Let everyone write. | 40 crowns | Paper is divided, ink stretched, and men who have not held a quill in years discover that their hands can still betray them in peacetime. **-40 crowns; +0.2 company mood; +0.1 mood for the writer.** |

[Complete scene and alternatives](../../content/events/65_letter.json)

### Bones in a Helmet

![Bones in a Helmet illustration](assets/gfx__ui__events__ne_road_dice.png)

The dice are being thrown in a helmet because someone has already lost the bowl.

**Eligibility:** from day 10; at least 30 days between repeats; at most 3 occurrences per campaign. at night; at least 5 living brothers. Requires 2 distinct brothers who meet this condition: a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Thirty crowns on the first brother. Pass him the helmet. | 30 crowns | You put thirty crowns into the pot and tell the first brother to throw for you. |
| New dice. Small stakes. the second brother keeps the pot. | Current scene conditions | The smooth-cornered die is retired after considerable discussion of its innocent character. **+0.15 company mood.** |
| Return the stakes and put the dice away. | Current scene conditions | You make the players return the last round's stakes and scatter them to their duties. **+0.2 mood for the second brother; -0.15 mood for the first brother.** |

[Complete scene and alternatives](../../content/events/66_dice.json)

### The Cart in the Mire

![The Cart in the Mire illustration](assets/gfx__ui__events__ne_road_mire.png)

The wheel has sunk to its hub.

**Eligibility:** from day 10; at least 45 days between repeats; at most 2 occurrences per campaign. in marshland; at least 3 living brothers. Requires 2 distinct brothers who meet this condition: a brother at 80% HP or more with no temporary/semi-permanent injury.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Unload it. Use six provisions and four tools to make a sound crossing. | 6 food; 4 tools | The lightest man carries the first load. **-6 food; -4 tools; +0.2 mood for the second brother.** |
| Put your backs into it. the first brother takes the wheel. | Current scene conditions | He climbs down without enthusiasm. The men find purchase wherever the ground permits it and prepare to haul. Strength and endurance will help; whether the axle has the same qualities remains to be seen. |
| Leave eight provisions and four tools. Lighten the cart. | 8 food; 4 tools | You identify the expendable load before anyone can nominate another man's boots. **-8 food; -4 tools.** |
| Unpack it by hand. Take the whole company off the march. | Current scene conditions | You put every available man on the work. **-0.15 company mood.** |

[Complete scene and alternatives](../../content/events/67_mire.json)

### The Wrong Password

![The Wrong Password illustration](assets/gfx__ui__events__ne_road_password.png)

A spearpoint stops you on your way back to the fire.

**Eligibility:** from day 10; at least 40 days between repeats; at most 2 occurrences per campaign. at night; at least 3 living brothers. Requires a brother with at most fourteen company days.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Good. Tonight's word is 'Onion.' Remember to tell the next watch. | Current scene conditions | He lowers the spear slowly and repeats the word as though committing an oath to memory. **+0.35 mood for the first brother.** |
| Lower it before you hurt somebody, you fool. | Current scene conditions | The spear drops at once. **-0.25 mood for the first brother.** |
| Wake the relief. We will put the whole watch in order. | Current scene conditions | The misunderstanding becomes an exercise. **-0.1 company mood; +0.2 mood for the first brother.** |

[Complete scene and alternatives](../../content/events/68_password.json)

### A Supper of Knuckles

![A Supper of Knuckles illustration](assets/gfx__ui__events__ne_road_brawl.png)

The noise outside your tent has the rhythm of a battle and none of its useful purpose.

**Eligibility:** from day 35; once per campaign. at night; at least 8 living brothers; 160 crowns; 3 medicine. Requires 2 distinct brothers who meet this condition: a healthy non-player brother below neutral mood, and a brother with at least twenty company days, and 2 distinct brothers who meet this condition: a brother at 80% HP or more with no temporary/semi-permanent injury.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Shields and buckets. Budget 60 crowns and 3 medicine. | Current scene conditions | You order the watch to sling its crossbows. **-60 crowns; -3 medicine; light injury to the first brother; light injury to the second brother; +0.1 mood for the third brother.** |
| Let them knock the argument out of each other. | Current scene conditions | You stand aside. **-120 crowns; brawl injury to the first brother; light injury to the second brother; light injury to the third brother; light injury to the fourth; light injury to the fifth; -0.5 mood for the first brother; -0.5 mood for the second brother.** |
| Watch, level your crossbows. Make them stand apart. | Current scene conditions | The click of spanning mechanisms is louder than you expect. |
| Shoot both men. They die permanently. | Current scene conditions | The bolts put an end to the argument. **permanent deaths of the two named participants; -0.5 mood for the third brother; -0.5 mood for the fourth; -0.5 mood for the fifth.** |
| Lower them. Shields and water: 60 crowns, 3 medicine. | Current scene conditions | You raise a hand before anyone looses. **-60 crowns; -3 medicine; light injury to the first brother; light injury to the second brother.** |

[Complete scene and alternatives](../../content/events/69_brawl.json)

### The Red Book

![The Red Book illustration](assets/gfx__ui__events__ne_road_red_book.png)

The little chapel has been opened by weather and roots.

**Eligibility:** from day 30; once per campaign. near ruins; at least 2 living brothers. Requires a brother who has not earned this story lesson and can still spend a perk point, and a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Keep it, the reader. Study it when you have the time. | Current scene conditions | He folds the loose leaf into its proper place and wraps the book again, this time in clean cloth. **+0.25 mood for the reader.** |
| A discreet buyer may pay for it. | Current scene conditions | A trader examines the book with the solemnity of a man preparing to offer too little. **+100 crowns.** |
| Burn it. Some studies cost more than they teach. | Current scene conditions | The pages curl quickly, their fine measurements vanishing before their subjects. **+0.1 mood for the witness.** |

[Complete scene and alternatives](../../content/events/70_red_book.json)

### The Man Who Fenced the Rain

![The Man Who Fenced the Rain illustration](assets/gfx__ui__events__ne_road_fencing.png)

The stranger practises beneath a broken gutter.

**Eligibility:** from day 35; once per campaign. on a road; at least 2 living brothers. Requires a brother who has not earned this story lesson and can still spend a perk point, and a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| One hundred and twenty crowns. Teach the learner. | 120 crowns | The stranger gives no speech. **-120 crowns; +0.25 mood for the learner.** |
| The learner, ask him for a practice bout. | Current scene conditions | The stranger agrees to use practice sticks. He suggests that your man keep one hand empty. He does not suggest keeping his pride intact. |
| We have our own road to follow. | Current scene conditions | The stranger inclines his head and turns away. the learner watches for another moment before joining the column. Behind you the gutter resumes its patient work. Nobody agrees on how long the sound continued after the sword was sheathed. |

[Complete scene and alternatives](../../content/events/71_fencing.json)

### The Bell Beneath the Earth

![The Bell Beneath the Earth illustration](assets/gfx__ui__events__ne_road_bell.png)

The bell sounds beneath your boots.

**Eligibility:** from day 40; once per campaign. near ruins; in the evening; at least 2 living brothers. Requires a brother who has not earned this story lesson and can still spend a perk point, and a brother at 80% HP or more with no temporary/semi-permanent injury.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Two men, a rope, and a light. Keep each other in sight. | 4 tools; 2 medicine | You spend four tools making a sound line and two medicine cleaning the cuts the steps inflict. **-4 tools; -2 medicine; +0.2 mood for the learner.** |
| The learner, go only if you are certain. | Current scene conditions | He takes a light and tests the first step. |
| Cover the opening. We owe it no watch. | Current scene conditions | The men pull fallen stones across the gap. |

[Complete scene and alternatives](../../content/events/72_bell.json)

### The Man Under His Own Stone

![The Man Under His Own Stone illustration](assets/gfx__ui__events__ne_road_watchman.png)

The tapping begins while the men are filling their waterskins.

**Eligibility:** from day 45; once per campaign. near ruins; at least 2 living brothers; your origin admits recruitment of Last Watchman. Requires 2 distinct brothers who meet this condition: a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Free him. Two hundred crowns, and a place in the company. | 200 crowns | The lid comes away. **-200 crowns; recruit Eckhart (last watchman); the recruit gains grave quiet; apply the Last Watchman recruit profile.** |
| Free him and give him seventy crowns for the road. | 70 crowns | You free the man and put seventy crowns in his hand. **-70 crowns; +0.25 mood for the finder.** |
| Set it down. We will not open this grave. | Current scene conditions | The men lower the edge they have raised. The hand withdraws before it is trapped. From beneath the stone comes a patient question about the next relief. You lead the company away. The tapping resumes only after nobody is looking back. **-0.15 mood for the finder.** |

[Complete scene and alternatives](../../content/events/73_watchman.json)

### A Sword for the Wrong Grave

![A Sword for the Wrong Grave illustration](assets/gfx__ui__events__ne_road_grave_sword.png)

The grave has a sword instead of a marker.

**Eligibility:** from day 30; once per campaign. on a road; at least 2 living brothers. Requires 2 distinct brothers who meet this condition: a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| The dead have no use for good steel. | Current scene conditions | The finder works the point free and cleans the blade with a rag. **receive road warden sword.** |
| Open it carefully. Put the sword with whoever is there. | Current scene conditions | There are bones, scraps of cloth, and the remains of a belt. **+2 Resolve for the finder.** |
| Twenty crowns for a sound marker. Leave the sword. | 20 crowns | You pay for a plain marker without a name. **-20 crowns; +0.2 mood for the witness.** |
| Leave the names to argue with each other. | Current scene conditions | The sword remains. the finder checks its edge once more before turning away. The shepherd raises a hand in farewell, or warning, or merely to shade his eyes. You do not ask him to choose. |

[Complete scene and alternatives](../../content/events/74_grave_sword.json)

### The Seamstress at the Tollhouse

![The Seamstress at the Tollhouse illustration](assets/gfx__ui__events__ne_road_tollhouse.png)

An old woman sits in the roofless tollhouse, sewing mail through a leather coat.

**Eligibility:** from day 40; once per campaign. on a road; at least 2 living brothers. Requires 2 distinct brothers who meet this condition: a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Two hundred crowns. We will take the coat. | 200 crowns | She bites the last thread and passes the coat to the brother. **-200 crowns; receive tollkeeper coat.** |
| Eight provisions. Keep the coat, and have a proper meal. | 8 food | The woman accepts the food after inspecting it as carefully as you inspected the coat. **-8 food; +0.3 mood for the witness.** |
| We have placed no order. Good day. | Current scene conditions | She resumes stitching as though the coat has not yet been finished. |

[Complete scene and alternatives](../../content/events/75_tollhouse.json)

### A Stone for Every Sin

![A Stone for Every Sin illustration](assets/gfx__ui__events__ne_road_sins.png)

The confessor carries a sack of river stones.

**Eligibility:** from day 25; at least 90 days between repeats; at most 2 occurrences per campaign. in remote country; at least 2 living brothers. Requires a brother below neutral mood; without Unburdened, and a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Fifty crowns. Let him speak in private. | 50 crowns | You put the money down and lead the others away. **-50 crowns; the brother gains unburdened; +0.35 mood for the brother.** |
| Sit with us. Say what may help all of us. | Current scene conditions | The old man talks about roads which divide, debts which cannot be paid, and the difficulty of forgiving a man who is still alive to be annoying. **+0.15 company mood.** |
| Keep your stones. We have enough to carry. | Current scene conditions | The old man closes his sack. |

[Complete scene and alternatives](../../content/events/76_sins.json)

### No Pay for the Dead

![No Pay for the Dead illustration](assets/gfx__ui__events__ne_road_dead_pay.png)

The dead company lies around an extinguished fire.

**Eligibility:** from day 40; once per campaign. in remote country; at least 2 living brothers. Requires a living ordinary company brother, and a Monk, Anatomist, Apprentice or Restored Apprentice.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Bury them. Ninety crowns for their households. | 90 crowns | The graves are shallow enough to finish before dark and deep enough to keep the scavengers waiting. **-90 crowns; +2 Resolve for the brother.** |
| Take the coffer. We have living men to pay. | Current scene conditions | The coffer contains two hundred and twenty crowns. **+220 crowns; receive shortsword; -0.2 mood for the witness.** |
| Close it. We will not make this our account. | Current scene conditions | The witness shuts the ledger and rests it on the paymaster's knee. |

[Complete scene and alternatives](../../content/events/77_dead_pay.json)

### Breath in the Black

![Breath in the Black illustration](assets/gfx__ui__events__ne_road_kiln.png)

There is knocking inside the abandoned kiln.

**Eligibility:** from day 40; once per campaign. in the mountains; at least 2 living brothers. Requires a brother who has not earned this story lesson and can still spend a perk point, and a brother at 80% HP or more with no temporary/semi-permanent injury.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Four tools, two medicine, and a line around him. Work slowly. | 4 tools; 2 medicine | The stones come away one at a time. **-4 tools; -2 medicine; +0.2 mood for the learner.** |
| The learner, see if you can reach him now. | Current scene conditions | He leaves his heavier gear outside and works his shoulders through the opening. The voice begins counting. Above ground, the men count the same beats without meaning to. |
| Keep your breath. We are leaving. | Current scene conditions | The voice continues counting while your men collect their things. the companion leaves a cup of water outside the opening. The last thing you hear is an impatient instruction to start again. Nobody in the company answers. |

[Complete scene and alternatives](../../content/events/78_kiln.json)

### The Road the Map Forgot

![The Road the Map Forgot illustration](assets/gfx__ui__events__ne_road_lost_road.png)

The milestones count down toward a town nobody recognises.

**Eligibility:** from day 50; once per campaign. in remote country; at least 2 living brothers. Requires a brother at 80% HP or more with no temporary/semi-permanent injury, and a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Eight provisions. the scout, keep our return in sight. | 8 food | You take only a short detour and keep the main road within reach. The difficulty is in noticing what has changed between one marker and the next. Quick judgement and a steady head will help more than running ahead. |
| Search the buildings beside this road. Go no farther. | Current scene conditions | The men search where you can still see them. **+70 crowns.** |
| Our map has served us well enough. | Current scene conditions | You take the known track. The men are happy to be told which direction is ordinary. After a while, the witness asks whether the sign named the old town or your destination. You tell him to stop improving the story until you are out of sight of it. |

[Complete scene and alternatives](../../content/events/79_lost_road.json)

### A Pin for the Current

![A Pin for the Current illustration](assets/gfx__ui__events__ne_first_water_pin.png)

A boatwoman is pushing a narrow craft off the mud when one of your men offers to help.

**Eligibility:** from day 20; once per campaign. near water; during daylight; at least 3 living brothers.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Five crowns. Tell it properly. | 5 crowns | She pockets the money with a speed which suggests that the Lady's accounts are not her only concern. **-5 crowns.** |
| We can listen while your boat is loaded. | Current scene conditions | She considers your men, their swords and the easy work of lifting the last sacks. |

[Complete scene and alternatives](../../content/events/80_first_water_pin.json)

### The Woman in the Dry Well

![The Woman in the Dry Well illustration](assets/gfx__ui__events__ne_dry_well.png)

The well beside the road has been dry long enough for grass to grow from its joints.

**Eligibility:** from day 30; once per campaign. on a road; during daylight; at least 3 living brothers.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Five crowns for a drink. Continue the argument. | 5 crowns | He takes a long drink and tells you that old steel sometimes sings when water moves beneath it. **-5 crowns.** |
| Show me the mark. Keep the rest. | Current scene conditions | He rubs the stone clean with his sleeve. |

[Complete scene and alternatives](../../content/events/81_dry_well.json)

### One More Bowl

![One More Bowl illustration](assets/gfx__ui__events__ne_ninth_bowl.png)

There is one more bowl by the fire than there are men sitting around it.

**Eligibility:** from day 40; once per campaign. in remote country; at night; at least 3 living brothers.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Let him finish the verse. | Current scene conditions | The old hand sings badly and quietly. |
| Put that away. There are living men to feed. | Current scene conditions | A brother takes the bowl, wipes it with his sleeve and begins serving. |

[Complete scene and alternatives](../../content/events/82_ninth_bowl.json)

### The Quarry Court

![The Quarry Court illustration](assets/gfx__ui__events__ne_quarry_court.png)

The quarryman has built himself a shelter beneath a slab large enough to bury his workshop.

**Eligibility:** from day 50; once per campaign. in the mountains; during daylight; at least 3 living brothers.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| What was the empty place for? | Current scene conditions | A clerk, perhaps, to write what the others said. |
| Who could cut stone like that? | Current scene conditions | Men with time, good tools and somebody willing to feed them, he says. |

[Complete scene and alternatives](../../content/events/83_quarry_court.json)

### The Barber's Third Face

![The Barber's Third Face illustration](assets/gfx__ui__events__ne_barber_faces.png)

A barber has set up beneath a patched awning by the road.

**Eligibility:** from day 50; once per campaign. on a road; during daylight; at least 3 living brothers.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Five crowns. Let him keep his precautions. | 5 crowns | The razor is sharp and his hands are steady. **-5 crowns.** |
| Uncover it. I want to see this dangerous customer. | Current scene conditions | The apprentice pulls the cloth aside. |

[Complete scene and alternatives](../../content/events/84_barber_faces.json)

### A Soldier Without Scars

![A Soldier Without Scars illustration](assets/gfx__ui__events__ne_soldier_scars.png)

The stranger comes to the edge of your camp with a soldier's walk and a civilian's empty belt.

**Eligibility:** from day 70; once per campaign. in remote country; in the evening; at least 3 living brothers.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Give him a bowl. Set aside three rations. | 3 food | He eats without haste. **-3 food.** |
| Tell us the direction, then keep walking. | Current scene conditions | He tries to describe the road. |

[Complete scene and alternatives](../../content/events/85_soldier_scars.json)

### A Chorus Without a Patron

![A Chorus Without a Patron illustration](assets/gfx__ui__events__ne_081_cantor_meeting.png)

The song reaches you before the wagons do.

**Eligibility:** from day 20; once per campaign. on a road; during daylight; at least 4 living brothers; within 4 world-map tiles of a settlement; your origin admits recruitment of Company Cantor.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Eighty crowns. Give the men a proper performance. | 80 crowns | The fiddler tests a string with the solemnity of a priest. |
| Share ten provisions. Let them sing for their supper. | 10 food | Food changes hands without ceremony. |
| Whose name did you scratch off the board? | Current scene conditions | Eckart turns the board over. |
| Keep singing. We have miles to cover. | Current scene conditions | The fiddler begins before you finish speaking. He has been doing this long enough to know when an audience is moving on. The tune follows the company for a little way. By the next bend, two of your men are arguing over its words. |
| Hire Eckart: 450 crowns, plus 80 for the performance. | 530 crowns | Eckart takes the offered coins and counts them once, without making a performance of it. **-80 crowns; +0.25 company mood; -450 crowns; recruit Eckart (company cantor); set the cantor specialist talents.** |
| Keep your road. We have our own. | Current scene conditions | The cantor goes back to the singers. **-80 crowns; +0.25 company mood.** |
| Hire Eckart: 600 crowns and the ten provisions. | 600 crowns | Eckart takes the offered coins and counts them once, without making a performance of it. **-10 food; +0.1 company mood; -600 crowns; recruit Eckart (company cantor); set the cantor specialist talents.** |
| Keep your road. We have our own. | Current scene conditions | The cantor goes back to the singers. **-10 food; +0.1 company mood.** |
| 600 crowns. Eckart, take a place under our banner. | 600 crowns | Eckart takes the offered coins and counts them once, without making a performance of it. **-600 crowns; recruit Eckart (company cantor); set the cantor specialist talents.** |
| Keep your road. We have our own. | Current scene conditions | The cantor goes back to the singers. |

[Complete scene and alternatives](../../content/events/90_01_cantor_meeting.json)

### The Rope Above the Ruts

![The Rope Above the Ruts illustration](assets/gfx__ui__events__ne_081_rope_meeting.png)

A rope hangs above the road, tied between two wagons with wheels of different sizes.

**Eligibility:** from day 15; once per campaign. on a road; during daylight; at least 4 living brothers; within 5 world-map tiles of a settlement; your origin admits recruitment of Caravan Ropewalker.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Sixty crowns. Let us see what they can do. | 60 crowns | The master announces three feats of impossible danger. |
| Four tools for the rigging. Then put on your show. | 4 tools | Wenzel inspects your spare fittings and immediately finds work for them. |
| Ask the man above the wagons why he stays up there. | Current scene conditions | 'Fewer errands,' Wenzel says. |
| Clear the road. We cannot stop. | Current scene conditions | The rope comes down with an efficiency the performance lacked. A boy carries the stool away before the bear has decided whether to use it. Your company passes between the wagons, each man looking back as though he alone has resisted the temptation to linger. |
| Hire Wenzel: 400 crowns, plus 60 for the show. | 460 crowns | Wenzel counts the coins into the master's hand. **-60 crowns; +0.2 company mood; -400 crowns; recruit Wenzel (caravan ropewalker); set the ropewalker specialist talents.** |
| Keep your road. We have our own. | Current scene conditions | Wenzel climbs back onto the wagon to finish securing the load. **-60 crowns; +0.2 company mood.** |
| Hire Wenzel: 300 crowns and four tools for the rigging. | 300 crowns | Wenzel counts the coins into the master's hand. **-4 tools; +0.1 company mood; -300 crowns; recruit Wenzel (caravan ropewalker); set the ropewalker specialist talents.** |
| Keep your road. We have our own. | Current scene conditions | Wenzel climbs back onto the wagon to finish securing the load. **-4 tools; +0.1 company mood.** |
| 400 crowns. Wenzel, take a place under our banner. | 400 crowns | Wenzel counts the coins into the master's hand. **-400 crowns; recruit Wenzel (caravan ropewalker); set the ropewalker specialist talents.** |
| Keep your road. We have our own. | Current scene conditions | Wenzel climbs back onto the wagon to finish securing the load. |

[Complete scene and alternatives](../../content/events/90_02_rope_meeting.json)

### A Chorus for Worn Boots

![A Chorus for Worn Boots illustration](assets/gfx__ui__events__ne_081_boots_chorus.png)

The cantor has been listening to complaints about the road.

**Eligibility:** from day 20; at least 40 days between repeats; at most 3 occurrences per campaign. at night; at least 5 living brothers. Requires a Company Cantor.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Let them finish it. Even the verse about me. | Current scene conditions | The rhyme is poor and the delivery worse. **+0.15 company mood.** |
| Twenty-five crowns for a better last verse. | 25 crowns | The cantor weighs the coins, then announces that the captain has commissioned a revision. It makes you sound considerably wiser until the final rhyme. The company takes to that one immediately. You have paid more for less useful things. **-25 crowns; +0.25 company mood.** |
| Enough. We march early. | Current scene conditions | The instrument goes quiet at once. The company settles back into its ordinary murmuring. Later you hear someone repeat the blister rhyme very softly, followed by the sound of a man trying not to laugh. |

[Complete scene and alternatives](../../content/events/90_03_boots_chorus.json)

### The Song He Does Not Finish

![The Song He Does Not Finish illustration](assets/gfx__ui__events__ne_081_unfinished_song.png)

The cantor begins a song at the fire, then stops where a name ought to have been.

**Eligibility:** from day 20; at least 40 days between repeats; at most 3 occurrences per campaign. at night; at least 5 living brothers. Requires a Company Cantor.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Leave the fire burning. Let them listen. | Current scene conditions | He plays a tune that needs no words. Nobody is made into a hero, and nobody is asked to explain why he is still alive. Men drift toward the warmth a few at a time. They stay longer than they intended. **+0.15 company mood.** |
| Something foolish. Give them a little room to breathe. | Current scene conditions | The cantor changes the tune. A familiar village fool enters the song, followed by a magistrate with an unfortunate appetite. The men listen to discover whether the old joke can still find them. |
| Let them sleep. There will be other evenings. | Current scene conditions | He wraps the lute and lays it beside his blanket. You tell the men to bank the fire when they are ready. One stays to finish his cup; another takes his bowl away untouched. The cantor makes room beside him without asking either man to stay. |

[Complete scene and alternatives](../../content/events/90_04_unfinished_song.json)

### A Needle Through the Rain

![A Needle Through the Rain illustration](assets/gfx__ui__events__ne_081_rain_needle.png)

Rain has found every weakness in the company canvas.

**Eligibility:** from day 20; at least 40 days between repeats; at most 3 occurrences per campaign. in marshland; at least 5 living brothers. Requires a Caravan Ropewalker, and 2 distinct brothers who meet this condition: a brother at 80% HP or more with no temporary/semi-permanent injury.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Let him put the camp in order. | Current scene conditions | The canvas rises, the water runs where it should, and the cook is persuaded that dryness is worth one wet shirt. **+0.15 company mood.** |
| Let them try. Keep the needle away from the cook. | Current scene conditions | The first brother and the second brother take opposite corners of the shelter and promptly disagree about which rope needs tightening. **+0.3 mood for the winner.** |
| We keep moving. | Current scene conditions | The men pack damp canvas with damp hands. the performer finishes his knot before helping with another man's load. Some skills remain useful even when nobody applauds. |

[Complete scene and alternatives](../../content/events/90_05_rain_needle.json)

### Before the Second Bell

![Before the Second Bell illustration](assets/gfx__ui__events__ne_081_second_bell.png)

The performer has packed his blanket before the cook has finished ringing for breakfast.

**Eligibility:** from day 20; at least 40 days between repeats; at most 3 occurrences per campaign. on a road; during daylight; at least 5 living brothers. Requires a Caravan Ropewalker, and 2 distinct brothers who meet this condition: a brother at 80% HP or more with no temporary/semi-permanent injury.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Make a game of it. Keep the food upright. | Current scene conditions | Blankets roll and pegs come free. **+0.15 company mood.** |
| Twenty crowns in the boot for the winner. | 20 crowns | The winner shakes the boot to make certain the prize is genuine. **-20 crowns; +0.2 company mood; +0.2 mood for the winner.** |
| Pack normally. We have enough competitions. | Current scene conditions | The ropewalker shrugs and tightens a strap that another man had left loose. The men return to their ordinary pace. The cook rings the second bell anyway, since he has been waiting to make the point. |

[Complete scene and alternatives](../../content/events/90_06_second_bell.json)

### A Name That Rings

![A Name That Rings illustration](assets/gfx__ui__events__ne_081_name_rings.png)

The company recognizes the deed before the cantor reaches the name.

**Eligibility:** from day 30; at least 40 days between repeats; at most 3 occurrences per campaign. at night; at least 3 living brothers. Requires a living ordinary company brother; a brother with a recorded notable deed, and a Company Cantor.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Sing it as it happened. His name belongs there. | Current scene conditions | The cantor takes the disputed line apart. **+0.35 mood for the selected brother; +1 Resolve for the selected brother.** |
| Give the men a better ending. | Current scene conditions | You keep the better ending. **+0.2 mood for the selected brother; +0.1 company mood.** |
| Leave his name out if he wants it left out. | Current scene conditions | You tell the cantor to leave the name out. **+0.1 mood for the selected brother.** |

[Complete scene and alternatives](../../content/events/90_07_name_rings.json)

### Leave Out the Refrain

![Leave Out the Refrain illustration](assets/gfx__ui__events__ne_081_no_refrain.png)

The song makes the selected brother sound difficult to kill.

**Eligibility:** from day 30; at least 40 days between repeats; at most 2 occurrences per campaign. at night; at least 3 living brothers. Requires a living ordinary company brother; a brother with a recorded survival deed, and a Company Cantor.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Ask him which part should remain. | Current scene conditions | You ask which part he wants kept. **+0.25 mood for the selected brother; +1 Resolve for the selected brother.** |
| Make him the hero anyway. He has earned that much. | Current scene conditions | You tell the singer to keep him the hero. |
| Put the instrument away for tonight. | Current scene conditions | You tell the cantor to put the instrument away. |

[Complete scene and alternatives](../../content/events/90_08_no_refrain.json)

### The Man Before the Name

![The Man Before the Name illustration](assets/gfx__ui__events__ne_081_old_name.png)

The cantor has a verse about the trade the selected brother followed before he joined you.

**Eligibility:** from day 25; at least 40 days between repeats; at most 2 occurrences per campaign. at night; at least 3 living brothers. Requires a living ordinary company brother; a brother with the relevant earlier service history, and a Company Cantor.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Give him a verse of his own. | Current scene conditions | You give the selected brother the line. |
| No man's old trade is a joke at my fire. | Current scene conditions | You tell the cantor to find another subject. **+0.15 mood for the selected brother.** |
| Go on. The men are enjoying it. | Current scene conditions | You let the song continue. **+0.1 company mood; -0.35 mood for the selected brother; -1 Resolve for the selected brother.** |

[Complete scene and alternatives](../../content/events/90_09_old_name.json)

### A Crown in Every Chorus

![A Crown in Every Chorus illustration](assets/gfx__ui__events__ne_081_crown_chorus.png)

The cantor is singing about a coat so fine it pays another coat to keep it warm.

**Eligibility:** from day 20; once per campaign. at night; at least 3 living brothers. Requires a living ordinary company brother; the lower-paid brother in the qualifying wage comparison, and a living ordinary company brother; the higher-paid brother in that same comparison, and a Company Cantor.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Enough counting other men's coins. | Current scene conditions | You end the verse. **+0.1 mood for the selected brother.** |
| Let them trade verses. Fairly. | Current scene conditions | You give each man a turn. |
| The patched coat deserves another verse. | Current scene conditions | You ask for another verse about the patch. **+0.1 company mood; -0.35 mood for the selected brother; -1 Resolve for the selected brother.** |

[Complete scene and alternatives](../../content/events/90_10_crown_chorus.json)

### His First Camps

![His First Camps illustration](assets/gfx__ui__events__ne_081_new_banner.png)

The selected brother has found a fastening he remembers from his first weeks under your banner.

**Eligibility:** from day 250; once per campaign. at night; at least 3 living brothers. Requires a living ordinary company brother; a brother with a recorded relic deed, and the newest eligible recruit.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Sit down. Let us hear the whole account. | Current scene conditions | The selected brother names the man who showed him where to sleep, then admits that the advice kept him directly beneath a leaking seam. **+0.35 mood for the selected brother; +0.2 mood for the newcomer; +1 Resolve for the selected brother.** |
| Forty crowns for a meal in honor of his long service. | 40 crowns | The cook objects to the timing and accepts the coins. **-40 crowns; +0.25 company mood; +0.2 mood for the selected brother.** |
| Keep it for another evening. We have miles ahead. | Current scene conditions | He puts the fastening away. the newcomer rises with the others, having learned that the old company also had its stories interrupted by the road. the selected brother is quieter during the next preparations. **-0.1 mood for the selected brother.** |

[Complete scene and alternatives](../../content/events/90_11_new_banner.json)

### Relieved at Dawn

![Relieved at Dawn illustration](assets/gfx__ui__events__ne_081_watchman_dawn.png)

The selected brother is still standing beside the cold watch fire when the newcomer comes to fetch water.

**Eligibility:** from day 30; once per campaign. during daylight; at least 2 living brothers. Requires a Last Watchman; at least 30 company days, and the newest eligible recruit.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Finally, some sleep. | Current scene conditions | The selected brother hangs the lantern on the baggage hook and lies down with his coat over his eyes. **+0.25 mood for the selected brother; +0.15 mood for the newcomer.** |

[Complete scene and alternatives](../../content/events/90_12_watchman_dawn.json)

### Room for One More

![Room for One More illustration](assets/gfx__ui__events__ne_081_carter_room.png)

The noise comes from the baggage wagon: the steady tap of a man taking care over work that does not need to be finished tonight.

**Eligibility:** from day 20; once per campaign. at night; at least 3 living brothers. Requires a Corpse Carter.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Two tools. I will hold the board. | 2 tools | The repair takes longer with you helping, although he is tactful enough not to say so. Other men find small jobs around the wagon. The empty space remains when you finish. At least it no longer looks abandoned. **-2 tools; +0.3 mood for the selected brother; +0.1 company mood.** |
| Let him finish in peace. | Current scene conditions | You leave a lamp where it will be useful and ask nobody to explain the work. The tapping continues until the board sits flush. In the morning the wagon is ready, and the carter has slept a little. **+0.15 mood for the selected brother.** |
| We need fuel more than an empty shelf. | Current scene conditions | He sets down the hammer. The wood burns readily enough, which does not make the supper beside it easier to eat. Afterward the carter checks the lashings on the remaining baggage with unusual care. **-0.3 mood for the selected brother.** |

[Complete scene and alternatives](../../content/events/90_13_carter_room.json)

### The Crossing on Dry Land

![The Crossing on Dry Land illustration](assets/gfx__ui__events__ne_081_dry_crossing.png)

The little bridge would barely inconvenience a mule, but the newcomer has stopped at its first broken plank.

**Eligibility:** from day 20; once per campaign. near water; at night; at least 3 living brothers. Requires a Tollboat Hand; at least 20 company days, and the newest eligible recruit.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Let the ferryman show him. | Current scene conditions | They cross at the pace of the more frightened man. **+0.25 mood for the selected brother; +0.25 mood for the newcomer.** |
| Three tools. Give the bridge a handrail. | 3 tools | The men lash a rope between sound posts. the selected brother leans his weight against each fastening, then makes the first crossing with one hand on the line. the newcomer follows. Nobody on the far bank offers another joke. **-3 tools; +0.15 company mood.** |
| Follow the bank to a better crossing. | Current scene conditions | The men turn upstream, where the banks run lower. |

[Complete scene and alternatives](../../content/events/90_14_dry_crossing.json)

### The Name at Muster

![The Name at Muster illustration](assets/gfx__ui__events__ne_081_muster_name.png)

The selected brother comes to the roll before anyone calls him.

**Eligibility:** from day 20; once per campaign. at night; at least 3 living brothers. Requires a Disbanded Levy; at least 20 company days, and the newest eligible recruit.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Have him call the roll. | Current scene conditions | He starts too formally, then finds the rhythm of names he knows. **+0.3 mood for the selected brother; +0.15 mood for the newcomer.** |
| Say his name yourself. | Current scene conditions | You call it plainly. He answers at once, without the hesitation you have come to expect. There is no speech to follow. He takes his place among the others, and the roll continues. **+0.35 mood for the selected brother.** |
| Numbers are enough. Let us get on with it. | Current scene conditions | He answers with the others. Nothing in the count is wrong. Yet he remains apart a little longer than the rest, as though waiting to discover which figure was meant to include him. **-0.2 mood for the selected brother.** |

[Complete scene and alternatives](../../content/events/90_15_muster_name.json)

### The Bandage He Kept

![The Bandage He Kept illustration](assets/gfx__ui__events__ne_081_kept_bandage.png)

A strip of old dressing drops from the selected brother's bundle.

**Eligibility:** from day 30; once per campaign. at night; at least 3 living brothers. Requires a Roadside Stranger; at least 30 company days, and a brother below full HP.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Pass the care on: two medicine. | 2 medicine | You spend two medicine on clean dressings and have the selected brother take them round the bedrolls before packing away the rest. **-2 medicine; +0.3 mood for the selected brother; +0.2 mood for the wounded.** |
| The debt is paid. You have marched beside us. | Current scene conditions | You tell him the debt was paid on the road, among the other men carrying company kit. **+0.35 mood for the selected brother.** |
| Remember who paid for that medicine. | Current scene conditions | You remind him who bought the medicine. **-0.3 mood for the selected brother.** |

[Complete scene and alternatives](../../content/events/90_16_kept_bandage.json)

### The Ninth Place

![The Ninth Place illustration](assets/gfx__ui__events__ne_081_ninth_place.png)

Someone has laid eight bowls beside the selected brother.

**Eligibility:** from day 100; once per campaign. at night; at least 3 living brothers. Requires a Ninth, and 2 distinct brothers who meet this condition: a living ordinary company brother; an optional Court survivor with Unquiet Sleep.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Leave the places as they are. | Current scene conditions | The meal goes on. Some of the men eat elsewhere, some remain. the selected brother finishes his own bowl and sets it down among the empty ones. When the fire is low he gathers them without asking for help. **+0.15 mood for the selected brother.** |
| Five provisions. Sit beside him and share an ordinary meal. | 5 food | You sit beside him and break the loaf between you. He passes a piece back without looking up. The cook serves the living, then sets the kettle down where either of you can reach it. When the selected brother asks for salt, you pass that too. **-5 food; +0.25 mood for the selected brother; +0.1 mood for the witness; +0.1 mood for the other.** |
| Put the empty bowls away. | Current scene conditions | The men obey too quickly. the selected brother watches the places disappear, then eats what remains in his own bowl. Nobody asks whether he is satisfied. **-0.25 mood for the selected brother.** |

[Complete scene and alternatives](../../content/events/90_17_ninth_place.json)

### One Too Many at Supper

![One Too Many at Supper illustration](assets/gfx__ui__events__ne_081_extra_spoon.png)

The selected brother counts the company before supper.

**Eligibility:** from day 20; once per campaign. at night; at least 2 living brothers. Requires a Uncounted; at least 20 company days, and the newest eligible recruit.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Let them finish their supper. | Current scene conditions | The spoon is collected with the others. It has not been used. the selected brother helps wash the bowls and says nothing more about the number of men at the fire. the newcomer takes a place a little farther from him the following evening. **-0.1 mood for the newcomer.** |

[Complete scene and alternatives](../../content/events/90_18_extra_spoon.json)

### Same Fire, Different Pay

![Same Fire, Different Pay illustration](assets/gfx__ui__events__ne_081_different_pay.png)

By the time the laughter stops, the high has already said the number twice.

**Eligibility:** from day 40; once per campaign. at night; at least 8 living brothers.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Thirty percent. Put it in the book. | Current scene conditions | The spokesman listens while you repeat the terms. |
| Twenty percent. An 80% chance to settle it here. | Current scene conditions | You lay out the cost of food, steel and the men who have not yet been paid by your employers. The spokesman listens. He has heard accounts used as an excuse before, but this time you have put the figures where he can see them. |
| Ten percent. A 45% chance of agreement. | Current scene conditions | You offer ten percent and explain how much of the next payment is already owed to people who do not carry a company spear. The spokesman folds his arms. The men behind him wait to discover whether that answer is enough. |
| No increase. Hear the accounts first. A 15% chance. | Current scene conditions | You offer the accounts instead of a raise. It is a difficult argument to make beside a man whose purse is twice his companion's. Still, the company has survived difficult arguments before. You wait while the spokesman decides whether this can be one of them. |
| Five days' pay now. No new daily rate. | Current scene conditions | You offer a single payment instead of an increase to the daily bill. |
| No raise. Those two leave the company. | Current scene conditions | The answer reaches the men before the spokesman has finished turning around. |
| Put the agreement in the book. | Current scene conditions | The last offer is repeated plainly, so that no man can leave this fire claiming he heard a different figure. The spokesman nods. The company has its answer, and you will have to live with its cost. |
| Put the agreement in the book. | Current scene conditions | The last offer is repeated plainly, so that no man can leave this fire claiming he heard a different figure. The spokesman nods. The company has its answer, and you will have to live with its cost. |
| Put the agreement in the book. | Current scene conditions | The last offer is repeated plainly, so that no man can leave this fire claiming he heard a different figure. The spokesman nods. The company has its answer, and you will have to live with its cost. |

[Complete scene and alternatives](../../content/events/90_19_different_pay.json)

### A Hundred Days Is a Long Promise

![A Hundred Days Is a Long Promise illustration](assets/gfx__ui__events__ne_081_hundred_days.png)

A purse is set beside your accounts.

**Eligibility:** from day 140; at least 100 days between repeats; at most 2147483647 occurrences per campaign. at night; at least 3 living brothers.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Another five days of wages. | Current scene conditions | The purse is no longer empty when it returns to the fire. |
| Ten percent permanently. Then the bonuses end. | Current scene conditions | You offer a smaller increase that will be paid every day instead of another single purse. |
| Put the purse away. We are done with bonuses. | Current scene conditions | The spokesman leaves the purse where it is until you hand it back. Nobody can pretend to have misunderstood. The men will not bring this request again, but the answer has made the evening longer than it needed to be. |

[Complete scene and alternatives](../../content/events/90_20_hundred_days.json)

### The Timber Account

![The Timber Account illustration](assets/gfx__ui__events__ne_road_mire.png)

The carpenter sets a notched strip beside your wages.

**Eligibility:** from day 10; once per campaign. during daylight; at least 2 living brothers. Requires a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Forty crowns. The company used the timber. | 40 crowns | You count forty crowns into his hand. **-40 crowns.** |
| The boards are still in the yard. Take them back. | Current scene conditions | The carpenter asks whether you would care to dig the boards out. |

[Complete scene and alternatives](../../content/events/91_01_timber_account.json)

### A Name on the Roll

![A Name on the Roll illustration](assets/gfx__ui__events__ne_road_letter.png)

The witness finds a little stitched book beneath the spare straps.

**Eligibility:** from day 20; once per campaign. at least 2 living brothers. Requires a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Keep it with the roll. The dead belong in our account. | Current scene conditions | You put the page back and bind the book with a spare strap. |
| Use the paper. We have enough to carry. | Current scene conditions | You tell him to use the paper. |

[Complete scene and alternatives](../../content/events/91_02_name_on_roll.json)

### The Defeated Banner

![The Defeated Banner illustration](assets/gfx__ui__events__ne_081_new_banner.png)

The latest report credits your company with destroying the rival company.

**Eligibility:** from day 20; once per campaign. at night; at least 2 living brothers. Requires a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Keep the report. We will give a plain account of the victory. | Current scene conditions | You keep the report and ask for the parts the men actually saw. |
| Let the men tell it. We need no special account. | Current scene conditions | You leave the report to the ordinary talk. |

[Complete scene and alternatives](../../content/events/91_03_defeated_banner.json)

### The Survey Book

![The Survey Book illustration](assets/gfx__ui__events__ne_0115_survey_book.png)

A man beside the road is searching the ditch with a stick.

**Eligibility:** from day 13; once per campaign. during daylight; at least 2 living brothers. Requires a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Give it back. He has measured enough fences. | Current scene conditions | The witness hands over the book. |
| We found it. Keep it with the baggage. | Current scene conditions | The surveyor asks once more. |

[Complete scene and alternatives](../../content/events/91_04_survey_book.json)

### A Name Across the Fire

![A Name Across the Fire illustration](assets/gfx__ui__events__ne_081_new_banner.png)

A man from the living company is explaining a point with a strip of boot leather.

**Eligibility:** from day 5; once per campaign. on a road; at night; at least 2 living brothers. Requires a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Introduce the company. | Current scene conditions | You give the name: the player company. |
| Keep moving. | Current scene conditions | You call the spokesman on. |

[Complete scene and alternatives](../../content/events/92_01_rival_spacing.json)

### Before the News Goes Round

![Before the News Goes Round illustration](assets/gfx__ui__events__ne_081_new_banner.png)

The man from the living company has folded the report to one line.

**Eligibility:** from day 5; once per campaign. on a road; at night; at least 2 living brothers. Requires a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| That's our company. I'm not giving you a story. | Current scene conditions | You confirm the company name and decline to give him a story. |
| I'm not discussing it. | Current scene conditions | You refuse to discuss it. |

[Complete scene and alternatives](../../content/events/92_02_rival_account.json)

### One Clean Bandage

![One Clean Bandage illustration](assets/gfx__ui__events__ne_081_kept_bandage.png)

Two men from the living company are beside the fire.

**Eligibility:** from day 5; once per campaign. on a road; at night; at least 2 living brothers. Requires a living ordinary company brother.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Give one ordinary bandage. [1 bandage] | Current scene conditions | You hand over the clean dressing. |
| Keep it. | Current scene conditions | “We are keeping ours,” you say. |

[Complete scene and alternatives](../../content/events/92_03_rival_bandage.json)

### The Posted Account

![The Posted Account illustration](assets/gfx__ui__events__ne_road_letter.png)

A clerk travelling with the supply carts brings you a folded complaint.

**Eligibility:** while world time is running; while travelling; living company present; from day 12; the witness is available. beginning from day 0. Requires a brother without ruthless.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Bring the statements. We will answer the complaint. | Current scene conditions | The clerk opens his message bag and writes your request on the back of the complaint. |
| We do not recognise the mark. Send back our refusal. | Current scene conditions | You tell him that the mark and the company name do not establish who drove the cart. |

[Complete scene and alternatives](../../content/events/93_01_posted_account_discovery.json)

### The Posted Account

![The Posted Account illustration](assets/gfx__ui__events__ne_hundred_fires.png)

A packet from the clerk catches up with the baggage.

**Eligibility:** while world time is running; while travelling; living company present; from day 12; the witness is available. the hearing chapter of Posted Account, at least 2 days after the previous stage. Requires a brother without ruthless.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Have an independent weigher check the mill's scale. | Current scene conditions | You ask for the scale to be tested with the same weights and the pan free of its frame. |
| Find the carrier. Ask why he used our name. | Current scene conditions | You send the copied banner back with a question beneath it: who told the carrier he could speak for your company? |
| Enough. Send our denial and close the enquiry. | Current scene conditions | You have the messenger take back a plain denial of the company's involvement. |

[Complete scene and alternatives](../../content/events/93_02_posted_account_hearing.json)

### The Posted Account

![The Posted Account illustration](assets/gfx__ui__events__ne_road_letter.png)

The clerk's reply is wrapped round the independent weigher's certificate.

**Eligibility:** while world time is running; while travelling; living company present; from day 12; the witness is available. the post company chapter of Posted Account, at least 1 day after the previous stage. Requires a brother without ruthless.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Post the weighing certificate with the correction. | Current scene conditions | You sign a reply asking for the test and its result to be posted together. |
| Accept the withdrawal. Tell him to warn the other mills privately. | Current scene conditions | You accept the short public correction and write separately that everyone borrowing the weights should be told about the faulty scale. |
| Send us the papers. We want no part in his new notice. | Current scene conditions | You keep the test certificate and decline to put the company's name to the miller's preferred correction. |

[Complete scene and alternatives](../../content/events/93_03_posted_account_company.json)

### The Posted Account

![The Posted Account illustration](assets/gfx__ui__events__ne_road_letter.png)

The carrier has answered in his own cramped hand, with the clerk's signature beneath it.

**Eligibility:** while world time is running; while travelling; living company present; from day 12; the witness is available. the post miller chapter of Posted Account, at least 1 day after the previous stage. Requires a brother without ruthless.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Name the carrier and his admission. Leave his sister out. | Current scene conditions | You select the draft naming the carrier and strike out the reason he gave for using your name. |
| Clear the company. Let the clerk settle with the carrier privately. | Current scene conditions | You choose the draft that clears your company without naming the carrier. |
| Withdraw our reply. We are finished with this. | Current scene conditions | You tell the messenger to return the carrier's admission to the clerk, but send neither public draft. |

[Complete scene and alternatives](../../content/events/93_04_posted_account_miller.json)

### The Mark on the Stone

![The Mark on the Stone illustration](assets/gfx__ui__events__ne_road_lost_road.png)

The track narrows beside a standing stone.

**Eligibility:** while world time is running; while travelling; living company present; from day 16; the witness is available. beginning from day 0. Requires a brother without ruthless.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Lever the loose slab aside. Clear the runnel. | Current scene conditions | The witness braces the pole while the herder gets a shoulder under the end. |
| Leave it. Take the carts round above the stone. | Current scene conditions | You send the baggage up the higher track. |

[Complete scene and alternatives](../../content/events/94_01_waystone_discovery.json)

### The Mark on the Stone

![The Mark on the Stone illustration](assets/gfx__ui__events__ne_road_lost_road.png)

A baker travelling from the houses near the standing stone recognises your banner.

**Eligibility:** while world time is running; while travelling; living company present; from day 16; the witness is available. the claims chapter of Waystomark, at least 1 day after the previous stage. Requires a brother without ruthless.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Ask them to cut a bypass above the graves. | Current scene conditions | You sketch a narrow bypass across the upper slope, joining the fold below the burial ground. |
| Close the runnel until the wall is made safe. | Current scene conditions | You ask for the loose slab to be put back as a temporary stop, with a little water carried through by a shallow gutter for the flock. |
| Have the reeve inspect the channel before deciding. | Current scene conditions | You ask for a mason who works for neither claimant to follow the visible channel, without opening the graves. |

[Complete scene and alternatives](../../content/events/94_02_waystone_claims.json)

### The Mark on the Stone

![The Mark on the Stone illustration](assets/gfx__ui__events__ne_road_lost_road.png)

The baker's wagon finds you again.

**Eligibility:** while world time is running; while travelling; living company present; from day 16; the witness is available. the pour chapter of Waystomark, at least 1 day after the previous stage. Requires a brother without ruthless.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Support a lined channel and a fence clear of the graves. | Current scene conditions | You choose the proposal that carries water past the burial ground in a lined channel, with a fence set far enough back for the wall to be repaired. |
| The watercourse stays. Support moving the fold away from the wall. | Current scene conditions | You support keeping the old channel open and moving the fold farther from the soft ground. |
| Send both back. The reeve must settle his own boundary. | Current scene conditions | You return both proposals without the company's endorsement. |

[Complete scene and alternatives](../../content/events/94_03_waystone_pour.json)

### What the Lane Heard

![What the Lane Heard illustration](assets/gfx__ui__events__ne_road_letter.png)

The drover puts a printed blade-in-stone on your baggage.

**Eligibility:** while world time is running; while travelling; living company present; from day 24; the witness is available. beginning from day 0. Requires a brother without ruthless.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| Send a warning. He is not collecting in our name. | Current scene conditions | The witness writes that the company authorized neither the collection nor its promises. |
| We have no road to sell. Deal with your own nephew. | Current scene conditions | You tell him the company has no road to sell. |

[Complete scene and alternatives](../../content/events/95_01_later_oath_discovery.json)

### What the Lane Heard

![What the Lane Heard illustration](assets/gfx__ui__events__ne_road_letter.png)

The nephew arrives wearing a brighter patch where his pilgrimage badge used to be.

**Eligibility:** while world time is running; while travelling; living company present; from day 24; the witness is available. the book chapter of Later Oath, at least 1 day after the previous stage. Requires a brother without ruthless, and the original Ashen Oath recipient.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| He reads the correction to the donors before returning their money. | Current scene conditions | You make the nephew begin with what he collected and what he promised. |
| Let the brother who tried the stone hear what he has done. | the master is available | You send for the master. |
| His uncle takes him home and handles the repayments. We are done. | Current scene conditions | You tell the drover to take him home and handle the repayments. |

[Complete scene and alternatives](../../content/events/95_02_later_oath_book.json)

### What the Lane Heard

![What the Lane Heard illustration](assets/gfx__ui__events__ne_road_letter.png)

The nephew stands beside his uncle, rolling the donor list until the paper begins to split.

**Eligibility:** while world time is running; while travelling; living company present; from day 24; the witness is available. the master chapter of Later Oath, at least 1 day after the previous stage. Requires a brother without ruthless, and the original Ashen Oath recipient.

| Choice | Requirements | Outcome and explicit effects |
| --- | --- | --- |
| The master will hear the proposal. Accept the supervised work. | the master is available | The master asks who buys the tools and feeds the workers. |
| Have the master confront the claim before we send him back. | the master is available | You have the master set the print beside the donor list. |
| I will settle it. Return the money and read the correction. | Current scene conditions | You settle it yourself: return the remaining money, explain the false promise wherever it was made, and have the uncle supervise it. |

[Complete scene and alternatives](../../content/events/95_03_later_oath_master.json)

## Every camp vignette

These are **100 authored vignettes**, not one hundred long quest chains. Their component variants adapt ordinary scenes to the eligible brothers and facts. A factual role can require a particular background, native trait, recent deed, service length or company record. Reading the same pending scene again preserves its chosen participants and words.

The finite optional effects are small: mood ±0.25; XP +15; crowns ±20; food ±2; tools ±1; medicine ±1; ammunition ±2; or a nonstacking +1 Fatigue recovery until the next day. Each choice below lists its actual effect. A choice without one has no configured resource or stat reward. Eligibility and repeat limits remain separate from the Story Director's general pacing.

### A Clean Strip

![A Clean Strip illustration](assets/gfx__ui__events__ne_081_kept_bandage.png)

The patient catches the helper reaching for his outer wrap.

**Eligibility:** from day 5; at least 2 living brothers. Requires an injured brother. Rarity: common. At most 3 occurrences, at least 100 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Use a fresh strip from the medicine roll. (1 medicine) | −1 medicine; +0.25 mood for the patient | None beyond the scene |
| Wash the spare strip and dry it by the fire. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/bandage_water.json)

### Bare Hand on the Door

![Bare Hand on the Door illustration](assets/gfx__ui__events__ne_shield_and_door.png)

The deserter catches the rim of the militia's shield before it reaches the cottage door.

**Eligibility:** from day 11; at least 2 living brothers; during daylight; near a settlement. Requires one of Deserter, and equipped with a shield. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Knuckles. We are asking for water. | No numerical effect | None beyond the scene |
| Keep the shield up. Knock gently. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/bare_knock.json)

### The Last Move

![The Last Move illustration](assets/gfx__ui__events__ne_0115_board_piece.png)

After supper, a sleeve catches the small board between the player and the opponent.

**Eligibility:** from day 5; at least 2 living brothers; at night. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Put it at the agreed start. Let him take that turn again. | No numerical effect | None beyond the scene |
| Keep the rest as it stands. Agree a place for that one. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/board_piece.json)

### A Borrowed Cup

![A Borrowed Cup illustration](assets/gfx__ui__events__ne_081_extra_spoon.png)

The owner holds out a hand for the cup he lent the borrower.

**Eligibility:** from day 5; at least 2 living brothers; at night. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Pour it into my bowl. | No numerical effect | None beyond the scene |
| Let him finish first. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/borrowed_cup.json)

### The Boundary Stone

![The Boundary Stone illustration](assets/gfx__ui__events__ne_road_stone.png)

A local shepherd plants his staff beside the boulder blocking the wagon.

**Eligibility:** from day 10; at least 2 living brothers; in the mountains; during daylight; away from settlements. Requires one of Shepherd. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Unload the heaviest bundles and go around. | No numerical effect | None beyond the scene |
| Shift it just far enough, then put it back. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/boundary_stone.json)

### A Turn at the Target

![A Turn at the Target illustration](assets/gfx__ui__events__ne_ten_breaths_before_shot.png)

The archer takes aim, lowers his weapon and adjusts his feet.

**Eligibility:** from day 5; at least 2 living brothers; during daylight. Requires equipped with a ranged weapon, and equipped with a ranged weapon. Rarity: common. At most 3 occurrences, at least 90 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Three shots each. Lowering the weapon counts as a shot. | No numerical effect | None beyond the scene |
| Take one shot each. I will count the time. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/bow_wait.json)

### The Bigger Bowl

![The Bigger Bowl illustration](assets/gfx__ui__events__ne_road_onion.png)

The complainer sets his deep bowl beside the server's shallow one. The stew stands at the same height. "You think I can't see?" the server offers to exchange them. the complainer says that would merely put the stolen supper in a different hand. A third man leans over the bowls to judge and is told by both to keep his beard out.

**Eligibility:** from day 5; at least 3 living brothers. Rarity: common. At most 3 occurrences, at least 80 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| One level ladle each. Use the ladle to measure. | No numerical effect | None beyond the scene |
| Swap the bowls tonight. Reverse the serving order tomorrow. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/bowl_measure.json)

### A Little Light

![A Little Light illustration](assets/gfx__ui__events__ne_road_letter.png)

The seated has nearly finished a letter when the mate reaches for the candle.

**Eligibility:** from day 9; at least 2 living brothers; at night. Requires one of Historian. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Let him finish the line. Then find the button. | No numerical effect | None beyond the scene |
| Hold the light low. Find it, then finish the letter. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/candle_up.json)

### Not for a Watch

![Not for a Watch illustration](assets/gfx__ui__events__ne_0115_board_piece.png)

The gambler has proposed a new stake for the board: the loser takes the winner's dawn watch.

**Eligibility:** from day 11; at least 4 living brothers; at night. Requires one of Gambler. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Bowls, not watches. Play on. | No numerical effect | None beyond the scene |
| No duties on the board. Finish for the game itself. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/chore_stake.json)

### The Bucket Below

![The Bucket Below illustration](assets/gfx__ui__events__ne_road_bell.png)

The holder lifts the lantern over the cistern lip.

**Eligibility:** from day 12; at least 2 living brothers; at night; away from settlements. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Secure him and let him free the bucket. | No numerical effect | None beyond the scene |
| Mark the cistern and leave the bucket. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/cistern_short.json)

### The Clasp Weight

![The Clasp Weight illustration](assets/gfx__ui__events__ne_road_tollhouse.png)

The broker has spread the owner's spare coat across his counter.

**Eligibility:** from day 11; at least 2 living brothers; during daylight; near a settlement. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Sell the clasps for the company. (Gain 20 crowns) | +20 crowns | None beyond the scene |
| Keep the clasps. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/clasp_weight.json)

### Before the Bread

![Before the Bread illustration](assets/gfx__ui__events__ne_water_in_the_basin.png)

The worker dips a dirty cloth in the basin beside the bread. the butcher catches his wrist before the second dip. "Hands. That is for hands." the worker shows him the hand holding the cloth. The butcher turns the bowl so you can see the grit settling. He says he can distinguish the two without help from a philosopher.

**Eligibility:** from day 5; at least 3 living brothers. Requires one of Butcher. Rarity: common. At most 3 occurrences, at least 100 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Keep this basin for hands. Put the cloths by the bucket. | No numerical effect | None beyond the scene |
| Move the basin away. Finish the cloths, then refill it. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/clean_basin.json)

### The Copper Disk

![The Copper Disk illustration](assets/gfx__ui__events__ne_road_copper.png)

A farmer is trying to pull a copper disk off the fence post the archer chose for a target.

**Eligibility:** from day 9; at least 2 living brothers; during daylight; away from settlements. Requires equipped with a ranged weapon. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Buy the disk for his target. (20 crowns) | −20 crowns | None beyond the scene |
| Remove the disk. He can shoot bare wood. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/copper_disk.json)

### The Right of Way

![The Right of Way illustration](assets/gfx__ui__events__ne_081_dry_crossing.png)

A drover is halfway onto the bridge with his goats when the knight tells him to stand aside.

**Eligibility:** from day 12; at least 2 living brothers; during daylight; away from settlements. Requires one of Hedge Knight. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Wait. He was on the bridge first. | No numerical effect | None beyond the scene |
| Help him get the goats over, then bring the company. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/crossing_order.json)

### Twenty Crowns for the Cup

![Twenty Crowns for the Cup illustration](assets/gfx__ui__events__ne_0115_market_corner.png)

A stallholder has offered twenty crowns for the vagabond's tin cup.

**Eligibility:** from day 8; at least 2 living brothers; during daylight; near a settlement. Requires one of Vagabond. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Take his offer for the company. (Gain 20 crowns) | +20 crowns | None beyond the scene |
| Keep your cup. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/cup_sale.json)

### The Cup at First Light

![The Cup at First Light illustration](assets/gfx__ui__events__ne_081_second_bell.png)

The ringer strikes a cup against the wagon rim.

**Eligibility:** from day 8; at least 2 living brothers; during daylight. Requires one of Daytaler. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Wake him. He walks with the rest. | No numerical effect | None beyond the scene |
| Let him ride until the next halt. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/dawn_cup.json)

### Who Holds the Lantern?

![Who Holds the Lantern? illustration](assets/gfx__ui__events__ne_081_watchman_dawn.png)

Daylight has reached the tents.

**Eligibility:** from day 5; at least 2 living brothers; during daylight. Rarity: common. At most 3 occurrences, at least 100 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Stand up and hand it over. That is the change. | No numerical effect | None beyond the scene |
| Give me the lantern. Change places while I hold it. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/dawn_relief.json)

### Not That Word

![Not That Word illustration](assets/gfx__ui__events__ne_road_verse.png)

The singer has made a verse about one of the company's defeats.

**Eligibility:** from day 18; at least 4 living brothers; on a road; during daylight; at least 1 recorded defeat. Requires one of Minstrel. Rarity: rare. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Put the song away. | No numerical effect | None beyond the scene |
| Try it once without the insult. Do not pass it off as testimony. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/defeat_verse.json)

### The Drinking Basin

![The Drinking Basin illustration](assets/gfx__ui__events__ne_water_in_the_basin.png)

The hurt reaches towards the drinking basin with his grubby outer wrap.

**Eligibility:** from day 8; at least 2 living brothers; during daylight. Requires an injured brother. Rarity: uncommon. At most 2 occurrences, at least 40 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Pour a little into the cup. Wash the cover separately. | No numerical effect | None beyond the scene |
| Use the clean rag to wipe it. Keep the cup. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/drinking_basin.json)

### The Dry Blanket

![The Dry Blanket illustration](assets/gfx__ui__events__ne_dry_blanket.png)

The dry blanket is stretched between the newer and the longer.

**Eligibility:** from day 7; at least 2 living brothers; during daylight. Requires no more than 12 company days, and at least 40 company days. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Return it to the man who packed it dry. | No numerical effect | None beyond the scene |
| Shared baggage, shared blankets. Let the newer man keep it. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/dry_claim.json)

### Before His Supper Cools

![Before His Supper Cools illustration](assets/gfx__ui__events__ne_081_extra_spoon.png)

The brother's supper has stopped steaming.

**Eligibility:** from day 5; at least 2 living brothers; at night. Requires a recorded first lifetime kill deed within 3 days. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Sit here with us. Pass him the bread. | +0.25 mood for the brother | None beyond the scene |
| Take the warm place by the baggage. Eat in your own time. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/first_kill_supper.json)

### A Place at Supper

![A Place at Supper illustration](assets/gfx__ui__events__ne_081_extra_spoon.png)

The newcomer has a spoon but no supper. Every time the server points to the empty place, he steps out of another man's way. "That place," the server says. "Whose?" "Yours, if you get there before I eat it." He looks from the empty place to the occupied benches, waiting for somebody to object.

**Eligibility:** from day 5; at least 3 living brothers; at night. Requires the newest eligible recruit; no more than 3 company days. Rarity: common. At most 3 occurrences, at least 100 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| That place is yours. Sit and eat. | +0.25 mood for the newcomer | None beyond the scene |
| Help with the bowls, then take that place. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/first_supper.json)

### Something in the Flour

![Something in the Flour illustration](assets/gfx__ui__events__ne_road_onion.png)

The miller spits a hard grain into his palm and takes the flour away from the cook.

**Eligibility:** from day 5; at least 2 living brothers. Requires one of Miller. Rarity: common. At most 3 occurrences, at least 100 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Sift the flour. Keep the grit out of the pot. | No numerical effect | None beyond the scene |
| Use the bread. Set the flour aside for sorting. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/flour_sieve.json)

### The Borrowed Pot

![The Borrowed Pot illustration](assets/gfx__ui__events__ne_road_kiln.png)

At a mountain kiln, a potter is trying to pull a cracked cooking pot from the helper's hands.

**Eligibility:** from day 14; at least 2 living brothers; in the mountains; during daylight; away from settlements. Requires one of Mason. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Help carry her clay. We did borrow the pot. | No numerical effect | None beyond the scene |
| Return the pot. An old crack is not our debt. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/foreign_pot.json)

### The Green Plank

![The Green Plank illustration](assets/gfx__ui__events__ne_081_carter_room.png)

The carter has one nail started in the replacement board on the cart bed.

**Eligibility:** from day 9; at least 2 living brothers; during daylight. Requires one of Lumberjack. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Nail it in. We will watch for the warp. | No numerical effect | None beyond the scene |
| Rope the sacks onto the sound boards for now. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/green_plank.json)

### The Grip

![The Grip illustration](assets/gfx__ui__events__ne_road_fencing.png)

The master asks the sellsword to hold a practice blade still.

**Eligibility:** from day 16; at least 2 living brothers; during daylight. Requires one of Swordmaster. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Leave the lesson for another time. | No numerical effect | None beyond the scene |
| Let them make the test. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/grip_lesson.json)

### Half a Shave

![Half a Shave illustration](assets/gfx__ui__events__ne_barber_faces.png)

The barber has cleared one cheek of the knight's face.

**Eligibility:** from day 9; at least 2 living brothers; during daylight; near a settlement. Requires one of Hedge Knight. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Pay the twenty crowns. Finish the shave. | −20 crowns | None beyond the scene |
| Get up. The company is not paying for it. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/half_shave.json)

### Half Speed

![Half Speed illustration](assets/gfx__ui__events__ne_road_fencing.png)

The teacher holds up a blunted practice blade.

**Eligibility:** from day 15; at least 2 living brothers; during daylight. Requires one of Retired Soldier; equipped with a melee weapon, and no more than 12 company days. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Put the blades away for today. | No numerical effect | None beyond the scene |
| One slow pass. Then stop. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/half_speed.json)

### The Wrong Three Marks

![The Wrong Three Marks illustration](assets/gfx__ui__events__ne_081_muster_name.png)

The newcomer has fetched three buckets for a job already finished.

**Eligibility:** from day 5; at least 2 living brothers. Requires the newest eligible recruit; no more than 7 company days, and at least 14 company days. Rarity: common. At most 3 occurrences, at least 100 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Put names beside the tasks. Explain the tally. | No numerical effect | None beyond the scene |
| Clear the finished jobs. Show only what remains. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/handover_marks.json)

### Under the Rim

![Under the Rim illustration](assets/gfx__ui__events__ne_barber_faces.png)

The customer shows the cutter where his hair catches beneath the helmet.

**Eligibility:** from day 5; at least 2 living brothers; near a settlement. Rarity: common. At most 3 occurrences, at least 100 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| A narrow trim at the neck. Show him each cut. | No numerical effect | None beyond the scene |
| Keep the hair. Tie it clear with a cloth strip. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/helmet_hair.json)

### A Finger of Blue

![A Finger of Blue illustration](assets/gfx__ui__events__ne_wrong_colours.png)

The noble points to the fraying edge of his cloak.

**Eligibility:** from day 12; at least 2 living brothers; during daylight. Requires one of Tailor, and one of Adventurous Noble. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Use the blue for his cloak. | No numerical effect | None beyond the scene |
| Save it for the baggage. Shorten the cloak instead. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/hem_or_cloth.json)

### The Knot Beneath the Load

![The Knot Beneath the Load illustration](assets/gfx__ui__events__ne_count_the_packs.png)

The fisher needs the bundle at the bottom.

**Eligibility:** from day 5; at least 2 living brothers. Requires one of Fisherman. Rarity: common. At most 3 occurrences, at least 110 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Lift the packs. Retie it with the knot on top. | No numerical effect | None beyond the scene |
| Work in the loop. Leave a clear end to pull. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/hook_line.json)

### A Draught Through the Kiln

![A Draught Through the Kiln illustration](assets/gfx__ui__events__ne_road_kiln.png)

The scout has found a dry kiln arch.

**Eligibility:** from day 5; at least 2 living brothers; in the mountains; away from settlements. Requires one of Miner. Rarity: common. At most 3 occurrences, at least 130 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Keep the load at the entrance. Nobody goes farther in. | No numerical effect | None beyond the scene |
| Stay outside. Shelter the load against the wall. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/kiln_draft.json)

### The Lee of the Kiln

![The Lee of the Kiln illustration](assets/gfx__ui__events__ne_road_kiln.png)

The miner is unrolling his blanket against the sheltered side of a kiln.

**Eligibility:** from day 14; at least 2 living brothers; in the mountains; during daylight; away from settlements. Requires one of Miner. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Rest clear of the kiln for now. | No numerical effect | None beyond the scene |
| Let it cool. Take the sheltered spot afterward. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/kiln_lee.json)

### The Wood Underneath

![The Wood Underneath illustration](assets/gfx__ui__events__ne_081_new_banner.png)

The woodman lifts the bottom of the woodpile and finds wet twigs beneath a log.

**Eligibility:** from day 5; at least 3 living brothers. Requires one of Lumberjack. Rarity: common. At most 3 occurrences, at least 110 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Restack it. Small wood at the sheltered end. | No numerical effect | None beyond the scene |
| Split enough for the next watch. Leave the pile standing. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/kindling_stack.json)

### The Knife at the Fire

![The Knife at the Fire illustration](assets/gfx__ui__events__ne_road_brawl.png)

The brawler has the deserter pinned against a rolled blanket.

**Eligibility:** from day 13; at least 3 living brothers; at night; away from settlements. Requires one of Brawler. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Put the knife away. Both of you sit down. | No numerical effect | None beyond the scene |
| Send the borrower to help the picket. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/knife_at_fire.json)

### A Light for the Latecomers

![A Light for the Latecomers illustration](assets/gfx__ui__events__ne_081_watchman_dawn.png)

The relief has covered the lantern at the entrance to camp.

**Eligibility:** from day 11; at least 4 living brothers; in forest; at night; away from settlements. Requires one of Militia. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Leave the light showing until they come in. | No numerical effect | None beyond the scene |
| Screen it. Send him to guide them back. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/lantern_post.json)

### The Letter He Still Has

![The Letter He Still Has illustration](assets/gfx__ui__events__ne_road_letter.png)

The messenger has kept a sealed letter from his old work.

**Eligibility:** from day 14; at least 2 living brothers; at night. Requires one of Messenger. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Keep it sealed. Ask another carrier when we find one. | No numerical effect | None beyond the scene |
| Open it and read the full address. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/leftover_letter.json)

### One More Line

![One More Line illustration](assets/gfx__ui__events__ne_road_letter.png)

The writer has covered the sheet with a letter.

**Eligibility:** from day 5; at least 2 living brothers. Requires one of Messenger. Rarity: common. At most 3 occurrences, at least 90 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Keep the supper. Shorten the greetings. | No numerical effect | None beyond the scene |
| Turn the sheet. Put the last line along the edge. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/letter_margin.json)

### The Missing Sack

![The Missing Sack illustration](assets/gfx__ui__events__ne_0115_oven_door.png)

The miller counts the small sacks on the baker's cart.

**Eligibility:** from day 8; at least 2 living brothers; during daylight; near a settlement. Requires one of Miller. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Wait for the missing sack. | No numerical effect | None beyond the scene |
| Let the bakery sort it out. Move the cart. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/loaf_count.json)

### Where the Price Ends

![Where the Price Ends illustration](assets/gfx__ui__events__ne_0115_market_corner.png)

A buyer has paid for a sack at a market stall and is refusing to lift it.

**Eligibility:** from day 5; at least 2 living brothers; during daylight; near a settlement. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Can you agree on a delivery now? | No numerical effect | None beyond the scene |
| I was not there. Ask your witness. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/market_witness.json)

### The Leaning Load

![The Leaning Load illustration](assets/gfx__ui__events__ne_road_mire.png)

At each rut the hauler has to put his shoulder against the cart.

**Eligibility:** from day 5; at least 2 living brothers; in marshland; away from settlements. Requires one of Caravan Hand. Rarity: common. At most 3 occurrences, at least 120 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Repack it. Heavy bundles low and in the middle. | No numerical effect | None beyond the scene |
| Carry that bundle separately over this stretch. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/mire_axle.json)

### The Morning Word

![The Morning Word illustration](assets/gfx__ui__events__ne_road_password.png)

The sentry has a spear across the path.

**Eligibility:** from day 7; at least 4 living brothers; at night. Requires no more than 10 company days, and at least 30 company days. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Keep the old word until the watch changes. | No numerical effect | None beyond the scene |
| Teach him the new word. Tell every post. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/morning_word.json)

### Before the Column Moves

![Before the Column Moves illustration](assets/gfx__ui__events__ne_081_muster_name.png)

The knight wants the roll finished from the wagon.

**Eligibility:** from day 11; at least 3 living brothers; during daylight; away from settlements. Requires one of Hedge Knight. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Finish the count before we move. | No numerical effect | None beyond the scene |
| Start moving. Finish from the wagon. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/muster_count.json)

### To the Next Gate

![To the Next Gate illustration](assets/gfx__ui__events__ne_0115_market_corner.png)

A stallholder asks whether his younger brother can walk behind your baggage as far as the gate.

**Eligibility:** from day 10; at least 2 living brothers; during daylight; near a settlement. Requires one of Peddler. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| We have enough quarrels. He goes his own way. | No numerical effect | None beyond the scene |
| He walks with us until the gate. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/next_gate.json)

### The Odd Boot

![The Odd Boot illustration](assets/gfx__ui__events__ne_hundred_fires.png)

The clerk counts the boots drying beside the fire.

**Eligibility:** from day 6; at least 2 living brothers; at night. Requires one of Servant. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Mark the missing boot and finish the count. | No numerical effect | None beyond the scene |
| Look for it before marking anyone short. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/odd_boot.json)

### The Name in the Chorus

![The Name in the Chorus illustration](assets/gfx__ui__events__ne_081_old_name.png)

The singer has put the sellsword into a new chorus.

**Eligibility:** from day 12; at least 4 living brothers; in forest; at night. Requires one of Minstrel. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Use his name. Find another way to sing it. | No numerical effect | None beyond the scene |
| Keep the nickname in the song. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/old_name_song.json)

### One at a Time

![One at a Time illustration](assets/gfx__ui__events__ne_081_dry_crossing.png)

The crosser has stopped where the bridge bows.

**Eligibility:** from day 8; at least 3 living brothers; during daylight; away from settlements. Requires one of Caravan Hand. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Pass the loads over first. Men cross light. | No numerical effect | None beyond the scene |
| Each man carries his own. Leave a full span between them. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/one_at_a_time.json)

### The Purse on the Crate

![The Purse on the Crate illustration](assets/gfx__ui__events__ne_081_crown_chorus.png)

The thief is trying to count his own purse while a song gathers round the fire.

**Eligibility:** from day 10; at least 3 living brothers; at night. Requires one of Thief. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Finish the count. Keep the singer out of it. | No numerical effect | None beyond the scene |
| Put it away. Count somewhere quieter. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/open_purse.json)

### The Oven Door

![The Oven Door illustration](assets/gfx__ui__events__ne_0115_oven_door.png)

The bakehouse has bought an iron oven door and forgotten the cost of moving it.

**Eligibility:** from day 5; at least 3 living brothers; during daylight; near a settlement. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Pay the porter. (20 crowns) | −20 crowns | None beyond the scene |
| We will carry it to the oven. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/oven_door.json)

### The Name He Uses

![The Name He Uses illustration](assets/gfx__ui__events__ne_081_muster_name.png)

At muster, the noble starts to repeat a clerk's claim from the last town: the bastard is the unacknowledged son of a northern count.

**Eligibility:** from day 16; at least 3 living brothers; during daylight. Requires one of Bastard, and one of Disowned Noble. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Use the name he gave us. | No numerical effect | None beyond the scene |
| Mention the clerk's claim once. Then use his own name. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/own_name.json)

### Off the Fire

![Off the Fire illustration](assets/gfx__ui__events__ne_count_the_packs.png)

The carter has laid the wet packs beside the fire.

**Eligibility:** from day 8; at least 2 living brothers; during daylight. Requires one of Caravan Hand. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Empty them. Dry the leather slowly. | No numerical effect | None beyond the scene |
| Spread them out. Keep the loads packed. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/pack_fire.json)

### A Place for Everything

![A Place for Everything illustration](assets/gfx__ui__events__ne_count_the_packs.png)

The newcomer searches the wrong bundle, finds two socks and asks where the bowls live.

**Eligibility:** from day 5; at least 2 living brothers. Requires the newest eligible recruit; no more than 5 company days, and at least 14 company days. Rarity: common. At most 3 occurrences, at least 90 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Give him a small bundle for his own things. | No numerical effect | None beyond the scene |
| Mark the flap. Keep the eating gear together. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/pack_places.json)

### Beside the New Seal

![Beside the New Seal illustration](assets/gfx__ui__events__ne_0115_parcel_seal.png)

The carrier's parcel is tied, but the wax has split at a bend in the cord.

**Eligibility:** from day 5; at least 2 living brothers; on a road; during daylight. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| I can mark that I saw you seal it. | No numerical effect | None beyond the scene |
| I won't mark it. I'd show the sender. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/parcel_seal.json)

### The Point Stays

![The Point Stays illustration](assets/gfx__ui__events__ne_road_fencing.png)

The knight has stopped a practice thrust just short of the squire's chest.

**Eligibility:** from day 15; at least 2 living brothers; during daylight. Requires one of Squire, and one of Hedge Knight. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Lower it. Let him show the correction. | No numerical effect | None beyond the scene |
| Answer him first. Then reset. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/point_stays.json)

### Sit With the Pot

![Sit With the Pot illustration](assets/gfx__ui__events__ne_soldier_scars.png)

The cook has filled a bowl and set it aside for himself, but every time he reaches for it another man comes up to the pot.

**Eligibility:** from day 8; at least 4 living brothers; during daylight; a battle within the last 2 days. Requires one of Butcher. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Take a few mouthfuls. The pot can wait. | No numerical effect | None beyond the scene |
| Finish the line. I will save him a place. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/pot_seat.json)

### Behind the Line

![Behind the Line illustration](assets/gfx__ui__events__ne_0115_practice_audience.png)

Two children begin copying the practiser's footwork.

**Eligibility:** from day 5; at least 2 living brothers; during daylight; near a settlement. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Scratch them a line to stand behind. | No numerical effect | None beyond the scene |
| Enough practice. Let them have the patch. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/practice_audience.json)

### Under the Bedroom

![Under the Bedroom illustration](assets/gfx__ui__events__ne_0115_quiet_roof.png)

The performer taps a spoon against an empty pan and calls out the inn's supper as though announcing a royal visit. the witness laughs so hard he misses the next item. The innkeeper comes across the room. “My child's trying to sleep above you. Take that out from under the bedroom.”

**Eligibility:** from day 5; at least 3 living brothers; near a settlement. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Take your performance into the yard. | No numerical effect | None beyond the scene |
| Put it away. We have baggage to move. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/quiet_roof.json)

### A Little Maintenance

![A Little Maintenance illustration](assets/gfx__ui__events__ne_count_the_packs.png)

The brother has spent the halt persuading a buckle pin through its hole. It works whenever he means only to demonstrate the fault. The moment he tries to fasten it, the pin catches. He glances up to see whether you witnessed its last betrayal.

**Eligibility:** from day 5; at least 1 living brother. Rarity: common. At most 20 occurrences, at least 28 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Leave him to it. | +0.25 mood for the brother | None beyond the scene |
| Let him take a quiet rest. | +1 Fatigue recovery until the next day, nonstacking for the brother | has Dexterous |

[Complete vignette and text components](../../content/vignettes/quiet_work.json)

### The Second Track

![The Second Track illustration](assets/gfx__ui__events__ne_0115_survey_book.png)

The slayer kneels beside a line of flattened reeds near the wagon track.

**Eligibility:** from day 15; at least 2 living brothers; in marshland; during daylight; away from settlements. Requires one of Beast Slayer. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Look as far as the pool. Stay together. | No numerical effect | None beyond the scene |
| Leave it. Keep the company together. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/reed_track.json)

### A Poor Net

![A Poor Net illustration](assets/gfx__ui__events__ne_road_swim.png)

The fisher holds a wet shirt above a wide marsh channel.

**Eligibility:** from day 9; at least 2 living brothers; in marshland; during daylight; away from settlements. Requires one of Fisherman. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| He borrowed it. He can wear it back. | No numerical effect | None beyond the scene |
| Hang it from the baggage. He helps mend it tonight. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/river_hitch.json)

### The Shirt on the Bank

![The Shirt on the Bank illustration](assets/gfx__ui__events__ne_road_swim.png)

The swimmer is waist-deep in a marsh channel, probing the bottom with a stick.

**Eligibility:** from day 8; at least 2 living brothers; in marshland; during daylight; away from settlements. Requires one of Fisherman. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Guard his things while he checks the bottom. | No numerical effect | None beyond the scene |
| Call him out. Use the crossing we have. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/river_shirt.json)

### Between Halts

![Between Halts illustration](assets/gfx__ui__events__ne_road_lost_road.png)

Dust has joined the company without asking a wage. At the halt a man shakes enough from his cloak to make the fellow beside him move. That man shakes his own cloak back. For a while the quarrel has an unusually visible frontier.

**Eligibility:** from day 5; at least 2 living brothers; on a road. Rarity: common. At most 20 occurrences, at least 28 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Keep moving. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/road_interval.json)

### The Borrowed Basket

![The Borrowed Basket illustration](assets/gfx__ui__events__ne_0115_market_corner.png)

The stallholder catches the hand by the basket handle as he turns toward the company carts.

**Eligibility:** from day 8; at least 2 living brothers; during daylight; near a settlement. Requires one of Peddler. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Empty it into the cloth. Return her basket now. | No numerical effect | None beyond the scene |
| He brings it straight back after unloading. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/sack_mouth.json)

### Salt in the Helmet

![Salt in the Helmet illustration](assets/gfx__ui__events__ne_road_dice.png)

The dice are in a helmet.

**Eligibility:** from day 7; at least 2 living brothers; at night. Requires one of Gambler. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| No throw, no wager. Return the salt. | No numerical effect | None beyond the scene |
| Let the wager stand. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/salt_helmet.json)

### Tomorrow's Meat

![Tomorrow's Meat illustration](assets/gfx__ui__events__ne_0118_salt_tomorrow.png)

The raider has unwrapped the salt meat beside the pot.

**Eligibility:** from day 8; at least 2 living brothers; during daylight. Requires one of Raider. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Put the meat in tonight's pot. | No numerical effect | None beyond the scene |
| Keep it for the morning. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/salt_tomorrow.json)

### The Saved Fat

![The Saved Fat illustration](assets/gfx__ui__events__ne_0115_quiet_roof.png)

The landlady sets a pan between the payer and the mate.

**Eligibility:** from day 8; at least 2 living brothers; at night; near a settlement. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Pay for the fat and jug. (20 crowns) | −20 crowns | None beyond the scene |
| Finish outside. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/saved_fat.json)

### The Number on the Scrap

![The Number on the Scrap illustration](assets/gfx__ui__events__ne_road_letter.png)

The historian is copying a route when the messenger puts a finger beside the distance.

**Eligibility:** from day 13; at least 2 living brothers; at night. Requires one of Historian, and one of Messenger. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Keep the cart route on this copy. | No numerical effect | None beyond the scene |
| Put in both routes. Mark the footpath clearly. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/scrap_number.json)

### Before Anyone Eats

![Before Anyone Eats illustration](assets/gfx__ui__events__ne_soldier_scars.png)

The cook is serving the pot when the hungry points to the empty rise behind the camp.

**Eligibility:** from day 6; at least 4 living brothers; during daylight; away from settlements. Requires the brother with the lowest mood. Rarity: common. At most 2 occurrences, at least 45 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Send them up. Keep their portions warm. | No numerical effect | None beyond the scene |
| Feed them first. They go straight to the rise. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/sentries_first.json)

### Turn the Page

![Turn the Page illustration](assets/gfx__ui__events__ne_road_letter.png)

The first brother turns the battle sketch towards you. the second brother turns it back. "He came from there." "That was behind me." Drawing from opposite ends of the table has put each man's beginning through the other's name. One has marked a position twice to prove it existed. The other has crossed both out.

**Eligibility:** from day 10; at least 2 living brothers. Requires has a recorded shared battle with the first brother within 7 days. Rarity: uncommon. At most 2 occurrences, at least 120 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Choose one end of the page. Mark the direction with an arrow. | No numerical effect | None beyond the scene |
| Make two sketches. Start each from where you stood. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/shared_battle_map.json)

### Leave That Fight Out

![Leave That Fight Out illustration](assets/gfx__ui__events__ne_081_name_rings.png)

The first brother has suggested a verse about the fight he and the second brother shared recently.

**Eligibility:** from day 14; at least 3 living brothers; at night. Requires has a recorded shared battle with the first brother within 14 days. Rarity: rare. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Leave the fight out. Find them another song. | No numerical effect | None beyond the scene |
| Only that they were there. No borrowed deeds. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/shared_verse.json)

### Sideways Through

![Sideways Through illustration](assets/gfx__ui__events__ne_shield_and_door.png)

The carrier has wedged a shield across the store doorway.

**Eligibility:** from day 5; at least 3 living brothers; near a settlement. Requires equipped with a shield. Rarity: common. At most 3 occurrences, at least 100 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Shield first, then the baggage. One man at a time. | No numerical effect | None beyond the scene |
| Set the bundles down in the yard. Sort them there. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/shield_at_door.json)

### The Short Nails

![The Short Nails illustration](assets/gfx__ui__events__ne_0115_shoe_nails.png)

The brother holds his loose sole down on the cobbler's bench.

**Eligibility:** from day 5; at least 2 living brothers; during daylight; near a settlement. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Pay for the proper work. (20 crowns) | −20 crowns | None beyond the scene |
| Leave it for now. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/shoe_nails.json)

### A Short Account

![A Short Account illustration](assets/gfx__ui__events__ne_081_new_banner.png)

The recruit asks the older hand how to recognize a field that is about to go badly. The long-serving hand points at the mud on their boots.

**Eligibility:** from day 5; at least 2 living brothers. Requires the brother with the most recorded battles; at least 50 recorded battles; at least 30 company days, and the newest eligible recruit; no more than 10 company days. Rarity: common. At most 20 occurrences, at least 28 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Enough stories. On your feet. | +15 XP for the recruit | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/short_account.json)

### The Captain's Loaf

![The Captain's Loaf illustration](assets/gfx__ui__events__ne_0115_market_corner.png)

A baker holds up a new board for his stall: "The Captain's Loaf." Beneath the words, he has painted a sword and an enormous piece of bread.

**Eligibility:** from day 10; at least 2 living brothers; during daylight; near a settlement. Requires one of Miller. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Taste it. He may use that name for the loaf. | No numerical effect | None beyond the scene |
| Leave the captain out of his bread. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/short_flour.json)

### The Short Rope

![The Short Rope illustration](assets/gfx__ui__events__ne_road_mire.png)

The wagon wheel has sunk in black mud.

**Eligibility:** from day 9; at least 2 living brothers; in marshland; during daylight. Requires one of Farmhand. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Use the tent line before pulling. | No numerical effect | None beyond the scene |
| Pull on what we have. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/short_rope.json)

### The Spare Shroud

![The Spare Shroud illustration](assets/gfx__ui__events__ne_tools_for_the_dead.png)

The digger has laid a spare shroud across the tailboard.

**Eligibility:** from day 20; at least 2 living brothers; during daylight; away from settlements; at least 1 recorded fallen company brother. Rarity: rare. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Bury the empty shroud and raise a stone. | No numerical effect | None beyond the scene |
| Raise the stone. Keep the shroud for someone who needs it. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/shroud_shovel.json)

### Under the Strap

![Under the Strap illustration](assets/gfx__ui__events__ne_wrong_colours.png)

The hurt puts his pack down for the third time.

**Eligibility:** from day 9; at least 2 living brothers; during daylight. Requires one of Tailor, and an injured brother. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Use the long blue cloth as a pad. | No numerical effect | None beyond the scene |
| Stitch the red around the strap. Save the blue. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/sling_cloth.json)

### A Small Purchase

![A Small Purchase illustration](assets/gfx__ui__events__ne_081_hundred_days.png)

The buyer has brought a small whetstone from the last supply stop. the witness tries its grit, finds no crack and announces that the company could use it. "You mean you could," the owner says. The other man has already turned his belt knife towards the light.

**Eligibility:** from day 5; at least 2 living brothers. Requires the newest eligible recruit, and the longest-serving eligible brother. Rarity: common. At most 20 occurrences, at least 28 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Put it in the company stores. (20 crowns) | −20 crowns; +1 tool | None beyond the scene |
| Keep your stone. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/small_purchase.json)

### Smoke on the Castle Road

![Smoke on the Castle Road illustration](assets/gfx__ui__events__ne_081_second_bell.png)

With greenskin raiders abroad, the militia has begun studying every ridge.

**Eligibility:** from day 22; at least 2 living brothers; on a road; during daylight; during the greenskin crisis. Requires one of Militia, and one of Caravan Hand. Rarity: rare. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Keep below the ridge. Use the field track. | No numerical effect | None beyond the scene |
| Stay on the road. Put a man forward to look. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/smoke_road.json)

### Unasked Advice

![Unasked Advice illustration](assets/gfx__ui__events__ne_081_carter_room.png)

Beside a stopped cart, the miner watches a teamster work another turn into the knot around his load.

**Eligibility:** from day 14; at least 2 living brothers; on a road; during daylight; away from settlements. Requires one of Caravan Hand. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Ask before helping. Let him choose. | No numerical effect | None beyond the scene |
| Show him the knot. Keep your hands off his load. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/snagged_rope.json)

### The Cord on the Pack

![The Cord on the Pack illustration](assets/gfx__ui__events__ne_count_the_packs.png)

The hunter lifts a pack and discovers that its extra binding is the poacher's snare cord.

**Eligibility:** from day 11; at least 2 living brothers; in forest; during daylight. Requires one of Hunter. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Cut it. The pack needs to move. | No numerical effect | None beyond the scene |
| Untie it. We can wait for one knot. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/snare_cord.json)

### Ash for the Pots

![Ash for the Pots illustration](assets/gfx__ui__events__ne_081_boots_chorus.png)

The tune has ended when the cultist asks for the fire ash to be left alone until morning.

**Eligibility:** from day 14; at least 3 living brothers; in forest; at night. Requires one of Cultist. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Leave the ash tonight. Wash the pots with what you have. | No numerical effect | None beyond the scene |
| Use the ash. The pots need cleaning. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/song_or_ward.json)

### The Spare Shovel

![The Spare Shovel illustration](assets/gfx__ui__events__ne_tools_for_the_dead.png)

A stopped farm cart has churned a rut across the track.

**Eligibility:** from day 18; at least 2 living brothers; during daylight; away from settlements. Requires one of Gravedigger. Rarity: rare. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Lend it. Let the farmer mend his road. | No numerical effect | None beyond the scene |
| Then clear it yourself. Keep hold of the shovel. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/spare_shovel.json)

### An Empty Stall

![An Empty Stall illustration](assets/gfx__ui__events__ne_0115_market_corner.png)

An empty stall stands between two busy ones. the brother tries its shutter. It comes down crooked and stops against a swollen corner. “Give that a bench and you could do something with it,” he says. He holds the shutter up while you look inside. There is bare earth where a counter might stand.

**Eligibility:** from day 5; at least 2 living brothers; during daylight; near a settlement. Requires at least 14 company days. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| What would you sell? | No numerical effect | None beyond the scene |
| Show me what needs fixing first. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/stall_ambition.json)

### Two Lists

![Two Lists illustration](assets/gfx__ui__events__ne_road_letter.png)

The scribe's clean supply list has twice as many straps as the keeper's dirty one. The former historian explains that a pair contains two pieces. "I packed it as one bundle." "There are still two straps." The keeper fetches the bundle and drops it on the clean page. "Count that while I put the other one back."

**Eligibility:** from day 5; at least 2 living brothers. Requires one of Historian. Rarity: common. At most 3 occurrences, at least 100 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Write the units beside the numbers. | No numerical effect | None beyond the scene |
| Draw the bundles. Keep the old numbers. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/tally_copy.json)

### The Low Side of the Tent

![The Low Side of the Tent illustration](assets/gfx__ui__events__ne_dry_blanket.png)

The keeper lifts a blanket just as a trickle finds its lower edge.

**Eligibility:** from day 5; at least 1 living brother. Rarity: common. At most 3 occurrences, at least 75 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Cut a channel behind the tent. | No numerical effect | None beyond the scene |
| Move the rolls onto the higher ground. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/tent_runoff.json)

### Two Cloths

![Two Cloths illustration](assets/gfx__ui__events__ne_wrong_colours.png)

The picker wants blue round the lookout's helmet.

**Eligibility:** from day 6; at least 3 living brothers; during daylight; away from settlements. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Use the blue. Stand clear of the tree trunks. | No numerical effect | None beyond the scene |
| Use the red. Keep to the edge of the trees. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/two_cloths.json)

### The Unfinished Line

![The Unfinished Line illustration](assets/gfx__ui__events__ne_081_unfinished_song.png)

The singer reaches the line about the saint falling into a pigsty and stops.

**Eligibility:** from day 10; at least 4 living brothers; at night; away from settlements. Requires one of Minstrel, and one of Monk. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Take another song. | No numerical effect | None beyond the scene |
| Finish it. Let the minstrel play the saint. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/unfinished_line.json)

### The Stone in the Track

![The Stone in the Track illustration](assets/gfx__ui__events__ne_road_stone.png)

The hauler has both hands under a stone that will not quite move.

**Eligibility:** from day 5; at least 2 living brothers; in the mountains; away from settlements. Rarity: common. At most 3 occurrences, at least 120 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Clear the lower side. Shift it into the hollow. | No numerical effect | None beyond the scene |
| Leave the stone. Take the loads round separately. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/uphill_stone.json)

### The Flapping Corner

![The Flapping Corner illustration](assets/gfx__ui__events__ne_081_rain_needle.png)

The cover's loose corner slaps the wagon.

**Eligibility:** from day 5; at least 2 living brothers. Requires one of Tailor. Rarity: common. At most 3 occurrences, at least 90 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Hold it steady. Let him sew the patch. | No numerical effect | None beyond the scene |
| Fold the corner under and bind it for today. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/wagon_patch.json)

### The Last Dry Shirt

![The Last Dry Shirt illustration](assets/gfx__ui__events__ne_road_swim.png)

The holder guards the last dry shirt while its owner washes in the stream.

**Eligibility:** from day 5; at least 4 living brothers; in forest; during daylight; away from settlements. Rarity: common. At most 3 occurrences, at least 120 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Run a line to the branch. Keep the dry things at one end. | No numerical effect | None beyond the scene |
| Half out, half in. Wash in turns. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/washing_line.json)

### The Password Was Too Long

![The Password Was Too Long illustration](assets/gfx__ui__events__ne_road_password.png)

The sentry begins the challenge confidently, then forgets the reply.

**Eligibility:** from day 5; at least 2 living brothers; at night. Requires the newest eligible recruit; no more than 7 company days, and at least 14 company days. Rarity: common. At most 3 occurrences, at least 100 days apart.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Use the short version. Tell every man on watch. | No numerical effect | None beyond the scene |
| Keep it. Practise the whole exchange together. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/watch_word.json)

### The Crack in the Rim

![The Crack in the Rim illustration](assets/gfx__ui__events__ne_dry_well.png)

The nomad points to a cross cut into the well rim.

**Eligibility:** from day 18; at least 2 living brothers; during daylight; away from settlements. Requires one of Nomad. Rarity: rare. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Clear the loose stone and look. | No numerical effect | None beyond the scene |
| Leave the marked well alone. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/well_crack.json)

### The Wet Sack

![The Wet Sack illustration](assets/gfx__ui__events__ne_0115_market_corner.png)

The seller turns a sack on the grain stall.

**Eligibility:** from day 7; at least 2 living brothers; during daylight; near a settlement. Requires one of Peddler. Rarity: common. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Open it here. | No numerical effect | None beyond the scene |
| Take his money back and try another stall. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/wet_sack.json)

### The Hand at the Wheel

![The Hand at the Wheel illustration](assets/gfx__ui__events__ne_road_mire.png)

The carter braces on a dry hump with a rope round the loaded cart. the wild has both hands beneath the sunken wheel. "Pull." "Lift." They try together. The load rocks sideways. Each declares this proof that the other is doing it wrong. You stop them while the fingers beneath the rim still belong to their owner.

**Eligibility:** from day 12; at least 2 living brothers; in marshland; during daylight. Requires one of Caravan Hand. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Straighten the rope. Lift together on the count. | No numerical effect | None beyond the scene |
| Both on the rope. Free the wheel from the side. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/wheel_hand.json)

### The Word Along the File

![The Word Along the File illustration](assets/gfx__ui__events__ne_count_the_packs.png)

At the halt the speaker asks which word he should hear when you call the company back.

**Eligibility:** from day 5; at least 2 living brothers; at night. Requires a recorded company retreats deed within 7 days. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Listen for my call: 'Company, back to me.' | No numerical effect | None beyond the scene |
| Pass the whole order along the file. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/withdrawal_orders.json)

### Days He Saw

![Days He Saw illustration](assets/gfx__ui__events__ne_081_hundred_days.png)

The clerk wants one witness line for the recruit's service letter.

**Eligibility:** from day 20; at least 2 living brothers; during daylight. Requires at least 21 company days; a recorded veteran deed within 90 days, and no more than 20 company days. Rarity: rare. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Have him witness this company's service only. | No numerical effect | None beyond the scene |
| Let the company roll speak for itself. He need not witness it. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/witnessed_days.json)

### The Added Line

![The Added Line illustration](assets/gfx__ui__events__ne_road_letter.png)

The recruit lays a crumpled hiring notice beside the pay book.

**Eligibility:** from day 18; at least 2 living brothers; at night. Requires the longest-serving eligible brother, and no more than 15 company days. Rarity: uncommon. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Honor the joining payment this once. (20 crowns) | −20 crowns | None beyond the scene |
| I agreed to the book, not his added promise. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/written_rate.json)

### The Yard

![The Yard illustration](assets/gfx__ui__events__ne_0115_market_corner.png)

A reeve meets the speaker outside a harness stall with a shovel in his hand.

**Eligibility:** from day 16; at least 2 living brothers; during daylight; near a settlement; at least 1 recorded completed contract. Rarity: rare. Once per campaign.

| Choice | Effect | Additional condition |
| --- | --- | --- |
| Clean his corner and be done with it. | No numerical effect | None beyond the scene |
| Find another harness seller. | No numerical effect | None beyond the scene |

[Complete vignette and text components](../../content/vignettes/yard_manure.json)

## Location chapter screens

The two location chapters use these named screens and choices in addition to the road-event catalogue. Some are repeatable service menus or result screens within the same chapter, not additional independent adventures. Their numerical rules, costs and permanent consequences are explained in the Old Craft and Third Witness sections above.

### Old Craft screens

| Chapter illustration | Subject |
| --- | --- |
| ![Old Craft alchemist illustration](assets/gfx__ui__events__ne_oldcraft_alchemist.png) | Alchemist |
| ![Old Craft apprentice illustration](assets/gfx__ui__events__ne_oldcraft_apprentice.png) | Apprentice |
| ![Old Craft basin illustration](assets/gfx__ui__events__ne_oldcraft_basin.png) | Basin |
| ![Old Craft channel illustration](assets/gfx__ui__events__ne_oldcraft_channel.png) | Channel |
| ![Old Craft fish illustration](assets/gfx__ui__events__ne_oldcraft_fish.png) | Fish |
| ![Old Craft formula a illustration](assets/gfx__ui__events__ne_oldcraft_formula_a.png) | Formula a |
| ![Old Craft formula b illustration](assets/gfx__ui__events__ne_oldcraft_formula_b.png) | Formula b |
| ![Old Craft plates illustration](assets/gfx__ui__events__ne_oldcraft_plates.png) | Plates |
| ![Old Craft restoration illustration](assets/gfx__ui__events__ne_oldcraft_restoration.png) | Restoration |
| ![Old Craft retort illustration](assets/gfx__ui__events__ne_oldcraft_retort.png) | Retort |
| ![Old Craft sage illustration](assets/gfx__ui__events__ne_oldcraft_sage.png) | Sage |
| ![Old Craft toll illustration](assets/gfx__ui__events__ne_oldcraft_toll.png) | Toll |
| ![Old Craft treatment illustration](assets/gfx__ui__events__ne_oldcraft_treatment.png) | Treatment |

The following screens show the chapter's conversations, service menus and outcomes.

| Screen | Choices | Scene |
| --- | --- | --- |
| The Toll That Outlived the Road | Keep the curious piece.; Leave the piece here for now. | The road ends before the tollhouse does. |
| An Unspent Toll | Pack the piece and move on. | The brother wraps the pale piece in a scrap of linen. |
| The Man Gathering Bitter Leaves | Tell him about the old tollhouse.; Ask about his ordinary preparations.; Leave the scholar to his gathering. | An old man squats at the roadside cutting bitter leaves into a sack. |
| Counted Before It Was Weighed | Return to the workbench.; Keep the directions. Return to the road. | "A stater," he says. |
| The White Retort | Speak with the scholar.; Purchase ordinary preparations.; Discuss Foundation work.; Ask after ancient formulae.; Give him the first recovered text.; Give him the second recovered text.; Ask about the basin in the margin.; Leave the White Retort. | The White Retort is less white than advertised. |
| What the Old Craft Remembers | Let the Anatomist answer him.; Ask after the young man at the door.; Show him the ancient empty shell.; Ask whether news has come from the basin.; Return to the workbench.; Leave the White Retort. | He sets a common tonic beside the stater. |
| Two Directions of Travel | A man ought to keep the shape he was born with.; A sound improvement is worth having. Let the man decide.; Return to the workbench.; Leave them to the argument. | The Anatomist rolls the pearl between two fingers. |
| The Man's Choice | Return to the workbench.; Return to the company. | Your opinion settles nothing. |
| A Recipe Without Its Measure | Take the sealed text and its two Staters.; Leave the sealed box for now. | The mapped workroom has no roof. |
| The Weight in the Cellar | Pay 750 crowns for access.; Leave him 15 tools and lift the lintel.; Leave the cellar for now. | A shepherd has built a pen against the cellar entrance. |
| What the Translation Left Out | Return to the workbench.; Leave him to the translation. | The scholar reads the disputed line three times. |
| The Measure of a Former Man | Return to the workbench.; Leave him to compare the texts. | The second text supplies a method which the first assumed its reader already knew. |
| Foundation Work | Commission the uncertain preparation: 2 Staters, 2,000 crowns.; Commission Wholeness: 2 Staters, 2,500 crowns.; Commission Second Spring: 2 Staters, 2,500 crowns.; Commission Deep Renewal: 3 Staters, 3,500 crowns.; Collect the preparation which is ready.; Discuss the Great Restoration.; Return to the workbench.; Commission nothing more. Leave the Retort. | The scholar weighs out nothing until you have agreed what is being attempted. |
| A Day at the Furnace | Return to the workbench.; Return when the bottle is ready. | The scholar checks the agreed work in his notebook and puts your material away. |
| Glass Worth Carrying | Return to the workbench.; Pack the bottle and leave. | The bottle is cold, its stopper sealed with plain wax. |
| What Belongs to a Man | Consider another brother.; He understands. Begin the Great Restoration.; Return to the workbench.; Leave without beginning the procedure. | The selected brother sits beside the workbench while the scholar explains the Great Restoration. |
| The Remembered Form | Return to the workbench.; Take him back to the company. | At first the selected brother says nothing. |
| A Place Left Out of the Book | Put the basin on the map.; Return to the workbench.; Leave the directions for now. | There is a basin drawn in the margin, above a narrow channel and a fish whose fins have been counted with great care. |
| Something Beneath the Silt | Recover only the three loose Staters.; Keep the place between the men who found it.; Inspect the broken watercourse.; Bring the scholar here, if he will come.; Leave the basin for now. | The basin is fed by a spring so cold that the brother jerks his hand from it. |
| The Water's Old Road | Begin: 1,000 crowns, 35 tools and 50 provisions.; Use the scholar's plan: 500 crowns, 20 tools and 30 provisions.; Inspect the completed channel after a day.; Leave the channel for now. | Water seeps through the fallen stones but a fish could not pass. |
| The Old Man Has No Name for It | Use his plan: 500 crowns, 20 tools and 30 provisions.; Keep the colony undisturbed for now.; End the discussion for now. | The scholar kneels beside the water. |
| Work for Men with Hands | Give the work its day. | The first stones come away with ropes and bad language. |
| The Channel Opens | Return to the road. | The first water over the sill carries mud, a dead leaf and nothing worth selling. |
| Fish in the Channel | Keep the note and the single old Stater.; Return to the workbench.; Leave the note for now. | A folded note from the White Retort reaches the company. |
| Plates from an Empty Shell | Prepare one set: the dead shell and 2,500 crowns.; Return to the workbench.; Leave the shell for now. | The scholar turns the empty shell toward the light. |
| What the Shell Left Behind | Return to the workbench.; Pack the plates and leave. | The plates are pale without shining. |
| A Trade with Moving Men | Offer him a place: 600 crowns.; Tell him honestly that this life is not his to follow.; Return to the workbench.; Decide another time. | The apprentice waits until the scholar has finished speaking before asking you whether the company needs another pair of hands. |
| A Place of His Own | Take Otmar back to the company. | Otmar brings a bag of clean clothes, a small box of ordinary remedies and no book of secret formulae. |
| The Work That Remains | Return to the workbench.; Leave the White Retort. | He takes the answer without asking you to dress it more kindly. |
| The Least Interesting Man in the Room | Tell the men to ask him about his day instead.; An unusual man must expect unusual questions.; Leave the men to their supper. | Otmar sits by the fire repairing a strap. |
| An Ordinary Supper | Let him finish his meal. | Otmar finishes the strap while the talk carries on around him. |
| Preparations for Ordinary Troubles | Purchase an ordinary antidote.; Purchase clean bandages.; Return to the workbench.; Buy nothing more. Leave. | The small shelf holds antidote and clean dressings. |
| Not Like This | Return to the workbench.; Set the work aside for now. | The scholar puts down his tools. |
| The Work Is Set Aside | Return to the workbench.; Return to the road. | The scholar closes the relevant page. What was taken, paid or learned has been accounted for. The rest can wait until you return. |

[Complete Old Craft chapter](../../content/encounters/old_craft.json)

### House of the Third Witness screens

| Chapter illustration | Subject |
| --- | --- |
| ![House of the Third Witness approach illustration](assets/gfx__ui__events__ne_mirror_approach.png) | Approach |
| ![House of the Third Witness battle illustration](assets/gfx__ui__events__ne_mirror_battle.png) | Battle |
| ![House of the Third Witness victory illustration](assets/gfx__ui__events__ne_mirror_victory.png) | Victory |
| ![House of the Third Witness defeat illustration](assets/gfx__ui__events__ne_mirror_defeat.png) | Defeat |

The following screens show the chapter's conversations, service menus and outcomes.

| Screen | Choices | Scene |
| --- | --- | --- |
| Blocked | Leave the court. | The roof has gone, but two walls remain polished beneath the dust. |
| Approach | Set the line. We are going in.; Leave it standing. | A broken wall encloses a court of dark stone. |
| Confirm | Hold together. Forward.; Outside. Now. | In the northern wall stand your men. |
| Victory | There is room at our fire. Come out.; Take the helm. Leave the stranger.; Wait outside. We need to make room. | The last likeness drops its weapon. |
| Joined | Count the company. Move on. | He says he has no money for a weapon. |
| Declined | Leave the house. | Konrad accepts the answer without bargaining. |
| Pending | Make room outside. | You bring the men into the daylight and begin the ordinary business of counting wounds, bandages and space in the packs. |
| Rewards | There is room at our fire. Come out.; Take the helm. Leave the stranger.; Take the waiting helm.; Return outside. | The court is quiet. The northern wall reflects the men at the gate; the eastern one shows no company. You check the bench behind the third frame for what you left here. |
| Claimed | Leave the house. | The empty bench is only a bench now. You take what is still yours to take and bring it into the daylight. |
| Defeat | Keep walking. | You find the road by following the men who can still walk without help. |
| Exhausted | Leave the house. | The house stands empty. Dust lies across the bench, and the polished walls offer only an ordinary reflection. There is nothing more to claim here. |

[Complete House of the Third Witness chapter](../../content/encounters/third_witness.json)

## Images and source reference

Illustrations and inventory/background icons on this page are original assets made for Narrative Expansion. Native Battle Brothers assets are referenced by the installed mod where needed, but extracted game images are not redistributed in this wiki. The Last Yew retains the native War Bow's tactical armament; its new inventory and event art are original.

The [art provenance guide](../ART.md), [Last Yew art record](../../assets-source/0.16.0/production-manifest.json), [content format](../../CONTENT_FORMAT.md), [lore map](../LORE_MAP.md) and [story reward definitions](../../content/rewards.json) provide further authoring context. The adjacent [catalog](catalog.json) lists every documented entry and current equipment profile; [source references](sources.json) bind the documentation to the files it describes. They are documentation data, not player settings.
