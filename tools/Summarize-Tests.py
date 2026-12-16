"""Summarize native log evidence; never infer gameplay success from startup alone."""
from pathlib import Path
import argparse
import html
import json
import re

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("logs", nargs="+", type=Path, help="Archived runtime HTML logs")
args = parser.parse_args()
project = Path(__file__).resolve().parents[1]
messages, snapshots, legacy, errors, choices = [], [], [], [], []
for log in args.logs:
    data = log.read_text(encoding="utf-8", errors="replace")
    for row in re.findall(r'<div class="row (?:error|critical)">(.*?)(?=<div class="row |</body>|$)', data, re.S):
        errors.append({"log": str(log), "message": html.unescape(re.sub(r"<[^>]*>", " ", row)).strip()})
    current = None
    for encoded in re.findall(r'<div class="text">(\[(?:NE|NE_STAGE1)\][^<]*)', data):
        message = html.unescape(encoded)
        messages.append({"log": str(log), "message": message})
        choice = re.search(r"event=(\S+) CHOICE outcome=(\S+)", message)
        if choice:
            choices.append({"log": str(log), "event": choice[1], "outcome": choice[2]})
        match = re.search(r"(CHOICE|SAVE|LOAD) (STATE|CHARACTER|STRANGER|ITEM|COMPANY) (.*)", message)
        if not match:
            continue
        phase, kind, tail = match.groups()
        fields = dict(re.findall(r"(\w+)=(.*?)(?= \w+=|$)", tail))
        if message.startswith("[NE_STAGE1]"):
            legacy.append({"log": str(log), "phase": phase, **fields})
            continue
        if current is None or current["phase"] != phase:
            current = {"log": str(log), "phase": phase, "events": {}, "characters": [], "strangers": [], "items": []}
        if kind == "STATE":
            current["events"][fields.pop("event")] = fields
        elif kind == "COMPANY":
            current["company"] = fields
            snapshots.append(current)
            current = None
        else:
            current[{"CHARACTER": "characters", "STRANGER": "strangers", "ITEM": "items"}[kind]].append(fields)

def summary(records, event=None):
    result = {}
    for outcome in sorted({r.get("outcome") for r in records if r.get("outcome") not in (None, "false")}):
        branch = [r for r in records if r.get("outcome") == outcome]
        saves = [r for r in branch if r["phase"] == "SAVE"]
        loads = [r for r in branch if r["phase"] == "LOAD"]
        def state(r):
            return {k: v for k, v in r.items() if k not in ("phase", "log")}
        result[outcome] = {
            "native_choice_seen": any(c["event"] == event and c["outcome"] == outcome for c in choices)
                if event else any(r["phase"] == "CHOICE" for r in branch),
            "save_seen": bool(saves), "load_seen": bool(loads),
            "matching_save_load_state": any(state(s) == state(l) for s in saves for l in loads),
        }
    return result

events = {}
for snapshot in snapshots:
    for event, state in snapshot["events"].items():
        events.setdefault(event, []).append({"phase": snapshot["phase"], "log": snapshot["log"], **state})
report = {
    "runtime_logs": [str(log) for log in args.logs],
    "events": {event: summary(records, event) for event, records in events.items()},
    "legacy_stage1": summary(legacy),
    "choices": choices, "snapshots": snapshots, "errors": errors, "messages": messages,
    "note": "Matching flags do not prove visual UI behavior, equipping, or absence of repeats; confirm those with the tester.",
}
output = project / "artifacts" / "native-test-evidence.json"
output.parent.mkdir(parents=True, exist_ok=True)
output.write_text(json.dumps(report, indent=2), encoding="utf-8")
print(json.dumps({"events": report["events"], "legacy_stage1": report["legacy_stage1"], "error_rows": len(errors)}, indent=2))
print(f"Saved {output}")
