#!/usr/bin/env python3
"""Localization quality gate. Exit code 1 on any error.

Checks every lib/l10n/app_*.arb against the English template:
  * valid JSON, @@locale matches file name
  * no missing and no extra keys
  * identical placeholder sets
  * ICU plural/select syntax balanced, required 'other' branch present
  * plural branches only use categories valid for the locale
  * no non-Western digits (Arabic-Indic, Persian, Devanagari)
  * no empty values; values not identical to English unless allow-listed
  * language list uses no flag emoji (regional indicator symbols)
  * every ARB language is in lib/l10n/languages.json (and the other way round)
    with plural rules, a date locale intl knows and a writing system that agrees
    with the right-to-left list (tool/gen_languages.py), and its own Android
    res/values-<code>/ copy of every *_strings.xml with the same names
  * a language intl has no plural rules for always takes 'other', so its
    plurals must spell out =1 wherever the language has a 'one' form
  * =0/=1/=2 never sit next to zero/one/two: Flutter merges them and drops the first
  * no unused keys: every message is referenced from lib/ (a dead string is
    work for every translator and every future language)
  * no literal escape or markup reaching the reader as text: a decoded value
    holding the two characters \\ and n, &amp;, %s, <b> or ** is a defect,
    never a style, and note templates are the only markdown in the app
  * every brace belongs to a real placeholder or ICU construct whose kind,
    argument and (for select) branch names match English, so a translated
    branch name cannot silently fall through to 'other'
  * no control characters, and no space at either end beyond the two the
    English text itself intends
  * no duplicate JSON keys, no character from a writing system the locale
    does not use, no stale same_as_english.json record, and the checked-in
    lib/l10n/gen mirrors the template keys and all 81 locales
    (tool/l10n_integrity.py)

What needs a reader rather than a rule is printed as REVIEW and does not
fail the gate: gendered parentheses and slashes, a backslash that is not
an escape, a line count that left English, an empty ICU branch.
"""
import collections, json, re, sys, pathlib, unicodedata

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from gen_languages import problems  # noqa: E402
from l10n_common import (PLURAL_CATS, android_folder, android_strings, base_code, languages,  # noqa: E402
                         load_arb, load_manifest, overlays, support_data)
from l10n_integrity import duplicate_keys, gen_staleness, stale_same_as_english, wrong_script  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parent.parent
L10N = ROOT / 'lib' / 'l10n'
REQUIRED = languages()
SCRIPTS = {row['code']: row['script'] for row in load_manifest()}
OVERLAYS = overlays()
INTL_PLURALS = set(support_data()['intl_plurals'])
# Keys that may legitimately equal English in some locales.
SAME_OK = {'appName', 'percentValue', 'taskSubtaskProgress', 'durationHours', 'durationMinutes',
           'durationHoursMinutes', 'settingsMinutesValue', 'focusModePomodoro', 'statSessionsDetail',
           'dashFocusOfTarget', 'reviewProgress', 'goalProgressOf', 'intervalMinutes', 'habitCountToday',
           'notifEventBody', 'weekdaysShort', 'focusPlanTotal', 'flashcardsAudio', 'soundsNature', 'speechSeconds', 'flashcardsImage',
           'templateFieldPlural',
           # Hijri month names are proper nouns (same spelling in several languages).
           *(f'hijriMonth{i}' for i in range(1, 13)),
           # Country names used as prayer-method names.
           'prayerMethodKuwait', 'prayerMethodQatar', 'prayerMethodFrance',
           # Pure placeholder/format strings: nothing to translate.
           'analyticsBarValue', 'assistantTimeRange', 'calendarTimeRange', 'calendarWeekRange',
           'goalsAmountWithUnit', 'notesTagFilter', 'notesUpdatedAt', 'calendarDaySemantics',
           'calendarEventSemantics', 'focusHistoryItem', 'goalsCardSemantics',
           # Words that are spelled the same in some target languages (es "Color", fr "Notes").
           'calendarEventColor', 'habitsColor', 'notesNotebookColor', 'projectLinkedNotes',
           'repeatCountLabel', 'calendarAgenda', 'guardWeekPaused', 'wordsOriginal'}
BAD_DIGITS = re.compile('[\u0660-\u0669\u06F0-\u06F9\u0966-\u096F\u09E6-\u09EF\u0A66-\u0A6F\u0AE6-\u0AEF\u0BE6-\u0BEF\u0C66-\u0C6F\u0CE6-\u0CEF\u0D66-\u0D6F\u0E50-\u0E59\u0ED0-\u0ED9\u1040-\u1049\u17E0-\u17E9\uFF10-\uFF19]')
FLAG = re.compile('[\U0001F1E6-\U0001F1FF]')

