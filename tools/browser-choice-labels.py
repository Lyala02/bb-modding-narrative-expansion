"""Check long-name event labels using actual compiled definitions and stock UI."""
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def sources():
    return {p.relative_to(ROOT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
            for folder in ('mod', 'content', 'tools', 'tests')
            for p in sorted((ROOT / folder).rglob('*')) if p.is_file() and '__pycache__' not in p.parts}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('sq', 'node', 'reference', 'playwright-module', 'browser', 'output'):
        parser.add_argument('--' + key, type=Path, required=True)
    args = parser.parse_args()
    out = args.output.resolve()
    if not out.is_relative_to((ROOT / 'artifacts/browser-tests').resolve()) or out.exists():
        parser.error('Use a fresh output below this checkout artifacts/browser-tests')
    out.mkdir(parents=True)
    before = sources()
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE='1', PYTHONUTF8='1', PYTHONIOENCODING='utf-8')
    argv = [str(args.sq.resolve()), str(ROOT / 'tests/browser-choice-labels.nut'), str(ROOT)]
    exported = subprocess.run(argv, cwd=ROOT, env=env, capture_output=True, text=True, encoding='utf-8', timeout=60)
    (out / 'export.stdout.log').write_text(exported.stdout, encoding='utf-8')
    (out / 'export.stderr.log').write_text(exported.stderr, encoding='utf-8')
    if exported.returncode or re.search(r'AN ERROR|COMPILE ERROR', exported.stdout + exported.stderr):
        raise ValueError('Current compiled label export failed; retained logs contain the cause')
    events = json.loads(exported.stdout)
    assert len(events) == 2 and sum(len(e['choices']) for e in events) == 14
    pay = next(e for e in events if e['id'] == 'event.ne_081_different_pay')
    assert all(name in pay['prompt'] for name in ('Jürgen of the Northern Crossing', 'Albrecht of the Old Stone Bridge')), 'Both departing identities must be disclosed before the short refusal'
    (out / 'events.json').write_text(json.dumps(events, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    config = {'root': str(ROOT), 'narrativeRoot': str(ROOT), 'oldCraftOnly': True,
              'output': str(out), 'reference': str(args.reference.resolve()),
              'playwrightModule': str(args.playwright_module.resolve()), 'browser': str(args.browser.resolve()),
              'sizes': [{'scale': s, 'width': w, 'height': h} for s, w, h in
                        [(8, 1066, 600), (10, 1280, 720), (12, 1600, 900), (14, 1920, 1080), (16, 2560, 1440), (20, 3840, 2160)]]}
    (out / 'config.json').write_text(json.dumps(config, indent=2) + '\n', encoding='utf-8')
    result = subprocess.run([str(args.node.resolve()), str(ROOT / 'tests/browser/choice-labels.cjs'), str(out / 'config.json')],
                            cwd=ROOT, env=env, capture_output=True, text=True, encoding='utf-8', timeout=240)
    (out / 'browser.stdout.log').write_text(result.stdout, encoding='utf-8')
    (out / 'browser.stderr.log').write_text(result.stderr, encoding='utf-8')
    report = json.loads((out / 'browser-report.json').read_text(encoding='utf-8'))
    after = sources()
    accepted = result.returncode == 0 and report['status'] == 'passed' and before == after
    workflow = {'status': 'passed' if accepted else 'failed', 'argv': argv, 'source_before': before,
                'source_unchanged': before == after, 'cases': len(report['cases']),
                'checks': sum(c.get('checks', 0) for c in report['cases']), 'native_gameplay_accepted': False,
                'scope': 'Actual two compiled scenes,14choices and declared long names at six viewport/scale pairs. Native stock event frontend; all choice effects/eligibility and game rendering remain separate.'}
    (out / 'workflow-report.json').write_text(json.dumps(workflow, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({k: workflow[k] for k in ('status', 'cases', 'checks', 'source_unchanged')}))
    return 0 if accepted else 1


if __name__ == '__main__':
    raise SystemExit(main())
