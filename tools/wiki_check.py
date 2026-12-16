"""Check the complete player wiki against current owned content and art. No game."""
from pathlib import Path
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parents[1]


def read(path):
    return json.loads((ROOT / path).read_text(encoding='utf-8'))


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def clean_text(text, label):
    # UTF8 can be syntactically valid after an accidental Windows-codepage
    # round trip. Check the decoded text as well as the file's encoding.
    damaged = re.search(r'\ufffd|\u00e2[\u0080\u20ac]|\u00c3[\u0080-\u00bf]|\u00c2[\u0080-\u00bf]|\u00f0\u0178|[\ud800-\udfff]', text)
    if damaged:
        raise ValueError('Damaged text encoding in ' + label + ' at character ' + str(damaged.start()))


def clean_documentation():
    paths = [ROOT / 'README.md', ROOT / 'CHANGELOG.md']
    paths += [p for p in (ROOT / 'docs/wiki').rglob('*') if p.is_file() and p.suffix in ('.md', '.json', '.html')]
    for path in paths:
        text = path.read_text(encoding='utf-8', errors='strict')
        label = path.relative_to(ROOT).as_posix()
        clean_text(text, label)
        if path.suffix == '.json':
            def visit(value):
                if isinstance(value, str):
                    clean_text(value, label)
                elif isinstance(value, list):
                    for item in value:
                        visit(item)
                elif isinstance(value, dict):
                    for key, item in value.items():
                        clean_text(key, label)
                        visit(item)
            visit(json.loads(text))


