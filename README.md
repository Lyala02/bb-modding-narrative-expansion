# Narrative Expansion 0.18.1

Road encounters, camp conversations and longer personal stories give the company people to remember. Recruits bring their own work and mistakes. Rare recoveries lead through investigation and an occupied site, with choices about what to keep or return.

[Illustrated player guide](docs/wiki/README.md) · [Offline HTML guide](docs/wiki/index.html) · [Patch notes](release/0.18.1-notes.md)

## What it adds

Three rare road encounters offer **The Last Due**, **The Blacksmith’s Hammer**, and **The Coffin Knife**. The sword’s Swing bypasses body armor and helmets with zero equipment damage. One committed Swing breaks it and leaves its wielder Hollowed, including on a miss. After Batter lands on a surviving enemy, both fighters lose the same amount of body armor, up to 80 each. A killing Stab or Puncture with the knife in hand keeps an ordinary corpse from rising. These three encounters are registered when Dynamic Character Dossier is installed.

The illustrated guide covers 101 authored events, 100 camp vignettes, eleven artifact recoveries, nineteen equipment rewards, thirteen background classes and two location chapters, including these three weapons. Its story appendices contain spoilers.

The Last Yew is a northern legendary bow with a complete Far Hunter recovery story. Quick Shot reaches seven tiles, or eight with Bow Mastery; Aimed Shot reaches nine, or ten with mastery. Native visibility, height, cover, accuracy, ammunition and costs still apply.

Ashen Oath awakens in its original master's mainhand with 110–130 damage, 41% armor penetration and +5 Resolve. Bladebound adds +3 Resolve and +2 Melee Skill while he wields that original sword. Remembered Cut records ordinary paid sword attacks and repeats their hexes on the next true turn with fresh rolls. Other hands wield a dormant blade.

0.18.1 keeps verified artifact deliveries settled even if their Chronicle entry could not be recorded. An uncertain delivery stays blocked to prevent a duplicate reward.

## Install and start

1. Download the intact normal `mod_narrative_expansion_stage1.zip` from the release assets.
2. Install [Modern Hooks](https://www.nexusmods.com/battlebrothers/mods/685) **0.6.0 or newer** and [MSU](https://www.nexusmods.com/battlebrothers/mods/479) **1.9.0 or newer** separately. Place each intact ZIP in `Battle Brothers/data`, keeping one version of each mod.
3. Start a fresh campaign. Keep the exact package set with its saves and back up both before changing it. Older-preview upgrades and mid-campaign removal are unsupported; restore matching saves and packages together when rolling back.

Ordinary vignettes and Old Craft work without Character Dossier. Curated persistent stories and artifact acquisition require **Dynamic Character Dossier >=0.10.4, public API 1**. Dynamic Company Profile and Tallies and Measures are optional companions. Agent Bridge is separate developer tooling.

The current four-mod smoke used Battle Brothers **1.5.2.3 with all official DLC**, Modern Hooks **0.7.0** and MSU **1.9.0**. It covered a fresh campaign and cold reload, plus an Ashen Oath reward and wielding. A separate game run checked a standalone event and resource transaction. Natural pacing, old-save upgrades and overhaul combinations need their own evidence.

## Settings and support

MSU exposes functional Stories, Backgrounds and Earned Techniques switches, plus story frequency, camp frequency and varied camp stories. Weapons and artifacts use one authored configuration; existing ownership survives temporary content disabling.

Report an issue with the installed mod/framework versions, DLC, reproduction steps, expected and actual behavior, and a relevant log excerpt with personal paths removed.

## Contributing

Start with the [modder guide](modder/README.md) to create a story pack or contribute a vignette, event or item. [Development](DEVELOPMENT.md) covers builds and tests from a checkout or source ZIP. See [Architecture](ARCHITECTURE.md) for the module map, [Content format](CONTENT_FORMAT.md) for authoring, [Artwork provenance](docs/ART.md) for art, and [the changelog](CHANGELOG.md) for earlier releases.
