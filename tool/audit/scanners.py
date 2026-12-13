"""Read-only checks. Findings contain coordinates and rule names, never source lines."""
import csv
import io
import json
import re
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tool/ai/packs'))
sys.path.insert(0, str(ROOT / "tool"))
from check_l10n import SAME_OK, OVERLAYS, placeholders, balanced, plural_cats
import rules  # shared, standard-library-only content filters

CODE = {
    'light-theme': r'\b(?:Colors\.black\w*|(?:Brightness|ThemeMode|ThemeData)\.dark|darkTheme\s*:)',
    'force-unwrap': r'\w!!|\w!(?=[.\[;,\)])',
    'periodic-timer': r'Timer\.periodic\(',
    'stream-lifetime': r'\.listen\(',
    'directionality': r'\b(?:EdgeInsets\.fromLTRB|Alignment\.(?:centerLeft|centerRight)|EdgeInsets\.only\([^)]*(?:left|right):)',
}
SECURITY = {
    'cleartext': r'http://(?!schemas\.android\.com/|www\.w3\.org/)|usesCleartextTraffic="true"',
    'credentials': r"""(?i)(?:api_?key|password|secret|token)\s*[:=]\s*['"][^'"$\s]{8,}['"]|-----BEGIN (?:RSA )?PRIVATE KEY-----""",
    'sensitive-log': r'(?i)\b(?:print|debugPrint|Log\.\w+)\(.*(?:password|token|apiKey|secret)',
    'storage': r'(?i)(?:setString|putString)\(.*(?:password|token|apiKey|secret)',
    'tls-bypass': r'badCertificateCallback|setHostnameVerifier|checkServerTrusted',
    'external-input': r'android:exported="true"|getStringExtra\(|ACTION_VIEW|launchUrl\(',
    'unsafe-uri': r'file://|FLAG_GRANT_WRITE_URI_PERMISSION|allowFileAccess\s*=\s*true',
}
PATTERNS = [(group, rule, re.compile(rx)) for group, checks in
            [('code', CODE), ('security', SECURITY)] for rule, rx in checks.items()]
BAD = re.compile(r'\ufffd|[\x00-\x08\x0b\x0c\x0e-\x1f]|[\u202a-\u202e]')
PHON = re.compile(r'(?i)^(?:pron|pronunciation|phonetic|ipa|transliteration)$')
TRANSCRIPTION = re.compile(r'[\[／/][^\]\n/]{0,50}[\u0250-\u02afˈˌː][^\]\n/]{0,50}[\]／/]')
MASTER = 'lang id lvl pos main sub ar target'.split()


def source(path, text, flag):
    lines = text.splitlines()
    if len(lines) >= 400 and path.suffix in ('.py', '.java', '.kt', '.dart'):
        flag(400, '', 'code', 'size')
    for i, line in enumerate(lines, 1):
        if line.lstrip().startswith(('//', '*', '#', '<!--')):
            continue
        for group, rule, rx in PATTERNS:
            if path.name == 'scanners.py' and path.parent.name == 'audit':
                continue
            if group == 'code' and path.suffix not in ('.dart', '.kt', '.java'):
                continue
            if rx.search(line):
                flag(i, '', group, rule)
    return len(lines)


def invalid_number(value):
    raise ValueError('non-finite JSON number')


def unique(pairs):
    obj = dict(pairs)
    if len(obj) != len(pairs):
        raise ValueError('duplicate-key')
    return obj


def load(path):
    return json.loads(path.read_text(encoding='utf-8-sig'), object_pairs_hook=unique, parse_constant=invalid_number)


def defects(text):
    if BAD.search(text):
        yield 'control-or-replacement'
    if TRANSCRIPTION.search(text):
        yield 'possible-transcription'
    if text != text.strip():
        yield 'outer-space'


def intended_space(key, value, base):
    if key == 'habitsListSeparator':
        return value == value.lstrip() and value.endswith(' ') and not value.endswith('  ')
    if key.startswith('tpl') and key.endswith('Body'):
        return (value == value.lstrip() and value[len(value.rstrip()):]
                == base[len(base.rstrip()):])
    return False


