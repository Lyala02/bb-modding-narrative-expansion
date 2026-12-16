## Story Director and JSON vignettes — 0.10.0

Existing schemas 1/2 keep their concrete mechanics and compile into the same registry. Their explicit bucket/rarity/authority metadata now lives in `content/story_director.json`; five gateways own normal NE scheduling. New low-authority stories use `content/vignettes/*.json` and reusable text components, with no loader edits. See [the vignette contract](docs/VIGNETTES.md). DCD is optional for new vignettes and Old Craft; history-dependent scenes still require genuine public API facts.

## Native service catalogue added in 0.9.0

`content/encounters/old_craft.json` is the text catalogue for one cohesive native chapter, separate from ordinary schema-1/2 event files. It declares schema version 1, `id`, owned `art`, sixteen `beats` mapped to screen IDs, and bounded `screens` with `title`, `text`, `art` and labelled `options`. The compiler uses the existing literal/field validators and emits `OldCraftText`; unknown actions, missing exits, malformed beats and invalid mutation references are rejected. There is no executable JSON or new expression language.

Ordinary new travel stories should continue using the existing event schemas/callback facilities. Unique Retort mechanics stay in the chapter's native adapter; adding a screen does not authorize arbitrary state/effect injection. Render tokens are the explicit named chapter values, not evaluated code. `content/old_craft_mutations.json` holds audited native IDs/script paths only, never copied proprietary source. Regenerate or check the catalogue with the content compiler. For Old Craft paintings, compare the shipped PNGs against the SHA-256 values in the [Old Craft art manifest](assets-source/0.9.0/production-manifest.json). DCD outcomes remain optional, owner-bound public API 1 writes with preflight and real recipients.

## Songs and Silver: schema-2 additions (0.8.1)

Existing schema-2 scenes remain valid. These additions reuse the existing registry, runner and effects; JSON never contains executable code.

- Optional scene `when`, `on_enter`, `on_prompt`, `on_preflight` and `on_choice` name reviewed functions in `custom/event_hooks.nut`. They receive the normal context; prompt also receives the native screen, preflight the selected choice, and choice its ID. Use a small cohesive adapter for effects that cannot be represented by the existing primitives.
- An actor may specify a catalogued `background`, named `filter(ctx, brother)` or `minimum_service` in days. Profile `newest` selects the shortest-serving eligible brother. Required scarce roles are assigned before broad roles; optional actors never displace required ones.
- Setting `near_settlement` accepts 1–6 world tiles. `performer: true` applies the shared 15-day performance gap in addition to personal/family cooldowns. Three `variants` provide authored repeat openings; the saved occurrence count chooses the next opening, without re-rolling on reload.
- A choice can use a named `when` guard. Every branch still needs an unconditional usable exit. Resource spending and records belong on terminal choices.
- `Mood` supports `optional: true` for an absent optional role. `SongResolve` accepts only +1 or -1 and uses the brother/campaign song budgets. `Specialist` accepts only cantor/ropewalker and assigns talents to the fresh level-1 event recruit before ordinary level-up rolls are used.
- Ordinary repeats stay capped at three. The recurring pay promise alone uses the signed native maximum occurrence count with at least 100 days of cooldown.

Automatic professional capabilities belong to backgrounds (Cantor mood support, Ropewalker roadcraft, Ninth innate powers). Learned combat lessons use native perk points; acquired consequences remain traits. A paid native starting perk stays a perk. Ninth donor-family gifts do not copy company-wide background capabilities.

## 0.8 authoring additions

Schema-2 `actors` may be an empty array for a rumor that names no recipient. Omit DCD records and personal rewards when listening should only add world flavor. Files 80–85 are the complete once-per-campaign examples and use the existing adventuring schedule/spacing.

The bespoke native mirror encounter keeps prose/art/labels in `content/encounters/third_witness.json`. Its strict eleven-screen catalogue compiles with the normal content compiler; battle deployment, copies and bounded delivery receipts stay cohesive native adapters. This is one fixed encounter, not a second event DSL. Add ordinary travel scenes through the existing templates/effects first.

Before irreversible multi-record effects, use the public DCD `canRecordOutcomes(handle, rows)` capability `narrative_preflight_v1` (DCD >=0.8.0), then revalidate identities and retain bounded native receipts. Check mutually exclusive outcomes separately. Preflight does not reserve capacity or create a transaction.

The `twice_tested` descriptive distinction is in the normal JSON catalogue. Mundane reflected lesson effects come from the existing reward catalogue rather than a duplicate balance table.

# JSON content, schemas 1 and 2

