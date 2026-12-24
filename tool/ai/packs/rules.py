"""Deterministic rules for word packs (no model involved). Anything in doubt is refused."""
import re
import unicodedata

# Concepts never offered (family-friendly and within Islamic guidelines). In doubt: refuse.
BANNED = re.compile(
    r'\b(alcohol|wine|beer|vodka|whisk(e)?y|liquor|cocktail|champagne|bar|pub|nightclub|drunk|pork|pig|'
    r'ham|bacon|lard|gelatin|gambl\w*|casino|bet|betting|lottery|poker|cards? game|dice|horoscope|zodiac|'
    r'astrolog\w*|fortune|magic\w*|witch\w*|spell|idol|statue|cross|church|temple|shrine|santa|christmas|'
    r'easter|halloween|valentine|music\w*|song|sing\w*|guitar|piano|drum\w*|violin|flute|cello|harp|trumpet|trombone|clarinet|saxophone|accordion|harmonica|tambourine|oboe|bassoon|banjo|ukulele|xylophone|bagpipes?|lute|lyre|dance|dancing|'
    r'disco|kiss\w*|date|dating|boyfriend|girlfriend|lover|romanc\w*|sexy|sex\w*|bikini|swimsuit|'
    r'underwear|lingerie|bra|tattoo|cigarette|cigar|tobacco|smok\w*|vape|drug\w*|weed|gun|rifle|pistol|'
    r'bomb|weapon|kill\w*|murder|blood|dead|death|grave|ghost|devil|demon|hell|curse|stupid|idiot|ugly|'
    r'fat|hate|interest rate|usury|loan)\b|'
    # money matters the owner does not want taught (tax, banks, interest, insurance, credit):
    r'\b(?:taxes|taxation|taxed|taxpayers?|tax(?= (?:form|payment|return|refund|rate|office|bill))|tax\b|'
    r'(?<!river )(?<!power )banks?|bankers?|banking|mortgages?|interests?|credit cards?|store credit|'
    r'insurance|investments?|investors?|overdrafts?|dividends?|down payment|loans|debts?|debtors?|creditors?|credit|stock markets?|stock exchange|shares? prices?|nicotine|e-cigarettes?|ashtrays?|snuff|romantic\w*|pawn\w*)\b', re.I)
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
    'Ethi': ('ETHIOPIC',), 'Mymr': ('MYANMAR',), 'Khmr': ('KHMER',),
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


PHRASE_LIMIT = 120

# Uzbek writes oʻ/gʻ with U+02BB and the tutuq with U+02BC.  Unicode calls both
# modifier letters rather than Latin ones, so a short correct Uzbek phrase used
# to fall under the script threshold ("Yomgʻir yogʻayapti" scored 15/17).
_LATIN_MODIFIERS = '\u02bb\u02bc'


def _script_problem(t, script):
    want = SCRIPTS.get(script)
    letters = [ch for ch in t if unicodedata.category(ch).startswith('L')]
    if not want or not letters:
        return False
    ok = sum(1 for ch in letters
             if any(w in unicodedata.name(ch, '') for w in want)
             or (script == 'Latn' and ch in _LATIN_MODIFIERS))
    return ok / len(letters) < 0.9


def concept_problem(cid, c, screened=True, *, phrase=False):
    if not ID.match(cid):
        return 'bad id'
    en = str(c.get('en', '')).strip()
    if not en or len(en) > (PHRASE_LIMIT if phrase else 40) or '\n' in en:
        return 'bad English'
    if BANNED.search(en) or BANNED.search(str(c.get('note', ''))) or (screened and (screen(en) or screen(c.get('note', '')))):
        return 'not allowed'
    if not emoji_ok(c.get('emoji', '')):
        return 'emoji not allowed'
    return None


def term_problem(term, script, en='', *, phrase=False):
    t = str(term or '').strip()
    if not t or len(t) > (PHRASE_LIMIT if phrase else 48) or '\n' in t or '<' in t or '{' in t:
        return 'bad text'
    if script != 'Latn' and en and t.lower() == en.lower():
        return 'left in English'
    if re.search(r'\d', t) and not re.search(r'\d', en):
        return 'digits'
    if _script_problem(t, script):
        return f'not in {script} script'
    # No general banned-word scan on translated words: harmless words collide with English ones
    # (Swedish 'sex' = six, 'bra' = good). The concept was already checked in English and
    # the critic rejects any word with a bad meaning in its own language. Money matters have an
    # own screen of unambiguous terms per language (finance_term).
    if finance_term(t, en):
        return 'money matter (tax, bank, interest, insurance, loan)'
    cat = cell_screen(t)
    if cat:
        return f'screen: {cat}'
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


