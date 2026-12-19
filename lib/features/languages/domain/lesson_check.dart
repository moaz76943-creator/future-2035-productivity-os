/// The graded check the lesson player can honestly build from a record.
///
/// Nothing here invents content. A prompt and its answer both come from the
/// record itself (or, for words and sentences, from the same id in the
/// meaning language), and the wrong options are other records' real
/// answers, chosen deterministically so the same lesson is the same lesson
/// after a restart. Where a record cannot support a check — a dialogue
/// with key phrases but no gloss, a grammar card with no comprehension
/// questions, an adposition whose examples all contract it away — this
/// returns null, and the player records progress and schedules nothing.
/// That is B5's rule kept, not worked around: exposure without a check is
/// not a review, and a question the data does not support would teach
/// something nobody reviewed.
///
/// The sections whose data already carries its own check are not here.
/// Texts, episodes and track items bring questions, exercises and dictation
/// bring a generated answer, and a verb's check needs its tier downloaded
/// first, so the player builds that one from the table it just loaded.
library;

import '../../../core/text/apostrophe_fold.dart';
import 'code_labels.dart';
import 'record_access.dart';
import 'verb_cell_display.dart';

/// One prompt, its answer, and the tags their directions belong to.
class LessonPair {
  const LessonPair({
    required this.itemId,
    required this.prompt,
    required this.answer,
    required this.promptTag,
    required this.answerTag,
    this.group = '',
    this.caption,
  });

  final String itemId;
  final String prompt;
  final String answer;
  final String promptTag;
  final String answerTag;

  /// Distractors come from here first: the same topic, level or kind is a
  /// question, while three answers from another shelf are a formality.
  final String group;

  /// What the prompt needs said beside it, named rather than coded.
  final String? caption;
}

/// A multiple-choice check, already in the order it is shown.
class LessonChoice {
  const LessonChoice(this.pair, this.options);

  final LessonPair pair;
  final List<String> options;

  int get answerIndex => options.indexOf(pair.answer);
}

/// Stable across runs and devices, which `String.hashCode` does not promise
/// to be. FNV-1a over code units is enough to spread a lesson's options.
int lessonHash(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  return h;
}

/// Case and spacing are not the answer. Punctuation and diacritics stay,
/// because in most of these languages they are part of the spelling being
/// learned, and quietly accepting a different word helps nobody.
///
/// The apostrophe stays too, and only its encoding folds: the content
/// itself writes one Ukrainian word three ways, so grading the codepoint
/// grades the keyboard. [lang] is the answer's tag where the caller knows
/// it, which is what lets Uzbek keep `oʻ`/`gʻ` apart from the tutuq.
/// Distractor distinctness uses this as well, so two encodings of one word
/// can no longer be offered as two options.
String normalizeAnswer(String s, {String? lang}) =>
    foldApostrophes(s.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase(), lang: lang);