## Reusable travel scenes — 0.7.6

Schema 2 compiles into the same registry and native event bridge as schema 1.
Add one `NN_name.json` file, supply its artwork, and compile; no loader edit is
needed. Files 60–79 are complete examples. Legacy stories keep schema 1.

Start with `template: "road_company"` or `"road_adventure"`. The templates supply
the content pack, scheduling family, cooldown, occurrence limit, minimum roster
and default terrain/time. Override individual `schedule` or `setting` fields;
these two objects merge with the template defaults.

| Field | Authoring contract |
| --- | --- |
| `schema_version` | Integer 2 |
| `id`, `state_prefix`, `title`, `image`, `weight`, `text` | Stable identities, native BBCode prose and an existing 210px painting |
| `schedule` | Unique short `key`; `family` company/adventuring; `minimum_day`; cooldown 20–365 days; maximum 1–3 occurrences; optional `competition` |
| `setting` | `terrain`: any, water, mountains, marsh, open, ruins, road, forest or remote; `time`: any, day, night or evening; `minimum_roster`; optional resource and origin-background gates |
| `actors` | Up to five named profiles: brother, healthy, wounded, learner, writer, newcomer, veteran, discontent or troubled; optional stat priority, perk key, excluded trait or optional role |
| `contest` | Two or three named contestants and 1–3 stat weights totaling 100 |
| `choices` | Named ID, label, result text, effects and optional DCD records; each decision requires a resource-free exit |
| `choice.next`, `choice.from` | One optional second decision. A branch has `next: true`; its children use the branch ID as `from`. No third decision or cycles |
| `choice.check` | A contestant result, or actor/stat weights/difficulty with `success` and `failure` text/effects/records |
| `choice.dcd` | Records with actor, stable key, memory, and optional reward, distinction or item provenance |
| `on_choice` | Existing named callback mechanism for exceptional bespoke behavior; ordinary scenes should use typed effects |

Typed effects cover resource changes, one-brother/company mood, native injuries,
small permanent stats, recruitment, traits and items. Permanent stat rewards
require a once-per-campaign scene and are also guarded per recipient. The
Watchman and brawl deaths are narrow reviewed native adapters, not a generic
expression or scripting language embedded in JSON.

Contest scores use 70% normalized permanent stats and 30% luck. Checks have a
15–85% chance bound. Gear, temporary perks and mood do not improve these scores;
traits and permanent injuries do. Participant UIDs and rolls are captured when
the scene is shown and reused after same-build reload. Shared spacing is three
days between scenes, six between company scenes, twelve between adventures,
and twenty between competitions. A scene cannot be farmed indefinitely.

`dcd` is optional: ordinary repeatable flavour need not create a new memory on
every occurrence. A stable record key retains the first accepted outcome and
its date. Rewards reference `content/rewards.json`; descriptive one-tier
distinctions reference `content/story_distinctions.json`. Those catalogues are
compiled by `tools/compile_rewards.py`. Perk opportunities cost an ordinary
native perk point to learn; an opportunity is not an automatic bonus.

Run both compilers and the focused authoring tests before full validation.
Game artwork ships as the PNG files under `mod/gfx`.

## Schema 1 reference

`content/events/*.json` is authoritative. `tools/compile_content.py` strictly validates it and emits readable, tracked Squirrel under `mod/narrative_expansion_stage1/content/events/`. The generated code calls the existing registry, conditions, effects, and runner; it does not implement another event engine. JSON/Python are build tools only and are absent from the game ZIP.

Use the twenty-three current sources as examples: twenty-one production scenes and two
technical examples. Original definitions preserve Stage 2A mechanics; deeds
and stories use the guarded extension below. Assign unique `id`/`state_prefix`,
describe conditions/actors/choices and build. Filenames `NN_lowercase_name.json`
sort registration and prompt order. Technical examples stay `test_only: true`.

## Contract

The compiler's small primitive tables and validators are the executable schema; this document describes them. There is no duplicate JSON Schema document or external schema/templating dependency.

