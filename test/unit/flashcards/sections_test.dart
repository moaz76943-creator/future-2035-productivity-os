import 'dart:io';
import 'dart:ui' show Locale;

import 'package:future_os/features/flashcards/application/section_names.dart';
import 'package:future_os/features/flashcards/data/word_packs.dart';
import 'package:future_os/features/flashcards/sections/pack_regroup.dart';
import 'package:future_os/features/flashcards/sections/section_assign.dart';
import 'package:future_os/features/flashcards/sections/section_edits.dart';
import 'package:future_os/features/flashcards/sections/section_tree.dart';
import 'package:future_os/features/flashcards/sections/taxonomy.dart';
import 'package:flutter_test/flutter_test.dart';

Taxonomy _tax() => Taxonomy.parse(
  File('assets/taxonomy/sections.json').readAsStringSync(),
  File('assets/taxonomy/alias.json').readAsStringSync(),
);

void main() {
  final tax = _tax();

  test('old keys regroup into the new tree, unknown keys stay', () {
    expect(tax.remapKey('home.kitchen.bowl'), 'home.kitchen_dishes.bowl');
    expect(tax.remapKey('life.body_health.heart'), 'body.body_organs.heart');
    expect(tax.remapKey('study.core_verbs.unlisted'), 'language.verbs_manage.unlisted');
    expect(tax.remapKey('study_and_work.career_and_travel.x'), 'study_and_work.career_and_travel.x');
    expect(tax.remapKey('home'), 'home');
    expect(tax.leafOfKey('life.body_health.heart'), 'body_organs');
    expect(tax.leafOfKey('body.body_organs.heart'), 'body_organs');
    expect(tax.leafOfKey('v_sq_00715'), isNull);
  });

  test('a pack is regrouped for every language alike, words and levels follow', () {
    const pack = WordPack(
      names: {},
      items: {'life.body_health.heart': 'Herz', 'home.kitchen.bowl': 'Schüssel', 'x.y.z': 'Zed'},
      levels: {'life.body_health.heart': 'A2'},
    );
    final g = pack.regrouped(tax);
    expect(g.items['body.body_organs.heart'], 'Herz');
    expect(g.items['home.kitchen_dishes.bowl'], 'Schüssel');
    expect(g.items['x.y.z'], 'Zed');
    expect(g.levels['body.body_organs.heart'], 'A2');
    expect(g.branchOrder.first, 'home.kitchen_dishes');
    expect(g.branchOrder, contains('body.body_organs'));
    expect(g.names, isEmpty);
    expect(pack.regrouped(tax, english: true).names['home.kitchen_dishes'], isNotEmpty);
    expect(leafByWord(g, tax)['herz'], 'body_organs');
  });

  test('titles of one language by id, missing ones left out', () {
    final t = tax.localTitles({'Home': 'Haus', 'Kitchen & table': 'Küche'});
    expect(t['home'], 'Haus');
    expect(t['home.kitchen_dishes'], 'Küche');
    expect(t.containsKey('body'), isFalse);
  });

  test('title file code of a locale: language, Traditional Chinese on its own', () {
    expect(sectionNamesCode(const Locale('en', 'GB')), 'en');
    expect(sectionNamesCode(const Locale('pt', 'BR')), 'pt');
    expect(sectionNamesCode(const Locale('zh')), 'zh');
    expect(sectionNamesCode(const Locale('zh', 'CN')), 'zh');
    expect(sectionNamesCode(const Locale('zh', 'TW')), 'zh_Hant');
    expect(sectionNamesCode(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')), 'zh_Hant');
  });

  test('card tags: hand-made section wins and other tags stay', () {
    expect(sectionTagOf('A1 Home sec_kitchen_dishes'), 'kitchen_dishes');
    expect(sectionTagOf('A1 Home'), isNull);
    expect(withSectionTag('A1 sec_old mine', 'u2'), 'A1 mine sec_u2');
    expect(withSectionTag('A1 sec_old', null), 'A1');
    expect(sectionOfCard(tags: '', front: ' Herz ', byWord: {'herz': 'body_organs'}), 'body_organs');
    expect(sectionOfCard(tags: 'sec_u1', front: 'Herz', byWord: {'herz': 'body_organs'}), 'u1');
    expect(sectionOfCard(tags: '', front: 'mine', byWord: {}), isNull);
  });

  test('edits survive a round trip and a damaged value means no edits', () {
    var e = const SectionEdits().rename('l:bathroom', ' Bad ').setHidden('l:senses', true).setPinned('g:food', true);
    final (e2, node) = e.addCustom('g:home', 'Balcony', emoji: '🌿');
    e = e2.reorder('root', ['g:food', 'g:home']).mergeInto('l:bedroom', 'l:furniture');
    final back = SectionEdits.decode(e.encode());
    expect(back.titles['l:bathroom'], 'Bad');
    expect(back.hidden, {'l:senses'});
    expect(back.pinned, ['g:food']);
    expect(back.custom.single.uid, 'c:${node.id}');
    expect(back.order['root'], ['g:food', 'g:home']);
    expect(back.resolve('l:bedroom'), 'l:furniture');
    expect(back.nextId, 2);
    expect(SectionEdits.decode('not json').titles, isEmpty);
    expect(SectionEdits.decode(null).custom, isEmpty);
    expect(e.mergeInto('l:furniture', 'l:bedroom').merged.containsKey('l:furniture'), isFalse);
    expect(e.removeCustom('c:u1').custom, isEmpty);
  });

  test('the tree shows only sections with words, applies edits and counts upward', () {
    String name(SecNode n) => n.en;
    const stats = {
      'kitchen_dishes': SectionStats(total: 10, due: 2, mastered: 5),
      'bathroom': SectionStats(total: 4),
      'senses': SectionStats(total: 3),
      'other': SectionStats(total: 1),
    };
    var views = buildSectionTree(tax: tax, edits: const SectionEdits(), statsById: stats, nameOf: name, otherTitle: 'Mine');
    expect(views.map((v) => v.node.id), ['home', 'body', 'other']);
    final home = views.first;
    expect(home.stats.total, 14);
    expect(home.children.map((c) => c.node.id), ['bathroom', 'kitchen']);
    expect(home.children.last.shortcut.node.id, 'kitchen_dishes');
    expect(views.last.title, 'Mine');

    final edits = const SectionEdits()
        .rename('g:home', 'My house')
        .setHidden('l:senses', true)
        .setPinned('g:body', true)
        .mergeInto('l:bathroom', 'l:kitchen_dishes');
    views = buildSectionTree(tax: tax, edits: edits, statsById: stats, nameOf: name, otherTitle: 'Mine');
    expect(views.map((v) => v.node.id), ['home', 'other']);
    expect(views.first.title, 'My house');
    expect(views.first.stats.total, 14);
    expect(views.first.children.single.shortcut.stats.total, 14);

    final (withCustom, c) = const SectionEdits().addCustom('root', 'Trip');
    views = buildSectionTree(tax: tax, edits: withCustom, statsById: {c.id: const SectionStats(total: 2)}, nameOf: name);
    expect(views.single.title, 'Trip');
    expect(views.single.stats.total, 2);
  });
}
