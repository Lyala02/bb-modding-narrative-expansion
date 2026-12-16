# JSON vignette authoring

Edit content/vignettes/*.json, content/vignette_templates.json, reusable content/vignette_components.json and curated content/story_director.json. Run python -B tools/compile_content.py --game-data <local-data>; commit the generated Squirrel catalogue. Normal package builds refuse drift. No JSON parser or Python ships in the game.

Start a draft with python -B tools/author-vignette.py --template quiet_work --id my_scene --output artifacts/my_scene.json. Review its factual role requirements, complete prose/choices and effects before moving it into content/vignettes/. The compiler refuses review.status=draft. Use the four proof files as working examples.

## Scene contract

Required fields: schema_version=1; stable event.ne_vignette_<name> id; title; validated image; rarity; semantic family and 1–6 tags; template; tone; length; review; cooldown_days (7–365); maximum_occurrences (1–1000); requirements; participants; text; choices. Unknown fields/code/amounts fail.

- template names a structural contract with exact role IDs and ordered component families. The catalogue supports 256 templates, 256 families, 128 tags, 256 component families and 5000 scenes.
- tone is mundane, warm, wry, bleak, tense or reflective. length is micro, short or standard. Curated metadata also supports long/chain.
- review has brief, status (sampled/approved), reviewer and notes. Record the actual editorial disposition, including similarity warnings. sampled means automated/editorial sampling, never human art or pacing approval.
- requirements always declares minimum_day, minimum_roster, terrain (any/road/forest/mountains/marsh), time (any/day/night). Optional origins (native scenario IDs), dlcs (native Const.DLC keys), crisis (any/none/noble/greenskin/undead/holy), location (any/settlement/wilderness), recent_battle_days (1–30), company {counter,minimum}. A settlement means the current native tile, not the last visited town. Recent battles are observed from real non-scenario native combat; unknown dates stay unknown.
- Each of 0–3 distinct roles has id and query: any, random, oldest, newest, most_battles, injured, permanent_injury, highest_resolve or lowest_mood. random is a stable daily ordering, so eligibility evaluation does not consume RNG. Assignment searches distinct combinations. Missing roles block the scene.
- Optional role filters: minimum_service/maximum_service, minimum_battles, backgrounds (native IDs), traits_all/traits_none, skills_all (injury/effect/perk IDs), equipment (melee/ranged/shield/unarmed), recent_fact, recent_memory, shared_battle_with. Injured checks current HP; permanent_injury checks current native skills. Lifetime injury counters do not claim a present wound.

DCD counters are battles/kills/victories/retreats/permanent_injuries. recent_fact is {id,within_days}; IDs are veteran, champions_bane, company_retreats, leviathans_bane, first_lifetime_kill. It requires Eligible, Observed and a known nonfuture day. recent_memory is {types,within_days,minimum_importance}; it reads retained public History entries, rejects imported/unknown/future dates, and accepts importance 0/1/2. A memory about an injury does not establish that it is still present; add a current skill filter when the prose needs that.

shared_battle_with is {actor,within_days}. It requires the optional real DCP company_history_v1 facade and genuine DCD identities, then matches a dated native battle's participants. It means shared observed service, not friendship or rivalry. company requirements allow battles, victories, defeats, withdrawals, contracts, completed, failed, fallen, hires. Missing/unready/stale providers never supply invented facts. No private producer globals or flags are read.

## Components and dialogue

text lists 1–6 ordered component families. Each family has 1–16 {id,text} alternatives and an unconditional fallback. {role} inserts the captured name in one pass. Native percent substitutions and HTML are forbidden; balanced b/i/hex color markup is supported. Body limits are 400 words/8192 worst-case rendered bytes, accounting for maximum names.

Optional variant tokens: provides_tokens, requires_tokens, excludes_tokens (up to six each). Tokens only flow forward within the current composition. The compiler checks all reachable token states and requires an unconditional compatible fallback for every prefix; it refuses more than 4096 states. The veteran proof prevents the dropped-glove ending from attaching to the hundred-battle insert. Maintenance uses blade_work so a blade-specific reply cannot follow buckle work; its generic fallback fits either opening. Validate every referenced native skill ID against installed resources: compilation alone cannot establish that a plausible trait exists.

Optional when is one typed predicate:

- {actor,counter,minimum}
- {actor,fact:{id,within_days}}
- {actor,memory:{types,within_days,minimum_importance}}
- {actor,skill:<native trait/injury/effects/perk ID>}
- {actor,maximum_service:<0–90>}
- {actor,shared_battle_with:<other role>,within_days}
- {terrain:<specific terrain>} or {time:day/night}

The same when applies to a choice; its offered availability is frozen with the displayed instance. Optional scene freshness uses one such predicate to double internal relevance, never the gateway budget. Fresh context is optional: mundane scenes remain useful contrast. Fictional dialogue is fine; invented historical deeds/relationships are not.

Each of 1–3 choices has id, label, text and effects, optionally when. One unconditional resource-free exit is mandatory. Components, labels/results, consulted factual receipts, offered choices and exact actor UID/native ID are captured before presentation. Rendering never rerolls after reload. Corrupt/incomplete saved presentation refuses instead of inventing replacement prose.

## Fixed effects

| ID | Budget |
| --- | --- |
| no_effect | None; empty effects is also valid. |
| mood_small_up/down | ±0.25 for actor; total absolute movement <=0.5. |
| gain_xp_small | 15 XP for actor. |
| gain/lose_crowns_small | 20 crowns. |
| gain/lose_provisions_small | Two provisions; gain needs a stash slot. |
| gain/lose_tools_small | One tool. |
| gain/lose_medicine_small | One medicine. |
| gain/lose_ammo_small | Two ammunition. |
| rested_one_day | actor gets +1 Fatigue Recovery until the next day; refuses stacking. |

Resource gains require room for the complete amount, including native fractional stores and difficulty/retinue capacity. A full store never admits a paid resource gain. Every asset operation rechecks capacity and verifies its actual delta; unexpected clipping interrupts the answer. Crown changes must remain exactly representable in native F32 before payment.

At most two effects; each aggregate group stays within the table budget. JSON supplies only {id}, plus actor when needed. No custom amounts/code, permanent stats/traits, death, injuries, unique items, chain mutation or lore expansion. Those belong to reviewed curated adapters. Native effects are sequential: partial completion is retained honestly and cannot replay.

## Review and testing

python -B tests/010-director-content-harness.py checks compiler refusals. tests/011-authoring-harness.py checks compatible sampling, duplicate signals, draft safety and timing invariants. The full validator executes production Squirrel contexts, native event source routing, saved instances and effect guards. Browser checks use actual component rendering with explicitly synthetic preview actors.

tools/director-report.py emits tone/background/terrain/template/effect distributions, near duplicates, repeated phrases, editorial dispositions, compatible full samples and pacing/starvation models. Unconditional samples contain no guarded history; qualified samples list their assumptions. Combination counts are mathematical upper bounds, not counts of good distinct stories. Human judgement is still needed for tone and natural pacing.

Developer reads: Director.explain(id), debugCatalogue(bucket), debugChains(), debugContext(id), inspectPending(). Test-only mutations/fixtures: debugForce(bucket), debugForceStory(id), debugClearCooldowns(), debugSimulate(bucket,count), debugBenchmark(bucket,iterations). Simulation draws from static eligibility without consuming occurrences. Benchmark measures the actual native clock when invoked in-game; compile/load timing from tools/director-scale.py is a separate measure. Context caches last one synchronous sweep and validate campaign/day/provider epochs.
