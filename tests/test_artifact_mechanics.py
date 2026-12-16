"""Execute artifact rules in Squirrel, optionally against private native seams.

NE_SQ supplies the compatible interpreter. NE_ARTIFACT_REFERENCE may name a
read-only extracted scripts/ directory. Native code is copied only into ignored
artifacts/ for the test invocation, never into runtime or committed fixtures.
"""
from pathlib import Path
import hashlib
import json
import os
import shutil
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]
PRIVATE = ROOT / "artifacts/mechanics-012/test"
SQ = os.environ.get("NE_SQ") or shutil.which("sq.exe")
REF = Path(os.environ.get("NE_ARTIFACT_REFERENCE", ROOT / "artifacts/reference/vanilla/scripts"))


def function(source, name):
    """Read one native function by balanced braces, without a committed copy."""
    start = source.index("function " + name + "(")
    opening = source.index("{", start)
    depth, quoted, escaped = 0, False, False
    for index in range(opening, len(source)):
        char = source[index]
        if quoted:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == '"':
                quoted = False
        elif char == '"':
            quoted = True
        elif char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
            if depth == 0:
                return source[start:index + 1]
    raise ValueError("Unclosed native function: " + name)


def assigned(source, marker):
    tail = source[source.index(marker):]
    start = tail.index("function(")
    return function(tail[start:].replace("function(", "function anonymous(", 1), "anonymous").replace("function anonymous(", "function(", 1)


