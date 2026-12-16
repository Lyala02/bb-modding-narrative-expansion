"""Export or verify the original Last Yew illustrations at native UI sizes."""
from pathlib import Path
import argparse
import hashlib
import io
import json
from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'assets-source/0.16.0'


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def outputs():
    icon = Image.open(SOURCE / 'masters/item_last_yew.png').convert('RGBA')
    alpha = icon.getchannel('A')
    if alpha.getextrema()[0] != 0 or alpha.getextrema()[1] < 200:
        raise ValueError('Last Yew inventory master must contain a transparent, visible bow')
    bounds = alpha.point(lambda a: 255 if a >= 16 else 0).getbbox()
    if bounds is None:
        raise ValueError('Empty Last Yew inventory master')
    icon = icon.crop(bounds)
    for suffix, size, angle in [('', (70, 140), 32), ('_70x70', (70, 70), 0)]:
        picture = icon.rotate(angle, Image.Resampling.BICUBIC, expand=True)
        bounds = picture.getchannel('A').point(lambda a: 255 if a >= 16 else 0).getbbox()
        picture = picture.crop(bounds)
        picture.thumbnail((size[0] - 4, size[1] - 4), Image.Resampling.LANCZOS)
        canvas = Image.new('RGBA', size)
        canvas.alpha_composite(picture, ((size[0] - picture.width) // 2, (size[1] - picture.height) // 2))
        yield 'mod/gfx/ui/items/weapons/ranged/ne_last_yew' + suffix + '.png', canvas, 'item_last_yew.png'
    event = Image.open(SOURCE / 'masters/ne_artifact_last_yew.png').convert('RGBA')
    yield 'mod/gfx/ui/events/ne_artifact_last_yew.png', ImageOps.fit(event, (210, 210), Image.Resampling.LANCZOS), 'ne_artifact_last_yew.png'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('command', choices=['export', 'check'])
    args = parser.parse_args()
    manifest = {'version': '0.16.0', 'assets': []}
    for name, picture, master_name in outputs():
        buffer = io.BytesIO()
        picture.save(buffer, format='PNG')
        payload = buffer.getvalue()
        target = ROOT / name
        if not target.resolve().is_relative_to((ROOT / 'mod/gfx').resolve()) or target.is_symlink():
            raise ValueError('Art output leaves owned graphics')
        if args.command == 'export':
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(payload)
        elif target.read_bytes() != payload:
            raise ValueError('Last Yew export drift: ' + name)
        master = SOURCE / 'masters' / master_name
        manifest['assets'].append({'master': master.relative_to(ROOT).as_posix(),
                                  'master_sha256': sha(master.read_bytes()), 'file': name,
                                  'sha256': sha(payload), 'size': list(picture.size)})
    path = SOURCE / 'production-manifest.json'
    if args.command == 'export':
        path.write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
    else:
        saved = json.loads(path.read_text(encoding='utf-8'))
        if saved.get('assets') != manifest['assets']:
            raise ValueError('Last Yew art provenance drift')
    print('PASS last-yew0160 art: three reproducible exports and original masters')


if __name__ == '__main__':
    main()