# A value here has already been through json.loads, so a backslash in it is a
# backslash the reader sees. JSON's own escaping never survives that far, and
# a real line break arrives as one newline character, not as \ and n. Two
# Vietnamese share texts shipped the two characters until 2026-12-19, because
# tool/l10n_lines.py unescapes \n on import and nothing else, and a hand edit
# skips even that.
ESCAPE = re.compile(r'\\(?:[ntrbfv0"\'\\/]|u(?:[0-9A-Fa-f]{4}|\{[0-9A-Fa-f]+\})|x[0-9A-Fa-f]{2})')
ENTITY = re.compile(r'&(?:#\d+|#x[0-9A-Fa-f]+|amp|lt|gt|quot|apos|nbsp);')
# Format syntax from another stack. ARB has {name} and nothing else, so %s and
# $name can only be a paste that never gets substituted. A price keeps working:
# $5 is a digit, not a name.
FOREIGN_FORMAT = re.compile(r'%(?:\d+\$)?[sdf@]|\$\{?[A-Za-z_]\w*')
HTML = re.compile(r'</?(?:b|i|u|s|br|p|div|span|strong|em|a|ul|ol|li|h[1-6]|code|pre|small|sup|sub|font|img|hr)(?:\s[^>]*)?/?>', re.I)
MARKDOWN = re.compile(r'\*\*|__|`|\]\(|(?:^|\n)[ \t]{0,3}(?:#{1,6} |[-*] \[[ xX]\]|> )')
# Note templates are note markdown the reader edits (note_templates.dart says
# so), and they are the whole of it. '#{tag}' and a quoted "- [ ]" mid-sentence
# do not match the pattern above, so they need no entry.
MARKDOWN_KEYS = {'tplLectureBody', 'tplBookBody', 'tplJournalBody', 'tplWeekBody'}
# Exact records a person has read and accepted, as (locale, key, fragment).
# Never widen this to a pattern: the next defect of the same shape is the one
# the guard exists for. Nothing needs an escape or a tag today; the entries
# below are Korean labels that put a unit or "(optional)" straight after the
# noun, which is how Korean writes them and not a gendered parenthesis.
LITERAL_OK = {
    ('ko', 'taskEstimateMinutes', '시간(분)'), ('ko', 'goalLogNote', '메모(선택)'),
    ('ko', 'chartFocusByDay', '시간(분)'), ('ko', 'goalsDeadline', '기한(선택)'),
    ('ko', 'goalsDescription', '설명(선택)'), ('ko', 'studyGoalTitle', '목표(카드)'),
    ('ko', 'prayerMethodIsna', '협회(ISNA)'), ('ko', 'flashSortManual', '순서(끌기)'),
    ('ko', 'readingTitleHint', '제목(선택)'),
}
# One word carrying two endings: завершил(а), Zdobyłem(-łam), dosegel/-a,
# završio/la. Hungarian a(z) and Korean 이(가) have the same shape and are a
# convention some software accepts, which is why this is REVIEW and not error.
TWO_ENDINGS = re.compile(r'[^\W\d_]+\(-?[^\W\d_]{1,4}\)|[^\W\d_]{3,}/-[^\W\d_]{1,4}'
                         r'|[^\W\d_]{4,}/[^\W\d_]{1,3}(?![^\W\d_/])')
URL = re.compile(r'https?://\S+')
# Zero-width joiner and non-joiner carry meaning in Persian and the Indic
# scripts here, and the right-to-left mark is deliberate in three Arabic
# strings. Everything else invisible is either broken or unexplained.
JOINERS = '\u200c\u200d\u200e\u200f'
BROKEN = '\u202a\u202b\u202c\u202d\u202e\ufeff\u00ad\ufffd'

def placeholders(text):
    """Top-level {name} and ICU argument names."""
    names = set()
    depth = 0
    i = 0
    while i < len(text):
        c = text[i]
        if c == '{':
            if depth == 0 or (depth % 2 == 0):
                m = re.match(r'\{\s*([A-Za-z_][A-Za-z0-9_]*)\s*(,|\})', text[i:])
                if m:
                    names.add(m.group(1))
            depth += 1
        elif c == '}':
            depth -= 1
        i += 1
    return names

def balanced(text):
    d = 0
    for c in text:
        if c == '{': d += 1
        elif c == '}':
            d -= 1
            if d < 0: return False
    return d == 0

