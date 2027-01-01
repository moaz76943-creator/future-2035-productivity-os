#!/usr/bin/env python3
"""Integrity checks check_l10n could not see (2027-01-01 adversarial audit).

Four blind spots, each found live in the corpus or proven by mutation:

* Duplicate JSON keys in an ARB file. json.loads keeps the last value and
  says nothing, so a translator's earlier line can vanish silently.
* Wrong-script contamination: one Arabic letter inside a Georgian word
  (app_ka.arb flashcardsTagAdded) passed every gate, because no gate knew
  which writing system a locale is supposed to use. languages.json does.
* Stale same_as_english.json records: 19 entries named keys that were
  deleted or had since been translated, so the allow-list no longer
  described the corpus it was excusing.
* A stale checked-in lib/l10n/gen: 172 template keys and 10 of the 81
  locales were missing from the generated Dart while lib/ code already
  called those keys, so the tree did not analyze until somebody ran
  flutter gen-l10n. CI regenerates before it checks, which hid the rot;
  this guard makes the local gate say it out loud instead.

Latin script is allowed everywhere (brand names, URLs, loanwords); the
guard only rejects a *different* non-Latin script than the locale's own,
plus Arabic presentation forms and the scripts of languages this app
does not ship (Hebrew, Syriac, Ethiopic) anywhere.
"""
import collections
import json
import pathlib
import re

# Unicode block ranges per ISO 15924 script code used in languages.json,
# plus the banned scripts. The danda (U+0964/U+0965) is shared Indic
# punctuation and belongs to no single script here.
_RANGES = [
    ('Hebr', 0x0590, 0x05FF), ('Syrc', 0x0700, 0x074F),
    ('Arab', 0x0600, 0x06FF), ('Arab', 0x0750, 0x077F), ('Arab', 0x08A0, 0x08FF),
    ('ArabPres', 0xFB50, 0xFDFF), ('ArabPres', 0xFE70, 0xFEFF),
    ('Cyrl', 0x0400, 0x04FF), ('Grek', 0x0370, 0x03FF),
    ('Armn', 0x0530, 0x058F), ('Geor', 0x10A0, 0x10FF),
    ('Deva', 0x0900, 0x097F), ('Beng', 0x0980, 0x09FF),
    ('Taml', 0x0B80, 0x0BFF), ('Telu', 0x0C00, 0x0C7F),
    ('Knda', 0x0C80, 0x0CFF), ('Mlym', 0x0D00, 0x0D7F),
    ('Gujr', 0x0A80, 0x0AFF), ('Guru', 0x0A00, 0x0A7F),
    ('Sinh', 0x0D80, 0x0DFF), ('Thai', 0x0E00, 0x0E7F),
    ('Kore', 0xAC00, 0xD7AF), ('Hira', 0x3040, 0x309F), ('Kata', 0x30A0, 0x30FF),
    ('Han', 0x4E00, 0x9FFF), ('Ethi', 0x1200, 0x137F),
]
_ALLOWED = {
    'Arab': {'Arab'}, 'Cyrl': {'Cyrl'}, 'Grek': {'Grek'}, 'Armn': {'Armn'},
    'Geor': {'Geor'}, 'Deva': {'Deva'}, 'Beng': {'Beng'}, 'Taml': {'Taml'},
    'Telu': {'Telu'}, 'Knda': {'Knda'}, 'Mlym': {'Mlym'}, 'Gujr': {'Gujr'},
    'Guru': {'Guru'}, 'Sinh': {'Sinh'}, 'Thai': {'Thai'},
    'Kore': {'Kore', 'Han'}, 'Jpan': {'Hira', 'Kata', 'Han'},
    'Hans': {'Han'}, 'Hant': {'Han'}, 'Latn': set(),
}


def _script_of(ch):
    o = ord(ch)
    if o in (0x0964, 0x0965):
        return None
    for name, lo, hi in _RANGES:
        if lo <= o <= hi:
            return name
    return None


def duplicate_keys(raw_text):
    """Keys that appear more than once at the top level of an ARB document."""
    dupes = []

    def hook(pairs):
        seen = collections.Counter(k for k, _ in pairs)
        dupes.extend(k for k, n in seen.items() if n > 1)
        return dict(pairs)

    json.loads(raw_text, object_pairs_hook=hook)
    return sorted(set(dupes))