/// The pair for one record, or null where the record cannot be checked.
///
/// [meaning] is the same id in the meaning language, for the two sections
/// that pair by id. [tag] is the language being learned, [backTag] and
/// [backCode] the meaning language, and [branch] a word's topic branch
/// where the concepts are on the phone.
LessonPair? lessonPair(
  String section,
  String itemId,
  Rec r, {
  required String tag,
  required String backTag,
  required String backCode,
  String? meaning,
  String? branch,
}) {
  LessonPair? pair(
    String? prompt,
    String? answer, {
    String? promptTag,
    String? answerTag,
    String group = '',
    String? caption,
  }) {
    if (prompt == null || answer == null) return null;
    if (prompt.trim().isEmpty || answer.trim().isEmpty) return null;
    // A prompt that already says its answer is not a check.
    if (normalizeAnswer(prompt, lang: promptTag ?? tag) ==
        normalizeAnswer(answer, lang: answerTag ?? backTag)) return null;
    return LessonPair(
      itemId: itemId,
      prompt: prompt,
      answer: answer,
      promptTag: promptTag ?? tag,
      answerTag: answerTag ?? backTag,
      group: group,
      caption: caption,
    );
  }

  switch (section) {
    case 'words':
      return pair(r.s('value'), meaning, group: branch ?? '');
    case 'sentences':
      // Comprehension, not word order: cutting a sentence into tiles needs
      // a segmenter per script, and Japanese, Chinese and Thai would get
      // a check built on spaces they do not have.
      return pair(r.s('text'), meaning, group: r.s('topic') ?? r.cefr ?? '');
    case 'collocations':
      final m = r.explained('meaning', backCode);
      return pair(r.s('form'), m?.text, answerTag: m?.tag, group: r.cefr ?? '');
    case 'idioms':
      return pair(
        r.s('idiom'),
        r.s('meaning_ar') ?? r.s('meaning_plain'),
        answerTag: r.s('meaning_ar') != null ? 'ar' : tag,
        group: r.s('topic') ?? '',
      );
    case 'numbers_time':
      // The prompt has to disambiguate itself: 1 is one word as a cardinal
      // masculine and another as an ordinal feminine, and a check that
      // hides which one it wants marks a right answer wrong.
      final kind = codeCaption([
            codeLabel('numbers_sub', r.s('section_sub'), backCode),
            codeLabel('gender', r.s('gender'), backCode),
            r.s('variant'),
          ]) ??
          '';
      final input = r.scalar('input');
      if (input == null) return null;
      return pair(
        [input, if (kind.isNotEmpty) kind].join(' · '),
        r.s('output'),
        answerTag: tag,
        group: '${r.s('section_main')}|${r.s('section_sub')}',
      );
    case 'synonyms_antonyms':
      // The type is the question. Similar and opposite are opposite tasks,
      // so it travels as the caption, exactly as
      // the section list already groups by it, under its name.
      return pair(
        r.s('a'),
        r.s('b'),
        answerTag: tag,
        group: r.s('type') ?? '',
        caption: codeLabel('synonyms', r.s('type'), backCode),
      );
    case 'word_families':
      // One member stands for the family, the first the data lists with a
      // gloss. Asking which word belongs would need an instruction in 81
      // languages for a check that is mostly about spelling resemblance.
      // Members carry an English gloss and nothing else. Prompting with it
      // for every meaning language made an Arabic learner's check an
      // English test; without an English meaning language this is exposure,
      // not a graded check.
      if (backCode.split(RegExp('[-_]')).first != 'en') return null;
      for (final m in r.maps('members')) {
        final p = pair(
          m.s('en'),
          m.s('value'),
          promptTag: 'en',
          answerTag: tag,
          group: '${r.i('level') ?? ''}',
        );
        if (p != null) return p;
      }
      return null;
    case 'prepositions':
      final adposition = r.s('adposition');
      if (adposition == null) return null;
      for (final u in r.maps('usages')) {
        final example = u.s('example');
        // Only an example that contains the form can have it blanked.
        // Contractions are the usual reason none does — German `im` is not
        // `in` with something after it — and blanking a contraction would
        // ask for a form the sentence never had.
        if (example == null) continue;
        // A whole token, not a substring: 'in' inside a longer word used to
        // be blanked, asking for a preposition the sentence never had.
        final blanked = blankToken(example, adposition);
        if (blanked == null) continue;
        return pair(
          blanked,
          adposition,
          answerTag: tag,
          group: r.s('type') ?? '',
          caption: codeLabel('sense', u.s('sense'), backCode),
        );
      }
      return null;
    case 'letters':
      return pair(
        r.s('grapheme'),
        r.s('name_native'),
        answerTag: tag,
        group: r.s('kind') ?? '',
      );
    default:
      return null;
  }
}

/// [text] with the first whole-token occurrence of [token] blanked, or null
/// when the token only appears inside other words. Letters and marks count
/// as word characters in every script here; digits and punctuation do not.
String? blankToken(String text, String token) {
  if (token.isEmpty) return null;
  final word = RegExp(r'[\p{L}\p{M}]', unicode: true);
  var from = 0;
  while (true) {
    final i = text.indexOf(token, from);
    if (i < 0) return null;
    final before = i == 0 ? '' : text[i - 1];
    final end = i + token.length;
    final after = end >= text.length ? '' : text[end];
    if (!word.hasMatch(before) && !word.hasMatch(after)) {
      return '${text.substring(0, i)}___${text.substring(end)}';
    }
    from = i + 1;
  }
}

/// Options for [pair] drawn from [pool], or null where the pool cannot
/// supply two honest wrong answers.
///
/// Wrong options are other records' answers from the same group first, and
/// a candidate is refused when its answer or its prompt matches this one:
/// two concepts that share a meaning in the meaning language would make a
/// question with two right answers, which is the failure worth avoiding
/// even at the cost of an easier question. Near-synonyms with different
/// wording can still slip through, because the project has no synonym table
/// across concepts to check against; B4's generator says the same about its
/// own word exercises, and it is a limit of the data, not of this code.
LessonChoice? lessonChoice(LessonPair pair, List<LessonPair> pool, {int options = 4}) {
  final answer = normalizeAnswer(pair.answer, lang: pair.answerTag);
  final prompt = normalizeAnswer(pair.prompt, lang: pair.promptTag);
  final seen = {answer};
  bool usable(LessonPair o) =>
      o.itemId != pair.itemId &&
      normalizeAnswer(o.answer, lang: o.answerTag) != answer &&
      normalizeAnswer(o.prompt, lang: o.promptTag) != prompt &&
      seen.add(normalizeAnswer(o.answer, lang: o.answerTag));

  // A deterministic walk from a hashed starting point, rather than sorting
  // fifteen thousand words to pick three of them.
  List<LessonPair> walk(bool Function(LessonPair) want) {
    final out = <LessonPair>[];
    if (pool.isEmpty) return out;
    final start = lessonHash('${pair.itemId}|${pair.prompt}') % pool.length;
    for (var i = 0; i < pool.length && out.length < options - 1; i++) {
      final o = pool[(start + i) % pool.length];
      if (want(o) && usable(o)) out.add(o);
    }
    return out;
  }

  final wrong = walk((o) => pair.group.isNotEmpty && o.group == pair.group);
  if (wrong.length < options - 1) {
    wrong.addAll(walk((o) => true).take(options - 1 - wrong.length));
  }
  if (wrong.length < 2) return null;
  final shown = [pair.answer, for (final o in wrong) o.answer]
    ..sort((a, b) {
      final byHash = lessonHash('${pair.itemId}|$a').compareTo(lessonHash('${pair.itemId}|$b'));
      return byHash != 0 ? byHash : a.compareTo(b);
    });
  return LessonChoice(pair, shown);
}

