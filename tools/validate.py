"""Validate this checkout locally. Game archives and bundled tools are read-only."""
import sys
sys.dont_write_bytecode = True

from pathlib import Path
import argparse
import ast
import hashlib
import importlib.util
import io
import json
import os
import re
import subprocess
import tempfile
import types
import unittest
import uuid
import zipfile
from datetime import datetime, timezone

PROJECT = Path(__file__).resolve().parents[1]
PRIVATE = PROJECT / "artifacts/validation/current"
ERROR_PATTERN = re.compile(r"\bFAIL\b|AN ERROR HAS|AN ERROR OCCURRED|COMPILE ERROR", re.I)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def inside_project(path):
    resolved = path.resolve()
    if not resolved.is_relative_to(PROJECT.resolve()):
        raise ValueError(f"Write destination is outside this repository: {resolved}")
    return resolved


def git_output(project, *args):
    # Extracted source can live under another checkout. Only this root's
    # own .git directory or worktree marker establishes repository identity.
    if not (project / ".git").exists():
        return None
    try:
        result = subprocess.run(["git", "-C", str(project), *args], capture_output=True)
    except FileNotFoundError:
        return None
    return result.stdout if result.returncode == 0 else None


def git_value(project, *args):
    result = git_output(project, *args)
    return result.decode("utf-8").strip() if result is not None else None


def archive_source_names(project):
    # Fingerprint source distributed in a Git-free repo root.
    owned = ("assets-source", "content", "coverage", "docs", "modder", "mod", "release", "tests", "tools")
    root_files = {".gitattributes", ".gitignore", "LICENSE", "NOTICE", "requirements-dev.txt"}
    candidates = [p for p in project.iterdir() if p.name in root_files or p.suffix == ".md"]
    candidates += [project / "dependencies/SOURCES.md"]
    for directory in owned:
        candidates.extend(p for p in (project / directory).rglob("*")
                          if "__pycache__" not in p.parts and p.suffix != ".pyc")
    return sorted(p.relative_to(project).as_posix() for p in candidates if p.is_file())


def source_state(project=None):
    project = PROJECT if project is None else project
    tracked = git_output(project, "ls-files", "--cached", "--others", "--exclude-standard", "-z")
    if tracked is None:
        names = archive_source_names(project)
    else:
        names = sorted(name.decode("utf-8") for name in tracked.split(b"\0") if name)
    files = {name: digest(project / name) if (project / name).is_file() else "<deleted>" for name in names}
    combined = "".join(f"{name}:{value}\n" for name, value in files.items())
    return files, hashlib.sha256(combined.encode("utf-8")).hexdigest()


def provider_runtime(root):
    rows = {}
    for path in sorted((root / "mod").rglob("*")):
        if path.is_symlink() or path.is_junction() or not path.resolve().is_relative_to(root.resolve()):
            raise ValueError("Redirected provider runtime refused")
        if path.is_file():
            rows[path.relative_to(root / "mod").as_posix()] = hashlib.sha256(path.read_bytes()).hexdigest()
    joined = "".join(f"{name}:{value}\n" for name, value in sorted(rows.items()))
    return rows, hashlib.sha256(joined.encode("utf-8")).hexdigest()


def squirrel_literal(value):
    return json.dumps(str(value), ensure_ascii=False)


def bootstrap(reference, destination):
    # Existing harnesses retain their exact sources and native routing fixtures.
    code = """local originalDofile = ::dofile;
local originalFile = ::file;
::NEExternalReference <- REFERENCE;
::NEExternalRemap <- function(path) {
    local prefix = "C:/path/to/.../reference/";
    if (path.len() >= prefix.len() && path.slice(0, prefix.len()) == prefix)
        return ::NEExternalReference + "/" + path.slice(prefix.len());
    return path;
};
::dofile = function(path, printError = false) {
    return originalDofile.call(getroottable(), ::NEExternalRemap(path), printError);
};
::file = function(path, mode) {
    if (mode != "r" && mode != "rb") throw "External harness permits read-only file access";
    return originalFile(::NEExternalRemap(path), mode);
};
local harness = vargv[0];
vargv.remove(0);
local args = [getroottable()];
foreach (arg in vargv) args.push(arg);
::loadfile(harness).acall(args);
"""
    destination.write_text(code.replace("REFERENCE", squirrel_literal(reference.as_posix())), encoding="utf-8")


def compiler_tests(sq, scratch):
    source_path = PROJECT / "tests/test_compiler.py"
    source = source_path.read_text(encoding="utf-8")
    os.environ["NE_SQ"] = str(sq)
    module = types.ModuleType("external_narrative_compiler_tests")
    module.__file__ = str(source_path)
    sys.modules[module.__name__] = module
    old_tempdir = tempfile.tempdir
    old_mkdtemp = tempfile.mkdtemp
    tempfile.tempdir = str(scratch)
    # Python 3.13 creates Windows mode-0700 temp directories with a user-only
    # DACL that excludes the restricted workspace token. Inherit the already
    # sandboxed repository directory's ACL instead, with no outside writes.
    def inherited_tempdir(suffix=None, prefix=None, dir=None):
        parent = inside_project(Path(dir) if dir is not None else scratch)
        path = inside_project(parent / f"{prefix or 'tmp'}{uuid.uuid4().hex[:12]}{suffix or ''}")
        path.mkdir()
        return str(path)
    tempfile.mkdtemp = inherited_tempdir
    try:
        exec(compile(source, str(source_path), "exec"), vars(module))
        suite = unittest.defaultTestLoader.loadTestsFromModule(module)
        output = io.StringIO()
        result = unittest.TextTestRunner(stream=output, verbosity=2).run(suite)
        passed = result.wasSuccessful() and result.testsRun >= 47 and not result.skipped
        return passed, output.getvalue(), {"tests": result.testsRun, "skipped": len(result.skipped)}
    finally:
        tempfile.tempdir = old_tempdir
        tempfile.mkdtemp = old_mkdtemp
        sys.modules.pop(module.__name__, None)