def wrong_script(loc, script, key, value):
    """Errors for characters from a script this locale does not write."""
    allowed = _ALLOWED.get(script)
    if allowed is None:
        return [f'{loc}: languages.json script {script!r} is unknown to '
                f'tool/l10n_integrity.py: teach it the ranges first']
    errors = []
    wrong = collections.Counter()
    for ch in value:
        found = _script_of(ch)
        if found and found not in allowed:
            wrong[found] += 1
    for found, n in sorted(wrong.items()):
        errors.append(f'app_{loc}.arb:{key}: {n} {found} character(s) in a '
                      f'{script} string: {value[:60]!r}')
    # Uzbek writes its tutuq belgisi as U+02BB (oʻ, gʻ, maʻlumot); the
    # look-alike U+02BC crept into 63 places and splits search and sorting.
    if loc == 'uz' and 'ʼ' in value:
        errors.append(f'app_uz.arb:{key}: U+02BC where Uzbek orthography '
                      f'uses U+02BB: {value[:60]!r}')
    return errors


def stale_same_as_english(root, english, arbs):
    """Allow-list records that no longer describe the corpus."""
    path = pathlib.Path(root) / 'lib' / 'l10n' / 'same_as_english.json'
    if not path.exists():
        return []
    errors = []
    allow = json.loads(path.read_text(encoding='utf-8'))
    for loc, keys in sorted(allow.items()):
        if loc not in arbs:
            errors.append(f'same_as_english.json: {loc} has no ARB file')
            continue
        for key in keys:
            if key not in english:
                errors.append(f'same_as_english.json: {loc}:{key} is not a '
                              f'template key any more: remove the record')
            elif arbs[loc].get(key) != english[key]:
                errors.append(f'same_as_english.json: {loc}:{key} is translated '
                              f'now, so the record excuses nothing: remove it')
    return errors


def gen_staleness(root, template_keys, codes):
    """Checked-in generated Dart vs the ARB corpus it claims to mirror."""
    gen = pathlib.Path(root) / 'lib' / 'l10n' / 'gen' / 'app_localizations.dart'
    if not gen.exists():
        return ['lib/l10n/gen/app_localizations.dart missing: run flutter gen-l10n']
    src = gen.read_text(encoding='utf-8')
    members = set(re.findall(r'String (?:get )?([a-zA-Z][a-zA-Z0-9]*)\s*(?:\(|;)', src))
    errors = []
    missing = sorted(set(template_keys) - members)
    if missing:
        errors.append(
            f'lib/l10n/gen is stale: {len(missing)} template key(s) have no '
            f'generated member (first: {", ".join(missing[:5])}): '
            f'run flutter gen-l10n and commit lib/l10n/gen')
    extra = sorted(members - set(template_keys) - {'localeName'})
    if extra:
        errors.append(
            f'lib/l10n/gen is stale: {len(extra)} generated member(s) have no '
            f'template key (first: {", ".join(extra[:5])}): '
            f'run flutter gen-l10n and commit lib/l10n/gen')
    block = src.split('static const List<Locale> supportedLocales', 1)
    have = set()
    if len(block) == 2:
        for args in re.findall(r'Locale(?:\.fromSubtags)?\(([^)]*)\)',
                               block[1].split('];', 1)[0]):
            lang = re.search(r"languageCode: '([^']+)'", args)
            if lang:
                script = re.search(r"scriptCode: '([^']+)'", args)
                country = re.search(r"countryCode: '([^']+)'", args)
                parts = [lang.group(1)]
                if script:
                    parts.append(script.group(1))
                elif country:
                    parts.append(country.group(1))
                have.add('_'.join(parts))
            else:
                have.add('_'.join(re.findall(r"'([^']+)'", args)))
    want = set(codes)
    if have != want:
        errors.append(
            f'lib/l10n/gen supportedLocales is stale: {len(have)} locale(s) '
            f'against {len(want)} in languages.json '
            f'(missing: {", ".join(sorted(want - have)[:12]) or "none"}; '
            f'extra: {", ".join(sorted(have - want)[:12]) or "none"}): '
            f'run flutter gen-l10n and commit lib/l10n/gen')
    return errors
