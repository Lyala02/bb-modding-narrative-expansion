"""Render all new chain stages and conditional history/recipient profiles in native event UI."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
CHAINS = {'posted_account', 'waystone_mark', 'later_oath'}
SCALES = [8, 10, 12, 14]


def source():
    return {p.relative_to(ROOT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
            for name in ('mod', 'content', 'tools', 'tests', 'assets-source')
            for p in sorted((ROOT / name).rglob('*')) if p.is_file() and '__pycache__' not in p.parts}


def checked_events(export):
    definitions = {}
    for path in sorted((ROOT / 'content/events').glob('*.json')):
        row = json.loads(path.read_text(encoding='utf-8-sig'))
        if row.get('chain', {}).get('id') in CHAINS:
            definitions[row['id']] = row
    if len(definitions) != 10:
        raise ValueError('Expected exactly ten source-defined new chain stages')
    events = export['events']
    if export['native_gameplay_accepted'] or export['human_taste_accepted']:
        raise ValueError('An offline browser exporter cannot grant native or human acceptance')
    expected = {(ident, outcome + '_' + present)
                for ident, row in definitions.items() if row['chain']['id'] == 'later_oath'
                for outcome in ('awakened', 'oathscarred') for present in ('present', 'absent')}
    expected |= {(ident, profile)
                 for ident, row in definitions.items() if row['chain']['id'] != 'later_oath'
                 for profile in (('upper_run', 'flow_stopped', 'survey_requested')
                                 if row['chain']['id'] == 'waystone_mark' and row['chain']['stage'] == 'pour'
                                 else ('default',))}
    actual = [(row['source_event'], row['profile']) for row in events]
    if len(actual) != len(set(actual)) or set(actual) != expected:
        raise ValueError('Missing, duplicate or unexpected stage/profile export')
    if export['literal_boundary_checks'] != len(events):
        raise ValueError('Every fixture must pass the actual production literal boundary check')
    facts = {}
    reports = {}
    for event in events:
        row = definitions[event['source_event']]
        image = '[img]' + row['image'] + '[/img]'
        if event['source_prompt'] != image + row['text']:
            raise ValueError('Generated prompt drift from current JSON: ' + row['id'])
        original = {choice['id']: choice for choice in row['choices']}
        if {choice['id'] for choice in event['authored_choices']} != set(original):
            raise ValueError('Generated choice IDs differ from current JSON')
        for choice in event['authored_choices']:
            raw = original[choice['id']]
            if choice != {'id': raw['id'], 'label': raw['label'], 'text': image + raw['text'], 'close': raw['close']}:
                raise ValueError('Generated choice text drift from current JSON: ' + row['id'])
        allowed = []
        for choice in row['choices']:
            visible = True
            for condition in choice['requires']:
                if condition['type'] != 'HasActor' or condition['actor'] not in ('master', 'witness'):
                    raise ValueError('New browser qualification needs an explicit fixture: ' + row['id'])
                visible &= condition['actor'] != 'master' or event['recipient_present']
            if visible:
                allowed.append(choice['id'])
        if [choice['id'] for choice in event['choices']] != allowed:
            raise ValueError('Exported options differ from actual recipient availability')
        texts = [event['prompt'], *[choice[key] for choice in event['choices'] for key in ('label', 'text', 'close')]]
        if any(re.search(r'%[A-Za-z][A-Za-z0-9_]*%', text) for text in texts):
            raise ValueError('Unresolved authored token in current chain export: ' + event['id'])
        if event['chain'] == 'later_oath':
            fact = event['literals'].get('oath_fact')
            if not fact or fact not in event['prompt']:
                raise ValueError('Missing production historical fact in Later Oath prompt')
            previous = facts.setdefault(event['ashen_result'], fact)
            if fact != previous:
                raise ValueError('Same historical result changed with stage/recipient availability')
        if event['chain'] == 'waystone_mark' and event['stage'] == 'pour':
            body = event['literals'].get('waystone_report')
            if not body or body not in event['prompt']:
                raise ValueError('Missing production interim-plan report')
            reports[event['profile']] = body
    if len(facts) != 2 or len(set(facts.values())) != 2:
        raise ValueError('Success and failure must export distinct production historical facts')
    if len(reports) != 3 or len(set(reports.values())) != 3:
        raise ValueError('The three Waystone interim plans must export distinct reports')
    return events


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('sq', 'node', 'reference', 'playwright-module', 'browser', 'output'):
        parser.add_argument('--' + key, type=Path, required=True)
    args = parser.parse_args()
    out = args.output.resolve()
    if not out.is_relative_to((ROOT / 'artifacts/browser-tests').resolve()) or out.exists():
        parser.error('Choose a fresh owning artifacts/browser-tests directory')
    out.mkdir(parents=True)
    before = source()
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE='1')
    for key in ('TEMP', 'TMP', 'TMPDIR', 'APPDATA', 'LOCALAPPDATA', 'XDG_CACHE_HOME'):
        folder = out / key.lower(); folder.mkdir(); env[key] = str(folder)
    definitions = [p for prefix in ('93_', '94_', '95_')
                   for p in sorted((ROOT / 'mod/narrative_expansion_stage1/content/events').glob(prefix + '*.nut'))]
    command = [str(args.sq), str(ROOT / 'tests/browser-chain-library.nut'), str(ROOT), *map(str, definitions)]
    result = subprocess.run(command, capture_output=True, text=True, encoding='utf-8', env=env, timeout=60)
    (out / 'catalogue.log').write_text(result.stdout + result.stderr, encoding='utf-8')
    if result.returncode or re.search(r'AN ERROR|COMPILE ERROR|\bFAIL\b', result.stdout + result.stderr):
        raise ValueError('Chain export failed; preserve private catalogue.log')
    exported = json.loads(result.stdout)
    events = checked_events(exported)
    (out / 'events.json').write_text(json.dumps(events, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    config = {'root': str(ROOT), 'narrativeRoot': str(ROOT), 'expectedEventCount': len(events), 'oldCraftOnly': True,
              'output': str(out), 'reference': str(args.reference.resolve()),
              'playwrightModule': str(args.playwright_module.resolve()), 'browser': str(args.browser.resolve())}
    (out / 'config.json').write_text(json.dumps(config, indent=2) + '\n', encoding='utf-8')
    result = subprocess.run([str(args.node), str(ROOT / 'tests/browser/old-craft.cjs'), str(out / 'config.json')],
                            capture_output=True, text=True, encoding='utf-8', env=env, timeout=1200)
    (out / 'execution.log').write_text(result.stdout + result.stderr, encoding='utf-8')
    report = json.loads((out / 'browser-report.json').read_text(encoding='utf-8'))
    unchanged = before == source()
    passed = result.returncode == 0 and report['status'] == 'passed' and unchanged
    receipt = {'passed': passed, 'native_gameplay_accepted': False, 'human_taste_accepted': False,
               'source_unchanged': unchanged, 'sources': before, 'stage_count': 10,
               'fixture_event_count': len(events), 'scales': SCALES,
               'literal_boundary_checks': exported['literal_boundary_checks'],
               'scope': 'Actual new-chain selectors, production Runner prompt/visible options and literal formatting; configured result text. Native event frontend/CSS at four scales. Synthetic world/history/participants; no effects or game engine executed.',
               'cases': len(report['cases']), 'checks': sum(case.get('checks', 0) for case in report['cases'])}
    (out / 'workflow-report.json').write_text(json.dumps(receipt, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({key: value for key, value in receipt.items() if key != 'sources'}, indent=2))
    return 0 if passed else 1


if __name__ == '__main__':
    raise SystemExit(main())
