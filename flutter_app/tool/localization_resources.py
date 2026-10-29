"""Shared, strict resource validation for the existing TSV -> Flutter ARB pipeline."""
import json
import re


def placeholders(value):
    # Include ICU selectors even when branches use literals or #, not {p0}.
    return {'{' + name + '}' for name in re.findall(r'\{(p\d+)(?=\s*[,}])', value)}


def plural_arguments(value):
    return set(re.findall(r'\{(p\d+)\s*,\s*plural\s*,', value))


def validated_translation(key, english, translated, missing=None, locale=''):
    if not translated or not translated.strip():
        if missing is not None:
            missing.append({'locale': locale, 'key': key})
        return english
    # Two legacy English captions inject the noun's English plural form as p1.
    # Other languages express the noun themselves; only this grammar-only value
    # may be omitted. Counts (p0) and all other semantic parameters are required.
    optional = {'m309': {'{p1}'}, 'm349': {'{p1}'}}.get(key, set())
    expected, actual = placeholders(english), placeholders(translated)
    if not actual.issubset(expected) or not (expected - optional).issubset(actual):
        raise ValueError(f'{locale}/{key}: placeholder mismatch')
    return translated.replace('\\n', '\n')


def read_tsv(path, columns):
    result = {}
    for number, row in enumerate(path.read_text(encoding='utf-8-sig').splitlines(), 1):
        if not row.strip() or row.startswith('#'):
            continue
        key, *values = row.split('|')
        if len(values) != columns or key in result:
            raise ValueError(f'{path.name}:{number}: duplicate key or wrong column count: {key}')
        result[key] = values
    return result


def read_json(path):
    def unique(pairs):
        result = {}
        for key, value in pairs:
            if key in result:
                raise ValueError(f'{path.name}: duplicate key: {key}')
            result[key] = value
        return result
    return json.loads(path.read_text(encoding='utf-8-sig'), object_pairs_hook=unique)


def content_key(ident, field):
    # IDs are the authority; English spelling changes never change this key.
    return 'content_' + re.sub(r'[^A-Za-z0-9_]', '_', ident) + '_' + field
