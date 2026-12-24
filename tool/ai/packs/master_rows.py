"""Read, validate and export the historical nine-field vocabulary CSV."""
import csv
import io
import json
import os
import re
import subprocess
import tempfile
from collections import defaultdict
from pathlib import Path

import levels
import rules
from seed_input import wrong_script

HEADER = ["lang", "id", "lvl", "pos", "main", "sub", "ar", "target", "pron"]
EXCLUDED_LANGS = frozenset(levels.cfg()['policy']['forbidden_langs'])
AR_RE = re.compile(r"[\u0600-\u06FF]")
ASCII_ONLY_RE = re.compile(r"^[A-Za-z0-9\s\-.,'\"()!?/:;+]+$")
ARABIC_SCRIPT_LANGS = {k for k, v in levels.cfg()['languages'].items() if v['script'] == 'Arab'}
NON_LATIN_LANGS = {k for k, v in levels.cfg()['languages'].items() if v['script'] != 'Latn'}


def norm_lang(code: str) -> str:
    c = code.strip().replace("_", "-")
    low = c.lower()
    if low in ("zh", "zh-cn", "zh-hans"):
        return "zh-CN"
    if low in ("zh-tw", "zh-hant"):
        return "zh-TW"
    if low == "pt-br":
        return "pt-BR"
    return low


def pack_code(tag: str) -> str:
    """The pack a language tag belongs to, by declared spelling.

    This used to truncate at the hyphen outside the two Chinese cases,
    which put pa-arab (the code load_world_languages itself builds for
    pa_Arab) into the Gurmukhi pa pack and then rejected every
    Shahmukhi word as an unexpected script, and folded fr-CA, pt-PT
    and the Englishes into their bases.  A registered language now
    keeps its own pack, an undeclared variant of a known language
    raises in levels.resolve_code, and only a wholly unknown code
    from the historical CSVs keeps the old base-code behaviour.
    """
    n = norm_lang(tag)
    resolved = levels.resolve_code(n)
    return resolved if resolved else n.split("-")[0]


def load_world_languages(repo_root: str):
    wl = os.path.join(repo_root, "lib", "features", "flashcards", "domain", "world_languages.dart")
    langs = {}
    if os.path.isfile(wl):
        txt = Path(wl).read_text(encoding="utf-8")
        for code, native in re.findall(r"'([a-zA-Z]{2,3}(?:-[a-zA-Z0-9]{2,4})?)'\s*:\s*'([^']+)'", txt):
            n = norm_lang(code)
            if n.split("-")[0] in EXCLUDED_LANGS or n in ("ar", "en"):
                continue
            langs.setdefault(n, native)
    registered = Path(repo_root) / 'lib/l10n/languages.json'
    if registered.is_file():
        for entry in json.loads(registered.read_bytes()):
            tag = norm_lang(entry['code'])
            if not entry.get('base') and tag.split('-')[0] not in EXCLUDED_LANGS | {'en', 'ar'}:
                langs.setdefault(tag, entry['native'])
    return langs


def read_csv_text(text: str, store: dict):
    reader = csv.reader(io.StringIO(text.removeprefix("\ufeff"), newline=""), strict=True)
    header = next(reader, None)
    if not header:
        return 0
    if header != HEADER:
        raise ValueError('Unexpected master CSV header')
    count = 0
    for r in reader:
        if len(r) != len(HEADER):
            raise ValueError(f'Unexpected master CSV width at line {reader.line_num}')
        lang = norm_lang(r[0])
        if not re.fullmatch(r'[a-z]{2,3}(?:-[a-zA-Z0-9]{2,4})?', lang) or lang.split("-")[0] in EXCLUDED_LANGS:
            continue
        _, wid, lvl, pos, main, sub, ar, target, pron = [x.strip() for x in r]
        if not (ar and target):
            continue
        ok, _ = validate_item(lang, target, pron)
        if not ok:
            continue
        key = (main.lower(), sub.lower(), ar)
        store[lang][key] = [lang, wid, lvl, pos, main, sub, ar, target, ""]
        count += 1
    return count


def load_existing_data(repo_root: str, master_path: str):
    store = defaultdict(dict)
    for fn in ("master_g1.csv", "master_g2.csv", "master_g3.csv", "master_all.csv"):
        try:
            raw = subprocess.check_output(
                ["git", "-C", repo_root, "show", f"origin/content-packs:packs/seed/{fn}"],
                text=True, stderr=subprocess.DEVNULL
            )
            read_csv_text(raw, store)
        except subprocess.CalledProcessError:
            pass
    for rel in (
        ("packs", "seed", "master_g1.csv"),
        ("packs", "seed", "master_g2.csv"),
        ("packs", "seed", "master_g3.csv"),
        ("packs", "seed", "master_all.csv"),
    ):
        p = os.path.join(repo_root, *rel)
        if os.path.isfile(p):
            read_csv_text(Path(p).read_text(encoding="utf-8-sig"), store)
    if os.path.isfile(master_path):
        read_csv_text(Path(master_path).read_text(encoding="utf-8-sig"), store)
    return store


def save_master(store: dict, master_path: str):
    path = Path(master_path)
    path.parent.mkdir(parents=True, exist_ok=True)
    count = 0
    tmp = None
    try:
        with tempfile.NamedTemporaryFile('w', dir=path.parent, encoding='utf-8',
                                         newline='', delete=False) as stream:
            tmp = Path(stream.name)
            writer = csv.writer(stream)
            writer.writerow(HEADER)
            for lang in sorted(store, key=lambda x: (x != 'en', x)):
                rows = sorted(store[lang].values(), key=lambda r: (r[4].lower(), r[5].lower(), r[1]))
                for pos, row in enumerate(rows, 1):
                    wid = row[1] or f"{lang.replace('-', '_')}_{pos:04d}"
                    writer.writerow([lang, wid, *row[2:8], ''])
                    count += 1
        os.replace(tmp, path)
    finally:
        if tmp is not None:
            tmp.unlink(missing_ok=True)
    return count


def validate_item(lang: str, target: str, pron: str):
    """Discard any old pronunciation while preserving the legacy return shape."""
    if not isinstance(target, str) or not target.strip():
        return False, 'empty target'
    if any(ch in target for ch in '/():*\r\n[]{}<>') or len(target.strip()) > 45:
        return False, 'junk chars or too long'
    word = ' '.join(target.split())
    code = pack_code(lang)
    if code not in ARABIC_SCRIPT_LANGS and AR_RE.search(word):
        return False, 'unexpected script'
    if wrong_script(code, word) or (code in NON_LATIN_LANGS and ASCII_ONLY_RE.fullmatch(word)):
        return False, 'unexpected script'
    if rules.cell_screen(word):
        return False, 'screened term'
    return True, (word, '')
