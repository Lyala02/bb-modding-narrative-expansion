"""Approved legendary/artifact balance against exact installed native methods.

NE_SQ and NE_ARTIFACT_GAME_DATA select the interpreter and read-only archives.
Decrypted native fixtures and evidence stay in ignored artifacts/b16. These are
source-executed engine facades, not native-game acceptance or balance simulation.
"""
from pathlib import Path
import hashlib
import json
import os
import re
import shutil
import subprocess
import unittest
import uuid
import zipfile

from test_artifact_mechanics import function

ROOT = Path(__file__).resolve().parents[1]
SQ = os.environ.get('NE_SQ') or shutil.which('sq.exe')
DATA = os.environ.get('NE_ARTIFACT_GAME_DATA')


def table_body(source, marker):
    start = source.index('{', source.index(marker))
    depth = 0
    quoted = escaped = False
    for index in range(start, len(source)):
        char = source[index]
        if quoted:
            if escaped:
                escaped = False
            elif char == '\\':
                escaped = True
            elif char == '"':
                quoted = False
        elif char == '"':
            quoted = True
        elif char == '{':
            depth += 1
        elif char == '}':
            depth -= 1
            if depth == 0:
                return source[start:index + 1]
    raise AssertionError('Unclosed native member defaults')


def nut(value):
    if isinstance(value, dict):
        return '{' + ','.join(key + '=' + nut(item) for key, item in value.items()) + '}'
    if isinstance(value, list):
        return '[' + ','.join(nut(item) for item in value) + ']'
    return json.dumps(value)