/// The cell a verb check asks about, and the forms it offers.
///
/// [facet] is what an exercise scheduled (`present|1sg`), so a review asks
/// about the cell the learner actually got wrong rather than opening the
/// whole table and calling that a review. A new verb gets its first cell,
/// which is where its own table starts. Wrong options are the verb's other
/// real forms, so a syncretic form that is also correct here is refused by
/// the same distinctness rule the other sections use.
({String facet, String prompt, String answer, List<String> options})? verbCheck(
  Rec table,
  String facet, {
  required String backCode,
  String? lang,
}) {
  final all = [
    for (final c in table.maps('cells'))
      if (c.s('form') != null && c.s('column') != null && c.s('person') != null) c,
  ];
  if (all.isEmpty) return null;
  // Only a cell whose phrase proves its pronoun belongs to its form can
  // carry a pronoun in the prompt (verb_cell_display.dart). A Tamil
  // inanimate form under "I", a Latvian dative owner or a Korean
  // addressee with no pronoun at all would make the prompt itself the
  // mistake, and their forms stay out of that question's options too.
  final askable = [
    for (final c in all)
      if (verbCellDisplay(c, lang: lang).askable) c,
  ];
  Rec? scheduled;
  for (final c in all) {
    if ('${c.s('column')}|${c.s('person')}' == facet) scheduled = c;
  }
  final cell = scheduled ?? askable.firstOrNull ?? all.first;
  var pool = askable;
  var pronoun = cell.s('pronoun');
  if (!askable.contains(cell)) {
    // The person cannot be named, but the column often can. Filipino
    // object-voice verbs replace every pronoun with a clitic while the
    // form varies only by aspect, so "which form is the completed one?"
    // is a real question where "ako, which form?" was not. A column
    // whose filled forms differ gets no such rescue, and a scheduled
    // cell there gets the table alone rather than a silent swap to
    // another person recorded as evidence about this one.
    final uniform = <String, Rec>{};
    for (final c in all) {
      final seen = uniform[c.s('column')!];
      if (seen == null) {
        uniform[c.s('column')!] = c;
      } else if (seen.isNotEmpty &&
          normalizeAnswer(seen.s('form')!, lang: lang) !=
              normalizeAnswer(c.s('form')!, lang: lang)) {
        uniform[c.s('column')!] = const {};
      }
    }
    uniform.removeWhere((_, c) => c.isEmpty);
    if (!uniform.containsKey(cell.s('column'))) return null;
    pool = uniform.values.toList();
    pronoun = null;
  }
  final answer = cell.s('form')!;
  final seen = {normalizeAnswer(answer, lang: lang)};
  final wrong = <String>[];
  // Same column first: the other persons of this tense are the confusion
  // worth testing, while a future form gives itself away.
  for (final sameColumn in [true, false]) {
    for (final c in pool) {
      if (wrong.length >= 3) break;
      if ((c.s('column') == cell.s('column')) != sameColumn) continue;
      final form = c.s('form')!;
      if (seen.add(normalizeAnswer(form, lang: lang))) wrong.add(form);
    }
  }
  if (wrong.length < 2) return null;
  final column = [
    for (final c in table.maps('columns'))
      if (c.s('key') == cell.s('column')) c,
  ].firstOrNull;
  final label = backCode == 'ar'
      ? column?.s('label_ar') ?? column?.s('label_en')
      : column?.s('label_en') ?? column?.s('label_ar');
  final shown = [answer, ...wrong]
    ..sort((a, b) {
      final byHash = lessonHash('${table.s('verb_id')}|$facet|$a')
          .compareTo(lessonHash('${table.s('verb_id')}|$facet|$b'));
      return byHash != 0 ? byHash : a.compareTo(b);
    });
  return (
    facet: '${cell.s('column')}|${cell.s('person')}',
    prompt: [
      ?table.s('base_form'),
      ?label,
      ?pronoun,
    ].join(' · '),
    answer: answer,
    options: shown,
  );
}
