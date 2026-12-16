# Maintaining Narrative Expansion

Start with [Development](DEVELOPMENT.md), [Architecture](ARCHITECTURE.md) and the [modder guide](modder/README.md).

- Preserve saved schema and stable event, item and actor identities. Keep finite campaign state as plain data. Resolve campaign, epoch, flags, handles and native ownership again at callback boundaries.
- Keep verified artifact deliveries settled even if their optional Dossier record fails. Unknown outcomes block replay. Rendering and previews do not pay, publish or advance progress.
- Use the genuine Dossier API 1 and supported Company Profile/Tallies facades. Never manufacture a provider or store a foreign NPC as a company participant. Preserve absent-provider stories and exit routes.
- Edit authored data and regenerate through the owning compiler. Retain the artwork masters, release exports and provenance. Keep test controls off in the normal package.
- Keep licensed local extracts, drivers, game saves, logs and credentials out of distributions. State the actual offline, browser or native scope for each test.