| Event field | Meaning |
|---|---|
| `schema_version` | Integer 1; unsupported versions fail |
| `id`, `state_prefix` | Unique saved event identity and native flag namespace; preserve existing values after release |
| `title`, `text` | Nonempty prose; Battle Brothers text markup is allowed |
| `image` | Existing vanilla or validated local `gfx/ui/events/*.png`, prepended to event/result text |
| `weight` | Positive 32-bit integer, relative to other eligible events |
| `conditions` | ANDed array; must include `Once` for the current once-only runner |
| `actors` | Array of named character selectors, possibly empty |
| `choices` | Nonempty array; at least one choice must have empty `requires` |
| `test_only` | Optional boolean, defaults false; excluded from Release registration |
| `on_enter`, `on_choice` | Optional named Squirrel callbacks, described below |
| `reaction` | Optional guarded `{actor,kind}`; kind survival/arena/service/first_kill/withdrawals/champion/veteran/kraken |
| `pack` | Optional `Stories` (default), `Backgrounds` or `Techniques`; all current sources declare it explicitly |
| `training` | Optional `shield_drill` or `bow_routine`, restricted to the Techniques pack |

Every choice requires `id`, `outcome`, `label`, `text`, `close`, `requires`, and `effects`. Choice IDs are unique within the event; `A` is reserved. `requires` and `effects` may be empty. Effects execute in listed order. Event IDs use `event.ne_*`; other identifiers use letters, numbers, and underscores, with dots allowed in state keys/outcomes. Unknown fields, duplicate JSON keys, nulls, wrong types, and unsupported primitives fail rather than being ignored.

## Conditions and effects

Each primitive is an object with `type` and these named arguments. No optional engine snippets or expressions are accepted.

| Conditions | Arguments |
|---|---|
| `Once`, `Unpaused`, `Travelling`, `CompanyPresent`, `RosterRoom`, `StashRoom` | None |
| `MinimumDay` | `day`: positive integer |
| `NotOrigin` | `origin`: resource alias |
| `Medicine` | `amount`: positive integer |
| `HasActor` | `actor`: selector ID available before choices |

| Effects | Arguments |
|---|---|
| `SpendMedicine`, `AddCrowns` | `amount`: positive integer |
| `Recruit` | `actor`: new ID; `background`: alias; `name`, `title`: text |
| `AddTrait` | `actor`: character ID; `trait`: alias |
| `CharacterFlag` | `actor`: character ID; `key`: namespaced state key; `value`: scalar |
| `AddItem` | `actor`: new ID; `item`: alias |
| `RenameItem` | `actor`: item ID; `name`: text |

Actor example:

```json
{"id": "learner", "select": {"type": "FirstWithoutTrait", "trait": "ruthless"}}
```

The selector's optional `fallback` boolean defaults false. With true, the first brother is used if everyone already has the trait. The compiler tracks character/item kinds and effect order: a recruited character or created item is available to subsequent effects in that choice only. It rejects undeclared actors, cross-choice leakage, replacement of an existing actor ID, and using an item as a character. A selector can return null; use `HasActor` in conditions/choice requirements to guard actor-dependent effects. Static validation does not prove runtime conditions.

State values are booleans, signed 32-bit integers, finite native 32-bit floats, or nonempty strings. Floats retain native float precision. Use namespaced keys. The runner records Completed/Outcome/Day consistently through the existing StateStore. There is no new persistence format.

## Guarded deed and story definitions, 0.5.0

`reaction` requires a matching DeedBrother selector and exact
DeedReaction(actor,kind) condition plus Once, Unpaused, Travelling and
CompanyPresent. ReactionWitness refers to an earlier primary and offset 0/1;
duplicate offsets fail. Selectors and Crowns/DeedReaction conditions require
metadata. Effects are SpendCrowns(amount), ReactionCrowns(amount) and
MoodChange(actor,amount,reason,optional). Money is a positive integer <=1000;
mood is numeric/nonzero within ±0.5; reason and required choice memory are
nonempty <=256 UTF-8 bytes. Primary mood actors cannot be optional. Deeds
forbid custom callbacks/unguarded original effects; all effects have preflight.

`ReactionNewcomer` takes only `primary`, referring to an earlier DeedBrother
selector of kind `veteran`. It chooses a distinct living brother with 0–10
native company days and less service than the primary, preferring the youngest
service. Add `HasActor` and nonoptional mood effects for a required participant.
Veteran reactions require exactly the matching actor ID `newcomer` and
`HasActor(newcomer)`; preflight rechecks that exact captured participant.
Other kinds reject the newcomer selector. A required witness likewise needs
`HasActor`.

Arena and champion choices may add personality with former_slave/greedy/brutal entries,
each exactly `{text,mood}`. Variant mood permits zero within ±0.5. Prose/emotion
are selected together; ordinary choice text/effects remain fallback. Native IDs
and precedence belong to the adapter. Other kinds reject personality variants.