class Content:
    def __init__(self):
        self.en = load(ROOT / 'lib/l10n/app_en.arb')
        self.scripts = {x['code']: x['script'] for x in load(ROOT / 'lib/l10n/languages.json')}
        for code, entry in load(ROOT / 'packs/language_rules.json')['languages'].items():
            self.scripts.setdefault(code, entry.get('script'))
        self.allowed = load(ROOT / 'lib/l10n/same_as_english.json')

    def arb(self, path, data, flag):
        code = path.stem[4:]
        if not isinstance(data, dict) or data.get('@@locale') != code or code not in self.scripts:
            raise ValueError('locale')
        allowed = SAME_OK | set(self.allowed.get(code, []))
        for i, (key, value) in enumerate(data.items(), 1):
            if key.startswith('@'):
                continue
            def issue(rule):
                flag(i, key, 'language', rule)
            base = self.en.get(key)
            if not isinstance(value, str) or not value.strip():
                issue('blank')
                continue
            if not isinstance(base, str):
                issue('extra')
                continue
            for rule in defects(value):
                if rule == 'outer-space' and intended_space(key, value, base):
                    continue
                issue(rule)
            if not balanced(value) or placeholders(value) != placeholders(base):
                issue('placeholders')
            if 'plural' in base and 'other' not in plural_cats(value):
                issue('plural-fallback')
            if code.split('_')[0] != 'en' and value == base and key not in allowed and re.search('[a-zA-Z]{3}', value):
                issue('english-copy')
            if re.search(r'[^\x00-\x7f]', ''.join(c for c in value if c.isdecimal())):
                issue('digits')
            concern = rules.cell_screen(value)
            if concern and not (concern == 'religious' and 'prayer' in base.casefold()):
                issue('family-review')
        for key in self.en.keys() - data.keys():
            if code not in OVERLAYS and not key.startswith('@'):
                flag(0, key, 'language', 'missing')
        return len(data)

    def word(self, i, column, lang, value, en, flag):
        def issue(rule):
            flag(i, column, 'vocabulary', rule)
        for rule in defects(value):
            issue(rule)
        if lang == 'en' and (rules.BANNED.search(value) or rules.screen(value)):
            issue('concept-review')
        if lang == 'ar' and rules.BANNED_AR.search(value):
            issue('concept-review')
        if rules.cell_screen(value) or rules.finance_term(value, en):
            issue('family-review')
        if lang != 'en' and en and en.casefold() == value.casefold():
            issue('english-copy')
        script = self.scripts.get(lang)
        want = rules.SCRIPTS.get(script)
        if want:
            letters = [c for c in value if c.isalpha() and unicodedata.category(c) != 'Lm']
            foreign = [c for c in letters if not unicodedata.name(c, '').startswith(want)]
            if 0 < len(foreign) < len(letters) and all('A' <= c <= 'Z' for c in foreign):
                return
            if foreign and (script == 'Cyrl' or len(foreign) > len(letters) / 10 or any(
                    unicodedata.name(c, '').startswith(('GREEK', 'CYRILLIC', 'HEBREW'))
                    for c in foreign)):
                issue('script')

    def table(self, text, flag):
        reader = csv.reader(io.StringIO(text, newline=''), strict=True)
        header = next(reader, [])
        hand = header[:2] == ['branch', 'en']
        schemas = [MASTER, MASTER + ['pron'], 'kind lang branch en word reason'.split(),
                   ['en', 'reason'], 'lang branch en reason'.split(),
                   'tier topic lang term gender_article pos translation'.split()]
        if len(set(header)) != len(header) or not (hand or header in schemas):
            flag(1, '', 'vocabulary', 'header')
        if hand:
            for code in header[2:]:
                if code not in self.scripts and code != 'note':
                    flag(1, code, 'vocabulary', 'unknown-column')
        count = 0
        for i, row in enumerate(reader, 2):
            count += 1
            if len(row) != len(header):
                flag(i, '', 'vocabulary', 'width')
                continue
            fields = dict(zip(header, row))
            for col in ('branch', 'en', 'target', 'lang'):
                if col in fields and not fields[col].strip():
                    flag(i, col, 'vocabulary', 'blank')
            for col, value in fields.items():
                if not value:
                    continue  # sparse columns are intentional
                if PHON.fullmatch(col):
                    flag(i, col, 'vocabulary', 'pronunciation')
                elif col in ('en', 'ar') or (hand and col not in ('branch', 'note')):
                    self.word(i, col, col, value, fields.get('en', ''), flag)
                elif col in ('target', 'word', 'term', 'translation'):
                    self.word(i, col, fields.get('lang'), value, fields.get('en', ''), flag)
        return count

    def document(self, path, text, flag):
        data = json.loads(text, object_pairs_hook=unique, parse_constant=invalid_number)
        if path.suffix == '.arb':
            return self.arb(path, data, flag)
        if path.parent.name == 'built':
            items = data.get('items') if isinstance(data, dict) else None
            if (not isinstance(items, list) or data.get('count') != len(items)
                    or not isinstance(data.get('lang'), str) or data['lang'] != path.stem):
                raise ValueError('pack-shape')
            if any(not isinstance(item, dict) or not isinstance(item.get('ar', ''), str)
                   for item in items):
                raise ValueError('pack-shape')
            for i, item in enumerate(items, 1):
                if not isinstance(item, dict) or not isinstance(item.get('target'), str) or not item['target'].strip():
                    flag(i, 'target', 'vocabulary', 'blank')
                    continue
                self.word(i, 'target', data.get('lang'), item['target'], '', flag)
                if item.get('ar'):
                    self.word(i, 'ar', 'ar', item['ar'], '', flag)
                for key, value in item.items():
                    if PHON.fullmatch(key) and value:
                        flag(i, key, 'vocabulary', 'pronunciation')
            return len(items)
        if path.parent.name == 'hand' and path.stem in self.scripts and isinstance(data, dict):
            for i, (key, value) in enumerate(data.items(), 1):
                if isinstance(value, str):
                    self.word(i, key, path.stem, value, '', flag)
        def walk(node, key, i):
            if isinstance(node, dict):
                for k, v in node.items():
                    if PHON.fullmatch(k) and v:
                        flag(i, k, 'vocabulary', 'pronunciation')
                    walk(v, k, i)
            elif isinstance(node, list):
                for v in node:
                    walk(v, key, i)
            elif isinstance(node, str):
                for rule in defects(node):
                    flag(i, key, 'language', rule)
                if path.parent.name == 'names' and (not node.strip() or rules.cell_screen(node)):
                    flag(i, key, 'language', 'label-review')
        if not isinstance(data, (dict, list)):
            raise ValueError('root')
        for i, (k, v) in enumerate(data.items() if isinstance(data, dict) else enumerate(data), 1):
            walk(v, k, i)
        return len(data)
