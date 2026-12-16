"""Adversarial tests for the real JSON director compiler."""
from pathlib import Path
import importlib.util
import json
import shutil
import unittest
import uuid
import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))

ROOT=Path(__file__).resolve().parents[1]

def module(name,path):
    spec=importlib.util.spec_from_file_location(name,path)
    value=importlib.util.module_from_spec(spec);spec.loader.exec_module(value);return value

API=module('content_compiler',ROOT/'tools/compile_content.py')
DIRECTOR=module('director_compiler',ROOT/'tools/story_director_content.py')
ARTIFACTS=module('artifact_compiler',ROOT/'tools/artifact_content.py')

class ContentTests(unittest.TestCase):
    def setUp(self):
        self.root=ROOT/'artifacts/t'/('director-'+uuid.uuid4().hex)
        self.root.mkdir(parents=True)
        shutil.copytree(ROOT/'content',self.root/'content')
        self.resources={row['image'] for row in (API.read_json(p) for p in (ROOT/'content/vignettes').glob('*.json'))}
        # These are explicit compiler fixtures, not installed-game acceptance.
        # The director now includes the finite artifact catalogue; fault tests
        # for unrelated fields still need its valid native/art resource inputs.
        self.resources |= ARTIFACTS.NATIVE_RESOURCES | {'gfx/ui/events/ne_artifact_'+key+'.png' for key in ARTIFACTS.KEYS}

    def tearDown(self):
        assert self.root.resolve().is_relative_to((ROOT/'artifacts/t').resolve())
        shutil.rmtree(self.root)

    def edit(self,name,change):
        path=self.root/name;data=API.read_json(path);change(data)
        path.write_bytes((json.dumps(data)+'\n').encode())

    def compile(self):
        return DIRECTOR.compile_catalog(self.root,vars(API),self.resources)

    def invalid(self,name,change,reason):
        self.edit(name,change)
        with self.assertRaisesRegex(API.ContentError,reason):self.compile()

    def test_real_catalogue(self):
        code,report=self.compile()
        vignettes=list((self.root/'content/vignettes').glob('*.json'))
        recoveries=API.read_json(self.root/'content/artifact_stories.json')['stories']
        expected=len(API.read_json(self.root/'content/story_director.json')['stories'])+len(vignettes)+3*len(recoveries)+sum('followup' in row for row in recoveries)
        self.assertEqual((report['stories'],report['vignettes'],report['nativeGateways']),(expected,len(vignettes),5))
        self.assertEqual(sum(report['byBucket'].values()),expected)
        # The original proof compositions retain their guarded alternatives;
        # a deliberately single-composition authored scene is also valid.
        for name in ('quiet_work','road_interval','short_account','small_purchase'):
            ident=API.read_json(self.root/'content/vignettes'/(name+'.json'))['id']
            self.assertGreaterEqual(report['compositionUpperBounds'][ident],4)
        self.assertTrue(all(v>=1 for v in report['compositionUpperBounds'].values()))
        self.assertIn('::NarrativeExpansion.DirectorContent',code)

    def test_missing_existing_story(self):
        self.invalid('content/story_director.json',lambda d:d['stories'].pop(),'every existing')

    def test_unknown_story(self):
        self.invalid('content/story_director.json',lambda d:d['stories'][0].update(id='event.ne_missing'),'unknown story')

    def test_duplicate_story(self):
        self.invalid('content/story_director.json',lambda d:d['stories'].append(dict(d['stories'][0])),'duplicate')

    def test_forced_native_score(self):
        self.invalid('content/story_director.json',lambda d:d['buckets']['vignette'].update(score=500),'1..100')

    def test_boolean_is_not_integer(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d.update(maximum_occurrences=True),'integer')

    def test_unreviewed_mechanics_cannot_be_relabelled(self):
        self.invalid('content/story_director.json',lambda d:d['stories'][0].update(bucket='vignette'),'relabelled')

    def test_urgency_requires_actual_chain(self):
        self.invalid('content/story_director.json',lambda d:d['stories'][0].update(bucket='continuation'),'declared non-discovery')

    def test_no_service_or_generator_fields(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d.update(provider_endpoint='http://localhost'),'unknown fields')

    def test_unknown_permanent_effect(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['choices'][0]['effects'][0].update(id='grant_permanent_trait'),'expected one of')

    def test_effect_cannot_set_amount(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['choices'][0]['effects'][0].update(amount=999),'unknown fields')

    def test_aggregate_budget(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['choices'][0].update(effects=[{'id':'gain_crowns_small'},{'id':'gain_crowns_small'}]),'budget exceeded')

    def test_free_exit(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['choices'][0].update(effects=[{'id':'lose_crowns_small'}]),'resource-free exit')

    def test_effect_actor_is_declared(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['choices'][0]['effects'][0].update(actor='stranger'),'declared participant')

    def test_unknown_factual_counter(self):
        self.invalid('content/vignette_components.json',lambda d:d['components']['veteran_detail'][1]['when'].update(counter='invented_deaths'),'expected one of')

    def test_unconditional_component_fallback(self):
        self.invalid('content/vignette_components.json',lambda d:d['components']['veteran_detail'].pop(0),'factual fallback')

    def test_undeclared_placeholder(self):
        self.invalid('content/vignette_components.json',lambda d:d['components']['equipment_reply'][0].update(text='{not_in_company} smiles.'),'participant placeholder')

    def test_unknown_component(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['text'].append('missing'),'unknown text component')

    def test_distinct_roles_require_roster(self):
        self.invalid('content/vignettes/small_purchase.json',lambda d:d['requirements'].update(minimum_roster=1),'distinct participants')

    def test_impossible_participant_interval(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['participants'][0].update(minimum_service=20,maximum_service=3),'impossible service')

    def test_stale_output_gate(self):
        code,_=self.compile();DIRECTOR.synchronize(self.root,code,False,API.fail)
        DIRECTOR.synchronize(self.root,code,True,API.fail)
        with self.assertRaisesRegex(API.ContentError,'stale'):DIRECTOR.synchronize(self.root,code+'\n',True,API.fail)

    def test_native_random_placeholder_is_not_an_actor(self):
        self.invalid('content/vignette_components.json',lambda d:d['components']['equipment_reply'][0].update(text='%randombrother% laughs.'),'percent substitutions')

    def test_unbalanced_native_formatting(self):
        self.invalid('content/vignette_components.json',lambda d:d['components']['equipment_reply'][0].update(text='[color=#ffffff]Unclosed.'),'unbalanced')

    def test_rendered_name_expansion_bound(self):
        self.edit('content/vignette_components.json',lambda d:d['components']['equipment_opening'][0].update(text='{brother} '*50))
        self.invalid('content/vignettes/quiet_work.json',lambda d:d.update(text=['equipment_opening']*3),'rendered composition')

    def test_typed_context_positive(self):
        self.edit('content/vignettes/quiet_work.json',lambda d:d['participants'][0].update(backgrounds=['background.farmhand'],traits_all=['trait.dexterous'],traits_none=['trait.cruel'],equipment='melee',recent_fact={'id':'champions_bane','within_days':20},recent_memory={'types':['permanent_injury'],'within_days':15,'minimum_importance':1}))
        code,_=self.compile();self.assertIn('recent_memory',code)

    def test_native_effect_selector(self):
        self.edit('content/vignettes/quiet_work.json',lambda d:d['participants'][0].update(skills_all=['effects.trained']))
        code,_=self.compile();self.assertIn('effects.trained',code)

    def test_native_effect_component_guard(self):
        self.edit('content/vignette_components.json',lambda d:d['components']['equipment_reply'][1].update(when={'actor':'brother','skill':'effects.trained'}))
        code,_=self.compile();self.assertIn('effects.trained',code)

    def test_native_effect_choice_guard(self):
        self.edit('content/vignettes/quiet_work.json',lambda d:d['choices'][1].update(when={'actor':'brother','skill':'effects.ne_vignette_rested'}))
        code,_=self.compile();self.assertIn('effects.ne_vignette_rested',code)

    def test_singular_effect_selector_is_not_native(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['participants'][0].update(skills_all=['effect.trained']),'invalid identifier')

    def test_singular_effect_component_guard_is_not_native(self):
        self.invalid('content/vignette_components.json',lambda d:d['components']['equipment_reply'][1].update(when={'actor':'brother','skill':'effect.trained'}),'invalid identifier')

    def test_singular_effect_choice_guard_is_not_native(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['choices'][1].update(when={'actor':'brother','skill':'effect.trained'}),'invalid identifier')

    def test_untyped_context_expression(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['requirements'].update(expression='World.killAll()'),'unknown fields')

    def test_contradictory_traits(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['participants'][0].update(traits_all=['trait.dexterous'],traits_none=['trait.dexterous']),'contradictory trait')

    def test_invalid_equipment(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['participants'][0].update(equipment='mythical_sword'),'expected one of')

    def test_fact_freshness_bound(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['participants'][0].update(recent_fact={'id':'veteran','within_days':999}),'1..90')

    def test_memory_importance_bound(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['participants'][0].update(recent_memory={'types':['champion_kill'],'within_days':20,'minimum_importance':3}),'0..2')

    def test_relationship_names_not_supported(self):
        self.invalid('content/vignettes/small_purchase.json',lambda d:d['participants'][0].update(relationship='friend'),'unknown fields')

    def test_shared_battle_requires_distinct_role(self):
        self.invalid('content/vignettes/small_purchase.json',lambda d:d['participants'][0].update(shared_battle_with={'actor':'buyer','within_days':5}),'another declared role')

    def test_shared_battle_requires_both_public_providers(self):
        self.edit('content/vignettes/small_purchase.json',lambda d:d['participants'][0].update(shared_battle_with={'actor':'witness','within_days':5}))
        code,_=self.compile();self.assertIn('["requires_company"]=true',code)
        self.assertIn('["requires_dcd"]=true',code)

    def test_company_counter_unknown(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['requirements'].update(company={'counter':'friendships','minimum':1}),'expected one of')

    def test_location_is_typed(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['requirements'].update(location='nearest_town_we_visited'),'expected one of')

    def test_component_compatibility_dead_end(self):
        self.invalid('content/vignette_components.json',lambda d:[v.update(requires_tokens=['impossible']) for v in d['components']['equipment_reply']],'compatible fallback')

    def test_component_compatibility_contradiction(self):
        self.invalid('content/vignette_components.json',lambda d:d['components']['equipment_reply'][0].update(requires_tokens=['x'],excludes_tokens=['x']),'contradictory component')

    def test_structural_template_roles(self):
        self.invalid('content/vignette_templates.json',lambda d:d['templates']['quiet_work'].update(roles=['stranger']),'template role/section')

    def test_structural_template_missing(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d.update(template='missing'),'unknown structural')

    def test_draft_cannot_ship(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['review'].update(status='draft'),'expected one of')

    def test_no_editorial_self_approval_flag(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['review'].update(human_approved=True),'unknown fields')

    def test_required_editorial_metadata(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d.pop('review'),'missing editorial')

    def test_conditional_free_exit_cannot_be_only_exit(self):
        self.edit('content/vignettes/quiet_work.json',lambda d:d['choices'].pop(1))
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['choices'][0].update(when={'actor':'brother','skill':'trait.dexterous'}),'resource-free exit')

    def test_condition_is_not_expression(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['choices'][1].update(when='actor.hasSkill("trait.dexterous")'),'predicate must be an object')

    def test_temporary_effect_cannot_stack(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['choices'][0].update(effects=[{'id':'rested_one_day','actor':'brother'}]*2),'budget exceeded')

    def test_ammo_budget(self):
        self.invalid('content/vignettes/quiet_work.json',lambda d:d['choices'][0].update(effects=[{'id':'gain_ammo_small'}]*2),'budget exceeded')

    def test_hard_expiry_order(self):
        self.invalid('content/story_director.json',lambda d:next(r for r in d['stories'] if r['bucket']=='continuation').update(expires_after_days=1),'expected integer')

    def test_chain_earliest_respects_native_delay(self):
        self.invalid('content/story_director.json',lambda d:next(r for r in d['stories'] if r['bucket']=='continuation').update(earliest_after_days=0),'expected integer')

    def test_curated_length_typed(self):
        self.invalid('content/story_director.json',lambda d:d['stories'][0].update(length='endless'),'expected one of')

    def test_duplicate_complete_prose(self):
        d=API.read_json(self.root/'content/vignettes/quiet_work.json');d['id']='event.ne_vignette_duplicate';d['title']='Another title'
        (self.root/'content/vignettes/duplicate.json').write_bytes(json.dumps(d).encode())
        with self.assertRaisesRegex(API.ContentError,'duplicate complete prose'):self.compile()

if __name__=='__main__':unittest.main()