This is a concrete extension, not a general scene scheduler. Eight kinds have
native eligibility and bounded guards in integration/deed_reactions.nut. A new
kind needs reviewed adapter/tests. See the tested reaction adapter and DCD API.
The five additional kinds use DCD's thin `builtin_eligibility_v1` queries;
The public query fields and exact prepared-actor guards own their date and participant rules.
All completed reaction memories use their actual saved event IDs as per-source dedupe keys. This development batch uses new saves; there is no conversion of old completion metadata or dedupe aliases.

## Recruitment and instruction, 0.6.0

Background encounters use `BackgroundWitness(kind)` with `undead` or `military`, `BackgroundAllowed(background)` and, for Tollboat Hand, `Coastal`. The undead witness needs the earned Grave Walker proof from public `Dossier.hasMilestone(bro,"grave_walker")`; the military witness uses the native combat-background predicate. Generated witness metadata rechecks that same prepared actor's qualification before payment. `RecruitmentRecord(actor,text)` writes a factual public DCD memory only for the current created actor. Admission and native origin hiring filters are rechecked before transfer. An occupied temporary roster refuses recruitment before payment; cleanup removes only the actor created by that answer. Native IDs/scripts remain declared in `content/resources.json`.

Instruction uses `TechniqueTeacher(technique)` and `TechniqueLearner(technique,teacher)`, plus `TrainingEligible(technique)`, `HasActor` for both named participants and the common settled-world guards. The teacher must precede the distinct learner in selector order. Only the two known techniques are permitted. An instruction definition cannot have custom callbacks or reaction metadata. The paid answer must contain exactly `SpendCrowns(amount)` followed by one matching `LearnTechnique(technique)`, with an exact `Crowns(amount)` guard. The unguarded decline answer remains available.

Generated definitions retain `Pack`/`Training` metadata; the shared runner does not execute JSON snippets. Instruction completion state is scoped to the captured learner's native flags instead of a once-per-company receipt. One scalar ownership record permits one technique per learner. Shared prompt spacing is three native days. A completed or declined learner is skipped for that route, while another learner can receive instruction later. Prompt text may use `%teacher%` and `%learner%`; the native bridge supplies exact prepared names and portraits before the fee.

Runtime effect preflight rejects known unready DCD writes before charging. The prepared campaign is checked again after native preflight and final day/actor reads, before saved completion is published. Subsequent native effects remain sequential and nontransactional. A late denial shows the terminal partial result described in the handoff kept in git history; the runner never promises rollback or replays the answer. Technique ownership accepts only a bounded positive DCD teacher UID and the exact NE technique source, and refuses corrupt provenance without constructing an effect.

## References and exceptional code

`content/resources.json` centralizes trait/background/item/origin aliases, script paths, and saved skill/origin IDs. Compilation verifies scripts against installed vanilla/DLC archives and this mod, images against game resources and validated local assets, categories, and explicit IDs in local skill sources. It cannot infer every logical ID inside encrypted vanilla inheritance; new vanilla ID/script pairs still need review. No dependency ZIPs or game scripts are copied into the repository.

Local paintings belong in `mod/gfx/ui/events/ne_lowercase_name.png`. They must
be flat namespaced files with 200–224px dimensions, 8-bit RGBA, noninterlaced
PNG encoding, valid chunk CRCs and complete bounded raster data. Native
210×210 is the target. Unsafe paths, malformed files and foreign names fail
before generation. Transparent background icons under `mod/gfx/ui/backgrounds/ne_lowercase_name.png` use exact native 56×56 RGBA dimensions and the same structural PNG integrity checks. `resource_index` includes these validated local resources;
the ZIP includes them alongside scripts. Source art/provenance remains in
`assets-source/` outside `mod`. Use inline image markup generated from `image`;
the ordinary event bridge does not rely on the unused screen Image field.

Source art remains in `assets-source/` outside `mod`. Those source folders never enter the runtime ZIP. See [artwork](docs/ART.md).

For bespoke behavior, add a reviewed function to `mod/narrative_expansion_stage1/custom/event_hooks.nut` and reference its name:

```json
"on_enter": "LogLearner"
```

Callbacks must be members of `NarrativeExpansion.Custom`, declared as `function Name(ctx)` for on_enter or `function Name(ctx, choice)` for on_choice. Use context/state operations; add a small integration operation only when a demonstrated mechanic needs one. The compiler checks declaration/signature, and validation loads every generated definition through the real registry, catching missing exported callbacks. Custom behavior still needs tests; the compiler does not parse or prove arbitrary Squirrel. JSON contains no executable Squirrel.

## Generate and check