def artifact_tests(name, expected_count, sq, scratch, source=None):
    """Run the complete new suites, refusing skips and preserving old receipts."""
    source_path = source or PROJECT / "tests" / ("test_artifact_" + name + ".py")
    module = types.ModuleType("external_narrative_artifact_" + name)
    module.__file__ = str(source_path)
    sys.modules[module.__name__] = module
    os.environ["NE_SQ"] = str(sq)
    old_path = list(sys.path)
    sys.path.insert(0, str(PROJECT / "tests"))
    try:
        exec(compile(source_path.read_text(encoding="utf-8"), str(source_path), "exec"), vars(module))
        # Both standalone suites normally use stable developer output paths.
        # An aggregate invocation owns a fresh directory and must retain all
        # earlier failed/native-reference receipts without overwriting them.
        module.PRIVATE = inside_project(scratch / "mechanics")
        module.RUN = inside_project(scratch / "stories")
        suite = unittest.defaultTestLoader.loadTestsFromModule(module)
        output = io.StringIO()
        result = unittest.TextTestRunner(stream=output, verbosity=2).run(suite)
        passed = result.wasSuccessful() and result.testsRun == expected_count and not result.skipped
        return passed, output.getvalue(), {"tests": result.testsRun, "skipped": len(result.skipped),
                                          "expected_tests": expected_count, "outputs": str(scratch)}
    finally:
        sys.path[:] = old_path
        sys.modules.pop(module.__name__, None)


