# Modding Narrative Expansion

A companion pack adds short story scenes to Narrative Expansion's existing vignette gateway. It uses the same native screen, eligibility checks, story pacing, saved presentation and fixed effects as ordinary vignettes. The base mod works without a companion. The example uses the standalone path and needs no Character Dossier.

## Try The Loose Peg

One brother can give a stranded carter a spare peg for one Tool or save the company supplies. This example uses the normal roadside vignette gateway, starts at day 7 and can occur once per company.

Run PowerShell from the folder containing this guide. Set `$NESource` to the root of matching Narrative Expansion source, which contains `tools/compile_story_pack.py`. The shipped preload is generated from [story-pack/pack.json](story-pack/pack.json).

```powershell
$NESource = 'C:/local/Narrative Expansion source'
New-Item -ItemType Directory -Force -Path "$NESource/artifacts" | Out-Null
python -B "$NESource/tools/compile_story_pack.py" --pack-root './story-pack' --check --archive "$NESource/artifacts/mod_ne_roadside_example.zip"
```

Install the ZIP alongside Narrative Expansion 0.18.1, Modern Hooks and MSU. Start a fresh campaign when comparing with the base mod. Check both choices and their resource changes, then reload after a completed choice to check that its effect cannot repeat.

## Make a pack with your own owner

Create a fresh folder with only the example [pack.json](story-pack/pack.json). Keep the underlying compiler in the matching NE source. Choose a unique lowercase Modern Hooks ID, set the pack name and version, and edit the story. Set the review record to `sampled` or `approved` after reviewing the scene and all outcomes.

```powershell
$PackRoot = '..\Cartwright Story'
New-Item -ItemType Directory -Path $PackRoot -ErrorAction Stop | Out-Null
Copy-Item -LiteralPath 'story-pack/pack.json' -Destination (Join-Path $PackRoot 'pack.json')
# Edit pack.json. The example below uses owner mod_cartwright_story.
python -B "$NESource/tools/compile_story_pack.py" --pack-root $PackRoot
python -B "$NESource/tools/compile_story_pack.py" --pack-root $PackRoot --check --archive (Join-Path $PackRoot 'mod_cartwright_story.zip')
```

The archive contains just `scripts/!mods_preload/mod_cartwright_story.nut` if you chose that owner. Choose an unused archive filename for another build. Release the JSON with the pack so others can inspect and rebuild it.

Keep shipped owner and story IDs stable because they own saved occurrences. For an unreleased owner rename, start another fresh folder with only the edited `pack.json`. The compiler refuses a leftover preload for the previous owner and preserves existing files.

`StoryPacks.registerVignettes(owner, pack)` accepts the canonical registered Modern Hooks Mod handle returned by `Hooks.register`. Registration is closed once the native event manager is created. The result contains `OK` and `Code`, plus `Count` on success. A rejected pack leaves the existing catalogue intact. Consumers should use the generated entry point and handle a refusal as an unavailable pack.

## Supported stories

- Up to four scenes per pack and eight packs per game process. Choose lowercase IDs with letters, digits and underscores, beginning with a letter. The saved ID is `event.ne_pack.<owner>.<story>`.
- Choose a minimum day from 1 to 1000, an existing terrain and time, a 7–365 day cooldown, up to three occurrences, and uncommon, rare or very rare weighting.
- A scene uses one plain opening, the shared NE landscape illustration and one to three choices. Set `brother` to true for one ordinary roster participant, then use `{brother}` as the only name token. Write plain text without markup or native replacement tokens.
- Each choice selects one of the fixed vignette effects listed in the matching source under `docs/VIGNETTES.md`. Include at least one choice with `no_effect`. An actor effect requires `brother: true`. Resource and capacity checks apply before admission and during the effect.
- Packs share the five existing gateways and use the same camp-story setting. Custom callbacks, arbitrary amounts, new classes, provider history predicates and chain stages belong in reviewed source changes.

If a prepared pack scene is absent or its definition has changed on load, the director retires that scene. Committed effects and its occurrence count remain recorded. Reinstalling the same pack does not reset those records. Keep matching game and mod versions with saves.

## Source pull requests for richer content

### A vignette or a native event

Start a built-in draft with `python -B tools/author-vignette.py --template quiet_work --id my_scene --output artifacts/my_scene.json`. Adapt an existing reviewed vignette in `content/vignettes/` or event in `content/events/` to the intended purpose. Complete the scene and choices, author any needed components and template, and record its review before adding it under `content/vignettes/`. Drafts fail the content check. Use `CONTENT_FORMAT.md` for role, resource, exit and callback constraints. For a curated event, give it a stable ID and state prefix, add its scheduling entry to `content/story_director.json`, and declare new native references in `content/resources.json` where needed. Keep bespoke callbacks in the owned adapter.