# Borrowing an everyday object is not a money matter, and Italian and Persian
# use the loan word for it ("prendere in prestito i tuoi appunti", "شارژری داری
# که بتوانم قرض بگیرم").  Only the borrowing construction leaves; prestito and
# قرض on their own still count as a loan.
_FIN_CONTEXT_OK = re.compile(r'prendere in prestito|قرض\s+(?:بگیرم|بگیر|گرفتن|می‌گیرم)', re.I)


def finance_term(term, en=''):
    """True when a translated word is about tax, banking, interest, insurance, loans or credit."""
    if en and _FIN_EXEMPT.search(en):
        return False
    t = _FIN_CONTEXT_OK.sub(' ', unicodedata.normalize('NFC', str(term or '')))
    return bool(_FIN_RE.search(t))


# ---- Unified owner screen: haram / religious / rude / brand-or-person, one rule set for words and phrases ----
# The English concept is the shared reference: a concept caught here leaves every language at the next purge
# (the words go to packs/quarantine, nothing is lost). Cell checks below only catch the same ideas in a translation.
# The screen never raises: it returns a category or None, and the caller quarantines. Doubtful = caught.
def _rx(words):
    return re.compile(r'\b(?:' + words + r')\b', re.I)


SCREEN = {
    'haram': _rx(
        r'beers?|wines?|brandy|rum|gin|tequila|sake|booze|boozy|tipsy|intoxicat\w*|alcoholic|bartender|brewery|winery|vineyards?|'
        r'hangover|mojito|sommelier|jackpot|roulette|blackjack|slot machines?|wager\w*|bookmaker|raffle|bingo|'
        r'cocaine|heroin|marijuana|cannabis|opium|narcotics?|hashish|ecstasy|methamphetamine|overdose|junkie|hookah|shisha|'
        r'swine|hogs?|boar|prosciutto|pepperoni|salami|pork\w*|sausages? roll|'
        r'porn\w*|erotic\w*|nude|nudity|naked|brothel|prostitut\w*|adultery|fornicat\w*|seduc\w*|sensual\w*|aphrodisiac|'
        r'intercourse|orgasm|foreplay|striptease|escort|mistress|affair|one-night stand|flirt\w*|'
        r'sorcer\w*|wizards?|occult|tarot|fortune[- ]tell\w*|psychics?|se[aá]nce|voodoo|amulets?|talismans?|'
        r'figurines?|sculptures?|totem|'
        r'concerts?|melod\w*|lyrics|choir|orchestra|karaoke|playlist|rapper|singers?|dj|'
        r'tipsy'),
    'religious': _rx(
        r'mosques?|masjid|church\w*|cathedrals?|chapels?|synagogues?|monaster\w*|convents?|abbey|altars?|minarets?|'
        r'pray\w*|worship\w*|sermons?|priest\w*|pastors?|rabbis?|imams?|monks?|nuns?|bishops?|pope|clergy|preachers?|'
        r'prophets?|prophecy|gods?|goddess\w*|allah|jesus|christ\w*|bible|biblical|qur\W?an|koran|torah|scriptures?|gospel|'
        r'holy|sacred|saints?|angels?|heavens?|paradise|sins?|sinful|sinners?|bless\w*|baptis\w*|baptiz\w*|communion|'
        r'ramadan|eid|hajj|umrah|pilgrim\w*|fasting|muslims?|islam\w*|christians?|jews?|jewish|hindus?|hinduism|'
        r'buddh\w*|sikh\w*|atheis\w*|religio\w*|faith|pious|devout|crucif\w*|rosary|mantra|karma|nirvana|afterlife|'
        r'reincarnation|zodiac|horoscope|astrolog\w*|ritual|rituals|sacrifice|sacrificial|halal|haram|kosher|'
        r'hallelujah|amen|inshallah|mashallah|bismillah|lent|advent|diwali|hanukkah|passover|yom kippur|vesak'),
    'rude': _rx(
        r'fuck\w*|shit\w*|bitch\w*|bastards?|assholes?|damn\w*|dick|cock|pussy|slut\w*|whores?|cunt|nigg\w*|fagg?ots?|'
        r'retard\w*|morons?|dumb|jerk|scum|racis\w*|sexis\w*|bigot\w*|xenophob\w*|hatred|hateful|'
        r'cripple\w*|midgets?|spastic|massacre|genocide|tortur\w*|rape|rapist|molest\w*|terroris\w*|suicid\w*|assassin\w*|'
        r'behead\w*|lynch\w*|hostage|incite\w*|incitement|extremis\w*|jihad\w*|crusade\w*|'
        r'shut up|piss\w*|crap|screw you|go to hell|bullshit|badass'),
    'doubtful': _rx(
        r'incense|dolls?|puppets?|marionettes?|mannequins?|statues?|idols?|effigy|effigies|lucky charms?|evil eye|nazar'),
    'politics': _rx(
        r'govern\w*|politic\w*|president\w*|prime minister|ministers?|ministry|parliament\w*|senat\w*|congress|elections?|'
        r'vot(?:e|es|ed|ing|ers?)|campaign\w*|part(?:y|ies) (?:leader|member)|armies|army|soldiers?|troops?|war|wars|'
        r'battles?|battlefield|weapons?|missiles?|air force|naval forces?|refugees?|sanctions?|border (?:guard|control)|'
        r'democra\w*|dictator\w*|regime|protest\w*|riots?|rebels?|occupation|colony|colonies|colonial\w*|independence day|national anthem|flag'),
    'brand/person': _rx(
        r'coca[- ]?cola|pepsi|mcdonald\w*|nike|adidas|google|facebook|instagram|tiktok|whatsapp|youtube|netflix|amazon|'
        r'ikea|starbucks|samsung|iphone|ipad|lego|barbie|disney|pok[eé]mon|nutella|walmart|toyota|ferrari|tesla|'
        r'einstein|newton|messi|ronaldo|trump|obama|putin|biden|michael jackson|elvis|beyonc\w*|shakespeare|napoleon|hitler|'
        r'mohamm?ed|moses|abraham|buddha|muhammad|gandhi|mandela'),
}
# Neutral wording that merely contains a screened stem stays (checked before the categories).
_SCREEN_OK = re.compile(
    r'\b(?:morning|evening|daily|weekly|bedtime|habit)[- ]ritual|\bmorning ritual|\bevening ritual|ritual-?stack|'
    r'screen[- ]time|dumbbells?|gin(?:ger)\w*|rum(?:or|our)\w*|passion|affair\w* of|public affairs|current affairs|'
    r'foreign affairs|boarding|boar\w*d|aboard|cockpit|cocktail sauce|escort\w* (?:service )?card|hogwash|'
    r'seduc\w* by|angel investor|lentil|lent (?:the|me)|wager (?:of)? time|jerk (?:chicken|spice)|holy basil|gods?-given|'
    r'good (?:morning|evening|night)|goodbye', re.I)
