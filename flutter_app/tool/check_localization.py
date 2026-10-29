"""Audit English authority, six locales, placeholders, duplicate and possibly unused keys."""
import argparse
import json
import re
from pathlib import Path
from localization_resources import read_json, read_tsv, validated_translation, content_key
from localization_inventory import strings

ROOT = Path(__file__).resolve().parents[1]
LOCALES = {'en': 'en', 'ko-KR': 'ko_KR', 'zh-CN': 'zh_Hans_CN',
           'ja-JP': 'ja_JP', 'zh-TW': 'zh_Hant_TW', 'zh-HK': 'zh_Hant_HK'}


def audit():
    files = {locale: read_json(ROOT / f'lib/l10n/app_{name}.arb') for locale, name in LOCALES.items()}
    english = {k: v for k, v in files['en'].items() if not k.startswith('@')}
    report = {'englishKeys': len(english), 'errors': [], 'locales': {}, 'duplicateKeys': []}
    for locale, resource in files.items():
        actual = {k for k in resource if not k.startswith('@')}
        missing, extra = sorted(english.keys() - actual), sorted(actual - english.keys())
        report['locales'][locale] = {'keys': len(actual), 'missing': missing, 'extra': extra}
        if missing or extra:
            report['errors'].append(f'{locale}: missing/extra keys')
        for key in actual & english.keys():
            try:
                if not isinstance(resource[key], str) or not resource[key].strip():
                    raise ValueError(f'{locale}/{key}: empty/non-string resource')
                validated_translation(key, english[key], resource[key], locale=locale)
            except ValueError as error:
                report['errors'].append(str(error))
    # Validate authoritative input files too. Generated English fallbacks must
    # never conceal incomplete source TSVs from development audit.
    for name, columns in [('translations.tsv', 3), ('settings_messages.tsv', 4),
                          ('conversation_messages.tsv', 4), ('travel_messages.tsv', 4),
                          ('reference_messages.tsv', 4),
                          ('traditional_zh.tsv', 2)]:
        read_tsv(ROOT / 'tool' / name, columns)
    generation = read_json(ROOT / 'tool/localization_generation_report.json')
    report['sourceFallbacks'] = generation['fallbacks']
    if generation['fallbacks']:
        report['errors'].append('Source translations missing; generated English fallback is active')
    content = read_json(ROOT / 'tool/content_localization.json')['items']
    report['contentIds'] = len(content)
    report['contentFields'] = sum(len(fields) for fields in content.values())
    for ident, fields in content.items():
        for field, source in fields.items():
            key = content_key(ident, field)
            if english.get(key) != source:
                report['errors'].append(f'Content English mismatch: {ident}/{field}')
    source = '\n'.join(p.read_text(encoding='utf-8-sig') for p in (ROOT / 'lib').rglob('*.dart')
                       if 'l10n' not in p.relative_to(ROOT / 'lib').parts)
    literals = {s for _, _, s in strings(source)}
    direct_ui = re.findall(r'\bLText\(\s*[\'\"]([^\'\"\n$]+)[\'\"]', source)
    report['unregisteredUiLiterals'] = sorted({s for s in direct_ui
        if re.search(r'[A-Za-z]', s) and s not in english.values()
        and not any(token in s for token in ['https://', 'http://', 'ganpan.', 'KOREAN, AROUND YOU'])})
    if report['unregisteredUiLiterals']:
        report['errors'].append('Static UI literals missing from English resources')
    # Conservative: runtime legacy templates and quiz options can be assembled.
    # Report candidates, never delete them or pretend this is runtime coverage.
    report['possiblyUnusedKeys'] = [k for k, value in english.items()
        if not k.startswith('content_') and not re.search(r'\b'+re.escape(k)+r'\b', source)
        and value not in literals and '{p' not in value]
    report['unusedPolicy'] = 'Static candidates only; legacy dynamic templates/options require review before removal.'
    report['regionalDifferenceKeys'] = [k for k in english if files['zh-TW'].get(k) != files['zh-HK'].get(k)]
    report['review'] = {'nativeSpeakerVerified': False,
        'scope': 'TW/HK: converted traditional seed + edited regional terminology. All regional copy still needs native review; inherited CN/JA/KO translations are not newly certified.'}
    return report


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--report', type=Path)
    args = parser.parse_args()
    result = audit()
    if args.report:
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(json.dumps(result, ensure_ascii=False, indent=2)+'\n', encoding='utf8')
    print(f"English keys {result['englishKeys']}; locales {len(LOCALES)}; errors {len(result['errors'])}; "
          f"fallbacks {len(result['sourceFallbacks'])}; unused candidates {len(result['possiblyUnusedKeys'])}")
    for error in result['errors']:
        print(error)
    raise SystemExit(1 if result['errors'] else 0)
