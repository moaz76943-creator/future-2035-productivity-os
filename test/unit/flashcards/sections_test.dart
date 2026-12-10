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
    expect(tax.remapKey('home.kitchen.bowl'), 'home.kitchen.bowl');
    expect(tax.remapKey('life.body_health.heart'), 'body.body.heart');
    expect(tax.remapKey('study.core_verbs.unlisted'), 'verbs.verbs_work.unlisted');
    expect(tax.remapKey('study_and_work.career_and_travel.x'), 'study_and_work.career_and_travel.x');
    expect(tax.remapKey('home'), 'home');
    expect(tax.sectionOfKey('life.body_health.heart'), 'body');
    expect(tax.sectionOfKey('body.body.heart'), 'body');
    expect(tax.sectionOfKey('body.body_organs.heart'), 'body'); // key of the 3-level tree
    expect(tax.sectionOfKey('v_sq_00715'), isNull);
  });

  test('ids and uids of the old 3-level tree land in the merged section', () {
    expect(tax.canonicalId('bathroom'), 'bathroom');
    expect(tax.canonicalId('bedroom_bath'), 'bedroom');
    expect(tax.canonicalId('kitchen_dishes'), 'kitchen');
    expect(tax.canonicalId('furniture'), 'furniture');
    expect(tax.canonicalId('u1'), 'u1');
    expect(tax.section('body_organs')?.id, 'body');
    expect(tax.groupOfSection('bedding_laundry'), 'home');
    expect(tax.migrateUid('l:bedroom_bath'), 'l:bedroom');
    expect(tax.migrateUid('s:kitchen'), 'g:home');
    expect(tax.migrateUid('c:u1'), 'c:u1');
    // Every group has several sections, every section holds words directly.
    for (final g in tax.groups) {
      expect(g.children.length, greaterThan(1), reason: g.id);
      expect(g.children.every((s) => s.kind == SecKind.section && s.children.isEmpty), isTrue);
    }
  });

  test('a pack is regrouped for every language alike, words and levels follow', () {
    const pack = WordPack(
      names: {},
      items: {'life.body_health.heart': 'Herz', 'home.kitchen.bowl': 'Schüssel', 'x.y.z': 'Zed'},
      levels: {'life.body_health.heart': 'A2'},
    );
    final g = pack.regrouped(tax);
    expect(g.items['body.body.heart'], 'Herz');
    expect(g.items['home.kitchen.bowl'], 'Schüssel');
    expect(g.items['x.y.z'], 'Zed');
    expect(g.levels['body.body.heart'], 'A2');
    expect(g.branchOrder.first, 'home.kitchen');
    expect(g.branchOrder, contains('body.body'));
    expect(g.names, isEmpty);
    expect(pack.regrouped(tax, english: true).names['home.kitchen'], isNotEmpty);
    expect(sectionByWord(g, tax)['herz'], 'body');
  });

  test('titles of one language by id, missing ones left out', () {
    final t = tax.localTitles({'Home': 'Haus', 'Kitchen': 'Küche'});
    expect(t['home'], 'Haus');
    expect(t['home.kitchen'], 'Küche');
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
    expect(sectionTagOf('A1 Home sec_kitchen'), 'kitchen');
    expect(sectionTagOf('A1 Home'), isNull);
    expect(withSectionTag('A1 sec_old mine', 'u2'), 'A1 mine sec_u2');
    expect(withSectionTag('A1 sec_old', null), 'A1');
    expect(sectionOfCard(tags: '', front: ' Herz ', byWord: {'herz': 'body'}), 'body');
    expect(sectionOfCard(tags: 'sec_u1', front: 'Herz', byWord: {'herz': 'body'}), 'u1');
    expect(sectionOfCard(tags: '', front: 'mine', byWord: {}), isNull);
  });

  test('edits survive a round trip and a damaged value means no edits', () {
    var e = const SectionEdits().rename('l:bedroom_bath', ' Bad ').setHidden('l:senses_health', true).setPinned('g:food', true);
    final (e2, node) = e.addCustom('g:home', 'Balcony', emoji: '🌿');
    e = e2.reorder('root', ['g:food', 'g:home']).mergeInto('l:bedroom_bath', 'l:furniture');
    final back = SectionEdits.decode(e.encode());
    expect(back.titles['l:bedroom_bath'], 'Bad');
    expect(back.hidden, {'l:senses_health'});
    expect(back.pinned, ['g:food']);
    expect(back.custom.single.uid, 'c:${node.id}');
    expect(back.order['root'], ['g:food', 'g:home']);
    expect(back.resolve('l:bedroom_bath'), 'l:furniture');
    expect(back.nextId, 2);
    expect(SectionEdits.decode('not json').titles, isEmpty);
    expect(SectionEdits.decode(null).custom, isEmpty);
    expect(e.mergeInto('l:furniture', 'l:bedroom_bath').merged.containsKey('l:furniture'), isFalse);
    expect(e.removeCustom('c:u1').custom, isEmpty);
  });

  test('edits of the old 3-level tree are read through the new ids', () {
    final old = const SectionEdits()
        .rename('l:bathroom', 'Bad')
        .rename('l:furniture', 'Möbel')
        .mergeInto('l:bedroom', 'l:bathroom')
        .mergeInto('l:bedding_laundry', 'l:furniture');
    final (withCustom, _) = old.addCustom('s:kitchen', 'Spices shelf');
    final m = withCustom.migrated(tax.migrateUid);
    expect(m.titles, {'l:furniture': 'Möbel'}); // a title of a merged-in part is dropped
    expect(m.merged, isEmpty); // both ends now sit in the same section
    expect(m.custom.single.parent, 'g:home');
  });

  test('two levels: groups show their sections with words, edits apply, counts go up', () {
    String name(SecNode n) => n.en;
    const stats = {
      'kitchen_dishes': SectionStats(total: 10, due: 2, mastered: 5), // an id of the old tree
      'bathroom': SectionStats(total: 4),
      'senses': SectionStats(total: 3),
      'other': SectionStats(total: 1),
    };
    var views = buildSectionTree(tax: tax, rawEdits: const SectionEdits(), statsById: stats, nameOf: name, otherTitle: 'Mine');
    expect(views.map((v) => v.node.id), ['home', 'body', 'other']);
    final home = views.first;
    expect(home.stats.total, 14);
    expect(home.children.map((c) => c.node.id), ['bedroom_bath', 'kitchen']);
    expect(home.children.every((c) => c.children.isEmpty && c.node.holdsWords), isTrue);
    expect(views.last.title, 'Mine');

    final edits = const SectionEdits()
        .rename('g:home', 'My house')
        .setHidden('l:senses_health', true)
        .setPinned('g:body', true)
        .mergeInto('l:bedroom_bath', 'l:kitchen');
    views = buildSectionTree(tax: tax, rawEdits: edits, statsById: stats, nameOf: name, otherTitle: 'Mine');
    expect(views.map((v) => v.node.id), ['home', 'other']);
    expect(views.first.title, 'My house');
    expect(views.first.stats.total, 14);
    expect(views.first.children.single.stats.total, 14);

    final (withCustom, c) = const SectionEdits().addCustom('root', 'Trip');
    views = buildSectionTree(tax: tax, rawEdits: withCustom, statsById: {c.id: const SectionStats(total: 2)}, nameOf: name);
    expect(views.single.title, 'Trip');
    expect(views.single.stats.total, 2);

    // A section made inside a section is shown under its group: never a third level.
    final (deep, d) = const SectionEdits().addCustom('l:kitchen', 'Mugs');
    views = buildSectionTree(tax: tax, rawEdits: deep, statsById: {d.id: const SectionStats(total: 1)}, nameOf: name);
    expect(views.single.node.id, 'home');
    expect(views.single.children.single.title, 'Mugs');
  });
}
