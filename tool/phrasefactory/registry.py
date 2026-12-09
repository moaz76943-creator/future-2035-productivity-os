"""Language registry (40 languages) and source/license registry.

Nothing here is a claim of verified fact about corpora: every availability field starts as
'unverified' and every source starts with license_verified=False, which blocks it (BLOCKED_LICENSE)
until a person records a verification (who, when, url, text of the license) in SOURCES_VERIFIED.
"""
# (iso1, iso3, bcp47, script, target variant, orthography note)
LANGS = [
    ('en', 'eng', 'en-US', 'Latn', 'US English', 'US spelling'),
    ('es', 'spa', 'es-ES', 'Latn', 'Peninsular Spanish', 'RAE'),
    ('zh', 'cmn', 'zh-CN', 'Hans', 'Mandarin, mainland', 'Simplified'),
    ('hi', 'hin', 'hi-IN', 'Deva', 'Standard Hindi', 'Devanagari'),
    ('ar', 'arb', 'ar', 'Arab', 'Modern Standard Arabic', 'no tashkeel'),
    ('bn', 'ben', 'bn-BD', 'Beng', 'Standard Bangla', 'Bangla Academy'),
    ('pt', 'por', 'pt-BR', 'Latn', 'Brazilian Portuguese', 'AO1990'),
    ('ru', 'rus', 'ru-RU', 'Cyrl', 'Standard Russian', 'post-1956'),
    ('ja', 'jpn', 'ja-JP', 'Jpan', 'Standard Japanese', 'joyo kanji'),
    ('de', 'deu', 'de-DE', 'Latn', 'Standard German (DE)', 'post-1996'),
    ('fr', 'fra', 'fr-FR', 'Latn', 'Metropolitan French', '1990 rectifications'),
    ('ko', 'kor', 'ko-KR', 'Kore', 'Standard Korean (South)', 'Hangul'),
    ('it', 'ita', 'it-IT', 'Latn', 'Standard Italian', 'standard'),
    ('tr', 'tur', 'tr-TR', 'Latn', 'Istanbul Turkish', 'TDK'),
    ('vi', 'vie', 'vi-VN', 'Latn', 'Northern Vietnamese', 'standard'),
    ('id', 'ind', 'id-ID', 'Latn', 'Standard Indonesian', 'EYD/PUEBI'),
    ('pl', 'pol', 'pl-PL', 'Latn', 'Standard Polish', 'standard'),
    ('uk', 'ukr', 'uk-UA', 'Cyrl', 'Standard Ukrainian', '2019 orthography'),
    ('nl', 'nld', 'nl-NL', 'Latn', 'Netherlands Dutch', 'Woordenlijst'),
    ('th', 'tha', 'th-TH', 'Thai', 'Central Thai', 'Royal Institute'),
    ('fa', 'pes', 'fa-IR', 'Arab', 'Iranian Persian', 'with ZWNJ'),
    ('ur', 'urd', 'ur-PK', 'Arab', 'Standard Urdu', 'Nastaliq spelling'),
    ('sv', 'swe', 'sv-SE', 'Latn', 'Standard Swedish', 'SAOL'),
    ('ro', 'ron', 'ro-RO', 'Latn', 'Standard Romanian', 'comma-below'),
    ('cs', 'ces', 'cs-CZ', 'Latn', 'Standard Czech', 'standard'),
    ('el', 'ell', 'el-GR', 'Grek', 'Modern Greek (monotonic)', 'monotonic'),
    ('hu', 'hun', 'hu-HU', 'Latn', 'Standard Hungarian', 'standard'),
    ('fi', 'fin', 'fi-FI', 'Latn', 'Standard Finnish', 'standard'),
    ('da', 'dan', 'da-DK', 'Latn', 'Standard Danish', 'standard'),
    ('nb', 'nob', 'nb-NO', 'Latn', 'Norwegian Bokmal', 'standard'),
    ('sk', 'slk', 'sk-SK', 'Latn', 'Standard Slovak', 'standard'),
    ('bg', 'bul', 'bg-BG', 'Cyrl', 'Standard Bulgarian', 'standard'),
    ('hr', 'hrv', 'hr-HR', 'Latn', 'Standard Croatian', 'standard'),
    ('sr', 'srp', 'sr-RS', 'Cyrl', 'Serbian ekavian, Cyrillic', 'Cyrillic'),
    ('ms', 'zsm', 'ms-MY', 'Latn', 'Standard Malay', 'standard'),
    ('fil', 'fil', 'fil-PH', 'Latn', 'Filipino', 'KWF'),
    ('sw', 'swa', 'sw-TZ', 'Latn', 'Standard Swahili', 'standard'),
    ('ta', 'tam', 'ta-IN', 'Taml', 'Standard Tamil', 'standard'),
    ('te', 'tel', 'te-IN', 'Telu', 'Standard Telugu', 'standard'),
    ('mr', 'mar', 'mr-IN', 'Deva', 'Standard Marathi', 'standard'),
]
KEYS = ('iso1', 'iso3', 'bcp47', 'script', 'variant', 'orthography')


def languages():
    out = []
    for row in LANGS:
        d = dict(zip(KEYS, row))
        d.update(corpus_availability='unverified', frequency_evidence='unverified',
                 native_review='none', variant_decided_by='default (owner must confirm)',
                 production_status='PENDING')
        out.append(d)
    return out


# Candidate sources. license_note is the author's recollection, NOT a verification.
# 'class' is what the audit does with it: 'blocked' (restrictive), 'candidate' (may be permissive,
# verify), 'stats_only' (aggregate numbers only, no phrase text may be copied).
SOURCES = [
    ('common_voice_text', 'Mozilla Common Voice sentence text', 'candidate', 'recalled CC0; verify per language'),
    ('own_generation', 'Original phrases written for this project', 'candidate', 'owned; needs provenance log'),
    ('tatoeba', 'Tatoeba sentences', 'blocked', 'recalled CC BY 2.0 FR (attribution)'),
    ('opensubtitles', 'OpenSubtitles corpora', 'blocked', 'copyrighted subtitles'),
    ('wikipedia', 'Wikipedia text', 'blocked', 'recalled CC BY-SA'),
    ('leipzig', 'Leipzig Corpora Collection', 'blocked', 'recalled CC BY'),
    ('flores', 'FLORES evaluation sets', 'blocked', 'recalled CC BY-SA'),
    ('wordfreq', 'wordfreq data', 'blocked', 'recalled CC BY-SA data'),
    ('google_ngrams', 'Google Books Ngram counts', 'stats_only', 'counts only; verify terms'),
    ('gutenberg', 'Project Gutenberg public-domain books', 'stats_only', 'old language; not conversational'),
]
# source id -> {'by','date','url','license'}; EMPTY on purpose: nothing is verified yet.
SOURCES_VERIFIED = {}


def source_state(sid):
    cls = {s[0]: s[2] for s in SOURCES}.get(sid)
    if cls is None:
        return 'BLOCKED_LICENSE', 'unknown source'
    if cls == 'blocked':
        return 'BLOCKED_LICENSE', 'restrictive license'
    if sid not in SOURCES_VERIFIED:
        return 'BLOCKED_LICENSE', 'license not verified yet'
    return 'OK', SOURCES_VERIFIED[sid]['license']