def load_compiler():
    spec = importlib.util.spec_from_file_location("external_content_compiler", PROJECT / "tools/compile_content.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def compile_source(sq, source, target):
    target.parent.mkdir(parents=True, exist_ok=True)
    target.unlink(missing_ok=True)
    result = subprocess.run([str(sq), "-o", str(target), "-c", str(source)], cwd=PROJECT,
                            capture_output=True, encoding="utf-8", errors="replace", timeout=30)
    if (result.returncode != 0 or ERROR_PATTERN.search(result.stdout + result.stderr)
            or not target.is_file() or target.stat().st_size == 0):
        raise RuntimeError(f"Squirrel syntax failed for {source}: {result.stdout}{result.stderr}")


def resource_and_boundary_check(game_data):
    resources = load_compiler().resource_index(PROJECT, game_data)
    source_root = PROJECT / "mod"
    for path in sorted(source_root.rglob("*.nut")):
        code = path.read_text(encoding="utf-8")
        for reference in re.findall(r'"((?:scripts/|narrative_expansion_stage1/)[A-Za-z0-9_!./-]+)"', code):
            if reference.endswith("/"):
                continue
            if reference + ".nut" not in resources and reference + ".cnut" not in resources:
                raise ValueError(f"Missing script reference {reference} in {path.relative_to(PROJECT)}")
        for reference in re.findall(r"(?:gfx/)?ui/[A-Za-z0-9_./-]+\.png", code):
            image = reference if reference.startswith("gfx/") else "gfx/" + reference
            if image not in resources and not (game_data / image).is_file():
                raise ValueError(f"Missing image reference {image}")
        if path.is_relative_to(source_root / "narrative_expansion_stage1/core") or path.is_relative_to(source_root / "narrative_expansion_stage1/content"):
            if re.search(r"(::World\b|\bthis\.World\b|::new\(|::Hooks\b|::MSU\b|::mods_)", code):
                raise ValueError(f"Game API leaked into core/content: {path.relative_to(PROJECT)}")
    return {"resources": len(resources), "scripts": len(list(source_root.rglob("*.nut")))}


def run_early_lane(run, record, args, sq, private, scratch, compiled):
    # Keep generated Squirrel trees short on Windows, even when the report
    # directory has a descriptive name. The report retains each evidence path.
    artifact_scratch = inside_project(scratch / ("a-" + uuid.uuid4().hex[:8]))
    # Authoring, artifact, and asset checks, in the previous order.
    run("example story pack drift", [sys.executable, "-B", PROJECT / "tools/compile_story_pack.py", "--pack-root", PROJECT / "modder/story-pack", "--check"], ["PASS story pack check"])
    run("external story pack compiler faults", [sys.executable, "-B", PROJECT / "tests/test_story_pack_compiler.py"], ["Ran 7 tests", "OK"])
    run("generated content drift", [sys.executable, "-B", "-S", PROJECT / "tools/compile_content.py", "--project", PROJECT, "--game-data", args.game_data, "--check"], ["Content check passed: 103 JSON events, schemas 1/2."])
    run("076 reward generation",[sys.executable,"-B",PROJECT/"tools/compile_rewards.py","--check"],["PASS public story reward compilation"])
    run("010 director compiler faults",[sys.executable,"-B",PROJECT/"tests/010-director-content-harness.py"],["Ran 56 tests","OK"])
    run("011 authoring and timing",[sys.executable,"-B",PROJECT/"tests/011-authoring-harness.py"],["Ran 12 tests","OK"])
    run("generation ownership preflight", [sys.executable, "-B", PROJECT/"tests/generation-plan-harness.py"], ["Ran 11 tests", "OK"])
    for name, count in (("mechanics", 4), ("stories", 29), ("status_icons", 1)):
        passed, output, details = artifact_tests(name, count, sq, inside_project(artifact_scratch / name))
        record("012 artifact " + name + " (mandatory, no skips)", passed, output, details)
    passed, output, details = artifact_tests("last_yew", 4, sq, inside_project(artifact_scratch / "yew"),
                                             PROJECT / "tests/test_last_yew.py")
    record("016 Last Yew native-source mechanics and recovery (mandatory, no skips)", passed, output, details)
    passed, output, details = artifact_tests("legendary_balance", 2, sq, inside_project(artifact_scratch / "balance"),
                                             PROJECT / "tests/test_legendary_balance.py")
    record("016 approved equipment balance and ownership (mandatory, no skips)", passed, output, details)
    run("016 Last Yew production assets", [sys.executable, "-B", PROJECT / "tools/last-yew-assets.py", "check"], ["PASS last-yew0160 art"])
    passed, output, details = artifact_tests("personal", 6, sq, inside_project(artifact_scratch / "personal"),
                                             PROJECT / "tests/test_personal_lives.py")
    record("013 personal lives (mandatory, no skips)", passed, output, details)
    run("013 company lives production callbacks", [sq, PROJECT / "tests/013-company-lives-harness.nut", PROJECT], ["PASS company013"])
    run("0118 postponed result replay",[sq,PROJECT/"tests/0118-postpone-harness.nut",PROJECT],["PASS 23 postpone0118 production Runner checks"])
    run("0118 complete generated story routes",[sq,PROJECT/"tests/0118-library-harness.nut",PROJECT],["library0118 production chain checks, 38 complete routes, 97 settled answers"])
    run("0116 cumulative library contracts",[sys.executable,"-B",PROJECT/"tests/0116-library-wave.py"],["Ran 5 tests","OK"])
    run("011 Old Craft receipts",[sq,PROJECT/"tests/011-oldcraft-prose-harness.nut",PROJECT],["PASS 123 Old Craft action receipt checks"])
    run("010 director catalogue and model",[sys.executable,"-B",PROJECT/"tools/director-report.py","--game-data",args.game_data,"--output",private/"director-report.json"],["PASS director catalogue/pacing report"])
    run("early background frame exports",[sys.executable,"-B",PROJECT/"tools/background-assets.py","check"],["PASS 3 early background vector-frame exports"])
    run("076 compiler faults",[sys.executable,"-B",PROJECT/"tests/076-compiler-harness.py"],["Ran 11 tests","OK"])
    run("070 sword assets", [sys.executable,"-B",PROJECT/"tools/sword-assets.py","check"],["PASS sword070 assets"])
    run("075 background map",[sys.executable,"-B",PROJECT/"tests/075-background-map.py","--reference",args.reference],["PASS ninth075 backgrounds"])
    passed, output, details = compiler_tests(sq, scratch)
    record("compiler unit tests", passed, output, details)
    run("validation tool fault contracts", [sys.executable, "-B", PROJECT / "tests/test_validation.py"], ["Ran 3 tests", "OK"])
    run("package safety fault contracts", [sys.executable, "-B", PROJECT / "tests/package-safety-harness.py"], ["Ran 6 tests", "OK"])
    details = resource_and_boundary_check(args.game_data)
    record("literal resources and core/content boundary", True, "Resources and boundary checks passed.", details)
    compiled_count = 0
    for source in sorted((PROJECT / "mod").rglob("*.nut")):
        # Keep the native Windows compiler output path independent of source nesting.
        target = inside_project(compiled / f"{compiled_count:04}.cnut")
        compile_source(sq, source, target)
        compiled_count += 1
    record("Squirrel source syntax", True, f"PASS {compiled_count} source scripts compiled.\n", {"scripts": compiled_count})
    for name in ("director.nut", "technical.nut"):
        compile_source(sq, PROJECT / "tests/agent_bridge" / name, compiled / "agent_plugins" / (name + ".cnut"))
    performance = (PROJECT / "tests/agent_bridge/technical_performance.nut").read_text(encoding="utf-8")
    for mode in ("provider", "ineligible"):
        source = compiled / "agent_plugins" / (mode + ".nut")
        source.write_text("return function(){" + performance.replace("__SIZE__", "50").replace("__MODE__", mode) + "};", encoding="utf-8")
        compile_source(sq, source, source.with_suffix(".cnut"))
    source = compiled / "agent_plugins/scheduler-clearance.nut"
    source.write_text("return function(){" + (PROJECT / "tests/agent_bridge/scheduler_clearance.nut").read_text(encoding="utf-8") + "};", encoding="utf-8")
    compile_source(sq, source, source.with_suffix(".cnut"))
    for name in ("technical.py", "technical_cold.py"):
        ast.parse((PROJECT / "tests/agent_bridge" / name).read_text(encoding="utf-8"))
    record("014 native audit plugin syntax", True, "PASS compiled director/technical plugins, complete performance wrappers and host syntax; constructors require separate resource/native checks.")


def run_harness_lane(run, sq, boot, reference, dossier, msu_container, private, cross_projects):
    # Native and paired harnesses, in the previous order.
    run("010 director production and native scheduler",[sq,boot,PROJECT/"tests/010-director-harness.nut",PROJECT],["director010 production/native-scheduler checks"])
    run("external story pack native gateway and persistence", [sq, boot, PROJECT / "tests/story-pack-harness.nut", PROJECT], ["external story pack contracts"])
    run("NE story medal registration and legacy facade", [sq, boot, PROJECT / "tests/story-medals-harness.nut", PROJECT, dossier], ["NE story medal registration checks"])
    run("011 director context and composition",[sq,boot,PROJECT/"tests/011-director-harness.nut",PROJECT],["PASS 106 director011 context/composition/pacing checks"])
    run("012 native resource capacity",[sq,boot,PROJECT/"tests/012-resource-capacity-harness.nut",PROJECT],["PASS 21 native resource-capacity checks"])
    run("014 director scheduler coexistence",[sq,boot,PROJECT/"tests/014-director-scheduler-harness.nut",PROJECT],["director014 native scheduler coexistence checks"])
    run("014 whole production inventory",[sys.executable,"-B",PROJECT/"tools/audit-catalogue.py","--output",private/"audit-inventory.json"],["PASS production inventory"])
    run("014 exact native currency",[sq,boot,PROJECT/"tests/014-currency-harness.nut",PROJECT],["PASS 41 currency014 exact-save checks"])
    run("011 event result icons",[sq,boot,PROJECT/"tests/011-result-icons-harness.nut",PROJECT],["PASS 24 event-result icon routing checks"])
    run("015 edited scenes preserve mechanics and disclose costs",[sys.executable,"-B",PROJECT/"tests/015-presentation.py"],["Ran 1 test","OK"])
    run("0152 vignette native mood",[sq,boot,PROJECT/"tests/0152-vignette-mood-harness.nut",PROJECT,reference/"vanilla/scripts/entity/tactical/player.nut"],["PASS 42 vignette native mood0152 checks"])
    run("0152 Remembered Cut tooltip",[sq,boot,PROJECT/"tests/0152-remembered-cut-tooltip-harness.nut",PROJECT],["PASS 20 Remembered Cut tooltip0152 checks"])
    run("0112 literal scene names at native formatting boundary",[sq,boot,PROJECT/"tests/0112-scene-native-text.nut",PROJECT,reference/"vanilla",dossier],["PASS 17 scene native text0112 checks"])
    run("0113 Old Craft and schema1 literal names",[sq,boot,PROJECT/"tests/0113-native-literal-text.nut",PROJECT,reference/"vanilla",dossier],["PASS 15 whole-mod native literal text0113 checks"])
    run("0114 native vignette literal names",[sq,boot,PROJECT/"tests/0114-vignette-native-text.nut",PROJECT,reference/"vanilla",dossier],["PASS 6 vignette native text0114 checks"])
    run("0115 reward tiers and frozen story slate",[sys.executable,"-B",PROJECT/"tests/0115-content-harness.py"],["OK"])
    run("0115 actual new scene qualification",[sq,boot,PROJECT/"tests/0115-director-harness.nut",PROJECT],["library0115 actual context/admission checks"])
    run("0115 exact native rival handover",[sq,PROJECT/"tests/0115-observed-rivals.nut",PROJECT,reference/"vanilla/scripts/tools/stash_container.nut"],["observed rivals0115 production/native-stash checks"])
    if cross_projects:
        run("0112 actual cross-mod producers and public receivers", [sq, PROJECT/"tests/0112-cross-mod-pilots.nut", PROJECT,
            cross_projects["company"]["root"], cross_projects["exchange"]["root"],
            cross_projects["exchange"]["root"]/"artifacts/reference"], ["cross-mod pilot production-adapter checks"])
    for name, markers in [
        ("stage1-harness.nut", ["PASS 23 behavior checks"]),
        ("architecture-harness.nut", ["PASS 23 behavior checks", "PASS 37 architecture checks"]),
        ("scene-safety-harness.nut", ["PASS 162 existing scene safety checks"]),
        ("scheduler-harness.nut", ["PASS 23 behavior checks", "PASS 15 scheduler checks"]),
        ("compiler-equivalence.nut", ["PASS 3 compiler migration comparisons"]),
    ]:
        run(name, [sq, boot, PROJECT / "tests" / name, PROJECT], markers)
    definitions = sorted((PROJECT / "mod/narrative_expansion_stage1/content/events").glob("*.nut"))
    run("content-load.nut", [sq, boot, PROJECT / "tests/content-load.nut", PROJECT, *definitions], ["PASS 103 compiled definitions loaded"])
    run("Relic acquisitions", [sq, boot, PROJECT / "tests/relic-acquisition-harness.nut", PROJECT], ["PASS relic acquisitions"])
    run("Blacksmith's Hammer armor exchange", [sq, PROJECT/"tests/blacksmith-hammer-harness.nut", PROJECT, reference/"vanilla"], ["PASS Blacksmith's Hammer"])
    run("Coffin Knife resurrection guards", [sq, PROJECT/"tests/coffin-knife-harness.nut", PROJECT, reference/"vanilla"], ["Coffin Knife checks"])
    run("081-load-order-harness.nut",[sq,boot,PROJECT/"tests/081-load-order-harness.nut",PROJECT,*definitions],["PASS 15 native load081 registration checks"] )
    run("081-company-support-harness.nut",[sq,boot,PROJECT/"tests/081-company-support-harness.nut",PROJECT],["company support081 checks"])
    run("081-scene-routing-harness.nut",[sq,boot,PROJECT/"tests/081-scene-routing-harness.nut",PROJECT,reference/"vanilla",dossier,*[p for p in definitions if p.name.startswith("90_")]],["20 scenes, 134 terminal routes"])
    run("081-company-edge-harness.nut",[sq,boot,PROJECT/"tests/081-company-edge-harness.nut",PROJECT,reference/"vanilla",dossier,*[p for p in definitions if p.name.startswith("90_")]],["company081 edge checks"])
    run("081 compiler contracts",[sys.executable,"-B",PROJECT/"tests/081-content-harness.py"],["Ran 6 tests","OK"])
    run("090 Old Craft mechanics",[sq,boot,PROJECT/"tests/090-old-craft-harness.nut",PROJECT,reference/"vanilla"],["Old Craft ledger, treatment and native-screen checks"])
    run("Last Due paid swing",[sq,boot,PROJECT/"tests/last-due-harness.nut",PROJECT,reference/"vanilla"],["Last Due checks"])
    run("090 loader",[sq,boot,PROJECT/"tests/090-loader-harness.nut",PROJECT],["Old Craft load boundary checks"])
    run("090 content faults",[sys.executable,"-B",PROJECT/"tests/090-content-harness.py"],["OK"])
    run("076-scene-ledger-harness.nut",[sq,boot,PROJECT/"tests/076-scene-ledger-harness.nut",PROJECT],["road076 scene ledger"])
    run("076-scene-routing-harness.nut",[sq,boot,PROJECT/"tests/076-scene-routing-harness.nut",PROJECT,reference/"vanilla",dossier,*[p for p in definitions if p.name[0] in "67"]],["20 scenes, 146 terminal routes"])
    run("080-mirror-harness.nut",[sq,boot,PROJECT/"tests/080-mirror-harness.nut",PROJECT,dossier],["mirror080 mechanics checks"])
    run("092-reflection-native-harness.nut",[sq,boot,PROJECT/"tests/092-reflection-native-harness.nut",PROJECT,reference/"vanilla"],["PASS 17 reflection092 native callback checks"])
    run("094-reflected-pet-corpse-harness.nut",[sq,boot,PROJECT/"tests/094-reflected-pet-corpse-harness.nut",PROJECT,reference/"vanilla"],["PASS 49 native reflected pet corpse checks"])
    run("080-event-harness.nut",[sq,boot,PROJECT/"tests/080-event-harness.nut",PROJECT,dossier],["mirror080 event and delivery checks"])
    run("080-uncounted-harness.nut",[sq,boot,PROJECT/"tests/080-uncounted-harness.nut",PROJECT,reference/"vanilla"],["uncounted080 salary checks"])
    run("080-echo-anchor-harness.nut",[sq,boot,PROJECT/"tests/080-echo-anchor-harness.nut",PROJECT,reference/"proposal080"],["echo080 anchor checks"])
    run("080 compiler contracts",[sys.executable,"-B",PROJECT/"tests/080-content-harness.py"],["Ran 5 tests","OK"])
    run("080-rumors-harness.nut",[sq,boot,PROJECT/"tests/080-rumors-harness.nut",PROJECT,reference/"vanilla",dossier,*[p for p in definitions if p.name[0]=="8"]],["rumors080 checks across 12 native choice routes"])
    run("075-ninth-ledger-harness.nut",[sq,boot,PROJECT/"tests/075-ninth-ledger-harness.nut",PROJECT],["ninth075 ledger"])
    run("075-ninth-native-xp-harness.nut",[sq,boot,PROJECT/"tests/075-ninth-native-xp-harness.nut",PROJECT],["PASS ninth075 native-XP regression checks=1976 roundtrips=7 invalid_refusals=324 witnesses_per_roundtrip=9"])
    run("075-ninth-powers-harness.nut",[sq,boot,PROJECT/"tests/075-ninth-powers-harness.nut",PROJECT,reference/"vanilla"],["ninth075 powers"])
    run("075-ninth-ritual-harness.nut",[sq,boot,PROJECT/"tests/075-ninth-ritual-harness.nut",PROJECT,reference/"vanilla",dossier],["PASS 219 ninth075 ritual fresh"])
    run("075-ninth-ritual-loaded-backgrounds",[sq,boot,PROJECT/"tests/075-ninth-ritual-harness.nut",PROJECT,reference/"vanilla",dossier,"loaded"],["PASS 219 ninth075 ritual loaded"])
    run("070-story-ledger-harness.nut", [sq, boot, PROJECT / "tests/070-story-ledger-harness.nut", PROJECT], ["story070"])
    run("070-echo-harness.nut",[sq,boot,PROJECT/"tests/070-echo-harness.nut",PROJECT,reference/"vanilla",msu_container],["echo070"])
    run("070-echo-markers-harness.nut",[sq,boot,PROJECT/"tests/070-echo-markers-harness.nut",PROJECT],["echo marker070"])
    run("070-disarm-harness.nut",[sq,boot,PROJECT/"tests/070-disarm-harness.nut",PROJECT,reference/"vanilla"],["disarm070"])
    run("070-story-selection-harness.nut",[sq,boot,PROJECT/"tests/070-story-selection-harness.nut",PROJECT],["story selection070"])
    run("070-story-resolution-harness.nut",[sq,boot,PROJECT/"tests/070-story-resolution-harness.nut",PROJECT],["story resolution070"])
    run("070-world-settings-harness.nut",[sq,boot,PROJECT/"tests/070-world-settings-harness.nut",PROJECT],["paused world settings070"])
    run("dossier-integration.nut", [sq, boot, PROJECT / "tests/dossier-integration.nut", PROJECT, dossier], ["PASS 23 behavior checks", "PASS 11 dossier consumer checks"])
    run("deed-reactions-harness.nut", [sq, boot, PROJECT / "tests/deed-reactions-harness.nut", PROJECT, dossier], ["PASS 23 behavior checks", "PASS 303 deed reaction checks", "PASS 529 story checks with native mood/public thin eligibility"])
    run("093-native-money-harness.nut", [sq, PROJECT / "tests/093-native-money-harness.nut", PROJECT], ["PASS 24 native money boundary checks", "PASS 22 native legacy scene currency checks"])
    run("095-vanilla-apprentice-harness.nut", [sq, PROJECT / "tests/095-vanilla-apprentice-harness.nut", PROJECT, reference / "vanilla"], ["PASS 2883 native apprenticeship eligibility comparisons"])
    run("native-batch-harness.nut", [sq, boot, PROJECT / "tests/native-batch-harness.nut", PROJECT], ["PASS NE native batch observer 6 checks"])
    run("060-technique-ledger-harness.nut", [sq, boot, PROJECT / "tests/060-technique-ledger-harness.nut", PROJECT], ["PASS 63 NE0.6"])
    run("060-native-cost-harness.nut", [sq, boot, PROJECT / "tests/060-native-cost-harness.nut", PROJECT, reference / "vanilla"], ["PASS 644 NE0.6"])
    run("060-native-origin-harness.nut", [sq, boot, PROJECT / "tests/060-native-origin-harness.nut", PROJECT, reference / "vanilla"], ["NE0.6 installed origin/background/native hiring checks", "17 native origins"])
    run("060-training-scenes-harness.nut", [sq, boot, PROJECT / "tests/060-training-scenes-harness.nut", PROJECT], ["PASS 134 NE0.6"])
    run("060-recruitment-scenes-harness.nut", [sq, boot, PROJECT / "tests/060-recruitment-scenes-harness.nut", PROJECT], ["PASS 163 NE0.6"])
    run("060-public-extension-consumer.nut", [sq, boot, PROJECT / "tests/060-public-extension-consumer.nut", PROJECT, dossier], ["PASS 44 NE0.6"])
    run("060-test-fixture-harness.nut", [sq, boot, PROJECT / "tests/060-test-fixture-harness.nut", PROJECT], ["PASS 38 NE0.6"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=PRIVATE)
    parser.add_argument("--game-data", required=True, type=Path)
    parser.add_argument("--tools", type=Path, required=True)
    parser.add_argument("--reference", type=Path, default=PRIVATE / "reference")
    parser.add_argument("--dossier-project", type=Path, default=PROJECT.parent / "bb-modding-dynamic-character-dossier")
    parser.add_argument("--company-project", type=Path, help="Include actual DCP producer/admission integration")
    parser.add_argument("--exchange-project", type=Path, help="Include actual Exchange claim/delivery integration")
    args = parser.parse_args()
    if bool(args.company_project) != bool(args.exchange_project):
        parser.error("Pass both --company-project and --exchange-project for cross-mod pilot checks")
    cross_projects = {}
    if args.company_project:
        for name, path in (("company", args.company_project), ("exchange", args.exchange_project)):
            root = path.resolve()
            if not (root / "mod").is_dir():
                parser.error("Cross-mod runtime source is missing: " + name)
            cross_projects[name] = {"root": root, "before": provider_runtime(root)}
    private = inside_project(args.output)
    if not private.is_relative_to((PROJECT / "artifacts/validation").resolve()):
        raise ValueError("Output must stay below artifacts/validation")
    scratch = inside_project(PROJECT / "artifacts/t")
    compiled = inside_project(private / "suite/compiled")
    reference = inside_project(args.reference)
    for path in (scratch, compiled):
        path.mkdir(parents=True, exist_ok=True)
    sq = args.tools.resolve() / "sq.exe"
    if not sq.is_file():
        parser.error(f"Squirrel interpreter unavailable: {sq}")
    for name in ("scripts/events/event.nut", "scripts/events/event_manager.nut", "scripts/tools/tag_collection.nut",
                 "scripts/entity/tactical/player.nut", "scripts/skills/skill_container.nut", "scripts/entity/world/settlement.nut", "scripts/entity/world/entity_manager.nut", "scripts/skills/effects/disarmed_effect.nut", "scripts/skills/effects/dodge_effect.nut",
                 "scripts/skills/backgrounds/miner_background.nut", "scripts/skills/backgrounds/messenger_background.nut", "scripts/skills/backgrounds/retired_soldier_background.nut"):
        if not (reference / "vanilla" / name).is_file():
            parser.error(f"Local read-only reference missing: {reference / 'vanilla' / name}")
    msu_container = reference / "msu/hooks/skills/skill_container.nut"
    if not msu_container.is_file():
        parser.error(f"Installed MSU reference missing; run extract-reference.py: {msu_container}")
    installed_msu = []
    for path in sorted(args.game_data.glob("*.zip")):
        with zipfile.ZipFile(path) as archive:
            if "msu/hooks/skills/skill_container.nut" in archive.namelist():
                installed_msu.append(archive.read("msu/hooks/skills/skill_container.nut"))
    if len(installed_msu) != 1 or msu_container.read_bytes() != installed_msu[0]:
        parser.error("Private MSU container reference differs from the installed framework; run extract-reference.py")
    artifact_reference = Path(os.environ.get("NE_ARTIFACT_REFERENCE", reference / "vanilla/scripts")).resolve()
    artifact_inputs = [artifact_reference / path for path in (
        "entity/tactical/actor.nut", "skills/skill.nut", "skills/skill_container.nut",
        "skills/special/stats_collector.nut", "tools/weak_table_ref.nut",
        "ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar.nut",
        "items/shields/shield.nut", "items/armor/armor.nut", "items/item_container.nut",
        "skills/injury_permanent/permanent_injury.nut")]
    artifact_msu = msu_container
    artifact_inputs.append(artifact_msu)
    if any(not path.is_file() for path in artifact_inputs):
        parser.error("Complete private 0.12 native/MSU callback references are required; skipped artifact tests cannot pass validation")
    if artifact_msu.read_bytes() != installed_msu[0]:
        parser.error("Artifact callback MSU reference differs from the installed framework")
    dossier = args.dossier_project.resolve()
    library_paths = ["api.nut", "core/store.nut", "core/milestones.nut", "core/vanilla_memories.nut", "core/builtin_queries.nut"]
    library_paths += ["core/extensions.nut","core/distinctions.nut","core/camp_mentor.nut","core/archive_pages.nut","integration/extensions.nut"]
    dossier_preload = dossier / "mod/scripts/!mods_preload/mod_dynamic_character_dossier.nut"
    if not dossier_preload.is_file():
        parser.error(f"Dossier source checkout is required at {dossier}; supply --dossier-project")
    dossier_version = re.search(r'Version\s*=\s*"([^"]+)"', dossier_preload.read_text(encoding="utf-8")).group(1)
    # Match the runtime's declared minimum; patch fixes must be tested against
    # their actual provider source, not a frozen 0.6.0 surrogate. The harnesses
    # below still exercise and fingerprint the complete supplied provider.
    if not re.fullmatch(r"\d+\.\d+\.\d+", dossier_version) or tuple(map(int, dossier_version.split("."))) < (0, 10, 4):
        parser.error("NE requires paired Dossier >=0.10.4 source")
    if not all((dossier / "mod/dynamic_character_dossier" / name).is_file() for name in library_paths):
        parser.error(f"Dossier consumer source unavailable: {dossier}")

    os.environ["TEMP"] = str(scratch)
    os.environ["TMP"] = str(scratch)
    os.environ["TMPDIR"] = str(scratch)
    os.environ["PYTHONDONTWRITEBYTECODE"] = "1"
    os.environ["NE_ARTIFACT_REFERENCE"] = str(artifact_reference)
    os.environ["NE_ARTIFACT_MSU"] = str(artifact_msu)
    os.environ["NE_ARTIFACT_GAME_DATA"] = str(args.game_data.resolve())
    os.environ["NE_SQ"] = str(sq)
    os.environ["NE_PERSONAL_REFERENCE"] = str(reference / "vanilla")
    os.environ["NE_DCD_PROJECT"] = str(dossier)
    tempfile.tempdir = str(scratch)
    paired_runtime_files, paired_runtime_hash = provider_runtime(dossier)
    files_before, source_hash = source_state()
    report = {
        "schema_version": 1, "all_passed": False,
        "created_at": datetime.now(timezone.utc).isoformat(),
        "git_head": git_value(PROJECT, "rev-parse", "HEAD"),
        "git_branch": git_value(PROJECT, "branch", "--show-current"),
        "source_files": files_before, "source_sha256": source_hash,
        "python_version": sys.version, "sq_path": str(sq), "sq_sha256": digest(sq),
        "game_data": str(args.game_data.resolve()), "proves_native_gameplay": False,
        "msu_container_sha256": digest(msu_container),
        "artifact_native_sources": {str(path): digest(path) for path in artifact_inputs},
        "personal_native_sources": {name: digest(reference / "vanilla" / name) for name in (
            "scripts/skills/backgrounds/character_background.nut", "scripts/skills/backgrounds/miner_background.nut",
            "scripts/skills/backgrounds/messenger_background.nut", "scripts/skills/backgrounds/retired_soldier_background.nut",
            "scripts/skills/skill_container.nut", "scripts/entity/tactical/player.nut", "scripts/entity/tactical/actor.nut", "scripts/tools/weak_table_ref.nut", "scripts/skills/effects/dodge_effect.nut")},
        "native_rival_stash": {"source_sha256":digest(reference/"vanilla/scripts/tools/stash_container.nut"),
            "scope":"Supplied read-only licensed native class; production removal is executed with explicit mocked engine edges, not native-game acceptance."},
        "dossier": {"project": str(dossier), "version": dossier_version, "preload_sha256": digest(dossier_preload), "git_head": git_value(dossier, "rev-parse", "HEAD"),
                    "git_branch": git_value(dossier, "branch", "--show-current"),
                    "source_files": {name: digest(dossier / "mod/dynamic_character_dossier" / name) for name in library_paths}, "mod_source_files":paired_runtime_files, "mod_source_sha256":paired_runtime_hash},
        "swifter": {"available": (reference / "swifter/event_manager.nut").is_file(),
                    "reference": str(reference / "swifter/event_manager.nut"),
                    "coverage": "installed wrapper" if (reference / "swifter/event_manager.nut").is_file() else "vanilla scheduler only"},
        "checks": [],
    }
    report["cross_mod_pilots"] = {"requested": bool(cross_projects), "native_gameplay_accepted": False,
        "providers": {name: {"runtime_files": row["before"][0], "runtime_sha256": row["before"][1]}
                      for name, row in cross_projects.items()}}
    log_parts = []

    def record(name, passed, output="", details=None):
        report["checks"].append({"name": name, "passed": bool(passed), "details": details or {}})
        log_parts.append(f"=== {name} ===\n{output}\n")
        print(f"{'PASS' if passed else 'FAIL'} {name}", flush=True)

    def run(name, command, markers=()):
        result = subprocess.run([str(part) for part in command], cwd=PROJECT, capture_output=True, encoding="utf-8", errors="replace", timeout=120)
        output = result.stdout + result.stderr
        passed = result.returncode == 0 and not ERROR_PATTERN.search(output) and all(marker in output for marker in markers)
        record(name, passed, output, {"returncode": result.returncode, "required_markers": list(markers)})
        return passed

    try:
        run_early_lane(run, record, args, sq, private, scratch, compiled)
        boot = inside_project(private / "suite/bootstrap.nut")
        bootstrap(reference, boot)
        run_harness_lane(run, sq, boot, reference, dossier, msu_container, private, cross_projects)
    except Exception as error:
        record("validation exception", False, f"{type(error).__name__}: {error}")
    finally:
        files_after, hash_after = source_state()
        unchanged = files_after == files_before
        report["source_unchanged"] = unchanged
        paired_unchanged = report["dossier"]["preload_sha256"] == digest(dossier_preload) and all(
            report["dossier"]["source_files"][name] == digest(dossier / "mod/dynamic_character_dossier" / name) for name in library_paths)
        paired_unchanged = paired_unchanged and provider_runtime(dossier)==(paired_runtime_files,paired_runtime_hash)
        report["dossier"]["source_unchanged"] = paired_unchanged
        if cross_projects:
            cross_unchanged = all(provider_runtime(row["root"]) == row["before"] for row in cross_projects.values())
            report["cross_mod_pilots"]["source_unchanged"] = cross_unchanged
            record("cross-mod provider sources unchanged", cross_unchanged, "Actual DCP and Exchange runtime fingerprints retained.")
        record("paired Dossier query sources unchanged", paired_unchanged, "Paired public API/store/milestone/query fingerprints checked before and after harnesses.")
        record("0115 native stash source unchanged",report["native_rival_stash"]["source_sha256"]==digest(reference/"vanilla/scripts/tools/stash_container.nut"),"Exact native removal fixture source retained.")
        record("012 native callback sources unchanged", all(digest(Path(path)) == value for path, value in report["artifact_native_sources"].items()), "All ten native callback seams and the installed MSU dispatch source retained.")
        record("013 native background sources unchanged", all(digest(reference / "vanilla" / name) == value for name, value in report["personal_native_sources"].items()), "Exact native background constructors, property dispatch and native XP source retained.")
        record("source files unchanged", unchanged, f"before={source_hash}\nafter={hash_after}\n")
        report["all_passed"] = bool(report["checks"]) and all(check["passed"] for check in report["checks"])
        inside_project(private / "suite.log").write_text("".join(log_parts), encoding="utf-8")
        inside_project(private / "suite-report.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"Report: {private / 'suite-report.json'}", flush=True)
    return 0 if report["all_passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
