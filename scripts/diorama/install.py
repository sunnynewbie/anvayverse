"""Copy approved renders into the app and refresh their manifest entries.

    python scripts/diorama/install.py scripts/diorama/stories/<story>.json [...]

Run render-scenes.js on the same files first. File names stay the same, so no app change.
"""
import io
import json
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
RENDERS = HERE / 'out' / 'scenes'
VARIANTS = HERE.parent.parent / 'public' / 'assets' / 'images' / 'katha' / 'variants'
MANIFEST = VARIANTS / 'manifest.json'


def dump(manifest):
    return json.dumps(manifest, indent=2, ensure_ascii=False)


def main(story_files):
    names = [s['asset'] for f in story_files for s in json.loads(Path(f).read_text(encoding='utf-8'))]
    lqips = {}
    for f in RENDERS.glob('lqip*.json'):
        lqips.update(json.loads(f.read_text(encoding='utf-8')))
    original = MANIFEST.read_text(encoding='utf-8')
    manifest = json.loads(original)

    # check everything before touching anything, so a half-installed batch cannot happen
    for name in names:
        missing = [k for k in ('_full.webp', '_full.jpg', '_thumb.webp') if not (RENDERS / (name + k)).exists()]
        if missing or name not in lqips:
            sys.exit(f'{name}: not rendered ({missing or "no placeholder"}); nothing installed')
        if name not in manifest['by_image_name']:
            sys.exit(f'{name}: not in the manifest; nothing installed')

    for name in names:
        for suffix in ('_full.webp', '_full.jpg', '_thumb.webp'):
            shutil.copyfile(RENDERS / (name + suffix), VARIANTS / (name + suffix))

    # match records by their image file: two old images can share one placeholder string,
    # and not every record carries an image name
    by_file = {name + '_full.webp': name for name in names}

    def refresh(node):
        if isinstance(node, dict):
            path = node.get('full_webp')
            name = by_file.get(path.rsplit('/', 1)[-1]) if isinstance(path, str) else None
            if name and isinstance(node.get('lqip'), str):
                node['lqip'] = lqips[name]
            for value in node.values():
                refresh(value)
        elif isinstance(node, list):
            for value in node:
                refresh(value)

    refresh(manifest)

    text = dump(manifest) + ('\n' if original.endswith('\n') else '')
    with io.open(MANIFEST, 'w', encoding='utf-8', newline='\n') as out:
        out.write(text)
    print(f'installed {len(names)} scenes into {VARIANTS}')


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(sys.argv[1:])