def plural_cats(text):
    cats = []
    for m in re.finditer(r'\{\s*\w+\s*,\s*plural\s*,', text):
        # scan branches
        i = m.end(); depth = 1; buf = ''
        while i < len(text) and depth > 0:
            c = text[i]
            if c == '{':
                if depth == 1:
                    cats.append(buf.strip()); buf = ''
                depth += 1
            elif c == '}':
                depth -= 1
            elif depth == 1:
                buf += c
            i += 1
    return cats

def icu(text):
    """Every ICU construct in [text], or the reason its braces do not parse.

    Returns (constructs, problem), where a construct is (kind, argument,
    [branch names], [branch texts]). placeholders() above cannot see a brace
    that holds no Latin name, so "{count} {عدد}" and a value that invents
    braces English never had both used to pass.
    """
    constructs, pos = [], 0

    def fail(why):
        raise ValueError(f'{why} at {text[max(0, pos - 12):pos + 12]!r}')

    def take(pattern, why):
        nonlocal pos
        m = re.match(r'\s*' + pattern, text[pos:])
        if not m:
            fail(why)
        pos += m.end()
        return m.group(1) if m.groups() else None

    def message(nested):
        nonlocal pos
        start = pos
        while pos < len(text):
            c = text[pos]
            if c == '}':
                if not nested:
                    fail("'}' with no '{' before it")
                return text[start:pos]
            if c != '{':
                pos += 1
                continue
            pos += 1
            arg = take(r'([A-Za-z_][A-Za-z0-9_]*)', 'a brace that holds no argument name')
            if re.match(r'\s*\}', text[pos:]):
                take(r'\}', 'placeholder')
                continue
            take(r',', 'a brace that is neither a placeholder nor an ICU construct')
            kind = take(r'(plural|select)\b', 'an ICU kind that is not plural or select')
            take(r',', f'{kind} without branches')
            names, bodies = [], []
            while not re.match(r'\s*\}', text[pos:]):
                if pos >= len(text):
                    fail(f'{kind} that never closes')
                names.append(take(r'(=\d+|[A-Za-z_][A-Za-z0-9_]*)', f'a {kind} branch with no name'))
                take(r'\{', f'a {kind} branch with no text')
                bodies.append(message(True))
                take(r'\}', f'a {kind} branch that never closes')
            take(r'\}', f'{kind} that never closes')
            if not names:
                fail(f'{kind} with no branches')
            constructs.append((kind, arg, names, bodies))
        if nested:
            fail("a '{' that never closes")
        return text[start:pos]

    try:
        message(False)
    except ValueError as e:
        return [], str(e)
    return constructs, None

def literal_checks(loc, key, value, english, english_icu):
    """(errors, reviews) for what the reader would literally see in [value]."""
    errors, reviews = [], []

    def hits(pattern, text=value):
        return [m.group(0) for m in pattern.finditer(text)
                if (loc, key, m.group(0).strip()) not in LITERAL_OK]

    for found, why in ((hits(ESCAPE), 'a literal escape the reader sees as text: write the character itself'),
                       (hits(ENTITY), 'an HTML entity nothing here decodes'),
                       (hits(FOREIGN_FORMAT), 'format syntax ARB does not substitute: ARB has {name} only'),
                       (hits(HTML), 'an HTML tag no widget here renders')):
        if found:
            errors.append(f'{sorted(set(found))} is {why}')
    if key not in MARKDOWN_KEYS and (found := hits(MARKDOWN)):
        errors.append(f'{sorted(set(f.strip() for f in found))} is markdown outside a note template')
    if '\\' in ESCAPE.sub('', value):
        reviews.append('a backslash that is not an escape: a path the reader needs, or a paste?')
    for c in sorted(set(value)):
        cat = unicodedata.category(c)
        if c == '\n' or c in JOINERS:
            continue
        if cat in ('Cc', 'Cs') or c in BROKEN:
            errors.append(f'U+{ord(c):04X} {unicodedata.name(c, "unnamed")} in a string a reader sees')
        elif cat in ('Cf', 'Co'):
            reviews.append(f'U+{ord(c):04X} {unicodedata.name(c, "unnamed")}: invisible, and not a joiner this app uses')
    # The two spaces English intends, which tool/audit/scanners.py also knows:
    # a list separator carries its own trailing space where the language wants
    # one (ja and zh do not), and a note template ends the way English ends.
    intended = (key == 'habitsListSeparator' and value.endswith(' ') and not value.endswith('  ')) or \
        (key in MARKDOWN_KEYS and value[len(value.rstrip()):] == english[len(english.rstrip()):])
    if value != value.lstrip() or (value != value.rstrip() and not intended):
        errors.append('space at one end of the string, where English has none to copy')
    if '  ' in value:
        reviews.append('a double space')
    if value.count('\n') != english.count('\n'):
        reviews.append(f"{value.count(chr(10))} line break(s) where English has {english.count(chr(10))}")
    if found := hits(TWO_ENDINGS, URL.sub(' ', value)):
        reviews.append(f'{sorted(set(found))} carries two endings in one word: '
                       'say it without guessing who is reading, or accept the record in LITERAL_OK')
    constructs, problem = icu(value)
    if problem:
        errors.append(f'braces do not parse: {problem}')
        return errors, reviews
    mine = collections.Counter((kind, arg) for kind, arg, _, _ in constructs)
    theirs = collections.Counter((kind, arg) for kind, arg, _, _ in english_icu)
    if mine != theirs:
        errors.append(f'ICU constructs {sorted(mine.elements())} != English {sorted(theirs.elements())}')
    # A select branch name is a code the app passes in, not a word. Translate
    # 'spark' and the icon quietly becomes the 'other' one in that language.
    want = sorted((arg, tuple(sorted(n))) for k, arg, n, _ in english_icu if k == 'select')
    have = sorted((arg, tuple(sorted(n))) for k, arg, n, _ in constructs if k == 'select')
    if want != have:
        errors.append(f'select branches {have} != English {want}: branch names are codes, not words')
    for kind, arg, names, bodies in constructs:
        if len(names) != len(set(names)):
            errors.append(f'{kind} on {arg} repeats a branch in {names}, and only one of them can win')
        if any(not b.strip() for b in bodies):
            reviews.append(f'{kind} on {arg} has a branch with no words in it')
    return errors, reviews

