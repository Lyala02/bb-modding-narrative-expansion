"""Extract native regression inputs locally; never write to the game installation."""
import argparse
import hashlib
import json
import re
from pathlib import Path
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ['scripts/factions/faction_manager', 'scripts/states/world/asset_manager', 'scripts/config/events', 'scripts/entity/tactical/player', 'scripts/entity/world/entity_manager', 'scripts/entity/world/party', 'scripts/entity/world/player_party', 'scripts/entity/world/settlement', 'scripts/entity/world/settlements/buildings/arena_building', 'scripts/events/event', 'scripts/events/event_manager', 'scripts/events/events/beggar_begs_event', 'scripts/events/events/deserter_in_forest_event', 'scripts/events/events/travelling_monk_event', 'scripts/items/item', 'scripts/items/stash_container', 'scripts/items/weapons/shortsword', 'scripts/preload', 'scripts/root_state', 'scripts/scenarios/world/starting_scenario', 'scripts/skills/backgrounds/brawler_background', 'scripts/skills/backgrounds/character_background', 'scripts/skills/backgrounds/slave_background', 'scripts/skills/traits/bloodthirsty_trait', 'scripts/skills/traits/greedy_trait', 'scripts/states/world_state', 'scripts/tools/tag_collection', 'scripts/tools/weak_table_ref']
SCRIPTS += ['scripts/skills/'+name for name in ['skill','actives/knock_back','actives/aimed_shot','perks/perk_mastery_bow','backgrounds/gravedigger_background','backgrounds/fisherman_background','backgrounds/militia_background','backgrounds/minstrel_background','backgrounds/juggler_background']]
SCRIPTS += ['scripts/skills/backgrounds/'+name+'_background' for name in ['miner','messenger','retired_soldier']]
SCRIPTS += ['scripts/scenarios/world/'+name+'_scenario' for name in ['anatomists','beast_hunters','cultists','deserters','early_access','gladiators','lone_wolf','manhunters','militia','paladins','raiders','random','rangers','southern_quickstart','trader','tutorial']]
SCRIPTS += ['scripts/ui/screens/world/modules/world_town_screen/town_hire_dialog_module']
SCRIPTS += ['scripts/items/item_container','scripts/skills/effects/disarmed_effect','scripts/skills/effects/dodge_effect']
SCRIPTS += ['scripts/skills/backgrounds/apprentice_background','scripts/skills/backgrounds/vagabond_background',
    'scripts/events/events/apprentice_learns_event','scripts/events/events/dlc8/apprentice_vs_anatomist_event','scripts/events/events/dlc8/apprentice_vs_oathtaker_event']
SCRIPTS += ['scripts/entity/tactical/wardog','scripts/entity/tactical/warhound']
SCRIPTS += ['scripts/items/armor/armor','scripts/items/weapons/warhammer','scripts/items/weapons/dagger',
    'scripts/skills/actives/hammer','scripts/skills/actives/stab','scripts/skills/actives/puncture',
    'scripts/skills/actives/raise_undead','scripts/entity/tactical/human','scripts/entity/tactical/enemies/zombie']
SCRIPTS += ['scripts/skills/'+name for name in ['traits/determined_trait','traits/dastard_trait','traits/oath_of_honor_trait','perks/perk_gifted','perks/perk_student']]
SCRIPTS += ['scripts/items/weapons/greatsword','scripts/items/weapons/weapon','scripts/skills/actives/swing','scripts/skills/actives/split_shield','scripts/skills/actives/overhead_strike','scripts/skills/actives/split', 'scripts/skills/perks/perk_berserk','scripts/skills/perks/perk_killing_frenzy','scripts/skills/traits/glorious_quickness_trait','scripts/skills/skill_container','scripts/entity/tactical/actor']


# Additional inputs used by the native-callback and save regression suites.
SCRIPTS += [
    'scripts/config/character',
    'scripts/items/armor_upgrades/armor_upgrade',
    'scripts/items/shields/shield',
    'scripts/mapgen/templates/tactical/tactical_quarry',
    'scripts/skills/actives/footwork',
    'scripts/skills/actives/hook',
    'scripts/skills/actives/repel',
    'scripts/skills/actives/rotation',
    'scripts/skills/actives/serpent_hook_skill',
    'scripts/skills/backgrounds/beggar_southern_background',
    'scripts/skills/backgrounds/butcher_southern_background',
    'scripts/skills/backgrounds/caravan_hand_southern_background',
    'scripts/skills/backgrounds/companion_1h_southern_background',
    'scripts/skills/backgrounds/companion_2h_southern_background',
    'scripts/skills/backgrounds/companion_ranged_southern_background',
    'scripts/skills/backgrounds/cripple_southern_background',
    'scripts/skills/backgrounds/daytaler_southern_background',
    'scripts/skills/backgrounds/eunuch_southern_background',
    'scripts/skills/backgrounds/executioner_southern_background',
    'scripts/skills/backgrounds/fisherman_southern_background',
    'scripts/skills/backgrounds/gambler_southern_background',
    'scripts/skills/backgrounds/gladiator_origin_background',
    'scripts/skills/backgrounds/historian_southern_background',
    'scripts/skills/backgrounds/juggler_southern_background',
    'scripts/skills/backgrounds/nomad_ranged_background',
    'scripts/skills/backgrounds/old_gladiator_background',
    'scripts/skills/backgrounds/old_paladin_background',
    'scripts/skills/backgrounds/peddler_southern_background',
    'scripts/skills/backgrounds/servant_southern_background',
    'scripts/skills/backgrounds/shepherd_southern_background',
    'scripts/skills/backgrounds/slave_barbarian_background',
    'scripts/skills/backgrounds/slave_southern_background',
    'scripts/skills/backgrounds/tailor_southern_background',
    'scripts/skills/backgrounds/thief_southern_background',
    'scripts/skills/injury_permanent/permanent_injury',
    'scripts/skills/special/stats_collector',
    'scripts/skills/traits/character_trait',
    'scripts/skills/traits/cultist_chosen_trait',
    'scripts/skills/traits/tough_trait',
    'scripts/ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar',
]
LEGACY_INPUTS = {
    'scripts/items/stash_container': ['vanilla/scripts/tools/stash_container.nut'],
    'scripts/items/armor_upgrades/armor_upgrade': ['presentation0151/scripts/items/armor_upgrades/armor_upgrade.nut'],
    'scripts/skills/actives/footwork': ['proposal080/scripts/skills/actives/footwork.nut'],
    'scripts/skills/actives/hook': ['proposal080/scripts/skills/actives/hook.nut'],
    'scripts/skills/actives/knock_back': ['proposal080/scripts/skills/actives/knock_back.nut'],
    'scripts/skills/actives/repel': ['proposal080/scripts/skills/actives/repel.nut'],
    'scripts/skills/actives/rotation': ['proposal080/scripts/skills/actives/rotation.nut'],
    'scripts/skills/actives/serpent_hook_skill': ['proposal080/scripts/skills/actives/serpent_hook_skill.nut'],
    'scripts/skills/traits/character_trait': ['ninth075/scripts/skills/traits/character_trait.nut'],
    'scripts/skills/traits/cultist_chosen_trait': ['ninth075/scripts/skills/traits/cultist_chosen_trait.nut'],
    'scripts/skills/traits/tough_trait': ['ninth075/scripts/skills/traits/tough_trait.nut'],
}