def main():
    clean_documentation()
    wiki = ROOT / 'docs/wiki'
    data = read('docs/wiki/catalog.json')
    sources = read('docs/wiki/sources.json')
    text = (wiki / 'README.md').read_text(encoding='utf-8')
    preload = (ROOT / 'mod/scripts/!mods_preload/mod_narrative_expansion_stage1.nut').read_text(encoding='utf-8')
    version = re.search(r'Version\s*=\s*"(\d+\.\d+\.\d+)"', preload).group(1)
    assert data['version'] == sources['version'] == version
    assert 'Version ' + data['version'] in text
    events = [json.loads(p.read_text(encoding='utf-8')) for p in sorted((ROOT / 'content/events').glob('*.json'))]
    production = [e for e in events if not e.get('test_only', False)]
    vignettes = [json.loads(p.read_text(encoding='utf-8')) for p in sorted((ROOT / 'content/vignettes').glob('*.json'))]
    artifacts = read('content/artifact_stories.json')['stories']
    assert len(events) == 103 and len(production) == 101 and len(vignettes) == 100 and len(artifacts) == 11
    for section, actual in [('events', production), ('vignettes', vignettes)]:
        listed = {r['id']: r for r in data[section]}
        assert len(listed) == len(actual)
        for row in actual:
            item = listed[row['id']]
            assert item['title'] == row['title'] and row['title'] in text
            assert item['choices'] == [c['id'] for c in row['choices']]
            expected_gates = {k: row[k] for k in ['conditions', 'schedule', 'setting', 'actors', 'chain', 'when', 'reaction', 'requirements', 'participants'] if k in row}
            assert item['gates'] == expected_gates, ('Catalogue eligibility drift', row['id'])
            assert '../../' + item['source'] in text
            for choice in row['choices']:
                label = choice['label']
                label = re.sub(r'\[img\].*?\[/img\]|\[/?color[^]]*\]|%SPEECH_(?:ON|OFF)%', '', label)
                # Names become readable role phrases in the guide. Preserve
                # every substantial literal portion as well as the exact
                # ordered choice IDs and full source gates in the catalogue.
                for fragment in re.split(r'%[^%]+%|\{[^{}]+\}', label):
                    fragment = re.sub(r'\s+', ' ', fragment.replace('\\n', ' ').replace('\n', ' ')).strip()
                    if len(fragment) >= 12:
                        assert fragment.replace('|', '/') in text, ('Missing choice wording', row['id'], choice['id'])
    for row in events:
        if row.get('test_only'):
            assert row['title'] not in text, 'Development-only fixture in player catalogue'
    assert {r['key'] for r in data['artifact_recoveries']} == {r['key'] for r in artifacts}
    equipment = data['equipment']
    assert len(equipment) == 19 and len({r['key'] for r in equipment}) == 19
    for row in equipment:
        assert row['name'] in text and row['source'] in text
        source = (wiki / row['source']).resolve()
        assert source.is_relative_to(ROOT) and source.is_file()
        fields = {k: float(v) for k, v in re.findall(r'this\.m\.(\w+)\s*=\s*(-?\d+(?:\.\d+)?);', source.read_text(encoding='utf-8'))}
        stats = row['stats']
        if 'damage' in stats:
            for field, value in zip(['RegularDamage', 'RegularDamageMax'], stats['damage']):
                if field in fields:
                    assert fields[field] == value, (row['name'], field)
        for field, key, scale in [('ArmorDamageMult', 'armor_effectiveness_pct', 100), ('StaminaModifier', 'maximum_fatigue_cost', -1), ('ConditionMax', 'durability', 1), ('MeleeDefense', 'melee_defense', 1), ('RangedDefense', 'ranged_defense', 1)]:
            if field in fields and key in stats:
                assert abs(fields[field] * scale - stats[key]) < .00001, (row['name'], field)
        if 'armor' in stats and 'ConditionMax' in fields:
            assert fields['ConditionMax'] == stats['armor']
    by_key = {r['key']: r for r in equipment}
    assert by_key['last_yew']['stats']['damage'] == [65, 91]
    assert by_key['last_yew']['stats']['durability'] == 100
    assert by_key['last_yew']['stats']['quick_shot_range'] == [7, 8]
    assert by_key['last_yew']['stats']['aimed_shot_range'] == [9, 10]
    assert by_key['ashen_oath']['stats']['damage_bound'] == [110, 130]
    assert by_key['ashen_oath']['stats']['penetration_bound_pct'] == 41
    assert len(data['backgrounds']) == 13
    for row in data['backgrounds']:
        assert row['name'] in text
        assert (ROOT / 'mod/scripts/skills/backgrounds' / (row['script'] + '.nut')).is_file()
    for path, row in data['images'].items():
        original = ROOT / row['source']
        assert original.is_relative_to(ROOT / 'mod/gfx') and original.is_file()
        assert digest(original) == digest(wiki / path) == row['sha256']
    for path, expected in sources['sources'].items():
        original = ROOT / path
        assert original.is_relative_to(ROOT) and original.is_file()
        assert digest(original) == expected, 'Documentation source changed: ' + path
    headings = set()
    for title in re.findall(r'^#{1,6} (.+)$', text, re.M):
        headings.add(re.sub(r'[^\w\- ]', '', title.lower()).replace(' ', '-'))
    targets = re.findall(r'\]\(([^)]+)\)', text)
    for target in targets:
        if '://' in target:
            continue
        if target.startswith('#'):
            assert target[1:] in headings, 'Missing wiki section: ' + target
        else:
            path = (wiki / target.split('#')[0]).resolve()
            assert path.is_relative_to(ROOT) and path.is_file(), 'Missing wiki link: ' + target
    assert not re.search(r'[A-Za-z]:[/\\]|/Users/|artifacts/|0\.15\.9', text)
    assert '114.999' not in text and '110.000000' not in text
    assert not any(token in text for token in ['PersonalSubject', 'CourtSurvivor', 'role brother', 'for subject', 'occurrence limit:', '**Eligibility:** True'])
    print('WIKI PASS', len(production), 'events,', len(vignettes), 'vignettes,', len(artifacts), 'recoveries,', len(equipment), 'equipment rewards,', len(data['backgrounds']), 'backgrounds,', len(data['images']), 'owned images,', len(targets), 'links/anchors,', len(sources['sources']), 'current source hashes')


if __name__ == '__main__':
    main()
