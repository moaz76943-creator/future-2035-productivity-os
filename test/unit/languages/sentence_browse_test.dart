import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/content_records.dart';
import 'package:future_os/features/languages/domain/sentence_browse.dart';

/// The sentences list as a value: level, search, the verb-linked
/// minority, and the place the learner returns to.
void main() {
  SentenceItem s(String id, String text, {String cefr = 'A1', bool verb = false}) =>
      SentenceItem(
        id: id,
        text: text,
        cefr: cefr,
        meaning: 'meaning of $id',
        verbLinks: verb
            ? [
                (
                  verbId: 'V1',
                  facet: 'present|1sg',
                  evidence: 'phrase',
                  tier: 1,
                  surface: text.split(' ').first,
                  start: 0,
                  length: text.split(' ').first.length,
                ),
              ]
            : const [],
      );

  final all = [
    s('S1', 'Ich komme aus Amman', cefr: 'A2', verb: true),
    s('S2', 'Der Markt ist groß', cefr: 'A1'),
    s('S3', 'Ich gehe zum Markt', cefr: 'A2', verb: true),
    s('S4', 'Das Wasser ist kalt', cefr: 'A2'),
  ];
  final index = SentenceSearchIndex(all, lang: 'de');

  test('the verb filter finds the minority and counts it honestly', () {
    expect(index.verbLinkedCount, 2);
    expect(
      index.shown(const SentenceBrowseState(verbsOnly: true)).map((e) => e.id),
      ['S1', 'S3'],
    );
    final none = SentenceSearchIndex([s('S9', 'Ohne Verb')], lang: 'de');
    expect(none.verbLinkedCount, 0);
    expect(none.shown(const SentenceBrowseState(verbsOnly: true)), isEmpty);
  });

  test('level and verb filter compose; search still looks everywhere', () {
    expect(
      index.shown(const SentenceBrowseState(level: 'A2', verbsOnly: true)).map((e) => e.id),
      ['S1', 'S3'],
    );
    expect(
      index.shown(const SentenceBrowseState(level: 'A1', verbsOnly: true)),
      isEmpty,
    );
    // Search ignores the level chip, as it always has, and the verb
    // filter then narrows the search rather than replacing it.
    expect(
      index
          .shown(const SentenceBrowseState(level: 'A1', query: 'markt', verbsOnly: true))
          .map((e) => e.id),
      ['S3'],
    );
    expect(
      index.shown(const SentenceBrowseState(query: 'meaning of s2')).map((e) => e.id),
      ['S2'],
      reason: 'the meaning side is searched too',
    );
  });

  test('level items from the level index narrow the same way', () {
    expect(
      index
          .shown(const SentenceBrowseState(verbsOnly: true), levelItems: [all[1], all[2]])
          .map((e) => e.id),
      ['S3'],
    );
  });

  test('the browse state is a value: return is equality, not hope', () {
    const left = SentenceBrowseState(
      level: 'A2',
      query: 'markt',
      verbsOnly: true,
      scrollOffset: 640,
    );
    const back = SentenceBrowseState(
      level: 'A2',
      query: 'markt',
      verbsOnly: true,
      scrollOffset: 640,
    );
    expect(back, left);
    expect(back.hashCode, left.hashCode);
    expect(left.copyWith(clearLevel: true).level, isNull);
    expect(left.copyWith(query: '').query, '');
    expect(left.copyWith(verbsOnly: false).verbsOnly, isFalse);
    expect(left, isNot(left.copyWith(scrollOffset: 0)));
  });

  test('query folding matches the index folding', () {
    expect(foldSentenceQuery('  MARKT ', lang: 'de'), 'markt');
    expect(
      index
          .shown(SentenceBrowseState(query: foldSentenceQuery(' Markt', lang: 'de')))
          .map((e) => e.id),
      ['S2', 'S3'],
    );
  });
}
