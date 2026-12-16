"""Typed context and editorial contracts for ordinary JSON scenes. No expressions."""
import hashlib
import json
import re

TONES = ('mundane', 'warm', 'wry', 'bleak', 'tense', 'reflective')
LENGTHS = ('micro', 'short', 'standard', 'long', 'chain')
FACTS = ('veteran', 'champions_bane', 'company_retreats', 'leviathans_bane', 'first_lifetime_kill')
COMPANY_COUNTERS = ('battles', 'victories', 'defeats', 'withdrawals', 'contracts', 'completed', 'failed', 'fallen', 'hires')


class Schema:
    def __init__(self, api):
        self.api = api
        self.fail, self.fields, self.text = (api[k] for k in ('fail', 'fields', 'text'))

    def integer(self, value, where, lo=0, hi=10000):
        if type(value) is not int or not lo <= value <= hi:
            self.fail(where, f'expected integer {lo}..{hi}')

    def enum(self, value, values, where):
        if not isinstance(value, str) or value not in values:
            self.fail(where, 'expected one of ' + ', '.join(values))

    def ids(self, values, where, pattern=r'[a-z][a-z0-9_]{0,47}', maximum=8):
        if not isinstance(values, list) or not 1 <= len(values) <= maximum:
            self.fail(where, 'expected bounded nonempty list')
        for value in values:
            self.text(value, where, pattern)
        if len(set(values)) != len(values):
            self.fail(where, 'duplicate IDs')

    def fact(self, value, where):
        self.fields(value, ['id', 'within_days'], [], where)
        self.enum(value['id'], FACTS, where)
        self.integer(value['within_days'], where, 1, 90)

    def memory(self, value, where):
        self.fields(value, ['types', 'within_days', 'minimum_importance'], [], where)
        self.ids(value['types'], where, r'[a-z][a-z0-9_:]{0,63}')
        self.integer(value['within_days'], where, 1, 90)
        self.integer(value['minimum_importance'], where, 0, 2)

    def participant(self, row, roles, where):
        for key in ('backgrounds', 'traits_all', 'traits_none', 'skills_all'):
            if key in row:
                prefix = 'background' if key == 'backgrounds' else 'trait' if key.startswith('traits') else '(?:injury|effects|perk)'
                self.ids(row[key], where, prefix + r'\.[a-z0-9_]{1,64}')
        if set(row.get('traits_all', [])) & set(row.get('traits_none', [])):
            self.fail(where, 'contradictory trait filters')
        if 'equipment' in row:
            self.enum(row['equipment'], ('melee', 'ranged', 'shield', 'unarmed'), where)
        if 'recent_fact' in row:
            self.fact(row['recent_fact'], where)
        if 'recent_memory' in row:
            self.memory(row['recent_memory'], where)
        if 'shared_battle_with' in row:
            self.fields(row['shared_battle_with'], ['actor', 'within_days'], [], where)
            if row['shared_battle_with']['actor'] not in roles or row['shared_battle_with']['actor'] == row['id']:
                self.fail(where, 'shared battle needs another declared role')
            self.integer(row['shared_battle_with']['within_days'], where, 1, 90)
        # Pool keys are shared across identical selectors during a single selection sweep.
        stable = {k: v for k, v in row.items() if k not in ('id', 'shared_battle_with')}
        return hashlib.sha256(json.dumps(stable, sort_keys=True).encode()).hexdigest()[:16]

    def requirements(self, row, where):
        for key in ('origins', 'dlcs'):
            if key in row:
                self.ids(row[key], where, r'scenario\.[a-z0-9_]+' if key == 'origins' else r'[A-Za-z][A-Za-z0-9_]{0,40}')
        if 'crisis' in row:
            self.enum(row['crisis'], ('any', 'none', 'noble', 'greenskin', 'undead', 'holy'), where)
        if 'location' in row:
            self.enum(row['location'], ('any', 'settlement', 'wilderness'), where)
        if 'recent_battle_days' in row:
            self.integer(row['recent_battle_days'], where, 1, 30)
        if 'company' in row:
            self.fields(row['company'], ['counter', 'minimum'], [], where)
            self.enum(row['company']['counter'], COMPANY_COUNTERS, where)
            self.integer(row['company']['minimum'], where, 1, 1000000)

    def when(self, condition, roles, counters, where):
        # Each alternative is one named predicate; richer boolean expressions stay out.
        if not isinstance(condition, dict):
            self.fail(where, 'context predicate must be an object')
        if 'counter' in condition:
            self.fields(condition, ['actor', 'counter', 'minimum'], [], where)
            self.enum(condition['counter'], counters, where)
            self.integer(condition['minimum'], where, 1)
        elif 'fact' in condition:
            self.fields(condition, ['actor', 'fact'], [], where)
            self.fact(condition['fact'], where)
        elif 'memory' in condition:
            self.fields(condition, ['actor', 'memory'], [], where)
            self.memory(condition['memory'], where)
        elif 'shared_battle_with' in condition:
            self.fields(condition, ['actor', 'shared_battle_with', 'within_days'], [], where)
            if condition['shared_battle_with'] not in roles or condition['shared_battle_with'] == condition['actor']:
                self.fail(where, 'shared battle needs another declared role')
            self.integer(condition['within_days'], where, 1, 90)
        elif 'terrain' in condition:
            self.fields(condition, ['terrain'], [], where)
            self.enum(condition['terrain'], ('road', 'forest', 'mountains', 'marsh'), where)
            return
        elif 'time' in condition:
            self.fields(condition, ['time'], [], where)
            self.enum(condition['time'], ('day', 'night'), where)
            return
        elif 'maximum_service' in condition:
            self.fields(condition, ['actor', 'maximum_service'], [], where)
            self.integer(condition['maximum_service'], where, 0, 90)
        else:
            self.fields(condition, ['actor', 'skill'], [], where)
            self.text(condition['skill'], where, r'(?:trait|injury|effects|perk)\.[a-z0-9_]{1,64}')
        if condition['actor'] not in roles:
            self.fail(where, 'context actor is undeclared')

    def composition(self, sections, where):
        states = {frozenset()}
        for section in sections:
            next_states = set()
            for state in states:
                candidates = [v for v in section['variants'] if set(v.get('requires_tokens', [])) <= state and not set(v.get('excludes_tokens', [])) & state]
                if not any('when' not in v for v in candidates):
                    self.fail(where, 'composition has a reachable prefix without an unconditional compatible fallback')
                for variant in candidates:
                    next_states.add(state | frozenset(variant.get('provides_tokens', [])))
            if len(next_states) > 4096:
                self.fail(where, 'composition compatibility exceeds 4096 states')
            states = next_states

    def editorial(self, data, templates, where):
        for key in ('template', 'tone', 'length', 'review'):
            if key not in data:
                self.fail(where, 'missing editorial field: ' + key)
        self.enum(data['tone'], TONES, where)
        self.enum(data['length'], LENGTHS[:3], where)
        if data['template'] not in templates:
            self.fail(where, 'unknown structural template')
        template = templates[data['template']]
        if set(template['roles']) != {p['id'] for p in data['participants']} or template['sections'] != data['text']:
            self.fail(where, 'story violates structural template role/section contract')
        review = data['review']
        self.fields(review, ['brief', 'status', 'reviewer', 'notes'], [], where)
        self.enum(review['status'], ('sampled', 'approved'), where)
        for key, maximum in (('brief', 500), ('reviewer', 80), ('notes', 1200)):
            self.text(review[key], where)
            if len(review[key].encode()) > maximum:
                self.fail(where, 'oversized editorial field')
        # sampled is an editorial disposition, never a claim of human art approval.
