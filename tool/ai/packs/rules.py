"""Deterministic rules for word packs (no model involved). Anything in doubt is refused."""
import re
import unicodedata

# Concepts never offered (family-friendly and within Islamic guidelines). In doubt: refuse.
BANNED = re.compile(
    r'\b(alcohol|wine|beer|vodka|whisk(e)?y|liquor|cocktail|champagne|bar|pub|nightclub|drunk|pork|pig|'
    r'ham|bacon|lard|gelatin|gambl\w*|casino|bet|betting|lottery|poker|cards? game|dice|horoscope|zodiac|'
    r'astrolog\w*|fortune|magic\w*|witch\w*|spell|idol|statue|cross|church|temple|shrine|santa|christmas|'
    r'easter|halloween|valentine|music\w*|song|sing\w*|guitar|piano|drum\w*|violin|flute|dance|dancing|'
    r'disco|kiss\w*|date|dating|boyfriend|girlfriend|lover|romanc\w*|sexy|sex\w*|bikini|swimsuit|'
    r'underwear|lingerie|bra|tattoo|cigarette|cigar|tobacco|smok\w*|vape|drug\w*|weed|gun|rifle|pistol|'
    r'bomb|weapon|kill\w*|murder|blood|dead|death|grave|ghost|devil|demon|hell|curse|stupid|idiot|ugly|'
    r'fat|hate|interest rate|usury|loan)\b|'
    # money matters the owner does not want taught (tax, banks, interest, insurance, credit):
    r'\b(?:taxes|taxation|taxed|taxpayers?|tax(?= (?:form|payment|return|refund|rate|office|bill))|tax\b|'
    r'(?<!river )(?<!power )banks?|bankers?|banking|mortgages?|interests?|credit cards?|store credit|'
    r'insurance|investments?|investors?|overdrafts?|dividends?|down payment|loans)\b', re.I)
# The same policy for Arabic meanings (the app's bridge language) in the owner's word lists.
_BANNED_AR_WORDS = set(
    'خمر نبيذ بيرة كحول مسكر خنزير قمار ميسر يانصيب موسيقى موسيقا أغنية أغاني غناء يغني رقص يرقص حبيب عشيق '
    'قبلة تقبيل تدخين سيجارة سجائر دخان مخدر مخدرات حشيش كنيسة صليب معبد وثن أصنام تمثال سحر ساحر تنجيم '
    'بيكيني مايوه وشم قتل دماء موت قبر جثة شيطان إبليس لعنة مسدس بندقية قنبلة سلاح جنس جنسي غبي قبيح يكره '
    'كراهية ربا قرض فوائد ضريبة ضرائب بنك بنوك مصرفي تأمين رهن استثمار أرباح فائدة'.split())


class _ArabicBan:
    """Whole-word match (an Arabic word may carry the article ال or one-letter prefixes): a plain
    substring test wrongly refuses كهرباء (contains ربا), كيلوغرام (غرام) or جنسية (جنس)."""

    @staticmethod
    def search(text):
        for token in re.findall(r'[\u0621-\u064A]+', str(text or '')):
            forms = {token, token[2:] if token.startswith('ال') else token}
            if len(token) > 3 and token[0] in 'وبلفك':
                forms.add(token[1:])
                forms.add(token[3:] if token[1:].startswith('ال') else token[1:])
            if forms & _BANNED_AR_WORDS:
                return token
        return None