Use `python -B tools/compile_content.py --game-data '<local-data>'` to regenerate edited JSON. Add `--check` to detect drift without rewriting generated definitions. Run `python -B tools/wiki_check.py` to verify the guide and its artwork hashes. Use the export checks in [Artwork](docs/ART.md) when working from masters, and see [Development](DEVELOPMENT.md) for full validation and packaging. Unknown fields/primitives, duplicate keys, invalid resources and unsupported versions fail. Commit JSON, generated .nut and any reviewed custom callback together. Generated output is owned; unmanaged files stop regeneration.

## Persistent chains, 0.7 preview

The two authored chains use the same compiler, registry, native screens and guarded runner. `template` selects a checked entry in `content/templates.json`; reusable templates may supply conditions, pack, image and a declared on_choice callback. There is no runtime template engine or executable JSON.

`chain` contains `id`, `stage`, `delay_days` and optional boolean `repeat`. Each choice additionally has `transition` with `stage`, `status` (waiting/success/failure/abandoned), and `postpone`. The compiler rejects missing, duplicate, unreachable or undeclared stages and invalid delays. Postponement has no effects and retains the stage. Repeated aftermath is confined to that stage, requires at least seven days, grants no declarative effects and never reopens an earlier trial. Beyond the Last Tale retains fourteen-native-day aftermath spacing. The two-event Ashen Oath ends at the sword draw's success/failure and has no recurring aftermath.

Persistent scalar ledgers store stage/status/date, committed UID/name snapshot and variation. Native choice receipts reject duplicate or interrupted effects. The mountain sword encounter freezes a shuffled set of three distinct names: one guaranteed permanent-stat qualifier and two random others. Tale candidates retain their deterministic ranking. Transient public DCD handles pin exact data/flags/epochs until choice admission; there is no substituted recipient or saved actor reference. `SwordCandidate(index)`, `TaleCandidate(index)` and `StoryRecipient` are reviewed selectors; resources and `StoryChoice(ctx,choice)` remain checked declarations.

The Ashen Oath has a historian rumor and one later mountain-only sword-in-stone event. The latter requires at least three brothers, stash room and one qualifier. Sword qualification clones native base properties (background/level growth), applies only innate Trait and PermanentInjury onUpdate modifiers, and floors the resulting Melee Skill/Resolve multipliers. Equipment, morale, temporary effects and earned rewards are excluded; success requires strictly >100 Melee Skill and >70 Resolve. Only the chosen brother attempts the draw. Success creates the one original sword and binds its story instance/MasterUID to him. Failure creates no sword, leaves him alive with permanent -15 Resolve Oathscarred and a 0.5 mood loss. Both results write dated prose and terminate the sword chain without additional stages or recurring aftermath.

Owner weapon bonuses and Echo tuning live in `SwordBalance`, with MSU controls and a frozen per-battle copy. Direct attacks commit one immutable coordinate footprint per action. Replay uses the corresponding native greatsword effect and native owner skill/kill callbacks after normal turn resets, striking each recorded coordinate once. There is no synthetic damage or copied one-use empowerment. Berserk/Glorious Quickness retain native qualification/consumption and grant full eligible Echo refunds immediately through the native AP counter, including overflow (9/9 to 13/9 or 14/9). A stateless property-refresh wrapper preserves already-held overflow only for a living in-battle Echo actor when the positive AP maximum is unchanged and native update capped AP exactly to that maximum. Changed limits/below-maximum AP retain native behavior. Later native callbacks preserve earned overflow; ordinary kills below maximum retain vanilla's cap. Skills, movement and inventory spend those points directly; there is no bank, delayed release or payment hook. Wait/resume preserves remaining AP; native turn initialization resets it. Story/pack toggles preserve paid/earned receipts while disabling provider effects through their owner.
# Finite artifact acquisitions (0.12)

`content/artifact_stories.json` supplies the ten fixed artifact identities, native encounter group/terrain, names, minimum day and complete rumor/investigation/battle/reward text and choices. `tools/artifact_content.py` validates schema 1, all ten keys, the fixed 45-day pool gap, substantial scenes, literal-safe bounded text and installed native resources. `tools/compile_content.py` generates `content/artifact_stories.nut` and thirty internal Director rows. Edit JSON, then regenerate; never hand-edit generated tables.

This is a specialized finite adapter. Authors cannot add executable effects, payment amounts, arbitrary script paths, markup/substitutions, new artifact keys or gateways through the JSON. Mournmail's explicit 600-crown alternative is the only authored payment. Mechanics and proof/delivery authority remain in reviewed production adapters. Tests must distinguish native-source fixtures from actual game acceptance.