def same_ok(loc):
    """Per-language texts that are rightly the same as English (lib/l10n/same_as_english.json)."""
    p = ROOT / 'lib' / 'l10n' / 'same_as_english.json'
    if not p.exists():
        return set()
    return set(json.loads(p.read_text(encoding='utf-8')).get(loc, []))

def project_checks(keys, english=None, arbs=None):
    """Everything outside the ARB files that a language needs."""
    errors = []
    langs = set(REQUIRED)
    errors += problems(load_manifest())
    base = android_strings('values')
    for c in sorted(langs - {'en'} - set(OVERLAYS)):  # a variant may use its base's
        got = android_strings(android_folder(c))
        for f, names in base.items():
            if f not in got:
                errors.append(f'android res/{android_folder(c)}/{f} missing (copy values/{f} and translate)')
            elif set(got[f]) != set(names):
                errors.append(f'android res/{android_folder(c)}/{f}: names differ from values/{f}')
    src = '\n'.join(
        p.read_text(encoding='utf-8') for p in (ROOT / 'lib').rglob('*.dart')
        if '/l10n/gen/' not in p.as_posix() and not p.name.endswith('.g.dart'))
    used = set(re.findall(r'\b[a-z][A-Za-z0-9]*\b', src))
    for k in keys:
        if k not in used:
            errors.append(f'unused key {k}: remove it with python3 tool/l10n_remove_keys.py {k}')
    errors += gen_staleness(ROOT, keys, REQUIRED)
    if english is not None and arbs is not None:
        errors += stale_same_as_english(ROOT, english, arbs)
    return errors

def denominator(counts, overlays, template_keys):
    """The corpus size, said honestly: full files plus deltas, never a product.

    This gate used to print "81 locales x 1626 keys", which is two true
    facts joined into a false multiplication. Ten of the files are regional
    deltas that hold only their differences and inherit the rest in the
    generated Dart, and this same gate fails a delta value that equals its
    base, so 81 complete files cannot exist here by design. Every report
    that copied the line inherited the lie. The numbers below are counted
    from the files this run actually read, so a delta that grows or a full
    file that stops being full changes the sentence instead of hiding in it.
    """
    deltas = {loc: n for loc, n in sorted(counts.items()) if loc in overlays}
    full = {loc: n for loc, n in counts.items() if loc not in overlays}
    stored, inherited = sum(counts.values()), sum(template_keys - n for n in deltas.values())
    if set(full.values()) == {template_keys}:
        head = f"{len(full)} full x {template_keys:,} template keys"
    else:
        head = (f"{len(full)} full holding {sum(full.values()):,} values against "
                f"{template_keys:,} template keys (they are not all complete)")
    if deltas:
        head += (f" + {len(deltas)} deltas holding {sum(deltas.values()):,} differing values "
                 f"({', '.join(f'{loc} {n}' for loc, n in deltas.items())})")
    return (f"{len(counts)} files = {head}; {stored:,} stored values, "
            f"{inherited:,} inherited from bases, {stored + inherited:,} visible to readers. "
            f"Not {len(counts)} x {template_keys:,}.")

