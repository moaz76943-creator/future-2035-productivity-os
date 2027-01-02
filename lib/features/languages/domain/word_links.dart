/// Where our own corpus actually uses a word, read from the derived
/// `links` field the pack builder merges into the word record.
///
/// Most words have no such field, and that is the honest shape of the data
/// rather than a gap in this file: the generator only writes a link where
/// the value was seen, or where the English twin of a parallel sentence
/// makes the concept likely, and it measured about a third of first-stage
/// words reaching an observed example. A treatment session therefore
/// designs around absence. The word's own card and its check are the
/// treatment; an example sentence is help that sometimes exists.
///
/// A link never carries a copy of the text it points at. It names a
/// section, a record, and where inside that record the surface stood, so a
/// section nobody downloaded resolves to nothing here and renders as
/// nothing on the screen — no download offered mid-session, which is the
/// catalog's standing rule, and no stale quotation left behind when a
/// later content version corrects the sentence. Spans count UTF-16 code
/// units because that is what a Dart string indexes; the Python generator
/// converts, and its checker proves every surface at its span.
library;

import 'record_access.dart';

/// Whether inferred parallel sentences may be shown.
///
/// Off, and not a preference. An exact link is an observation — the value
/// stands in that sentence and the English twin corroborates the sense —
/// while a parallel link only says the English sentence contains the
/// concept, so the translation probably expresses it, usually inflected,
/// sometimes rephrased away entirely. The plan made this layer the largest
/// addition precisely where inflection kills literal matching, which is
/// why it waits for an independent reader to judge a stratified sample
/// before a stuck learner is shown one as an example of the word.
const parallelWordLinksOn = false;

/// One readable example of a word, resolved against what is on the phone.
typedef WordExample = ({
  String text,
  String? meaning,
  String kind,
  String section,
  String itemId,

  /// The word's span inside [text], already adjusted where a long body
  /// was windowed around it. Null only for a parallel link, which claims
  /// no surface at all.
  int? start,
  int? length,
});

bool _spanHolds(String text, Rec link) {
  final surface = link.s('surface');
  final start = link.i('start'), length = link.i('length');
  if (surface == null || start == null || length == null) return false;
  if (start < 0 || length <= 0 || start + length > text.length) return false;
  return text.substring(start, start + length) == surface;
}

String? _textAt(Rec record, String field, int? index) {
  final v = record[field];
  if (index == null) return v is String && v.trim().isNotEmpty ? v : null;
  if (v is! List || index < 0 || index >= v.length) return null;
  final item = v[index];
  if (item is Map) {
    final t = item.cast<String, dynamic>().s('text');
    return t;
  }
  return item is String && item.trim().isNotEmpty ? item : null;
}

/// A graded body is a page, and the example in it is a sentence or two.
///
/// The window keeps the span with room on both sides and trims to a space
/// where the language writes them, so the excerpt rarely opens mid-word;
/// where it does not, the cut stays where the characters put it rather
/// than pretending to know a boundary nobody segmented. Ellipses mark the
/// cut honestly — an excerpt presented as a whole sentence would be a
/// quotation the author never wrote.
({String text, int start}) _window(String text, int start, int length) {
  const room = 110;
  if (text.length <= room * 2 + length) return (text: text, start: start);
  var from = start - room < 0 ? 0 : start - room;
  var to = start + length + room > text.length ? text.length : start + length + room;
  if (from > 0) {
    final space = text.indexOf(' ', from);
    if (space >= 0 && space < start) from = space + 1;
  }
  if (to < text.length) {
    final space = text.lastIndexOf(' ', to);
    if (space > start + length) to = space;
  }
  while (from < start && text[from].trim().isEmpty) {
    from++;
  }
  final head = from > 0 ? '… ' : '';
  final tail = to < text.length ? ' …' : '';
  return (
    text: '$head${text.substring(from, to).trimRight()}$tail',
    start: head.length + (start - from),
  );
}