def ninth_attribute_fixture(source):
    """Select the constants and level extension used by the Court fixtures."""
    names = ('XP', 'LevelXP', 'Attributes', 'AttributesLevelUp')
    blocks = [re.search(r'^gt\.Const\.' + name + r' <- [\[{].*?^[}\]];', source, re.M | re.S)
              for name in names]
    levels = re.search(r'^for[^\r\n]*\r?\n\s*\{\s*this\.Const\.LevelXP\.push\([^\r\n]+\);\s*\}', source, re.M)
    if any(block is None for block in blocks) or levels is None:
        raise ValueError('Native character constants for the Court fixtures could not be located')
    return 'local gt=getroottable();\n' + '\n'.join(block.group() for block in blocks) + '\n' + levels.group() + '\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--game-data", type=Path, required=True)
    parser.add_argument("--tools", type=Path, required=True)
    parser.add_argument("--output", type=Path, default=ROOT / "artifacts/reference")
    args = parser.parse_args()
    dest = args.output.resolve()
    if not dest.is_relative_to((ROOT / "artifacts/reference").resolve()):
        parser.error("Output must stay below this repo's artifacts/reference")
    found = {}
    requested = {script + ".cnut" for script in SCRIPTS}
    background_prefix = "scripts/skills/backgrounds/"
    for path in sorted(args.game_data.glob("data_*.dat")):
        with zipfile.ZipFile(path) as archive:
            for member in archive.namelist():
                is_background = member.startswith(background_prefix) and member.endswith(".cnut")
                if member in requested or is_background:
                    found[member.removesuffix(".cnut")] = archive.read(member)
    if set(SCRIPTS) - found.keys():
        raise ValueError("Missing native scripts: " + ", ".join(sorted(set(SCRIPTS) - found.keys())))
    background_inventory = []
    for script, data in sorted(found.items()):
        out = dest / "vanilla" / (script + ".cnut")
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_bytes(data)
        subprocess.run([str(args.tools / "bbsq.exe"), "-d", str(out)], capture_output=True, check=True)
        result = subprocess.run([str(args.tools / "nutcracker.exe"), str(out)], capture_output=True, check=True)
        source = result.stdout.decode("utf-8")
        if not source.strip() or source.startswith("Error"): raise ValueError("Decompilation failed: " + script)
        out.with_suffix(".nut").write_text(source, encoding="utf-8")
        if script == "scripts/config/character":
            target = dest / "ninth075/attributes.nut"
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(ninth_attribute_fixture(source), encoding="utf-8")
        aliases = LEGACY_INPUTS.get(script, [])
        if script.startswith(background_prefix):
            aliases = [*aliases, "ninth075/" + script + ".nut"]
            background_inventory.append({
                "path": script + ".cnut",
                "sha256": hashlib.sha256(data).hexdigest(),
                "ids": re.findall(r'\bthis\.m\.ID\s*=\s*"([^"]+)"', source),
            })
        for relative in aliases:
            target = dest / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(source, encoding="utf-8")
    inventory_path = dest / "ninth075/inventory.json"
    inventory_path.write_text(json.dumps(background_inventory, indent=2) + "\n", encoding="utf-8")
    # Keep installed framework code private too; the Echo regression exercises
    # MSU's real nested kill/update dispatch around the native AP clamp.
    member = "msu/hooks/skills/skill_container.nut"
    msu = []
    for path in sorted(args.game_data.glob("*.zip")):
        with zipfile.ZipFile(path) as archive:
            if member in archive.namelist():
                msu.append(archive.read(member))
    if len(msu) != 1:
        raise ValueError("Need exactly one installed MSU skill-container hook")
    out = dest / member
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(msu[0])
    print("Extracted native regression inputs: " + str(dest))


if __name__ == "__main__":
    main()