def main():
    errors, reviews, counts, arbs = [], [], {}, {}
    en = json.loads((L10N / 'app_en.arb').read_text(encoding='utf-8'))
    keys = [k for k in en if not k.startswith('@')]
    english_icu = {k: icu(en[k])[0] if isinstance(en[k], str) else [] for k in keys}
    present = {p.stem[4:]: p for p in L10N.glob('app_*.arb')}
    for loc in REQUIRED:
        if loc not in present:
            errors.append(f'missing locale file app_{loc}.arb')
    for loc, path in sorted(present.items()):
        try:
            raw = path.read_text(encoding='utf-8')
            data = json.loads(raw)
            for dup in duplicate_keys(raw):
                errors.append(f'{path.name}: duplicate JSON key {dup}: json.loads keeps only the last value')
        except Exception as e:
            errors.append(f'{path.name}: invalid JSON: {e}'); continue
        arbs[loc] = data
        if data.get('@@locale') != loc:
            errors.append(f'{path.name}: @@locale must be "{loc}"')
        vals = {k: v for k, v in data.items() if not k.startswith('@')}
        counts[loc] = len(vals)
        base = load_arb(OVERLAYS[loc]) if loc in OVERLAYS else None
        for k in keys:
            if k not in vals:
                if base is None:
                    errors.append(f'{path.name}: missing key {k}')
                continue
            v = vals[k]; ev = en[k]
            if base is not None and v == base.get(k):
                errors.append(f'{path.name}:{k}: same as {OVERLAYS[loc]}: remove it (a variant holds only differences)')
            if not isinstance(v, str) or not v.strip():
                errors.append(f'{path.name}:{k}: empty value'); continue
            if not balanced(v):
                errors.append(f'{path.name}:{k}: unbalanced braces')
            if placeholders(v) != placeholders(ev):
                errors.append(f'{path.name}:{k}: placeholders {sorted(placeholders(v))} != {sorted(placeholders(ev))}')
            if 'plural' in ev:
                cats = plural_cats(v)
                if 'other' not in cats:
                    errors.append(f"{path.name}:{k}: plural without 'other'")
                allowed = PLURAL_CATS.get(base_code(loc), {'one', 'other'})
                for c in cats:
                    if not c.startswith('=') and c not in allowed:
                        errors.append(f"{path.name}:{k}: plural category '{c}' invalid for {loc}")
                if base_code(loc) not in INTL_PLURALS and 'one' in allowed and '=1' not in cats:
                    errors.append(f"{path.name}:{k}: intl has no plural rules for {loc}: add an =1 branch")
                for exact, cat in (('=0', 'zero'), ('=1', 'one'), ('=2', 'two')):
                    if exact in cats and cat in cats:
                        errors.append(f"{path.name}:{k}: Flutter treats {exact} and {cat} as one branch and drops {exact}: keep only {cat}")
            if BAD_DIGITS.search(v):
                errors.append(f'{path.name}:{k}: non-Western digits')
            if FLAG.search(v):
                errors.append(f'{path.name}:{k}: flag emoji')
            if loc != 'en' and base is None and v == ev and k not in SAME_OK and k not in same_ok(loc) and len(ev) > 3:
                errors.append(f'{path.name}:{k}: identical to English (untranslated?)')
            if k == 'weekdaysShort' and len(v.split(',')) != 7:
                errors.append(f'{path.name}:{k}: must have 7 comma-separated items')
            errors += wrong_script(loc, SCRIPTS.get(loc, 'Latn'), k, v)
            found, look = literal_checks(loc, k, v, ev, english_icu[k])
            errors += [f'{path.name}:{k}: {e}' for e in found]
            reviews += [f'REVIEW {path.name}:{k}: {r}' for r in look]
        for k in vals:
            if k not in en:
                errors.append(f'{path.name}: unknown key {k}')
    errors += project_checks(keys, en, arbs)
    if reviews:
        print('\n'.join(reviews))
        print(f'{len(reviews)} string(s) want a reader. REVIEW does not fail this gate.\n')
    if errors:
        print('\n'.join(errors)); print(f'\n{len(errors)} localization error(s)'); sys.exit(1)
    print(f'Localization OK: {denominator(counts, OVERLAYS, len(keys))}')

if __name__ == '__main__':
    main()