/// The examples for one word that are actually on the phone, best first.
///
/// The generator already ordered them — observed sentences before corpus
/// examples, shorter and lower-level first inside each — so this keeps
/// that order and only removes what the phone cannot honour: a missing
/// section, a record a later version dropped, a locator that no longer
/// names text, a span whose surface moved. That last check matters more
/// than it looks. Links are derived once in C11 from the frozen body, but
/// a phone can hold sections from two content versions while an update
/// is half downloaded, and highlighting the wrong characters would teach
/// a reading nobody wrote.
///
/// The same text arriving twice — a grammar example that quotes a sentence
/// the sentence layer already found — shows once. Meeting it again under
/// another heading is not a second example.
List<WordExample> wordExamples(
  Rec word, {
  required Rec? Function(String section, String itemId) recordOf,
  required Map<String, String> meanings,
  bool includeParallel = parallelWordLinksOn,
}) {
  final links = word.nested('links');
  if (links == null || links.i('v') != 1) return const [];
  final out = <WordExample>[];
  final seenText = <String>{};

  void add(Rec link, String text, String? meaning) {
    final kind = link.s('kind') ?? '';
    if (kind == 'parallel') {
      if (!seenText.add(text.trim())) return;
      out.add((
        text: text,
        meaning: meaning,
        kind: kind,
        section: link.s('section') ?? 'sentences',
        itemId: link.s('item_id') ?? '',
        start: null,
        length: null,
      ));
      return;
    }
    if (!_spanHolds(text, link)) return;
    final cut = _window(text, link.i('start')!, link.i('length')!);
    if (!seenText.add(cut.text.trim())) return;
    out.add((
      text: cut.text,
      meaning: meaning,
      kind: kind,
      section: link.s('section') ?? '',
      itemId: link.s('item_id') ?? '',
      start: cut.start,
      length: link.i('length'),
    ));
  }

  for (final link in links.maps('sentences')) {
    final kind = link.s('kind');
    if (kind == 'parallel' && !includeParallel) continue;
    if (kind != 'exact' && kind != 'multiword' && kind != 'parallel') {
      continue;
    }
    final id = link.s('item_id');
    if (id == null) continue;
    final text = recordOf('sentences', id)?.s('text');
    if (text == null) continue;
    final meaning = meanings['sentences|$id'];
    add(link, text, meaning != null && meaning.trim().isNotEmpty ? meaning : null);
  }
  for (final link in links.maps('examples')) {
    final section = link.s('section'), id = link.s('item_id');
    final field = link.s('field');
    if (section == null || id == null || field == null) continue;
    final record = recordOf(section, id);
    if (record == null) continue;
    final text = _textAt(record, field, link.i('index'));
    if (text == null) continue;
    add(link, text, null);
  }
  return out;
}

/// The one word combination for this word, where its section came down.
///
/// Authored links may carry no span — an author can name a concept whose
/// dictionary form does not stand in the phrase exactly — so absence of a
/// span is not a defect here, while a span that no longer holds drops the
/// link for the same half-updated-phone reason as the examples.
Rec? wordCollocation(Rec word, {required Rec? Function(String section, String itemId) recordOf}) {
  final links = word.nested('links');
  if (links == null || links.i('v') != 1) return null;
  final link = links.nested('collocation');
  final id = link?.s('item_id');
  if (link == null || id == null) return null;
  final record = recordOf('collocations', id);
  final form = record?.s('form');
  if (record == null || form == null) return null;
  if (link.s('surface') != null && !_spanHolds(form, link)) return null;
  return record;
}

/// Known spans for a sentence that writes no spaces are not read here.
/// `sentence_tiles.dart` owns that display — its `sentenceBreakdown` takes
/// this contract's `known_spans` (concept, surface, UTF-16 start and
/// length) and proves each surface still stands where the linker saw it —
/// and a second reader in this file would be a second opinion about the
/// same characters, free to drift from the first.
