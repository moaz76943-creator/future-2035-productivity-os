/// The records the first screens read, typed; the rest stay maps until
/// their screen exists.
///
/// The builder normalises every section at build time (dynamic keys like
/// `base_form_de` never reach the phone), so Dart sees one schema per
/// section and these classes can be plain. Unknown fields are ignored and
/// missing optional ones stay null, because a content version that adds a
/// field must not break an app that predates it.
library;

import 'sentence_verb_links.dart';

String? _s(Map<String, dynamic> j, String k) {
  final v = j[k];
  return v is String && v.isNotEmpty ? v : null;
}

List<String> _list(Map<String, dynamic> j, String k) =>
    j[k] is List ? [for (final v in j[k] as List) '$v'] : const [];

/// One of the shared 15,000 concepts: where a word sits, in every language.
class Concept {
  const Concept({
    required this.id,
    required this.branch,
    required this.sectionMain,
    required this.sectionSub,
    this.en,
    this.senseNote,
    this.rank,
    this.dailyPathStage,
  });

  final String id;

  /// `basics.greetings`, or `world.common_02` for the 3,718 concepts that
  /// are not classified yet. The screen calls those general words out loud
  /// instead of inventing a topic or a level for them.
  final String branch;
  final String sectionMain;
  final String sectionSub;
  final String? en;
  final String? senseNote;

  /// Concept-frequency rank and the stage B1 derived from it, shipped by
  /// the builder from frequency/data. Null in a pack built before the
  /// builder carried them; the catalog then falls back visibly rather than
  /// pretending a branch shelf is a frequency.
  final int? rank;
  final int? dailyPathStage;

  bool get unclassified => branch == 'world.common_02';

  /// The curated picture key of this concept: `branch` plus the slug of its
  /// English name (`home.furniture` + `chair` = `home.furniture.chair`).
  ///
  /// This is the one bridge between the 15,000-concept matrix and the
  /// approved picture box, whose keys were minted exactly this way. It is
  /// derived from the concept itself, never from a word's spelling or its
  /// translation, so the same concept carries the same picture in every
  /// language and a different meaning (a different concept) can never
  /// borrow it. Null when the concept has no branch or English name to
  /// derive from: no key, no picture, never a guess.
  String? get pictureKey {
    final name = en?.trim().toLowerCase() ?? '';
    final slug = name.replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
    if (branch.isEmpty || slug.isEmpty) return null;
    return '$branch.$slug';
  }

  static Concept? parse(Map<String, dynamic> j) {
    final id = _s(j, 'id');
    if (id == null) return null;
    return Concept(
      id: id,
      branch: _s(j, 'branch') ?? '',
      sectionMain: _s(j, 'section_main') ?? '',
      sectionSub: _s(j, 'section_sub') ?? '',
      en: _s(j, 'en'),
      senseNote: _s(j, 'sense_note'),
      rank: j['rank'] is int ? j['rank'] as int : null,
      dailyPathStage: j['daily_path_stage'] is int ? j['daily_path_stage'] as int : null,
    );
  }
}

/// A word of one language, and its meaning in the language the learner
/// chose. The meaning is the same concept in the other language's file, so
/// it is never a gloss somebody wrote for one pair.
class WordItem {
  const WordItem({required this.id, required this.value, this.meaning, this.concept});

  final String id;
  final String value;

  /// Null when the other language does not have this concept. The row is
  /// hidden for that pair rather than filled from a third language.
  final String? meaning;
  final Concept? concept;
}

/// One of 5,000 sentences. Ids match 1:1 across languages, which is what
/// lets any language be the meaning of any other.
class SentenceItem {
  const SentenceItem({
    required this.id,
    required this.text,
    this.cefr,
    this.topic,
    this.grammarTag,
    this.register,
    this.registerNote,
    this.meaning,
    this.verbLinks = const [],
  });

  final String id;
  final String text;
  final String? cefr;
  final String? topic;
  final String? grammarTag;

  /// Formal, neutral or informal as this language itself draws the line,
  /// with its own note. Not a label translated from another language's
  /// manners.
  final String? register;
  final String? registerNote;
  final String? meaning;

  /// The verb cells this sentence proves, usually none. Absence is the
  /// ordinary case and renders as absence; see sentence_verb_links.dart
  /// for what a link has to prove before it may exist.
  final List<SentenceVerbLink> verbLinks;

  SentenceItem withMeaning(String? m) => SentenceItem(
    id: id,
    text: text,
    cefr: cefr,
    topic: topic,
    grammarTag: grammarTag,
    register: register,
    registerNote: registerNote,
    meaning: m,
    verbLinks: verbLinks,
  );

  static SentenceItem? parse(Map<String, dynamic> j) {
    final id = _s(j, 'sentence_id');
    final text = _s(j, 'text');
    if (id == null || text == null) return null;
    return SentenceItem(
      id: id,
      text: text,
      cefr: _s(j, 'cefr_level'),
      topic: _s(j, 'topic'),
      grammarTag: _s(j, 'grammar_tag'),
      register: _s(j, 'register'),
      registerNote: _s(j, 'register_note'),
      verbLinks: sentenceVerbLinks(j),
    );
  }
}

/// A verb as the index knows it: enough to search and list 1,512 verbs
/// without unpacking a single table.
class VerbIndexEntry {
  const VerbIndexEntry({
    required this.id,
    required this.tier,
    this.baseForm,
    this.lemmaEn,
    this.conceptIds = const [],
  });

  final String id;

  /// Which tier file holds the full table.
  final int tier;
  final String? baseForm;
  final String? lemmaEn;
  final List<String> conceptIds;

  String get tierFile => 'verbs_tier$tier';

  static VerbIndexEntry? parse(Map<String, dynamic> j) {
    final id = _s(j, 'verb_id');
    if (id == null) return null;
    return VerbIndexEntry(
      id: id,
      tier: j['tier'] is int ? j['tier'] as int : 1,
      baseForm: _s(j, 'base_form'),
      lemmaEn: _s(j, 'lemma_en'),
      conceptIds: _list(j, 'concept_ids'),
    );
  }
}

/// The identity a card carries for the item it came from.
///
/// The meaning language is part of it, so the same word with an Arabic
/// meaning and an English one is two cards by right, while adding the same
/// pair twice finds the card that already exists.
String contentKey({
  required String contentCode,
  required String sectionId,
  required String itemId,
  required String backCode,
}) => 'v2:$contentCode:$sectionId:$itemId:$backCode';

/// The identity of the deck the app keeps for one language, section and
/// meaning language. Found by this, never by its name.
String contentDeckKey({
  required String contentCode,
  required String sectionId,
  required String backCode,
}) => 'v2:deck:$contentCode:$sectionId:$backCode';

/// What a content key says, or null when the card was not made from content.
({String language, String section, String itemId, String back})? parseContentKey(String key) {
  final p = key.split(':');
  if (p.length != 5 || p.first != 'v2' || p[1] == 'deck') return null;
  return (language: p[1], section: p[2], itemId: p[3], back: p[4]);
}