class LegendaryBalance(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not SQ or not DATA:
            raise unittest.SkipTest('NE_SQ and NE_ARTIFACT_GAME_DATA are required for exact native balance checks')
        cls.out = ROOT / 'artifacts/b16' / uuid.uuid4().hex[:8]
        cls.out.mkdir(parents=True)
        paths = {
            'Item': 'scripts/items/item.cnut',
            'Weapon': 'scripts/items/weapons/weapon.cnut',
            'Greatsword': 'scripts/items/weapons/greatsword.cnut',
            'Cleaver': 'scripts/items/weapons/butchers_cleaver.cnut',
            'Falchion': 'scripts/items/weapons/falchion.cnut',
            'Spear': 'scripts/items/weapons/fighting_spear.cnut',
            'Crossbow': 'scripts/items/weapons/crossbow.cnut',
            'Mace': 'scripts/items/weapons/winged_mace.cnut',
            'Mail': 'scripts/items/armor/mail_shirt.cnut',
            'Armor': 'scripts/items/armor/armor.cnut',
            'Buckler': 'scripts/items/shields/buckler_shield.cnut',
            'Shield': 'scripts/items/shields/shield.cnut',
            'Trait': 'scripts/skills/traits/character_trait.cnut',
            'Named': 'scripts/items/weapons/named/named_weapon.cnut',
            'Items': 'scripts/items/item_container.cnut',
            'Container': 'scripts/skills/skill_container.cnut',
            'Generic': 'scripts/skills/items/generic_item.cnut',
        }
        sources = {}
        hashes = {}
        archives = sorted(Path(DATA).glob('data_*.dat'))
        for label, entry in paths.items():
            raw = None
            for archive in archives:
                with zipfile.ZipFile(archive) as z:
                    if entry in z.namelist():
                        raw = z.read(entry)
            if raw is None:
                raise AssertionError('Installed native source is missing: ' + entry)
            target = cls.out / (label + '.cnut')
            target.write_bytes(raw)
            for command in ([str(Path(SQ).parent / 'bbsq.exe'), '-d', str(target)],
                            [str(Path(SQ).parent / 'nutcracker.exe'), str(target)]):
                result = subprocess.run(command, capture_output=True, text=True, timeout=20)
                if result.returncode or result.stderr.strip():
                    raise AssertionError(result.stdout + result.stderr)
            sources[label] = result.stdout
            (cls.out / (label + '.nut')).write_text(result.stdout, encoding='utf-8')
            hashes[entry] = {'compiled_sha256': hashlib.sha256(raw).hexdigest(), 'decoded_sha256': hashlib.sha256(result.stdout.encode()).hexdigest()}
        blocks = []
        methods = {}
        for label in paths:
            selected = ['create'] if label not in ('Named', 'Items', 'Container', 'Generic') else []
            if label in ('Weapon', 'Armor', 'Shield', 'Falchion', 'Spear', 'Mace'):
                selected += ['onUpdateProperties']
            if label in ('Weapon', 'Shield'):
                selected += ['getTooltip']
            if label == 'Named':
                selected += ['randomizeValues']
            if label == 'Items':
                selected += ['getItemAtSlot']
            if label == 'Container':
                selected += ['update']
            if label == 'Generic':
                selected += ['onUpdate']
            for method in selected:
                body = function(sources[label], method)
                name = 'BalanceNative' + label + method[0].upper() + method[1:]
                methods[name] = body
                blocks.append(body.replace('function ' + method, '::' + name + ' <- function', 1) + ';')
        defaults = table_body(sources['Weapon'], 'm =')
        native_text = '\n'.join(blocks) + '\n' + defaults
        # Constants and engine services are explicit facades. Values used only
        # as assignment metadata are generated from the exact selected methods.
        constants = {}
        serial = 1
        for path in sorted(set(re.findall(r'this\.Const\.([A-Za-z_][A-Za-z_0-9]*(?:\.[A-Za-z_][A-Za-z_0-9]*)*)', native_text))):
            parts = path.split('.')
            node = constants
            for part in parts[:-1]:
                node = node.setdefault(part, {})
            value = [] if parts[0] == 'Sound' else '#abcdef' if parts[:2] == ['UI', 'Color'] else 1 << serial
            node[parts[-1]] = value
            serial = serial % 25 + 1
        constants['ItemSlot'] = {'None': -1, 'Mainhand': 0, 'Offhand': 1, 'Body': 2, 'Head': 3, 'Accessory': 4, 'Bag': 5, 'COUNT': 6}
        constants['BodyPart'] = {'Head': 0, 'Body': 1}
        constants['SkillType'] = {'Trait': 1}
        constants['SkillOrder'] = {'Trait': 10}
        constants.setdefault('Tactical', {})['TerrainType'] = {'Impassable': 0}
        # ItemType must be independent flags for native named-roll admission.
        kinds = constants.setdefault('Items', {}).setdefault('ItemType', {})
        for i, key in enumerate(sorted(set(kinds) | {'Weapon', 'MeleeWeapon', 'RangedWeapon', 'TwoHanded', 'Shield', 'Armor', 'Defensive', 'Named', 'Legendary'})):
            kinds[key] = 1 << i
        fields = sorted(set(re.findall(r'this\.m\.([A-Za-z_][A-Za-z_0-9]*)\s*(?:=|<-)', native_text)))
        fixture = cls.out / 'native-seams.nut'
        fixture.write_text('::Const <- ' + nut(constants) + ';\n::BalanceFields <- ' + nut(fields) + ';\n' + '\n'.join(blocks) + '\n::BalanceNativeWeaponDefaults <- ' + defaults + ';\n', encoding='utf-8')
        cls.fixture = fixture
        (cls.out / 'native-hashes.json').write_text(json.dumps(hashes, indent=2) + '\n', encoding='utf-8')

    def test_actual_native_properties_tooltips_and_approved_items(self):
        result = subprocess.run([SQ, str(ROOT / 'tests/016-balance-harness.nut'), ROOT.as_posix(), self.fixture.as_posix()], capture_output=True, text=True, cwd=ROOT, timeout=45)
        (self.out / 'balance.log').write_text(result.stdout + result.stderr, encoding='utf-8')
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertFalse(result.stderr.strip(), result.stdout + result.stderr)
        self.assertNotIn('AN ERROR', result.stdout)
        self.assertIn('LEGENDARY BALANCE PASS', result.stdout)

    def test_harness_compiles_and_production_has_no_tuning_page(self):
        result = subprocess.run([SQ, '-c', '-o', str(self.out / 'harness.cnut'), str(ROOT / 'tests/016-balance-harness.nut')], capture_output=True, text=True, timeout=20)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertFalse(result.stderr.strip(), result.stdout + result.stderr)
        source = (ROOT / 'mod/narrative_expansion_stage1/integration/echoes.nut').read_text(encoding='utf-8')
        self.assertNotIn('addPage', source)
        self.assertNotIn('addRangeSetting', source)
        self.assertNotIn('getValue', source)


if __name__ == '__main__':
    unittest.main(verbosity=2)
