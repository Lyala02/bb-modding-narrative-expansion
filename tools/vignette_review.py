"""Deterministic editorial samples and lexical signals, never automatic prose approval."""
from collections import Counter, defaultdict
import itertools
import re


def normalized(text):
    return re.findall(r'[a-z]+', re.sub(r'\{[^}]+\}', 'brother', text.lower()))


def samples(row, components, qualified=False, maximum=12):
    """Sample reachable compositions; guards are explicit assumptions, not invented facts."""
    result = []

    def walk(index, tokens, selected):
        if len(result) >= maximum:
            return
        if index == len(row['text']):
            body = '\n\n'.join(v['text'] for _, v in selected)
            for actor in row['participants']:
                body = body.replace('{' + actor['id'] + '}', actor['id'].title() + ' [preview]')
            result.append({'components': [s + ':' + v['id'] for s, v in selected], 'body': body,
                           'assumedGuards': [v['when'] for _, v in selected if 'when' in v]})
            return
        section = row['text'][index]
        for variant in components[section]:
            if 'when' in variant and not qualified:
                continue
            if set(variant.get('requires_tokens', [])) <= tokens and not set(variant.get('excludes_tokens', [])) & tokens:
                walk(index + 1, tokens | set(variant.get('provides_tokens', [])), selected + [(section, variant)])

    walk(0, set(), [])
    return result


def review(rows, components):
    phrases = defaultdict(set)
    documents = {}
    distributions = {key: Counter() for key in ('template', 'tone', 'length', 'background', 'terrain', 'effect', 'review')}
    signals = []
    cliches = ('little did', 'air was thick', 'tapestry', 'darkness within', 'smartphone', 'algorithm', 'synergy')
    for row in rows:
        for key in ('template', 'tone', 'length'):
            distributions[key][row[key]] += 1
        distributions['review'][row['review']['status']] += 1
        distributions['terrain'][row['requirements']['terrain']] += 1
        for actor in row['participants']:
            for background in actor.get('backgrounds', ['any']):
                distributions['background'][background] += 1
        for choice in row['choices']:
            for effect in choice['effects']:
                distributions['effect'][effect['id']] += 1
        texts = [v['text'] for s in row['text'] for v in components[s]] + [c['text'] for c in row['choices']]
        words = normalized(' '.join(texts))
        grams = {' '.join(words[i:i+5]) for i in range(max(0, len(words)-4))}
        documents[row['id']] = grams
        for phrase in grams:
            phrases[phrase].add(row['id'])
        for phrase in cliches:
            if phrase in ' '.join(words):
                signals.append({'id': row['id'], 'warning': 'tone phrase: ' + phrase, 'disposition': row['review']['notes']})
    # Bounded candidate retrieval; shared templates deliberately produce similarity warnings.
    pairs = Counter()
    for ids in phrases.values():
        for a, b in itertools.combinations(sorted(ids)[:64], 2):
            pairs[a, b] += 1
    similar = []
    for (a, b), intersection in pairs.most_common(1000):
        union = len(documents[a] | documents[b])
        score = intersection / union if union else 0
        if score >= .35:
            similar.append({'a': a, 'b': b, 'fiveGramJaccard': round(score, 3)})
    return {'distributions': {key: dict(sorted(value.items())) for key, value in distributions.items()},
            'nearDuplicates': similar, 'toneSignals': signals,
            'repeatedPhrases': [{'phrase': phrase, 'stories': sorted(ids)[:64]} for phrase, ids in sorted(phrases.items()) if len(ids)>1][:200],
            'signalsAreApproval': False, 'candidatePairLimitPerPhrase': 64,
            'samples': {r['id']: {'unconditional': samples(r, components), 'guardedAssumptions': samples(r, components, True),
                                 'choices': r['choices'], 'review': r['review']} for r in rows}}