Run `python -B tools/compile_content.py --game-data $GameData` to regenerate the owned definitions, then repeat with `--check`. Review the rendered result and run the appropriate production tests from `DEVELOPMENT.md`. A pull request should include authored JSON, generated output, approved owned art and any focused regression for a demonstrated native behavior.

### An item or a delivery

For a one-screen item handover, start with The Coffin Knife in `content/events/98_coffin_knife.json`. It uses the existing weapon constructor `mod/scripts/items/weapons/ne_coffin_knife.nut`. This entry belongs inside the `items` table in `content/resources.json`.

```json
"coffin_knife": {
  "script": "scripts/items/weapons/ne_coffin_knife"
}
```

The event has `{"type": "Once"}` and `{"type": "StashRoom"}` in its conditions. These are its two choices. `Take` checks stash room again at selection and gives the item once. `Leave` closes the encounter without granting it.

```json
"choices": [
  {
    "id": "Take",
    "outcome": "kept",
    "label": "It might do some good in living hands.",
    "text": "You wrap the knife and put it with the spare arms. The gravedigger watches until it's out of sight, then shovels a little soil over the fire.",
    "close": "Back to the road.",
    "requires": [{"type": "StashRoom"}],
    "effects": [{"type": "AddItem", "actor": "knife", "item": "coffin_knife"}]
  },
  {
    "id": "Leave",
    "outcome": "left",
    "label": "Leave the dead their knife.",
    "text": "He puts it back in the pit and heaps earth over it. There's still a little smoke rising when you look back from the road.",
    "close": "Onward.",
    "requires": [],
    "effects": []
  }
]
```

Copy the structure with your own unique event and state IDs, resource key, native constructor and prose. Keep item and skill IDs stable in the constructor under `mod/scripts/`. Regenerate and check through `compile_content.py`, then use the relic-acquisition test in `tests/relic-acquisition-harness.nut` as a model for delivery, a full stash, walking away and replay.

Use `content/rewards.json` and `compile_rewards.py` for perks granted through Dossier. For a multi-stage recovery, follow `content/artifact_stories.json` and its runtime adapter in `mod/narrative_expansion_stage1/integration/artifact_stories.nut`. Extend the existing checks for capacity, ownership and interrupted delivery at the adapter boundary.

For a Survey Book style parcel, follow the existing cross-mod producer in `mod/narrative_expansion_stage1/integration/cross_mod_pilots.nut` and the Stock API documented by Tallies. Use a company-once order key and take later story action from public purchased status. The provider-absent branch still needs a complete exit. An external vignette pack can talk about an item or delivery using ordinary prose, while those mechanics remain in reviewed source code.

A story that awards a Dossier distinction may register a medal symbol after the existing distinction. Check `milestone_symbol_icons_v1` before using the presentation API and keep the same declared tier. The Ashen Oath uses the centre of Bladebound’s sword for the Legendary medal while the original icon stays on the trait. Follow the Dossier modder guide for its presentation contract.

## Worked checks in a disposable source copy

Run the following from the root of a disposable NE source copy. It scaffolded a builtin scene called **The Bent Hook**. The first content check refused the draft. After authoring a new opening component, a matching template and two choices, the reviewed sample regenerated as vignette 101 and the check passed. The same check retained all 11 existing artifact recoveries and their 34 stages.

```powershell
python -B tools/author-vignette.py --template quiet_work --id handoff_bent_hook --output artifacts/handoff_bent_hook.json
# Complete the draft, its component and template. Review both choices and record the review.
Copy-Item -LiteralPath 'artifacts/handoff_bent_hook.json' -Destination 'content/vignettes/zz_handoff_bent_hook.json'
python -B tools/compile_content.py --game-data $GameData
python -B tools/compile_content.py --game-data $GameData --check
& "$Tools/sq.exe" -c -o artifacts/coffin-knife-check.cnut mod/scripts/items/weapons/ne_coffin_knife.nut
python -B tools/validate.py --tools $Tools --game-data $GameData --reference artifacts/reference --dossier-project $DCD --output artifacts/validation/item-delivery-check
```

Set `$GameData`, `$Tools` and `$DCD` and extract the local references as shown in `DEVELOPMENT.md`. The last two commands compile the existing Coffin Knife constructor and run the suite that supplies the relic-acquisition harness with the local references. Exercise a new item or delivery through its native adapter as well.