class ArtifactMechanics(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not SQ:
            raise unittest.SkipTest("NE_SQ is required for executable Squirrel checks")
        PRIVATE.mkdir(parents=True, exist_ok=True)

    def run_sq(self, native=""):
        result = subprocess.run(
            [SQ, str(ROOT / "tests/012-artifact-mechanics-harness.nut"), ROOT.as_posix(), native],
            capture_output=True, text=True, cwd=ROOT, timeout=30,
        )
        (PRIVATE / ("native.txt" if native else "rules.txt")).write_text(result.stdout + result.stderr, encoding="utf-8")
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertNotIn("AN ERROR", result.stdout + result.stderr)
        self.assertIn("PASS", result.stdout)
        return result.stdout

    def test_executable_rules_and_ownership(self):
        self.run_sq()

    def test_all_item_and_effect_files_compile(self):
        sources = [ROOT / "mod/narrative_expansion_stage1/integration/artifacts.nut"]
        sources += list((ROOT / "mod/scripts/skills/effects").glob("ne_artifact_*.nut"))
        keys = ["mournmail", "nine_notches", "last_man_falchion", "pilgrims_coat", "bridgekeeper_spear", "ashglass_crossbow", "hollow_kings_buckler", "late_bell", "watchmans_token", "saints_rib", "last_yew"]
        for key in keys:
            matches = list((ROOT / "mod/scripts/items").rglob("ne_" + key + ".nut"))
            self.assertEqual(len(matches), 1, key)
            sources += matches
        self.assertEqual(len(sources), 15)
        for index, source in enumerate(sources):
            with self.subTest(source=source.name):
                result = subprocess.run([SQ, "-c", "-o", str(PRIVATE / f"item-{index}.cnut"), str(source)], capture_output=True, text=True)
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertNotIn("error", (result.stdout + result.stderr).lower())

    def test_native_final_damage_rescue_priority_and_overkill(self):
        actor_path = REF / "entity/tactical/actor.nut"
        container_path = REF / "skills/skill_container.nut"
        if not actor_path.is_file() or not container_path.is_file():
            self.skipTest("Private native actor/container references unavailable")
        actor = actor_path.read_text(encoding="utf-8")
        container = container_path.read_text(encoding="utf-8")
        damage = function(actor, "onDamageReceived")
        self.assertLess(damage.index("DamageInflictedHitpoints = damage"), damage.index("this.m.Skills.onDamageReceived"))
        self.assertLess(damage.index("this.m.Skills.onDamageReceived"), damage.index("this.m.Hitpoints - damage"))
        self.assertLess(damage.index('"effects.lorekeeper_potion"'), damage.index('"perk.nine_lives"'))
        prefix = damage[:damage.index("local fatalityType")]
        prefix = prefix.replace("function onDamageReceived", "::NativeDamage <- function", 1) + "return damage;\n};\n"
        fixture = prefix
        weak_path = REF / "tools/weak_table_ref.nut"
        if weak_path.is_file():
            fixture += "::dofile(" + json.dumps(weak_path.as_posix()) + ");\n"
        fixture += prefix.replace("::NativeDamage <-", "::NativeDamageAfterFault <-", 1).replace("return damage;", 'throw "after-subtraction injected";')
        fixture += function(container, "onDamageReceived").replace("function onDamageReceived", "::NativeContainerDamage <- function", 1) + ";\n"
        fixture += function(container, "update").replace("function update", "::NativeContainerUpdate <- function", 1) + ";\n"
        # Preserve the exact activation prefix through native skill dispatch.
        # Visibility/AI work after dispatch is outside this AP contract.
        activation = function(actor, "onTurnStart")
        endpoint = activation.index("this.m.Skills.onTurnStart();") + len("this.m.Skills.onTurnStart();")
        activation = activation[:endpoint] + "\nreturn;\n};\n"
        fixture += activation.replace("function onTurnStart", "::NativeActivationPrefix <- function", 1)
        fixture += function(container, "onTurnStart").replace("function onTurnStart", "::NativeContainerTurnStart <- function", 1) + ";\n"
        credit_path = REF / "skills/special/stats_collector.nut"
        if credit_path.is_file():
            credit = credit_path.read_text(encoding="utf-8")
            kill = function(credit, "onTargetKilled")
            kill = kill[:kill.index("if (!_targetEntity.isPlayerControlled()")]
            fixture += kill.replace("function onTargetKilled", "::NativeCredit <- function", 1) + "};\n"
            fixture += function(actor, "onActorKilled").replace("function onActorKilled", "::NativeActorKilled <- function", 1) + ";\n"
            fixture += function(container, "onTargetKilled").replace("function onTargetKilled", "::NativeContainerKilled <- function", 1) + ";\n"
        msu_path = Path(os.environ.get("NE_ARTIFACT_MSU", ROOT / "artifacts/reference/msu/hooks/skills/skill_container.nut"))
        if msu_path.is_file():
            msu = msu_path.read_text(encoding="utf-8")
            fixture += "::MSUCallSkills <- " + assigned(msu, "q.callSkillsFunction <-") + ";\n"
            fixture += "::MSUDamage <- " + assigned(msu, "q.onDamageReceived =") + ";\n"
            fixture += "::MSUUpdateFactory <- @(__original) " + assigned(msu, "q.update =") + ";\n"
            fixture += "::MSUCallSkillsWhenAlive <- " + assigned(msu, "q.callSkillsFunctionWhenAlive <-") + ";\n"
            fixture += "::MSUTurnStart <- " + assigned(msu, "q.onTurnStart =") + ";\n"
        target = PRIVATE / "native-damage-seam.nut"
        target.write_text(fixture, encoding="utf-8")
        receipt = {"actor_sha256": hashlib.sha256(actor_path.read_bytes()).hexdigest(), "container_sha256": hashlib.sha256(container_path.read_bytes()).hexdigest(), "fixture_sha256": hashlib.sha256(target.read_bytes()).hexdigest()}
        if msu_path.is_file():
            receipt["installed_msu_container_sha256"] = hashlib.sha256(msu_path.read_bytes()).hexdigest()
        if credit_path.is_file():
            receipt["native_stats_collector_sha256"] = hashlib.sha256(credit_path.read_bytes()).hexdigest()
        if weak_path.is_file():
            receipt["native_weak_table_ref_sha256"] = hashlib.sha256(weak_path.read_bytes()).hexdigest()
        (PRIVATE / "native-sources.json").write_text(json.dumps(receipt, indent=2), encoding="utf-8")
        self.run_sq(target.as_posix())

    def test_native_callback_contracts_for_all_ten(self):
        paths = {key: REF / path for key, path in {
            "actor": "entity/tactical/actor.nut", "skill": "skills/skill.nut", "container": "skills/skill_container.nut",
            "turns": "ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar.nut", "shield": "items/shields/shield.nut",
            "armour": "items/armor/armor.nut", "items": "items/item_container.nut", "injury": "skills/injury_permanent/permanent_injury.nut",
        }.items()}
        if any(not path.is_file() for path in paths.values()):
            self.skipTest("Private callback references unavailable")
        text = {key: path.read_text(encoding="utf-8") for key, path in paths.items()}
        use = function(text["skill"], "use")
        self.assertLess(use.index("user.setFatigue"), use.index("this.m.Item.onUse(this)"))
        self.assertLess(use.index("this.m.Item.onUse(this)"), use.index("return this.onUse"))
        self.assertIn("this.Math.max(5, this.Math.min(95, toHit))", text["skill"])
        self.assertIn("this.m.Container.onTargetMissed(this, _targetEntity)", text["skill"])
        attack = function(text["skill"], "attackEntity")
        self.assertLess(attack.index("_targetEntity = blockedTiles["), attack.index("this.m.Container.onTargetMissed(this, _targetEntity)"))
        # The executable rule harness covers this installed-native ordering:
        # original hostile paid aim remains authoritative after early diversion.
        self.assertIn("original hostile paid aim earns correction", (ROOT / "tests/012-artifact-mechanics-harness.nut").read_text(encoding="utf-8"))
        hit = function(text["skill"], "onScheduledTargetHit")
        self.assertLess(hit.index("_info.TargetEntity.onDamageReceived"), hit.index("_info.Container.onTargetHit"))
        end = function(text["actor"], "onTurnEnd")
        self.assertLess(end.index("this.m.Skills.onTurnEnd()"), end.index("this.m.ActionPoints = 0"))
        wait = function(text["turns"], "initNextTurnBecauseOfWait")
        self.assertIn("activeEntity.wait()", wait)
        self.assertNotIn("onTurnEnd", wait)
        self.assertIn("onTurnResumed", function(text["turns"], "onEntityEntersFirstSlot"))
        shield = function(text["shield"], "applyShieldDamage")
        self.assertLess(shield.index("this.m.Container.unequip(this)"), shield.index("this.m.Condition = Condition"))
        self.assertIn("this.m.Condition - _damage", function(text["armour"], "onDamageReceived"))
        self.assertIn("PermanentInjury", text["injury"])
        self.assertIn("this.Const.ItemSlot.COUNT", function(text["items"], "onCombatStarted"))
        self.assertIn("!skill.isGarbage()", function(text["container"], "query"))
        source_hashes = {key: hashlib.sha256(path.read_bytes()).hexdigest() for key, path in paths.items()}
        (PRIVATE / "callback-contracts.json").write_text(json.dumps(source_hashes, indent=2), encoding="utf-8")


if __name__ == "__main__":
    unittest.main(verbosity=2)
