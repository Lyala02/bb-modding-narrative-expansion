"""Create an unreviewed JSON draft from an existing structural template."""
from pathlib import Path
import argparse
import json
import re

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--template', required=True)
    parser.add_argument('--id', required=True, help='Lowercase local ID, without event.ne_vignette_')
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    templates = json.loads((ROOT/'content/vignette_templates.json').read_text(encoding='utf-8'))['templates']
    if args.template not in templates or not re.fullmatch(r'[a-z][a-z0-9_]{0,39}', args.id):
        parser.error('Choose an existing template and stable lowercase ID')
    output = args.output.resolve()
    if output.exists() or not any(output.is_relative_to((ROOT/p).resolve()) for p in ('artifacts', 'content/vignettes')):
        parser.error('Choose a new JSON path inside this repo artifacts/ or content/vignettes/')
    template = templates[args.template]
    row = {'schema_version': 1, 'id': 'event.ne_vignette_'+args.id, 'title': 'REVIEW: '+args.id.replace('_', ' ').title(),
           'image': 'gfx/ui/events/ne_stranger.png', 'rarity': 'uncommon', 'family': args.template,
           'tags': [args.template], 'template': args.template, 'tone': 'mundane', 'length': 'short',
           'review': {'brief': template['brief'], 'status': 'draft', 'reviewer': 'unreviewed', 'notes': 'Review complete combinations, factual guards, tone and meaningful choices before admission.'},
           'cooldown_days': 28, 'maximum_occurrences': 20,
           'requirements': {'minimum_day': 5, 'minimum_roster': len(template['roles']), 'terrain': 'any', 'time': 'any'},
           'participants': [{'id': role, 'query': 'any'} for role in template['roles']], 'text': template['sections'],
           'choices': [{'id': 'continue', 'label': 'Back to the road.', 'text': 'The company moves on.', 'effects': []}]}
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open('x', encoding='utf-8', newline='\n') as stream:
        json.dump(row, stream, indent=2); stream.write('\n')
    print('DRAFT ONLY; compiler refuses draft review status:', output)


if __name__ == '__main__':
    main()
