import 'dart:convert';
import 'dart:io';

import 'package:future_os/features/flashcards/application/section_prefs.dart';
import 'package:future_os/features/flashcards/presentation/widgets/sections_reorder_sheet.dart';
import 'package:future_os/features/flashcards/sections/section_tree.dart';
import 'package:future_os/features/flashcards/sections/taxonomy.dart';
import 'package:flutter_test/flutter_test.dart';

Taxonomy _tax() => Taxonomy.parse(
  File('assets/taxonomy/sections.json').readAsStringSync(),
  File('assets/taxonomy/alias.json').readAsStringSync(),
  File('assets/taxonomy/phrases.json').readAsStringSync(),
);

SectionView _view(String id) => SectionView(
  node: SecNode(kind: SecKind.section, id: id, en: id, emoji: '🙂'),
  title: id,
  stats: const SectionStats(),
  children: const [],
  pinned: false,
);

void main() {
  final tax = _tax();

  test('phrase groups and sections sit next to the word groups, ids never clash', () {
    final phrases = tax.groups.where((g) => g.isPhrase).toList();
    expect(phrases.length, 10);
    expect(tax.groups.where((g) => !g.isPhrase).length, 14);
    // Phrase ids ('ph_...') must not equal any word group or section id.
    final wordIds = {
      for (final g in tax.groups.where((g) => !g.isPhrase)) ...[g.id, for (final s in g.children) s.id],
    };
    final seen = <String>{};
    for (final g in phrases) {
      expect(wordIds.contains(g.id), isFalse, reason: g.id);
      expect(seen.add(g.id), isTrue, reason: g.id);
      for (final s in g.children) {
        expect(wordIds.contains(s.id), isFalse, reason: s.id);
        expect(seen.add(s.id), isTrue, reason: s.id);
        expect(s.isPhrase, isTrue, reason: s.id);
      }
    }
  });

  test('every phrase section of the source is in the app asset', () {
    final src = jsonDecode(File('tool/taxonomy/phrase_sections.json').readAsStringSync())
        as Map<String, dynamic>;
    for (final g in (src['groups'] as List).cast<Map<String, dynamic>>()) {
      for (final s in (g['sections'] as List).cast<Map<String, dynamic>>()) {
        expect(tax.section('ph_${s['id']}'), isNotNull, reason: '${s['id']}');
        expect(tax.groupOfSection('ph_${s['id']}'), 'ph_${g['id']}');
      }
    }
  });

  test('phrase keys find their section, word keys are untouched', () {
    expect(tax.sectionOfKey('phrases.airport.fasten_your_seatbelt_please'), 'ph_airport');
    expect(tax.sectionOfKey('phrases.no_such_section.x'), isNull);
    expect(tax.sectionOfKey('body.body.heart'), 'body');
    // A phrase section that shares its name with a word section stays separate.
    expect(tax.sectionOfKey('phrases.transport.some_phrase'), 'ph_transport');
    expect(tax.section('transport')?.isPhrase, isFalse);
  });

  test('the words or phrases choice is saved with the other section settings', () {
    final back = SectionPrefs.decode(const SectionPrefs(phrases: true, listMode: true).encode());
    expect(back.phrases, isTrue);
    expect(back.listMode, isTrue);
    expect(SectionPrefs.decode(null).phrases, isFalse);
    expect(SectionPrefs.decode('{"stats":true}').phrases, isFalse);
  });

  test('dragging inside one side keeps the cards of the other side where they are', () {
    final all = [_view('w1'), _view('p1'), _view('w2'), _view('p2'), _view('w3')];
    final words = [all[0], all[2], all[4]];
    expect(mergeSectionOrder(all, words, 2, 0), ['l:w3', 'l:p1', 'l:w1', 'l:p2', 'l:w2']);
    expect(mergeSectionOrder(all, words, 0, 1), ['l:w2', 'l:p1', 'l:w1', 'l:p2', 'l:w3']);
    expect(mergeSectionOrder(all, all, 0, 0), ['l:w1', 'l:p1', 'l:w2', 'l:p2', 'l:w3']);
  });
}
