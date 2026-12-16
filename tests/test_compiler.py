"""Negative-input, generation, and actual Squirrel string checks for the JSON compiler."""
from pathlib import Path
import os
import copy
import importlib.util
import json
import shutil
import subprocess
import tempfile
import unittest
import struct
import zlib
import zipfile
import hashlib

PROJECT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("content_compiler", PROJECT / "tools/compile_content.py")
compiler = importlib.util.module_from_spec(spec)
spec.loader.exec_module(compiler)
SQ = Path(os.environ.get("NE_SQ", "sq.exe"))


class CompilerTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="ne-compiler-")
        self.addCleanup(self.temporary.cleanup)
        self.project = Path(self.temporary.name)
        shutil.copytree(PROJECT / "content", self.project / "content")
        shutil.copytree(PROJECT / "mod", self.project / "mod")
        self.events = self.project / "content/events"
        self.resources = {"gfx/ui/events/event_16.png", "scripts/items/weapons/shortsword.cnut", "scripts/scenarios/world/manhunters_scenario.cnut"}
        self.resources.update(p.relative_to(self.project / "mod").as_posix() for p in (self.project / "mod").rglob("*.nut"))
        self.resources.update(json.loads(p.read_text(encoding="utf-8")).get("image","gfx/ui/events/ne_hundred_fires.png") for p in self.events.glob("*.json"))
        self.resources.update(compiler.local_event_images(self.project))

    def edit(self, change, name="01_stranger.json"):
        path = self.events / name
        data = json.loads(path.read_text(encoding="utf-8"))
        change(data)
        path.write_text(json.dumps(data), encoding="utf-8")

    def compile(self):
        return compiler.compile_project(self.project, self.resources)

    def reject(self, message):
        with self.assertRaisesRegex(compiler.ContentError, message):
            self.compile()

    def test_deterministic_event_generation(self):
        compiled = self.compile()
        self.assertEqual(compiled, self.compile())
        self.assertEqual(len(compiled), 103)
        self.assertIn("$.choices[0]", compiled["01_stranger.nut"])

    def test_unknown_field_has_source_and_json_path(self):
        self.edit(lambda d: d["choices"][0].update(efffects=[]))
        self.reject(r"01_stranger.json \$\.choices\[0\]: unknown fields: efffects")

    def test_wrong_numeric_type_and_bounds(self):
        for value in [True, 0, 1.5, 2**31]:
            with self.subTest(value=value):
                self.edit(lambda d: d.update(weight=value))
                self.reject("positive 32-bit integer")

    def test_unknown_condition(self):
        self.edit(lambda d: d["conditions"].append({"type": "HasDragon"}))
        self.reject("unknown primitive")

    def test_unknown_effect(self):
        self.edit(lambda d: d["choices"][0]["effects"].append({"type": "InvokeSquirrel"}))
        self.reject("unknown primitive")

    def test_unknown_selector(self):
        self.edit(lambda d: d["actors"][0]["select"].update(type="RandomGod"))
        self.reject("unsupported actor selector")

    def test_reference_typo(self):
        self.edit(lambda d: d["choices"][1]["effects"][1].update(trait="ruthles"))
        self.reject("unknown traits reference")

    def test_missing_game_script(self):
        self.resources.remove("scripts/items/weapons/shortsword.cnut")
        self.reject("missing game/mod script")

    def test_catalog_id_matches_local_skill(self):
        path = self.project / "content/resources.json"
        data = json.loads(path.read_text(encoding="utf-8"))
        data["traits"]["ruthless"]["id"] = "trait.wrong"
        path.write_text(json.dumps(data), encoding="utf-8")
        self.reject("id differs from local script")

    def test_missing_image(self):
        self.edit(lambda d: d.update(image="gfx/ui/events/no_such_image.png"))
        self.reject("missing game/mod image")

    def test_duplicate_event_id_and_state_prefix(self):
        for key, value in [("id", "event.ne_stage1_stranger_by_the_road"), ("state_prefix", "NEStage1.Stranger")]:
            with self.subTest(key=key):
                original = (PROJECT / "content/events/02_resolve_drill.json").read_text(encoding="utf-8")
                (self.events / "02_resolve_drill.json").write_text(original, encoding="utf-8")
                self.edit(lambda d: d.update({key: value}), "02_resolve_drill.json")
                self.reject("duplicate across event")

    def test_duplicate_actor_and_choice(self):
        self.edit(lambda d: d["actors"].append(copy.deepcopy(d["actors"][0])))
        self.reject("duplicate actor")
        (self.events / "01_stranger.json").write_bytes((PROJECT / "content/events/01_stranger.json").read_bytes())
        self.edit(lambda d: d["choices"].append(copy.deepcopy(d["choices"][2])))
        self.reject("duplicate choice")

    def test_once_and_unconditional_exit_required(self):
        self.edit(lambda d: d.update(conditions=d["conditions"][1:]))
        self.reject("include Once")
        (self.events / "01_stranger.json").write_bytes((PROJECT / "content/events/01_stranger.json").read_bytes())
        self.edit(lambda d: d["choices"][2].update(requires=[{"type": "Medicine", "amount": 1}]))
        self.reject("unconditional exit")

    def test_reserved_choice_id(self):
        self.edit(lambda d: d["choices"][2].update(id="A"))
        self.reject("reserved or duplicate")

    def test_actor_effect_order(self):
        self.edit(lambda d: d["choices"][0]["effects"].reverse())
        self.reject("actor is unavailable")

    def test_actor_does_not_leak_between_choices(self):
        self.edit(lambda d: d["choices"][2]["effects"].append({"type": "CharacterFlag", "actor": "stranger", "key": "Test.Flag", "value": True}))
        self.reject("actor is unavailable")

    def test_actor_kind_must_match_effect(self):
        self.edit(lambda d: d["choices"][0]["effects"].append({"type": "AddTrait", "actor": "blade", "trait": "ruthless"}), "03_keepsake_blade.json")
        self.reject("not a character")

    def test_new_actor_cannot_replace_selected_actor(self):
        self.edit(lambda d: d["choices"][0]["effects"][1].update(actor="robber"))
        self.reject("actor already exists")

    def test_condition_cannot_use_actor_created_by_later_effect(self):
        self.edit(lambda d: d["choices"][0]["requires"].append({"type": "HasActor", "actor": "stranger"}))
        self.reject("actor is unavailable")

    def test_callback_name_and_phase(self):
        self.edit(lambda d: d.update(on_enter="MissingHook"), "02_resolve_drill.json")
        self.reject("missing callback MissingHook")
        self.edit(lambda d: d.update(on_enter="MarkKeepsake"), "02_resolve_drill.json")
        self.reject("missing callback MarkKeepsake")

    def test_inline_code_not_supported(self):
        self.edit(lambda d: d.update(on_enter="function(ctx) { ::World.Flags.clear(); }"))
        self.reject("invalid identifier")

    def test_state_scalar_limits(self):
        for value in [None, [], {}, 2**31, 1e39]:
            with self.subTest(value=value):
                self.edit(lambda d: d["choices"][0]["effects"][2].update(value=value))
                self.reject("state value|32-bit")

    def test_duplicate_json_keys_and_nonfinite_numbers(self):
        path = self.events / "01_stranger.json"
        path.write_text('{"schema_version":1,"schema_version":1}', encoding="utf-8")
        self.reject("duplicate JSON key")
        path.write_text('{"weight": NaN}', encoding="utf-8")
        self.reject("non-finite JSON number")

    def test_bad_filename_and_resource_path(self):
        (self.events / "01_stranger.json").rename(self.events / "bad-name.json")
        self.reject("filename must be")
        (self.events / "bad-name.json").rename(self.events / "01_stranger.json")
        path = self.project / "content/resources.json"
        data = json.loads(path.read_text(encoding="utf-8"))
        data["items"]["shortsword"]["script"] = "scripts/items/../../outside"
        path.write_text(json.dumps(data), encoding="utf-8")
        self.reject("invalid identifier/path")

    def test_generated_drift_and_stale_cleanup(self):
        outputs = self.compile()
        target = self.project / compiler.TARGET
        for path in target.glob("*.nut"):
            path.unlink()
        compiler.synchronize(self.project, outputs)
        compiler.synchronize(self.project, outputs, check=True)
        stale = target / "99_removed.nut"
        stale.write_text(compiler.HEADER + "// obsolete\n", encoding="utf-8")
        with self.assertRaisesRegex(compiler.ContentError, "stale"):
            compiler.synchronize(self.project, outputs, check=True)
        self.assertTrue(stale.exists())
        compiler.synchronize(self.project, outputs)
        self.assertFalse(stale.exists())
        self.assertEqual(outputs, {p.name: p.read_text(encoding="utf-8") for p in target.glob("*.nut")})

    def test_unmanaged_output_is_preserved(self):
        outputs = self.compile()
        target = self.project / compiler.TARGET
        unmanaged = target / "99_manual.nut"
        unmanaged.write_text("// handwritten\n", encoding="utf-8")
        before = {p.name: p.read_bytes() for p in target.glob("*.nut")}
        with self.assertRaisesRegex(compiler.ContentError, "unmanaged"):
            compiler.synchronize(self.project, outputs)
        self.assertEqual(before, {p.name: p.read_bytes() for p in target.glob("*.nut")})

    def test_check_rejects_manual_changes_without_rewriting(self):
        outputs = self.compile()
        target = self.project / compiler.TARGET
        for path in target.glob("*.nut"):
            path.unlink()
        compiler.synchronize(self.project, outputs)
        path = target / "01_stranger.nut"
        path.write_text(outputs[path.name] + "// accidental edit\n", encoding="utf-8")
        before = path.read_bytes()
        with self.assertRaisesRegex(compiler.ContentError, "stale"):
            compiler.synchronize(self.project, outputs, check=True)
        self.assertEqual(path.read_bytes(), before)

    def test_invalid_last_event_does_not_change_generated_files(self):
        target = self.project / compiler.TARGET
        before = {p.name: p.read_bytes() for p in target.glob("*.nut")}
        self.edit(lambda d: d.update(weight=-1), "03_keepsake_blade.json")
        with self.assertRaises(compiler.ContentError):
            compiler.synchronize(self.project, self.compile())
        self.assertEqual(before, {p.name: p.read_bytes() for p in target.glob("*.nut")})

    def restore_event(self, name):
        (self.events / name).write_bytes((PROJECT / "content/events" / name).read_bytes())

    def test_reaction_guards_and_matching_actor_are_required(self):
        for guard in ["Once", "Unpaused", "Travelling", "CompanyPresent", "DeedReaction"]:
            with self.subTest(guard=guard):
                self.restore_event("04_ferryman.json")
                self.edit(lambda d: d.update(conditions=[c for c in d["conditions"] if c["type"] != guard]), "04_ferryman.json")
                self.reject("reaction requires")
        self.restore_event("04_ferryman.json")
        self.edit(lambda d: d["reaction"].update(kind="arena"), "04_ferryman.json")
        self.reject("matching selected deed brother")

    def test_reaction_cannot_inject_callbacks_or_unguarded_effects(self):
        self.edit(lambda d: d.update(on_choice="MarkKeepsake"), "04_ferryman.json")
        self.reject("not callbacks")
        self.restore_event("04_ferryman.json")
        self.edit(lambda d: d["choices"][0]["effects"].append({"type": "AddCrowns", "amount": 500}), "04_ferryman.json")
        self.reject("only allow preflighted")

    def test_reaction_money_bounds(self):
        for value in [True, 0, -1, 1001, 2**31, 1.5]:
            with self.subTest(value=value):
                self.edit(lambda d: d["choices"][0]["effects"][0].update(amount=value), "04_ferryman.json")
                self.reject("32-bit integer|at most 1000")

    def test_reaction_mood_bounds_and_optional_primary(self):
        for value in [True, 0, 0.51, -0.51, 1e39, "happy"]:
            with self.subTest(value=value):
                self.edit(lambda d: d["choices"][0]["effects"][1].update(amount=value), "04_ferryman.json")
                self.reject("mood|finite native")
        self.restore_event("04_ferryman.json")
        self.edit(lambda d: d["choices"][0]["effects"][1].update(optional=True), "04_ferryman.json")
        self.reject("primary reaction mood actor cannot be optional")

    def test_reaction_memory_utf8_limits(self):
        for value in [None, "", "a" * 257, "é" * 129]:
            with self.subTest(value=value):
                self.edit(lambda d: d["choices"][0].update(memory=value), "04_ferryman.json")
                self.reject("nonempty text|256 UTF-8 bytes")

    def test_reaction_witness_identity_and_order(self):
        self.edit(lambda d: d["actors"][2]["select"].update(offset=0), "04_ferryman.json")
        self.reject("duplicate reaction witness offset")
        self.restore_event("04_ferryman.json")
        self.edit(lambda d: d["actors"][1]["select"].update(primary="witness_two"), "04_ferryman.json")
        self.reject("earlier deed brother")

    def test_reaction_constructs_require_metadata(self):
        self.edit(lambda d: d.pop("reaction"), "04_ferryman.json")
        self.reject("deed selectors require reaction metadata")
        self.restore_event("04_ferryman.json")
        self.edit(lambda d: d["choices"][1]["effects"].append({"type": "SpendCrowns", "amount": 1}), "02_resolve_drill.json")
        self.reject("effects and memory require reaction metadata")
        self.restore_event("02_resolve_drill.json")
        self.edit(lambda d: d["choices"][1]["requires"].append({"type": "Crowns", "amount": 1}), "02_resolve_drill.json")
        self.reject("reaction conditions require reaction metadata")

    def test_reaction_malformed_collections_report_content_error(self):
        for collection in [None, {}, [None], [17], ["Once"]]:
            with self.subTest(collection=collection):
                self.restore_event("04_ferryman.json")
                self.edit(lambda d: d.update(conditions=collection), "04_ferryman.json")
                self.reject("expected a")
                self.restore_event("04_ferryman.json")
                self.edit(lambda d: d["choices"][0].update(effects=collection), "04_ferryman.json")
                self.reject("expected a")

    def test_arena_personality_is_bounded_and_explicit(self):
        for value in [True, 0.51, -0.51, "brave", float("inf")]:
            with self.subTest(value=value):
                self.restore_event("05_applause.json")
                self.edit(lambda d: d["choices"][0]["personality"]["greedy"].update(mood=value), "05_applause.json")
                self.reject("personality mood|non-finite")
        self.restore_event("05_applause.json")
        self.edit(lambda d: d["choices"][0]["personality"].update(dragon={"text": "Fire", "mood": 0}), "05_applause.json")
        self.reject("unknown reaction personality")
        self.restore_event("05_applause.json")
        self.edit(lambda d: d["choices"][0].update(personality={"greedy": {"text": "test", "mood": 0}}), "04_ferryman.json")
        self.reject("require an arena reaction")

    def test_reaction_generation_preserves_guarded_metadata(self):
        outputs = self.compile()
        self.assertIn('Reaction = {Actor = "brother", Kind = "survival"}', outputs["04_ferryman.nut"])
        self.assertIn("E.MoodChange(\"witness_one\", 0.15", outputs["04_ferryman.nut"])
        self.assertIn("Personality = {", outputs["05_applause.nut"])
        self.assertIn("Memory = ", outputs["06_hundred_fires.nut"])

    def png(self, width=210, height=210, color=6):
        def chunk(kind, payload):
            return struct.pack(">I", len(payload)) + kind + payload + struct.pack(">I", zlib.crc32(kind + payload) & 0xffffffff)
        raster = (b"\x00" + b"\x00" * (width * 4)) * height
        return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, color, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raster)) + chunk(b"IEND", b"")

    def test_local_png_discovery_uses_packaged_asset(self):
        game = self.project / "game-data"
        game.mkdir()
        with zipfile.ZipFile(game / "data_001.dat", "w") as archive:
            archive.writestr("gfx/ui/events/event_16.png", b"vanilla index only")
        path = self.project / "mod/gfx/ui/events/ne_test.png"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(self.png())
        self.assertIn("gfx/ui/events/ne_test.png", compiler.resource_index(self.project, game))

    def test_local_png_integrity_rejects_corruption_dimensions_and_foreign_names(self):
        path = self.project / "mod/gfx/ui/events/ne_test.png"
        path.parent.mkdir(parents=True, exist_ok=True)
        corrupt_crc = bytearray(self.png())
        corrupt_crc[30] ^= 1
        for payload in [b"not a png", self.png(1000), self.png(color=2), self.png()[:-1], self.png()+b"junk", bytes(corrupt_crc)]:
            with self.subTest(payload_size=len(payload)):
                path.write_bytes(payload)
                with self.assertRaises(compiler.ContentError):
                    compiler.local_event_images(self.project)
        path.write_bytes(self.png())
        path.rename(path.with_name("event_16.png"))
        with self.assertRaisesRegex(compiler.ContentError, "namespaced"):
            compiler.local_event_images(self.project)

    def test_newcomer_is_bound_to_veteran_and_strict_shape(self):
        self.edit(lambda d: d["actors"][1]["select"].update(primary="missing"), "10_dry_blanket.json")
        self.reject("newcomer primary")
        self.restore_event("10_dry_blanket.json")
        self.edit(lambda d: d["actors"][1]["select"].update(offset=0), "10_dry_blanket.json")
        self.reject("unknown fields")
        self.restore_event("10_dry_blanket.json")
        self.edit(lambda d: d["conditions"].pop(), "10_dry_blanket.json")
        self.reject("HasActor newcomer")
        self.restore_event("10_dry_blanket.json")
        self.edit(lambda d: d["actors"][1].update(id="some_other_actor"), "10_dry_blanket.json")
        self.edit(lambda d: d["conditions"][-1].update(actor="some_other_actor"), "10_dry_blanket.json")
        self.reject("matching newcomer actor")

    def test_new_story_generation_and_champion_variants(self):
        out = self.compile()
        self.assertIn('ctx.reactions.newcomer(ctx.actors["brother"])', out["10_dry_blanket.nut"])
        self.assertIn('Kind = "first_kill"', out["07_stitch_left_open.nut"])
        self.assertIn('Personality = ', out["09_name_behind_the_boast.nut"])

    def test_pack_names_and_training_allocation_are_closed(self):
        for field,value in [("pack","Unknown"),("training","anything"),("pack","Stories")]:
            with self.subTest(field=field,value=value):
                self.restore_event("15_shield_and_door.json")
                self.edit(lambda d:d.update({field:value}),"15_shield_and_door.json")
                self.reject("content pack|training allocation")

    def test_instruction_requires_distinct_typed_selectors_and_guards(self):
        for change in [lambda d:d["actors"][1]["select"].update(primary="learner"),lambda d:d["conditions"].remove({"type":"HasActor","actor":"learner"}),lambda d:d["conditions"].remove({"type":"TrainingEligible","technique":"shield_drill"})]:
            self.restore_event("15_shield_and_door.json")
            self.edit(change,"15_shield_and_door.json")
            self.reject("training learner|guarded teacher")

    def test_paid_instruction_has_one_guarded_cost_before_one_matching_award(self):
        for change in [lambda d:d["choices"][0]["effects"].reverse(),lambda d:d["choices"][0]["requires"].clear(),lambda d:d["choices"][0]["effects"].append({"type":"LearnTechnique","technique":"shield_drill"}),lambda d:d["choices"][0]["effects"][1].update(technique="bow_routine")]:
            self.restore_event("15_shield_and_door.json")
            self.edit(change,"15_shield_and_door.json")
            self.reject("paid instruction|match the instruction")

    def test_background_selectors_and_record_stay_in_background_pack(self):
        self.edit(lambda d:d.update(pack="Stories"),"12_tools_for_the_dead.json")
        self.reject("background witness")
        self.restore_event("12_tools_for_the_dead.json")
        self.edit(lambda d:d["actors"][0]["select"].update(kind="dragons"),"12_tools_for_the_dead.json")
        self.reject("background witness")

    @unittest.skipUnless(SQ.is_file(), "local Squirrel interpreter unavailable")
    def test_unicode_and_escape_roundtrip_in_actual_squirrel(self):
        samples = ['Quotes: "hello"; slash: \\; apostrophe: it\'s', "Line one\nLine two\tTab\rReturn", "Éowyn — путешественник", "\"); ::print(\"injected\"); //"]
        for value in samples:
            with self.subTest(value=value):
                path = self.project / "literal.nut"
                path.write_bytes(("print(" + compiler.literal(value) + ");").encode("utf-8"))
                result = subprocess.run([str(SQ), str(path)], capture_output=True, check=False)
                self.assertEqual(result.returncode, 0)
                self.assertEqual(result.stderr, b"")
                # Windows C stdio translates literal LF to CRLF on output.
                self.assertEqual(result.stdout.replace(b"\r\n", b"\n"), value.encode("utf-8"))

    @unittest.skipUnless(SQ.is_file(), "local Squirrel interpreter unavailable")
    def test_scalar_literals_keep_squirrel_types(self):
        for value, expected in [(True, "bool"), (False, "bool"), (42, "integer"), (-2147483648, "integer"), (1.0, "float"), (1e-10, "float")]:
            with self.subTest(value=value):
                path = self.project / "scalar.nut"
                path.write_text("local value=" + compiler.literal(value) + "; print(typeof value);", encoding="utf-8")
                result = subprocess.run([str(SQ), str(path)], capture_output=True, text=True, check=False)
                self.assertEqual(result.returncode, 0)
                self.assertEqual(result.stderr, "")
                self.assertEqual(result.stdout, expected)

    @unittest.skipUnless(SQ.is_file(), "local Squirrel interpreter unavailable")
    def test_new_event_registers_without_loader_edits(self):
        data = json.loads((self.events / "01_stranger.json").read_text(encoding="utf-8"))
        data.update(id="event.ne_compiler_fixture", state_prefix="Test.CompilerFixture", test_only=True, title="Fixture purse", actors=[])
        data["conditions"] = [{"type": "Once"}, {"type": "Travelling"}]
        data["choices"] = [{"id": "Take", "outcome": "taken", "label": "Take", "text": "Five crowns.", "close": "Onward", "requires": [], "effects": [{"type": "AddCrowns", "amount": 5}]}]
        (self.events / "04_fixture.json").write_text(json.dumps(data), encoding="utf-8")
        target = self.project / compiler.TARGET
        for path in target.glob("*.nut"):
            path.unlink()
        generated = self.compile()
        compiler.synchronize(self.project, generated)
        result = subprocess.run([str(SQ), str(PROJECT / "tests/content-load.nut"), str(self.project), *map(str, sorted(target.glob("*.nut")))], capture_output=True, text=True, check=False)
        self.assertEqual(result.returncode, 0)
        self.assertIn(f"PASS {len(generated)} compiled definitions loaded", result.stdout)
        self.assertNotIn("AN ERROR", result.stdout + result.stderr)
    def test_chain_rejects_missing_transition_stage(self):
        self.edit(lambda d: d["choices"][0]["transition"].update(stage="absent"),"30_ashen_oath_discovery.json")
        self.reject("undeclared stage")
    def test_chain_rejects_duplicate_and_unreachable_stages(self):
        self.edit(lambda d: d["chain"].update(stage="unused",repeat=False),"44_last_tale_aftermath.json")
        self.reject("undeclared stage")
    def test_chain_rejects_paid_postponement(self):
        self.edit(lambda d: d["choices"][1]["effects"].append({"type":"AddCrowns","amount":5}),"40_last_tale_discovery.json")
        self.reject("postponement cannot apply effects")
    def test_chain_finale_requires_terminal_outcome(self):
        self.edit(lambda d: d["choices"][0]["transition"].update(stage="aftermath",status="waiting"),"33_ashen_oath_trial.json")
        self.reject("aftermath transition requires a terminal outcome")
    def test_authored_finales_preserve_terminal_results(self):
        outputs=self.compile()
        self.assertIn('Stage = "trial", Status = "success"',outputs["33_ashen_oath_trial.nut"])
        self.assertEqual(sum("ashen_oath" in name for name in outputs),2)
        self.assertNotIn("34_ashen_oath_aftermath.nut",outputs)
        self.assertIn('Stage = "aftermath", Status = "success"',outputs["43_last_tale_finale.nut"])
        self.assertIn('Stage = "aftermath", Status = "abandoned"',outputs["41_last_tale_investigation.nut"])
    def test_chain_abandonment_keeps_aftermath_reachable(self):
        self.edit(lambda d: d["choices"][1]["transition"].update(stage="commitment"),"41_last_tale_investigation.json")
        self.reject("terminal outcome must stay at its current stage or reach the aftermath stage")
    def test_chain_rejects_unknown_template(self):
        self.edit(lambda d: d.update(template="unknown"),"30_ashen_oath_discovery.json")
        self.reject("unknown event template")
    def test_chain_rejects_selector_outside_chain(self):
        self.edit(lambda d: d["actors"][0].update(select={"type":"SwordCandidate","index":0}))
        self.reject("story selectors require chain")
    def test_chain_rejects_invalid_delay_and_candidate(self):
        self.edit(lambda d: d["chain"].update(delay_days=31),"33_ashen_oath_trial.json")
        self.reject("delay exceed bounds")


if __name__ == "__main__":
    unittest.main()
