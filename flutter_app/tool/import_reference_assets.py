"""Extract the supplied UI's font and icon paths without modifying the HTML.

Run with Python + fonttools[woff] from the repository root.
"""
import base64
import gzip
import hashlib
import json
import re
import argparse
from pathlib import Path

from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools import subset
from io import BytesIO

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'Korea Travel Korean — App UI.html'
APP = ROOT / 'flutter_app'


def script(html, kind):
    match = re.search(r'<script[^>]*type="__bundler/' + kind + r'"[^>]*>(.*?)</script>', html, re.S)
    return json.loads(match.group(1))


def decode(item):
    raw = base64.b64decode(item['data'])
    return gzip.decompress(raw) if item.get('compressed') else raw


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--korean-font', type=Path, help='Optional official NotoSansKR[wght].ttf from google/fonts; supply its adjacent OFL.txt too.')
    args = parser.parse_args()
    source = SOURCE.read_bytes()
    html = source.decode('utf-8')
    pages = script(html, 'manifest')
    home = decode(pages[script(html, 'page_order')[0]]).decode('utf-8')
    template = script(home, 'template')
    assets = APP / 'assets' / 'reference'
    assets.mkdir(parents=True, exist_ok=True)
    for value in script(home, 'manifest').values():
        if value['mime'] != 'font/woff2':
            continue
        font = TTFont(BytesIO(decode(value)))
        if not all(ord(char) in font.getBestCmap() for char in 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'):
            continue
        for weight in [400, 600, 700, 800]:
            instance = instantiateVariableFont(font, {'wght': weight}, inplace=False)
            instance.flavor = None
            instance.save(assets / f'PlusJakartaSans-{weight}.ttf')
        break
    license_text = re.search(r'<!--(.*?)-->', html, re.S).group(1).strip()
    (assets / 'OFL.txt').write_text(license_text, encoding='utf-8')
    if args.korean_font:
        font = TTFont(args.korean_font)
        options = subset.Options()
        options.name_IDs = ['*']
        options.name_legacy = True
        options.name_languages = ['*']
        korean = subset.Subsetter(options=options)
        korean.populate(unicodes=list(range(0x20, 0x7f)) + list(range(0x1100, 0x1200))
            + list(range(0x3000, 0x3040)) + list(range(0x3130, 0x3190)) + list(range(0xac00, 0xd7a4)))
        korean.subset(font)
        for weight in [400, 600, 700, 800]:
            instantiateVariableFont(font, {'wght': weight}, inplace=False).save(assets / f'NotoSansKR-{weight}.ttf')
        ofl = args.korean_font.with_name('OFL.txt')
        if not ofl.exists():
            ofl = args.korean_font.with_name('NotoSansKR-OFL.txt')
        (assets / 'NotoSansKR-OFL.txt').write_bytes(ofl.read_bytes())
    # Preserve paths exactly, including all the category and tab icons.
    logic = re.findall(r'<script[^>]*>(.*?)</script>', template, re.S)[-1]
    tabs = re.findall(r"\['[^']+\.dc\.html', '([^']+)', '([^']+)'\]", logic)
    paths = {f'nav{label}': path for label, path in tabs}
    categories = re.findall(r"\{ en: '([^']+)', tint: '[^']+', ink: '[^']+', d: '([^']+)' \}", logic)
    paths.update({name: path for name, path in categories})
    steps = re.search(r'const STEP_ICONS = \[(.*?)\];', logic, re.S).group(1)
    paths.update(dict(zip(['word', 'sign', 'sentence', 'dialogue'], re.findall(r"'([^']+)'", steps))))
    for key, path in {
        'globe': 'M3 12a9 9 0 1 0 18 0a9 9 0 1 0-18 0M3 12h18M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18',
        'phone': 'M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z',
        'play': 'M8 5v14l11-7z', 'left': 'm15 6-6 6 6 6', 'right': 'm9 6 6 6-6 6',
        'arrow': 'M5 12h14m-6-6 6 6-6 6', 'check': 'm5 12 5 5 9-10',
        'review': 'M20 11a8 8 0 1 0-2.3 5.7M20 4v7h-7',
        'swap': 'M7 4 3 8l4 4M3 8h14M17 12l4 4-4 4M21 16H7',
        'clock': 'M3 12a9 9 0 1 0 18 0a9 9 0 1 0-18 0M12 7v5l3 2',
        'audio': 'M11 5 6 9H3v6h3l5 4zM15.5 8.5a5 5 0 0 1 0 7M18.5 5.5a9 9 0 0 1 0 13',
        'slow': 'M4 14c0-4 3-7 7-7s7 3 7 7H4zM4 14v4M18 14v4M18 11h3v4h-3M8 7V4M13 7V4',
        'close': 'M6 6l12 12M18 6 6 18', 'search': 'M10.5 3a7.5 7.5 0 1 0 0 15a7.5 7.5 0 1 0 0-15M16 16l5 5',
        'down': 'm6 9 6 6 6-6', 'bookmark': 'M6 3h12v18l-6-4-6 4z',
        'translate': 'M4 5h8M8 3v2M6 5c0 4 3 7 6 8M10 5c0 4-3 7-6 8M13 21l4-9 4 9M14.5 18h5',
        'mic': 'M9 5a3 3 0 0 1 6 0v7a3 3 0 0 1-6 0zM5 10v2a7 7 0 0 0 14 0v-2M12 19v3M8 22h8',
        'copy': 'M8 8h12v13H8zM16 8V3H3v14h5', 'send': 'M22 2 9 15M22 2l-8 20-5-7-7-5z',
        'flag': 'M5 21V4M5 4h11l-2 4 2 4H5',
        'person': 'M8 8a4 4 0 1 0 8 0a4 4 0 1 0-8 0M4 21a8 8 0 0 1 16 0',
        'scan': 'M3 9V3h6M15 3h6v6M21 15v6h-6M9 21H3v-6M7 12h10',
    }.items():
        paths[key] = path
    dart = '// Generated from the supplied HTML by tool/import_reference_assets.py.\nconst referencePaths = <String, String>{\n'
    dart += ''.join(f'  {json.dumps(k, ensure_ascii=False)}: {json.dumps(v)},\n' for k, v in paths.items())
    dart += '};\n'
    (APP / 'lib' / 'reference').mkdir(exist_ok=True)
    (APP / 'lib' / 'reference' / 'reference_assets.dart').write_text(dart, encoding='utf-8')
    (assets / 'source.json').write_text(json.dumps({
        'source': SOURCE.name, 'sha256': hashlib.sha256(source).hexdigest(),
        'font': 'Plus Jakarta Sans', 'fontWeights': [400, 600, 700, 800],
        'koreanFont': 'Noto Sans KR · Korean and Latin subset',
        'koreanFontSource': 'https://github.com/google/fonts/tree/main/ofl/notosanskr',
    }, ensure_ascii=False, indent=2), encoding='utf-8')
    assert SOURCE.read_bytes() == source
    print(f'Imported {len(paths)} icon paths and four font weights. Source unchanged.')


if __name__ == '__main__':
    main()