BANNED_AR = _ArabicBan()
# Emoji that show living beings, body parts or religious/forbidden things are not used.
BAD_EMOJI = re.compile(
    r'(FACE|PERSON|PEOPLE|RUNNER|SURFER|SWIMMER|ROWER|BICYCLIST|SKIER|SNOWBOARDER|GOLFER|LIFTER|JUGGLING|'
    r'CARTWHEEL|WRESTLER|PLAYER|BUST|SILHOUETTE|FOOTPRINT|MERMAID|PRINCE|PRINCESS|DETECTIVE|GUARD|'
    r'WORKER|COOK|FARMER|POLICE|ATHLETE|TRAVELLER|SPEAKING HEAD|MAN|WOMAN|BOY|GIRL|BABY|CHILD|ADULT|HAND|FINGER|THUMB|FIST|EYE|EAR|NOSE|MOUTH|'
    r'LIP|TONGUE|LEG|FOOT|BONE|SKULL|HEART|BRAIN|TOOTH|CAT|DOG|HORSE|COW|OX|PIG|BOAR|SHEEP|RAM|GOAT|'
    r'CAMEL|LLAMA|BIRD|CHICK|HEN|ROOSTER|DUCK|SWAN|OWL|EAGLE|PARROT|PENGUIN|FISH|WHALE|DOLPHIN|SHARK|'
    r'OCTOPUS|SQUID|SHRIMP|CRAB|LOBSTER|SNAIL|BUG|BEE|ANT|BEETLE|SPIDER|SCORPION|MOSQUITO|FLY|WORM|'
    r'SNAKE|LIZARD|DRAGON|DINOSAUR|SAUROPOD|TURTLE|FROG|MONKEY|GORILLA|ORANGUTAN|BEAR|PANDA|KOALA|LION|'
    r'TIGER|LEOPARD|ZEBRA|DEER|BISON|ELEPHANT|MAMMOTH|RHINO|HIPPO|MOUSE|RAT|HAMSTER|RABBIT|SQUIRREL|'
    r'HEDGEHOG|BAT|FOX|WOLF|RACCOON|BADGER|OTTER|SKUNK|KANGAROO|SLOTH|POODLE|UNICORN|BUTTERFLY|'
    r'MOON .*FACE|SUN WITH FACE|GHOST|ALIEN|ROBOT|CLOWN|OGRE|GOBLIN|ANGEL|DEVIL|IMP|SANTA|MAGE|FAIRY|'
    r'VAMPIRE|ZOMBIE|GENIE|MERPERSON|ELF|CROSS|CHURCH|TEMPLE|SHINTO|TORII|MENORAH|STAR OF DAVID|OM|'
    r'YIN YANG|DHARMA|PEACE SYMBOL|ATOM SYMBOL|ZODIAC|ARIES|TAURUS|GEMINI|CANCER|LEO|VIRGO|LIBRA|'
    r'SCORPIUS|SAGITTARIUS|CAPRICORN|AQUARIUS|PISCES|OPHIUCHUS|WINE|BEER|COCKTAIL|SAKE|TUMBLER|'
    r'CHAMPAGNE|BOTTLE WITH POPPING CORK|BACON|MUSICAL|GUITAR|PIANO|DRUM|VIOLIN|TRUMPET|SAXOPHONE|'
    r'MICROPHONE|HEADPHONE|NOTE|DICE|SLOT|JOKER|PLAYING CARD|MAHJONG|CRYSTAL BALL|NAZAR|HAMSA|'
    r'CIGARETTE|PILL|SYRINGE|PISTOL|BOMB|DAGGER|SWORD|KNIFE|COFFIN|URN|BIKINI|BRIEFS|SHORTS|'
    r'LIPSTICK|KISS|RING|DANCER|DANCE|BALLET|SHAMROCK|FLAG|GENDER|MALE|FEMALE|EGGPLANT|PEACH|BANANA)')
SCRIPTS = {
    'Latn': ('LATIN',), 'Arab': ('ARABIC',), 'Cyrl': ('CYRILLIC',), 'Deva': ('DEVANAGARI',),
    'Hans': ('CJK',), 'Hant': ('CJK',), 'Jpan': ('CJK', 'HIRAGANA', 'KATAKANA'), 'Kore': ('HANGUL',),
    'Thai': ('THAI',), 'Grek': ('GREEK',), 'Armn': ('ARMENIAN',), 'Geor': ('GEORGIAN',),
    'Beng': ('BENGALI',), 'Gujr': ('GUJARATI',), 'Guru': ('GURMUKHI',), 'Knda': ('KANNADA',),
    'Mlym': ('MALAYALAM',), 'Sinh': ('SINHALA',), 'Taml': ('TAMIL',), 'Telu': ('TELUGU',),
}
POLICY = ('Family-friendly app for children and adults that follows Islamic guidelines: no alcohol, pork, '
         'gambling, music or instruments, romance or dating, rude or vulgar words, words with a bad second '
         'meaning, violence or weapons, religious symbols of any faith, magic, horoscopes or revealing '
         'clothes. If in any doubt, leave it out.')
ID = re.compile(r'^[a-z][a-z0-9_]{1,30}$')


def emoji_ok(e):
    if not e:
        return True
    if len(e) > 4:
        return False
    for ch in e:
        if ch in '️‍':
            continue
        name = unicodedata.name(ch, '')
        if not name or BAD_EMOJI.search(name):
            return False
    return True


def concept_problem(cid, c):
    if not ID.match(cid):
        return 'bad id'
    en = str(c.get('en', '')).strip()
    if not en or len(en) > 40 or '\n' in en:
        return 'bad English'
    if BANNED.search(en) or BANNED.search(str(c.get('note', ''))):
        return 'not allowed'
    if not emoji_ok(c.get('emoji', '')):
        return 'emoji not allowed'
    return None


def term_problem(term, script, en=''):
    t = str(term or '').strip()
    if not t or len(t) > 48 or '\n' in t or '<' in t or '{' in t:
        return 'bad text'
    if script != 'Latn' and en and t.lower() == en.lower():
        return 'left in English'
    if re.search(r'\d', t) and not re.search(r'\d', en):
        return 'digits'
    want = SCRIPTS.get(script)
    letters = [ch for ch in t if unicodedata.category(ch).startswith('L')]
    if want and letters:
        ok = sum(1 for ch in letters if any(w in unicodedata.name(ch, '') for w in want))
        if ok / len(letters) < 0.9:
            return f'not in {script} script'
    # No general banned-word scan on translated words: harmless words collide with English ones
    # (Swedish 'sex' = six, 'bra' = good). The concept was already checked in English and
    # the critic rejects any word with a bad meaning in its own language. Money matters have an
    # own screen of unambiguous terms per language (finance_term).
    if finance_term(t, en):
        return 'money matter (tax, bank, interest, insurance, loan)'
    return None


