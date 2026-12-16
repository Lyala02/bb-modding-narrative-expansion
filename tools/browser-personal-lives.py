"""Render the twelve compiled NE 0.13 lives scenes in the native event UI.

All people, campaign state and public company responses are declared fixtures.
The export invokes registered prepare/prompt/result callbacks, not choice effects.
Native recruitment, XP, outcomes and scheduling have separate qualification.
"""
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
TOKEN = re.compile(r"%[A-Za-z_][A-Za-z_0-9]*%")
PROOFS = {"braced", "propped", "supported", "testified", "remembered", "names"}


def source():
    return {p.relative_to(ROOT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
            for folder in ("mod", "content", "tools", "tests", "assets-source")
            for p in sorted((ROOT / folder).rglob("*"))
            if p.is_file() and "__pycache__" not in p.parts}


def checked_catalogue(rows):
    originals = [json.loads(p.read_text(encoding="utf-8-sig"))
                 for p in sorted((ROOT / "content/events").glob("013_*.json"))]
    expected = {row["id"]: row for row in originals}
    if len(originals) != 12 or len(expected) != 12 or len(rows) != 12:
        raise ValueError("Expected exactly twelve authored and compiled 0.13 scenes")
    if {row["id"] for row in rows} != set(expected):
        raise ValueError("Compiled scene IDs differ from the twelve JSON source IDs")
    proof_rows, prompt_profiles, publication_profiles = [], [], []
    routes = 0
    for event in rows:
        original = expected[event["id"]]
        if original.get("schema_version") != 2 or len(event["choices"]) != 3:
            raise ValueError("Expected schema-2 scenes with three base choice routes")
        if [c["id"] for c in event["choices"]] != [c["id"] for c in original["choices"]]:
            raise ValueError("Compiled choice order/IDs differ: " + event["id"])
        if TOKEN.search(event["prompt"]):
            raise ValueError("Unresolved runtime token in prompt: " + event["id"])
        for choice, authored in zip(event["choices"], original["choices"]):
            routes += 1
            if choice["label"] != authored["label"] or TOKEN.search(choice["text"]):
                raise ValueError("Choice label or runtime token differs: " + event["id"])
            if choice["proof"] != authored.get("dcd", []):
                raise ValueError("Compiled personal proof differs from its authored memory: " + event["id"])
            for proof in choice["proof"]:
                if proof["actor"] != "subject" or TOKEN.search(proof["memory"]) or len(proof["memory"]) > 256:
                    raise ValueError("Invalid rendered personal proof memory")
                proof_rows.append({"event": event["id"], "choice": choice["id"], **proof})
            for variant in choice["variants"]:
                if TOKEN.search(variant["text"]):
                    raise ValueError("Unresolved token in variant: " + event["id"] + "/" + variant["profile"])
                identity = event["id"] + "/" + choice["id"] + "/" + variant["profile"]
                if variant["profile"].startswith("prompt_"):
                    prompt_profiles.append(identity)
                if variant["profile"].startswith("publication_"):
                    publication_profiles.append(identity)
                    recorded = variant["profile"] == "publication_recorded"
                    # Successful history writes are deliberately quiet. A
                    # refused/ambiguous publication still needs its warning.
                    warned = variant["text"].endswith("Chronicle entry unconfirmed.")
                    if warned == recorded:
                        raise ValueError("Publication text disagrees with its settled fixture status")
    if routes != 36 or len(proof_rows) != 6 or {r["key"] for r in proof_rows} != PROOFS:
        raise ValueError("Expected 36 base routes and exactly the six personal proof choices")
    if len(prompt_profiles) != 26 or len(publication_profiles) != 30:
        raise ValueError("Missing personal approach, company history or publication-status variant")
    return {"base_routes": routes, "personal_proofs": proof_rows,
            "prompt_profiles": prompt_profiles, "publication_profiles": publication_profiles}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("sq", "node", "dependency-config", "output"):
        parser.add_argument("--" + key, type=Path, required=True)
    args = parser.parse_args()
    out = args.output.resolve()
    if not out.is_relative_to((ROOT / "artifacts/browser-tests").resolve()) or out.exists():
        parser.error("Use a fresh output below this checkout's artifacts/browser-tests")
    dependencies = json.loads(args.dependency_config.read_text(encoding="utf-8-sig"))
    for key in ("reference", "playwrightModule", "browser"):
        if not Path(dependencies[key]).exists():
            parser.error("Missing local browser dependency: " + key)
    out.mkdir(parents=True)
    before = source()
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
    for key in ("TEMP", "TMP", "TMPDIR", "APPDATA", "LOCALAPPDATA", "XDG_CACHE_HOME"):
        folder = out / key.lower()
        folder.mkdir()
        env[key] = str(folder)
    report, catalogue, contract, error, returncode = {}, [], {}, None, None
    try:
        definitions = sorted((ROOT / "mod/narrative_expansion_stage1/content/events").glob("013_*.nut"))
        if len(definitions) != 12:
            raise ValueError("Compile all twelve 0.13 event definitions before browser testing")
        command = [str(args.sq.resolve()), str(ROOT / "tests/browser-event-catalogue.nut"),
                   str(ROOT), *map(str, definitions), "--personal-lives"]
        exported = subprocess.run(command, capture_output=True, text=True, encoding="utf-8", env=env, timeout=60)
        log = exported.stdout + exported.stderr
        (out / "catalogue.log").write_text(log, encoding="utf-8")
        if exported.returncode or re.search(r"AN ERROR|COMPILE ERROR|\bFAIL\b", log):
            raise ValueError("Compiled catalogue export failed; inspect catalogue.log")
        catalogue = json.loads(exported.stdout)
        contract = checked_catalogue(catalogue)
        (out / "events.json").write_text(json.dumps(catalogue, indent=2) + "\n", encoding="utf-8")
        (out / "render-contract.json").write_text(json.dumps(contract, indent=2) + "\n", encoding="utf-8")
        config = {"root": str(ROOT), "narrativeRoot": str(ROOT), "oldCraftOnly": True,
                  "expectedEventCount": 12, "output": str(out),
                  **{key: str(Path(dependencies[key]).resolve()) for key in ("reference", "playwrightModule", "browser")}}
        (out / "config.json").write_text(json.dumps(config, indent=2) + "\n", encoding="utf-8")
        rendered = subprocess.run([str(args.node.resolve()), str(ROOT / "tests/browser/old-craft.cjs"), str(out / "config.json")],
                                  capture_output=True, text=True, encoding="utf-8", env=env, timeout=1800)
        (out / "execution.log").write_text(rendered.stdout + rendered.stderr, encoding="utf-8")
        returncode = rendered.returncode
        report = json.loads((out / "browser-report.json").read_text(encoding="utf-8"))
    except (OSError, ValueError, subprocess.SubprocessError) as exception:
        error = str(exception)
    after = source()
    accepted = error is None and returncode == 0 and report.get("status") == "passed" and before == after
    workflow = {"status": "passed" if accepted else "failed", "source_before": before, "source_after": after,
                "source_unchanged": before == after, "native_gameplay_accepted": False,
                "mode": "ne-013-native-event-ui-declared-lives-fixtures", "error": error,
                "fixture_scope": "Twelve actual compiled scenes; 36 base choice results; nine personal approach prompts; "
                                 "eight company focuses, five changed-company accounts and four endings; "
                                 "30 settled publication status results. Six proof memories are checked metadata, "
                                 "not invented event UI. Scales 8/10/12/14. Registered When/prepare/prompt/result "
                                 "callbacks execute against explicit people/world/public-company fixtures. Choice "
                                 "callbacks, effects, provider writes, native scheduling and gameplay do not execute.",
                "render_contract": contract,
                "rendered_screens": sum(row.get("screens", 0) for row in report.get("cases", [])),
                "changed_files": sorted(key for key in before.keys() | after.keys() if before.get(key) != after.get(key))}
    (out / "workflow-report.json").write_text(json.dumps(workflow, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({"status": workflow["status"], "cases": len(report.get("cases", [])),
                      "checks": sum(row.get("checks", 0) for row in report.get("cases", [])),
                      "screens": workflow["rendered_screens"], "source_unchanged": workflow["source_unchanged"],
                      "failures": [row for row in report.get("cases", []) if row.get("status") != "passed"],
                      "error": error or report.get("error")}, indent=2))
    return 0 if accepted else 1


if __name__ == "__main__":
    raise SystemExit(main())
