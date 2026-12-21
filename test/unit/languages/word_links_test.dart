import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/record_access.dart';
import 'package:future_os/features/languages/domain/sentence_tiles.dart';
import 'package:future_os/features/languages/domain/word_links.dart';

/// A word's examples against a phone that may not hold their other end.
///
/// Absence is the ordinary case twice over here: most words carry no
/// `links` field at all, and a link whose section was never downloaded has
/// to resolve to nothing rather than to a placeholder. The cases that
/// matter most are the dishonest ones the reader must refuse — a parallel
/// inference shown as an example, a span that moved while an update was
/// half downloaded, a known word highlighted over the wrong characters.
void main() {
  final records = <String, Rec>{
    'sentences|S1': {'sentence_id': 'S1', 'text': 'Das Haus ist klein.'},
    'sentences|S2': {'sentence_id': 'S2', 'text': 'Ich wohne hier.'},
    'conversations|D1': {
      'dialogue_id': 'D1',
      'turns': [
        {'text': 'Guten Tag!'},
        {'text': 'Das Haus ist klein.'},
      ],
    },
    'collocations|C1': {'collocation_id': 'C1', 'form': 'ein kleines Haus'},
  };
  Rec? recordOf(String section, String id) => records['$section|$id'];

  Rec word() => {
    'id': 'W1',
    'value': 'Haus',
    'links': {
      'v': 1,
      'sentences': [
        {
          'kind': 'exact',
          'section': 'sentences',
          'item_id': 'S1',
          'surface': 'Haus',
          'start': 4,
          'length': 4,
        },
        {'kind': 'parallel', 'section': 'sentences', 'item_id': 'S2'},
        {
          'kind': 'exact',
          'section': 'sentences',
          'item_id': 'S999',
          'surface': 'Haus',
          'start': 0,
          'length': 4,
        },
      ],
      'examples': [
        {
          'kind': 'corpus',
          'section': 'conversations',
          'item_id': 'D1',
          'field': 'turns',
          'index': 1,
          'surface': 'Haus',
          'start': 4,
          'length': 4,
        },
      ],
      'collocation': {
        'kind': 'derived',
        'section': 'collocations',
        'item_id': 'C1',
        'surface': 'Haus',
        'start': 12,
        'length': 4,
      },
    },
  };

  test('an observed sentence resolves, with its meaning and span', () {
    final out = wordExamples(word(), recordOf: recordOf, meanings: {'sentences|S1': 'البيت صغير.'});
    // The dialogue turn quotes the same sentence, so it is not a second
    // example, and the missing sentence and the inference stay out.
    expect(out, hasLength(1));
    expect(out.single.text, 'Das Haus ist klein.');
    expect(out.single.meaning, 'البيت صغير.');
    expect(out.single.text.substring(out.single.start!, out.single.start! + 4), 'Haus');
  });

  test('the parallel layer stays off until somebody reads it', () {
    expect(parallelWordLinksOn, isFalse);
    final on = wordExamples(word(), recordOf: recordOf, meanings: const {}, includeParallel: true);
    expect(on.map((e) => e.kind), contains('parallel'));
    expect(on.firstWhere((e) => e.kind == 'parallel').start, isNull);
  });

  test('no field, another version, or an empty phone is an empty list', () {
    expect(wordExamples({'id': 'W1'}, recordOf: recordOf, meanings: const {}), isEmpty);
    final future = word()..['links'] = {'v': 99, 'sentences': <dynamic>[]};
    expect(wordExamples(future, recordOf: recordOf, meanings: const {}), isEmpty);
    expect(wordExamples(word(), recordOf: (_, _) => null, meanings: const {}), isEmpty);
    expect(wordCollocation(word(), recordOf: (_, _) => null), isNull);
  });

  test('a span that moved on a half-updated phone drops the example', () {
    final moved = <String, Rec>{
      'sentences|S1': {'sentence_id': 'S1', 'text': 'Ein grosses Haus steht hier.'},
    };
    expect(wordExamples(word(), recordOf: (s, id) => moved['$s|$id'], meanings: const {}), isEmpty);
  });

  test('a graded body windows around the word and says it was cut', () {
    final body = '${'Wort ' * 60}Das Haus ist klein. ${'Ende ' * 60}';
    final w = {
      'id': 'W1',
      'value': 'Haus',
      'links': {
        'v': 1,
        'examples': [
          {
            'kind': 'corpus',
            'section': 'graded_texts',
            'item_id': 'GT1',
            'field': 'body',
            'surface': 'Haus',
            'start': body.indexOf('Haus'),
            'length': 4,
          },
        ],
      },
    };
    final out = wordExamples(
      w,
      recordOf: (s, id) => {'text_id': 'GT1', 'body': body},
      meanings: const {},
    );
    expect(out.single.text, startsWith('…'));
    expect(out.single.text, endsWith('…'));
    expect(out.single.text.length, lessThan(body.length));
    expect(out.single.text.substring(out.single.start!, out.single.start! + 4), 'Haus');
  });

  test('the collocation resolves through its own section', () {
    expect(wordCollocation(word(), recordOf: recordOf)?['form'], 'ein kleines Haus');
  });

  test('the known-spans contract is the one the breakdown reads', () {
    // The generator writes UTF-16 spans into the sentence record, and
    // sentence_tiles.dart is their only reader. This test holds the two
    // halves to the same shape: a Thai house highlighted whole, never
    // split into crazy plus a letter.
    final out = sentenceBreakdown(
      'th',
      'ฉันอาศัยอยู่ในบ้านหลังเล็ก.',
      knownSpans: [
        {'concept_id': 'W1', 'surface': 'บ้าน', 'start': 14, 'length': 4},
      ],
      policy: 'recommended',
    );
    expect(out!.segments.map((s) => s.text).join(), 'ฉันอาศัยอยู่ในบ้านหลังเล็ก.');
    expect(out.segments.where((s) => s.conceptId != null).single.text, 'บ้าน');
  });
}
