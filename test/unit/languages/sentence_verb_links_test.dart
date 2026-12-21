import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/content_records.dart';
import 'package:future_os/features/languages/domain/sentence_verb_links.dart';

/// T09 and T12 at the contract, where a wrong link would be born.
///
/// The generator decides what a sentence proves; this reader decides what
/// the phone may believe. A half-downloaded update can leave sentences
/// and verbs from two versions side by side, so every span is proved
/// again here, and anything the app cannot prove renders as absence.

Map<String, dynamic> _link({
  String verb = 'V1',
  String facet = 'present|1sg',
  String evidence = 'phrase',
  int tier = 1,
  String surface = 'Ich komme',
  int start = 0,
  int? length,
}) => {
  'verb_id': verb,
  'facet': facet,
  'evidence': evidence,
  'tier': tier,
  'surface': surface,
  'start': start,
  'length': length ?? surface.length,
};

Map<String, dynamic> _sentence(
  List<Map<String, dynamic>> links, {
  String id = 'S1',
  String text = 'Ich komme aus Amman.',
  int v = 1,
}) => {
  'sentence_id': id,
  'text': text,
  'verb_links': {'v': v, 'links': links},
};

void main() {
  test('a documented link reads back whole', () {
    final links = sentenceVerbLinks(_sentence([_link()]));
    expect(links, hasLength(1));
    expect(links.single.verbId, 'V1');
    expect(links.single.facet, 'present|1sg');
    expect(links.single.evidence, 'phrase');
    expect(links.single.surface, 'Ich komme');
  });

  test('T12: an inflected surface alone proves nothing here', () {
    // No field, no link. The reader has no rules to derive go from went
    // with, and that is the point: derivation is where wented comes from.
    expect(
      sentenceVerbLinks({'sentence_id': 'S1', 'text': 'He went home.'}),
      isEmpty,
    );
    // And evidence the generator measures but never ships — a syncretic
    // subset, a verb without a column — is absence, not a weaker chip.
    for (final evidence in ['column', 'verb', 'ambiguous', 'inferred']) {
      expect(
        sentenceVerbLinks(_sentence([_link(evidence: evidence)])),
        isEmpty,
        reason: evidence,
      );
    }
  });

  test('a span whose surface moved drops its link, not the sentence', () {
    expect(sentenceVerbLinks(_sentence([_link(start: 4)])), isEmpty);
    expect(sentenceVerbLinks(_sentence([_link(surface: 'Ich gehe')])), isEmpty);
    expect(sentenceVerbLinks(_sentence([_link(length: 99)])), isEmpty);
    expect(sentenceVerbLinks(_sentence([_link(start: -1)])), isEmpty);
    final s = SentenceItem.parse(_sentence([_link(start: 4)]));
    expect(s, isNotNull);
    expect(s!.text, 'Ich komme aus Amman.');
    expect(s.verbLinks, isEmpty);
  });

  test('a facet that does not name a cell never reaches verbCheck', () {
    for (final facet in ['present', 'present|', '|1sg', 'present|1sg|x', '']) {
      expect(sentenceVerbLinks(_sentence([_link(facet: facet)])), isEmpty, reason: facet);
    }
  });

  test('a version this app does not speak renders as absence', () {
    expect(sentenceVerbLinks(_sentence([_link()], v: 2)), isEmpty);
    expect(sentenceVerbLinks(_sentence([_link(tier: 9)])), isEmpty);
  });

  test('one table per verb and cell, in the order the sentence says them', () {
    final links = sentenceVerbLinks(
      _sentence(
        [
          _link(verb: 'V2', facet: 'present|3sg', surface: 'arbeitet', start: 18),
          _link(),
          _link(),
        ],
        text: 'Ich komme, und er arbeitet hier.',
      ),
    );
    expect([for (final l in links) l.verbId], ['V1', 'V2']);
  });

  test('T09: the same text under two ids stays two sentences', () {
    // Identity is the id, never the words. Both parse, each keeps its own
    // link, and pairing a meaning onto one cannot touch the other.
    final a = SentenceItem.parse(_sentence([_link()], id: 'S1'))!;
    final b = SentenceItem.parse(
      _sentence([_link(verb: 'V9', facet: 'past|1sg')], id: 'S2'),
    )!;
    expect(a.text, b.text);
    expect(a.withMeaning('I come from Amman.').verbLinks.single.verbId, 'V1');
    expect(b.withMeaning('I am from Amman.').verbLinks.single.verbId, 'V9');
    expect(a.withMeaning('x').id, 'S1');
  });

  test('T14: a uniform column is a cell, with no person invented for it', () {
    // Japanese has no person in this column to distinguish; the facet is a
    // filled row of the column, and the evidence says what was proved.
    final links = sentenceVerbLinks(
      _sentence(
        [
          _link(
            facet: 'present_polite|1sg',
            evidence: 'column_uniform',
            surface: '買います',
            start: 8,
          ),
        ],
        text: '私たちは市場で新鮮なパンを買います。',
      ),
    );
    // The span is the generator's to prove and this reader's to check; a
    // wrong offset in a no-space script drops the link like any other.
    expect(links, isEmpty);
    final right = sentenceVerbLinks(
      _sentence(
        [
          _link(
            facet: 'present_polite|1sg',
            evidence: 'column_uniform',
            surface: '買います',
            start: 13,
          ),
        ],
        text: '私たちは市場で新鮮なパンを買います。',
      ),
    );
    expect(right.single.evidence, 'column_uniform');
  });
}
