# Developing Narrative Expansion 0.18.1

Extract the source ZIP or use a checkout. Run commands from its root. Start with [Architecture](ARCHITECTURE.md) for the module map, [Content format](CONTENT_FORMAT.md) for editing stories and [Dependencies](dependencies/SOURCES.md) for player and provider contracts.

## Build the gameplay ZIP

Use your licensed Battle Brothers `data` folder. Packaging needs the compatible BBBuilder `sq.exe`. The current release ZIP was reproduced using Miniforge CPython **3.13.12**, zlib **1.3.1** and the compatible compiler.

```powershell
$Python = 'C:/local/python.exe'
$Tools = 'C:/local/BBBuilder/tools'
$GameData = 'C:/local/Battle Brothers/data'
& $Python -B tools/package.py --mode preview --sq "$Tools/sq.exe" --game-data $GameData --output artifacts/packages/clean-build
```

The versioned source and payload manifest accompanies `mod_narrative_expansion_stage1.zip`. Use a fresh output directory under `artifacts/packages/`. The builder checks normal-package switches, artwork/resource contracts, every owned script compile and the ZIP round trip. It operates locally without installing mods or launching Battle Brothers.

## Test locally

The offline suite adds `bbsq.exe` and `nutcracker.exe`, and reads the actual locally installed MSU ZIP. Extract matching Dynamic Character Dossier source in a separate folder. Its public API is exercised directly in the paired tests. Dossier is required by this full test run even though the game mod offers standalone content.

```powershell
$DCD = 'C:/local/Dynamic Character Dossier source'
& $Python -B tools/extract-reference.py --game-data $GameData --tools $Tools
& $Python -B tools/compile_content.py --check --game-data $GameData
& $Python -B tools/compile_rewards.py --check
& $Python -B tools/wiki_check.py
& $Python -B tools/validate.py --tools $Tools --game-data $GameData --reference artifacts/reference --dossier-project $DCD --output artifacts/validation/clean-check
```

The validator works directly from extracted source ZIPs. Git metadata is recorded when the tested root owns it. Source, producer and native input hashes bind the report. Provide both `--company-project` and `--exchange-project` to add cross-mod pilot tests against actual Company Profile and Tallies source. Prepare Tallies' local reference first as described in its development guide. For the shared browser procedure, use the Dossier development guide and pass the NE checkout where required. See [Testing](TESTING.md) for scope.

## Edit stories and art

Use the [modder guide](modder/README.md) to make a separate vignette pack or prepare a source pull request for a larger story or delivery.

Change the owning JSON or reward definition, then regenerate with the relevant compiler and run its `--check` mode. Keep native effects in small owned adapters. Art masters, exports and credits are described in [Artwork provenance](docs/ART.md). Exact existing art reproduction uses **Python 3.12 and Pillow 12.3.0** from [requirements-dev.txt](requirements-dev.txt). Other Pillow versions can change antialiasing and PNG bytes. Reuse an approved export unless you intend to change its artwork and provenance.
