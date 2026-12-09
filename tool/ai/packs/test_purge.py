import os, sys
sys.path.insert(0, os.path.dirname(__file__))
import purge, rules


def test_finance_words_are_banned_but_homonyms_pass():
    for w in ('tax', 'tax form', 'bank', 'banker', 'credit card', 'insurance', 'interest', 'mortgage', 'loan'):
        assert rules.BANNED.search(w), w
    for w in ('taxi', 'river bank', 'power bank', 'shopping', 'installment', 'electronics'):
        assert not rules.BANNED.search(w), w
    assert rules.BANNED_AR.search('ضريبة') and not rules.BANNED_AR.search('كهرباء')


def test_purge_removes_from_concepts_and_packs_but_keeps_the_rest():
    concepts = {'life.shopping': {'tax': {'en': 'tax', 'emoji': ''}, 'coupon': {'en': 'coupon', 'emoji': ''}}}
    keys = purge.banned_keys(concepts, {'life.shopping.tax': 'tax'})
    assert keys == {'life.shopping.tax'}
    assert purge.drop_concepts(concepts, keys) == 1 and list(concepts['life.shopping']) == ['coupon']
    items = {'life.shopping.tax': 'vergi', 'life.shopping.coupon': 'kupon'}
    assert purge.split_pack(items, keys) == {'life.shopping.tax': 'vergi'} and items == {'life.shopping.coupon': 'kupon'}


def test_finance_term_screen():
    for w in ('impuestos', 'ضريبة الدخل', '银行', 'banque', 'sağlık sigortası', 'ธนาคารกลาง', '增值税', 'podatek'):
        assert rules.finance_term(w), w
    for w in ('税関', 'ऋणात्मक', 'vergiet', 'ٹیکسی', 'långt', 'riba', 'Bank'):
        assert not rules.finance_term(w), w
    assert not rules.finance_term('पावर बैंक', 'power bank')
    assert rules.term_problem('banque', 'Latn', 'savings') == 'money matter (tax, bank, interest, insurance, loan)'
    assert purge.split_pack({'a.x': 'impôt', 'a.y': 'maison'}, set()) == {'a.x': 'impôt'}


def test_unified_screen_words_and_cells():
    for w in ('beer', 'brothel', 'jackpot', 'mosque', 'prayer', 'Ramadan', 'church', 'holy', 'fuck', 'bastard', 'Coca-Cola', 'Michael Jackson', 'pork chop'):
        assert rules.screen(w), w
    for w in ('thank you', 'good morning', 'hello', 'goodbye', 'morning ritual', 'dumbbell', 'ginger', 'rumour', 'boarding pass', 'water', 'apple', 'screen time'):
        assert not rules.screen(w), w
    assert rules.cell_screen('مسجد') == 'religious' and rules.cell_screen('المسجد') == 'religious'
    assert rules.cell_screen('мечеть') == 'religious' and rules.cell_screen('啤酒') == 'haram' and rules.cell_screen('scheiße') == 'rude'
    for w in ('خدا حافظ', 'شکریہ', 'village', 'หมู่บ้าน', 'స్పందించు', 'na pola puta', 'جنس القماش', 'shukran'):
        assert not rules.cell_screen(w), w
    assert rules.concept_problem('mosque', {'en': 'mosque'}) == 'not allowed'
    assert rules.concept_problem('hello', {'en': 'hello'}) is None


def test_phrase_problem_catches_suspicious_phrases():
    assert rules.phrase_problem('Where is the station?', 'Latn', 'Where is the station?') is None
    assert rules.phrase_problem('Wo ist der Bahnhof?', 'Latn', 'Where is the station?') is None
    assert rules.phrase_problem('Wo ist (der) Bahnhof...', 'Latn', 'x') == 'brackets or ellipsis'
    assert rules.phrase_problem('Это станция, которая находится рядом', 'Latn', 'x') == 'not in Latn script'
    assert rules.phrase_problem('a ' * 20, 'Latn', 'x') == 'too long, explanatory'
    assert rules.phrase_problem('Dieu est grand', 'Latn', 'x') == 'screen: religious'
    assert rules.phrase_problem('Wo ist - der Bahnhof', 'Latn', 'x') == 'explanatory construction'


def test_screen_is_capped_when_a_rule_is_broken():
    concepts = {'a.b': {f'w{i}': {'en': 'beer', 'emoji': ''} for i in range(10)}}
    assert purge.screen_keys(concepts) == {}   # all 10 flagged: more than the cap, so none are applied
    ok = {'a.b': {**{f'w{i}': {'en': 'water', 'emoji': ''} for i in range(40)}, 'x': {'en': 'mosque', 'emoji': ''}}}
    assert purge.screen_keys(ok) == {'a.b.x': 'religious'}