# Money matters (tax, banks, interest, insurance, loans, credit, mortgage) in translated words.
# Only terms that are unambiguous in their own language (no 'banco' = bench, 'Steuer' = steering wheel,
# 'bunga' = flower, 'seguro' = safe, 'prêt' = ready). Latin terms match as word prefixes, so inflections count.
_FIN_WORDS = [
    # Latin script
    'impuesto', 'hipoteca', 'préstamo', 'prestamo', 'imposto', 'empréstimo', 'emprestimo',
    'impôt', 'impot', 'taxe', 'banque', 'assurance', 'hypothèque', 'hypotheque', 'imposta',
    'prestito', 'assicurazione', 'ipoteca', 'hypothek', 'versicherung', 'darlehen', 'zinsen',
    'belasting', 'hypotheek', 'verzekering', 'lening', 'banka', 'faiz', 'sigorta', 'ipotek',
    'podatek', 'kredyt', 'hipoteka', 'ubezpiecz', 'odsetki', 'pajak', 'asuransi', 'hipotek',
    'pinjaman', 'bima', 'mkopo', 'benki', 'skatt', 'ränta', 'försäkring', 'forsikring', 'rente',
    'pankki', 'vakuutus', 'laina', 'biztosítás', 'hitel', 'daň', 'úrok', 'pojištění',
    'půjčka', 'impozit', 'dobândă', 'asigurare', 'thuế', 'ngân hàng', 'lãi suất', 'bảo hiểm',
    'thế chấp', 'vay tiền', 'bankası', 'bankalar', 'bankanın', 'podatok', 'sigurim', 'tatimi', 'bankë', 'kamatna', 'porez', 'osiguranje',
    'davek', 'zavarovanje', 'bankas', 'mokestis', 'apdrošin', 'nodoklis',
    # other scripts
    'ضريبة', 'ضرائب', 'بنك', 'بنوك', 'مصرف', 'قرض', 'قروض', 'رهن عقاري',
    'مالیات', 'بانک', 'بیمه', 'بینک', 'ٹیکس', 'банк', 'кредит', 'ипотек', 'страхов', 'податок',
    'податк', 'іпотек', 'страхуван', 'данък', 'лихва', 'застраховка', 'данок', 'осигурување', 'порез',
    'осигурање', 'बैंक', 'बीमा', 'ब्याज', 'ऋण', 'ব্যাংক', 'বীমা', 'সুদ', 'ব্যাঙ্ক', 'ਬੈਂਕ', 'બેંક',
    'வங்கி', 'బ్యాంకు', 'ಬ್ಯಾಂಕ್', 'ബാങ്ക്', 'බැංකු', 'बँक', 'वित्त कर', '税金', '增值税', '所得税', '消费税', '营业税', '税率', '税务', '稅', '银行', '銀行', '利息', '保险',
    '保險', '贷款', '貸款', '抵押', '税金', '保険', 'ローン', '세금', '은행', '이자', '보험', '대출',
    'ภาษี', 'ธนาคาร', 'ดอกเบี้ย', 'ประกันภัย', 'สินเชื่อ', 'φόρος', 'φόροι', 'τράπεζα', 'τόκος', 'ασφάλιση',
    'δάνειο', 'בנק', 'ריבית', 'ביטוח', 'הלוואה', 'ბანკი', 'გადასახადი', 'ბანკ', 'բանկ', 'հարկ', 'ապահովագր',
    'ဘဏ်', 'ធនាគារ', 'ທະນາຄານ', 'банк', 'татвар', 'даатгал', 'салык', 'кредит',
]
def _fin_alt(w):
    c = ord(w[0])
    open_end = c >= 0x0E00 or (w.isascii() or 'LATIN' in unicodedata.name(w[0], '')) and len(w) >= 6
    return re.escape(w) + ('' if open_end else r'(?![\w\u0900-\u0dff])')


_FIN_RE = re.compile(r'(?<![\w])(?:' + '|'.join(_fin_alt(w) for w in sorted(set(_FIN_WORDS), key=len, reverse=True)) + ')', re.I)
_FIN_EXEMPT = re.compile(r'power bank|river bank|bank of|bench|stool|taxi|helmet|percent', re.I)


def finance_term(term, en=''):
    """True when a translated word is about tax, banking, interest, insurance, loans or credit."""
    if en and _FIN_EXEMPT.search(en):
        return False
    return bool(_FIN_RE.search(unicodedata.normalize('NFC', str(term or ''))))
