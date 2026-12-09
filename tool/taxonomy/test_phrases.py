"""Phrase sections: structure, one section per phrase, levels, owner screen. Run: python3 -m pytest tool/taxonomy/test_phrases.py"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, '..', 'ai', 'packs'))
import phrase_build, rules


def test_tree_passes_its_own_rules():
    tree, _ = phrase_build.build()
    assert phrase_build.check(tree) == []


def test_every_phrase_has_one_section_and_a_level():
    tree, _ = phrase_build.build()
    seen = {}
    for g in tree['groups']:
        for s in g['sections']:
            for p in s['phrases']:
                assert p['level'] in phrase_build.LEVELS
                assert p['en'].lower() not in seen, (p['en'], seen.get(p['en'].lower()), s['id'])
                seen[p['en'].lower()] = s['id']


def test_no_phrase_is_caught_by_the_owner_screen():
    tree, dropped = phrase_build.build()
    assert not [d for d in dropped if d[1].startswith('screen')], dropped
    for g in tree['groups']:
        for s in g['sections']:
            for p in s['phrases']:
                assert not rules.screen(p['en']), p['en']
                assert not rules.phrase_problem(p['en'], 'Latn', p['en']), p['en']


def test_easier_phrases_come_first_in_every_section():
    tree, _ = phrase_build.build()
    for g in tree['groups']:
        for s in g['sections']:
            lv = [phrase_build.LEVELS.index(p['level']) for p in s['phrases']]
            assert lv == sorted(lv), s['id']


def test_generated_file_is_current():
    path = os.path.join(HERE, 'phrase_sections.json')
    if os.path.exists(path):
        on_disk = json.load(open(path, encoding='utf-8'))
        assert [g['id'] for g in on_disk['groups']] == [g['id'] for g in phrase_build.build()[0]['groups']]