_SCREEN_ORDER = ('haram', 'religious', 'rude', 'doubtful', 'politics', 'brand/person')


def screen(text):
    """-> category ('haram' | 'religious' | 'rude' | 'doubtful' | 'politics' | 'brand/person') for an English concept or phrase, else None."""
    t = unicodedata.normalize('NFC', str(text or ''))
    if not t.strip():
        return None
    t = _SCREEN_OK.sub(' ', t)
    for cat in _SCREEN_ORDER:
        if SCREEN[cat].search(t):
            return cat
    return None


# The same ideas in translated cells: only unambiguous whole words per script (never a substring test, never a short
# word that means something else elsewhere: ar شراب = syrup, ar جنس = material, hr puta = times, ms salak = a fruit).
_CELL_TERMS = {
    'religious': [
        'الله', 'اللہ', 'مسجد', 'كنيسة', 'كنيسه', 'صلاة', 'نماز', 'دعاء', 'إن شاء', 'ان شاء', 'ماشاء', 'ما شاء', 'بسم', 'سبحان', 'الحمد', 'السلام عليكم',
        'السلام علیکم', 'церковь', 'мечеть', 'молитва', 'аллах', 'храм', 'църква', 'црква', 'џамија', 'dieu', 'dios', 'deus', 'tanrı', 'tuhan',
        'kirche', 'église', 'iglesia', 'igreja', 'chiesa', 'kościół', 'mecset', 'templom', 'moskee', 'kerk', 'moské', 'kyrka', 'kirkko', 'moskeija',
        'camii', 'masjid', 'gereja', 'nhà thờ', '教堂', '清真寺', '寺庙', '祈祷', '礼拜', '上帝', '佛', '教会', '神社', '祈り', '교회', '기도', '하나님',
        'โบสถ์', 'มัสยิด', 'พระเจ้า', 'चर्च', 'मंदिर', 'मस्जिद', 'प्रार्थना', 'भगवान', 'ঈশ্বর', 'মসজিদ', 'গির্জা', 'মন্দির', 'ਗੁਰਦੁਆਰਾ', 'கோவில்',
        'தேவாலயம்', 'ದೇವಸ್ಥಾನ', 'ക്ഷേത്രം', 'ეკლესია', 'եկեղեցի', 'εκκλησία', 'τζαμί', 'θεός', 'ναός', 'προσευχή',
    ],
    'haram': [
        'سيجارة', 'سجائر', 'سيجار', 'تبغ', 'تدخين', 'сигарета', 'сигареты', 'табак', 'курение', 'tabac', 'tabaco', 'tabacco',
        'cigarette', 'cigarro', 'zigarette', 'sigara', 'tütün', 'rokok', 'tembakau', 'thuốc lá', '香烟', '香菸', '烟草', '菸草', '吸烟',
        'たばこ', 'タバコ', '담배', '흡연', 'บุหรี่', 'ยาสูบ', 'सिगरेट', 'तंबाकू', 'তামাক', 'سگریت', 'تمباکو', 'σιγάρο', 'τσιγάρο', 'καπνός',
        'خمر', 'نبيذ', 'كحول', 'خنزير', 'قمار', 'ميسر', 'مخدرات', 'إباحي', 'مشروب كحولي', 'алкоголь', 'вино', 'пиво', 'водка', 'казино', 'наркотики',
        'alkohol', 'alcool', 'alcohol', 'alkol', 'vodka', 'schwein', 'porc', 'cerdo', 'porco', 'maiale', 'varkensvlees', 'kasino', 'casino', 'şarap',
        'domuz', 'minuman keras', 'rượu', 'lợn', '啤酒', '猪肉', '赌博', '毒品', '맥주', '돼지고기', '도박', 'เหล้า', 'เบียร์', 'การพนัน', 'शराब',
        'सूअर', 'जुआ', 'মদ', 'শুকর', 'জুয়া', 'ਸ਼ਰਾਬ', 'பன்றி', 'పంది', 'ಹಂದಿ', 'പന്നി', 'κρασί', 'μπύρα', 'χοιρινό',
    ],
    'rude': [
        'غبي', 'لعنة', 'عاهرة', 'احمق', 'أحمق', 'اللعنة', 'тупой', 'идиот', 'дурак', 'сука', 'блять', 'хуй', 'пизда', 'putain', 'merde', 'connard',
        'scheiße', 'scheisse', 'arschloch', 'mierda', 'cabrón', 'gilipollas', 'cazzo', 'stronzo', 'vaffanculo', 'kurwa', 'gówno', 'aptal', 'orospu',
        'bodoh', 'sialan', 'bangsat', 'đồ ngốc', '混蛋', '他妈的', '傻瓜', '笨蛋', '바보', '씨발', 'ばか', 'バカ', 'くそ', 'โง่', 'เหี้ย', 'बेवकूफ',
        'βλάκας', 'μαλάκας',
    ],
}
_NB = r'[\w\u0300-\u036f\u0900-\u0eff\u1000-\u109f]'   # word characters incl. combining marks of Indic/Thai scripts
_CELL_RE = {}
for _cat, _terms in _CELL_TERMS.items():
    _CELL_RE[_cat] = re.compile(r'(?<!' + _NB + r')(?:ال|[وبلفك]ال)?(?:' + '|'.join(re.escape(w) for w in sorted(set(_terms), key=len, reverse=True))
                                + r')(?!' + _NB + r')', re.I)
