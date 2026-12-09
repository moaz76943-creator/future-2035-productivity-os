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
