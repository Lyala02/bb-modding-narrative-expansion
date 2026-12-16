"""Offline contracts for the 0.11.6 library candidate. Not a native execution."""
import json
import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
FORBIDDEN = {"oathscarred", "abandoned", "master_lost", "recipient_lost"}
CHAINS = ("ashen_oath", "last_tale", "ninth_seat", "posted_account", "waystone_mark", "later_oath")


class LibraryWaveTests(unittest.TestCase):
    def test_chain_whitelist_agrees(self):
        ledger = (ROOT / "mod/narrative_expansion_stage1/core/story_ledger.nut").read_text(encoding="utf-8")
        registry = (ROOT / "mod/narrative_expansion_stage1/core/event_registry.nut").read_text(encoding="utf-8")
        compiler = (ROOT / "tools/compile_content.py").read_text(encoding="utf-8")
        for name in CHAINS:
            self.assertIn(f'"{name}"', ledger)
            self.assertIn(f'"{name}"', registry)
            self.assertIn(f'"{name}"', compiler)

    def test_posted_account_routes_and_variations(self):
        stories = (ROOT / "mod/narrative_expansion_stage1/integration/stories.nut").read_text(encoding="utf-8")
        self.assertIn('if(id=="posted_account" || id=="waystone_mark" || id=="later_oath"){this.libraryNote(id,choice,row);return;}', stories)
        notes = re.search(r"posted_account=\{([^}]+)\}", stories).group(1)
        tokens = dict(re.findall(r'([A-Za-z0-9]+)="([a-z0-9_]+)"', notes))
        self.assertTrue(FORBIDDEN.isdisjoint(tokens.values()))
        events = {}
        for path in sorted((ROOT / "content/events").glob("93_*.json")):
            row = json.loads(path.read_text(encoding="utf-8"))
            events[row["chain"]["stage"]] = row
            self.assertEqual(row["chain"]["id"], "posted_account")
            self.assertEqual(row["effects"] if "effects" in row else [], [])
            for choice in row["choices"]:
                self.assertEqual(choice["effects"], [])
                if choice["id"] in tokens:
                    self.assertFalse(choice["transition"]["postpone"])
        self.assertEqual(set(events), {"discovery", "hearing", "post_company", "post_miller"})
        self.assertEqual(events["discovery"]["choices"][0]["transition"]["stage"], "hearing")
        self.assertEqual(events["discovery"]["choices"][1]["transition"]["status"], "abandoned")
        self.assertEqual(events["hearing"]["choices"][0]["transition"]["stage"], "post_company")
        self.assertEqual(events["hearing"]["choices"][1]["transition"]["stage"], "post_miller")
        self.assertFalse(events["hearing"]["choices"][2]["transition"]["postpone"])
        self.assertEqual(events["hearing"]["choices"][2]["transition"]["status"], "abandoned")
        for stage in ("post_company", "post_miller"):
            statuses = [choice["transition"]["status"] for choice in events[stage]["choices"]]
            self.assertIn("success", statuses)
            self.assertIn("abandoned", statuses)
        self.assertEqual(tokens["WalkOff"], "reply_refused")
        self.assertEqual(tokens["PullBoard"], "notice_declined")
        self.assertEqual(tokens["DropName"], "reply_withdrawn")

    def test_waystone_routes_do_not_claim_a_shared_cause(self):
        stories = (ROOT / "mod/narrative_expansion_stage1/integration/stories.nut").read_text(encoding="utf-8")
        notes = re.search(r"waystone_mark=\{([^}]+)\}", stories).group(1)
        tokens = dict(re.findall(r'([A-Za-z0-9]+)="([a-z0-9_]+)"', notes))
        self.assertTrue(FORBIDDEN.isdisjoint(tokens.values()))
        stages = {}
        for path in sorted((ROOT / "content/events").glob("94_*.json")):
            row = json.loads(path.read_text(encoding="utf-8"))
            stages[row["chain"]["stage"]] = row
            blob = json.dumps(row)
            self.assertNotIn("Ashen", blob)
            self.assertNotIn("sword", blob.lower())
            for choice in row["choices"]:
                self.assertEqual(choice["effects"], [])
        self.assertEqual(stages["discovery"]["choices"][0]["transition"]["stage"], "claims")
        self.assertEqual(stages["discovery"]["choices"][1]["transition"]["status"], "abandoned")
        self.assertTrue(all(c["transition"]["stage"]=="pour" and c["transition"]["status"]=="waiting" for c in stages["claims"]["choices"]))
        self.assertEqual(stages["claims"]["choices"][2]["transition"]["stage"], "pour")
        self.assertEqual(stages["pour"]["choices"][2]["transition"]["status"], "abandoned")
        self.assertIn("%waystone_report%", stages["pour"]["text"])
        self.assertEqual({tokens[c["id"]] for c in stages["claims"]["choices"]}, {"upper_run","flow_stopped","survey_requested"})

    def test_later_oath_follows_only_a_finished_draw(self):
        stories = (ROOT / "mod/narrative_expansion_stage1/integration/stories.nut").read_text(encoding="utf-8")
        compiler = (ROOT / "tools/compile_content.py").read_text(encoding="utf-8")
        self.assertIn('if(chain.ID=="later_oath"){local oath=this.read("ashen_oath");if(!((oath.Variation=="awakened" && oath.Status=="success") || (oath.Variation=="oathscarred" && oath.Status=="failure")))return false;}', stories)
        self.assertIn("The old company account records that the blade was drawn from the mountain stone.", stories)
        self.assertIn("The old company account records a failed attempt: the blade stayed in the mountain stone.", stories)
        self.assertNotIn("It is in the master's keeping.", stories)
        self.assertIn('N.Stories.recipient("ashen_oath")', compiler)
        self.assertIn("Ashen recipient selector is only valid on later_oath", compiler)
        notes = re.search(r"later_oath=\{([^}]+)\}", stories).group(1)
        tokens = dict(re.findall(r'([A-Za-z0-9]+)="([a-z0-9_]+)"', notes))
        self.assertTrue(FORBIDDEN.isdisjoint(tokens.values()))
        stages = {}
        for path in sorted((ROOT / "content/events").glob("95_*.json")):
            row = json.loads(path.read_text(encoding="utf-8"))
            stages[row["chain"]["stage"]] = row
            self.assertEqual(row["chain"]["id"], "later_oath")
            self.assertNotIn("%master%", row["text"])
            for choice in row["choices"]:
                self.assertEqual(choice["effects"], [])
                if "%master%" in choice["text"]:
                    self.assertIn({"type": "HasActor", "actor": "master"}, choice["requires"])
        self.assertEqual(set(stages), {"discovery", "book", "master"})
        self.assertEqual(stages["discovery"]["choices"][0]["transition"]["stage"], "book")
        self.assertEqual(stages["discovery"]["choices"][1]["transition"]["status"], "abandoned")
        self.assertEqual(stages["book"]["choices"][0]["transition"]["status"], "success")
        self.assertEqual(stages["book"]["choices"][1]["transition"]["stage"], "master")
        self.assertEqual(stages["book"]["choices"][1]["requires"], [{"type": "HasActor", "actor": "master"}])
        self.assertEqual(stages["book"]["choices"][2]["transition"]["status"], "abandoned")
        self.assertEqual(stages["master"]["choices"][2]["requires"], [])
        self.assertEqual(stages["master"]["choices"][2]["transition"]["status"], "success")
        self.assertEqual(stages["master"]["actors"][1]["select"]["type"], "AshenRecipient")

    def test_new_vignettes_have_a_free_exit(self):
        names = {
            "saved_fat", "boundary_stone", "copper_disk", "wet_sack", "clasp_weight", "odd_boot",
            "river_shirt", "short_rope", "cistern_short", "foreign_pot", "half_speed", "salt_helmet",
            "sentries_first", "written_rate", "yard_manure", "shroud_shovel", "one_at_a_time",
            "morning_word", "two_cloths", "drinking_basin",
            "spare_shovel", "wheel_hand", "river_hitch", "point_stays", "own_name", "open_purse",
            "witnessed_days", "smoke_road", "pot_seat", "shared_verse", "loaf_count", "chore_stake",
            "candle_up", "next_gate", "scrap_number", "pack_fire", "hem_or_cloth", "half_shave",
            "bare_knock", "sack_mouth", "dry_claim", "snagged_rope",
        }
        files = list((ROOT / "content/vignettes").glob("*.json"))
        self.assertEqual(len(files), 100)
        for name in names:
            row = json.loads((ROOT / "content/vignettes" / f"{name}.json").read_text(encoding="utf-8"))
            free = [choice for choice in row["choices"] if not choice.get("when") and not choice["effects"]]
            self.assertTrue(free, name)
            self.assertNotIn("%", json.dumps(row["choices"]))


if __name__ == "__main__":
    unittest.main()