# Neutral everyday farewells that contain a religious stem in some languages stay.
_CELL_OK = re.compile(r'خدا ?حافظ|اللہ حافظ|الله حافظ', re.I)


def cell_screen(term):
    """-> category when a translated word or phrase is haram / religious / rude in its own language, else None."""
    t = unicodedata.normalize('NFC', str(term or '')).strip()
    if not t:
        return None
    t2 = _CELL_OK.sub(' ', t)
    for cat in ('religious', 'haram', 'rude'):
        if _CELL_RE[cat].search(t2):
            return cat
    return None


_EXPLAIN = re.compile(r'\b(?:which is|that is|that has|which has|used to|someone who|a person who|something that|a kind of)\b|'
                      r'\s[-–—]\s|[;:]', re.I)


def phrase_problem(text, script='Latn', en=''):
    """A phrase/sentence cell: -> reason or None. Stricter than term_problem (no brackets, digits, ellipsis,
    mixed scripts, explanatory tails); never raises, the caller quarantines."""
    t = str(text or '').strip()
    if not t or len(t) > PHRASE_LIMIT or '\n' in t or '<' in t or '{' in t:
        return 'bad text'
    if re.search(r'[()\[\]]|\.\.\.|…', t):
        return 'brackets or ellipsis'
    if re.search(r'\d', t) and not re.search(r'\d', en):
        return 'digits'
    if len(t.split()) > 14:
        return 'too long, explanatory'
    if _script_problem(t, script):
        return f'not in {script} script'
    if _EXPLAIN.search(t) and not _EXPLAIN.search(en):
        return 'explanatory construction'
    cat = cell_screen(t) or screen(t if script == 'Latn' else '')
    if cat:
        return f'screen: {cat}'
    if finance_term(t, en):
        return 'money matter (tax, bank, interest, insurance, loan)'
    return None
