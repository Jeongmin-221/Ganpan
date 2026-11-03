"""Resize the user-supplied master for the existing Android/iOS icon slots.

No artwork generation, cropping, recoloring, model or runtime dependency.
Requires the locally installed Pillow package.
"""
from pathlib import Path
import json
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
MASTER = ROOT.parent / 'design/traversation-app-icon-cutout.png'
BACKGROUND = (0, 148, 168, 255)


def main():
    with Image.open(MASTER) as image:
        assert image.width == image.height and image.width >= 1024
        artwork = image.convert('RGBA')
        # Android adaptive foreground keeps alpha. Legacy/iOS slots must be
        # opaque, so reveal the illustration's teal rather than a white frame.
        source = Image.alpha_composite(
            Image.new('RGBA', artwork.size, BACKGROUND), artwork,
        ).convert('RGB')
        for density, size in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96),
                              ('xxhdpi', 144), ('xxxhdpi', 192)]:
            target = ROOT / f'android/app/src/main/res/mipmap-{density}/ic_launcher.png'
            source.resize((size, size), Image.Resampling.LANCZOS).save(target)
        art = ROOT / 'android/app/src/main/res/drawable-nodpi/traversation_icon_art.png'
        art.parent.mkdir(parents=True, exist_ok=True)
        artwork.save(art)
        directory = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
        spec = json.loads((directory / 'Contents.json').read_text(encoding='utf-8'))
        written = set()
        for slot in spec['images']:
            name = slot.get('filename')
            if not name or name in written:
                continue
            size = round(float(slot['size'].split('x')[0]) * float(slot['scale'].rstrip('x')))
            source.resize((size, size), Image.Resampling.LANCZOS).save(directory / name)
            written.add(name)
        print(f'Android5 density icons + adaptive artwork; iOS{len(written)} icon files generated.')


if __name__ == '__main__':
    main()
