# Narrative Expansion architecture

Narrative Expansion owns event selection, story text, backgrounds, artifact and item effects. The normal preload is `mod/scripts/!mods_preload/mod_narrative_expansion_stage1.nut`. Modern Hooks orders providers and adapters. MSU exposes settings and persists the shared UI settings. Campaign ledgers own story progress and ownership proof.

## Module map

Paths under `mod/narrative_expansion_stage1` are relative to that directory.

| Area | Start here |
| --- | --- |
| Loader and provider boundary | `load.nut`, `load_dossier.nut`, `integration/dossier.nut`, `integration/cross_mod_pilots.nut` |
| Authored events and scheduling | `content/events/`, `core/event_registry.nut`, `core/event_runner.nut`, `core/scene_ledger.nut`, `integration/scenes.nut` |
| Small vignettes and reusable story context | `core/director_rules.nut`, `integration/director.nut`, `integration/story_context.nut`, `integration/vignettes.nut` |
| Companion vignette packs | `integration/story_packs.nut`, [StoryPacks API 1](modder/README.md) |
| Native effects and safe boundaries | `integration/scene_effects.nut`, `integration/scene_safety.nut`, `integration/scene_records.nut`, `custom/event_hooks.nut` |
| Artifacts and sequential recoveries | `integration/artifacts.nut`, `integration/artifact_stories.nut`, `content/artifact_stories.nut` |
| Old Craft and bespoke chapters | `core/old_craft_ledger.nut`, `integration/old_craft.nut`, `integration/ninth.nut`, `integration/mirror.nut` |
| Save primitives and ownership | `core/state_store.nut` and the feature-specific `core/*_ledger.nut` files |
| Item, skill and background constructors | `mod/scripts/items/`, `mod/scripts/skills/` at the repository root |

## Data and provider boundaries

Root `content/` contains authored JSON inputs. The content/reward compilers emit the owned runtime definitions. Editor-friendly source art and provenance are under `assets-source/`. Native constructors and cohesive exceptional mechanics remain in Squirrel. New ordinary events use the existing registry, schema and effect adapters.

`load.nut` always loads the standalone spine for vignettes and Old Craft. `load_dossier.nut` loads character history, persistent story and reward paths with the real Dossier provider. Dossier owns recorded history and native admission for its own rewards. Company Profile and Tallies own their own records and transactions. NE interacts through their optional public facades. Absent or unavailable providers have authored fallbacks.

Native effects execute sequentially against exact campaign ownership. A delivery remains settled after its verified stash insertion, including when its optional record fails. An ambiguous native result blocks replay. Ledgers persist bounded scalar identities and evidence; live handles and actor references are revalidated when a callback runs.
