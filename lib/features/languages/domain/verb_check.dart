/// The graded check a verb table can honestly support.
///
/// Apart from lesson_check.dart because a verb is the one section whose
/// check cannot be built from its record: the table arrives in its own
/// tier file, and only the table knows whether the cell that was
/// scheduled still exists. That question — is what was due still
/// here? — is most of what this file answers.
library;

import 'lesson_check.dart';
import 'record_access.dart';
import 'verb_cell_display.dart';

/// One verb question: the cell it asks about, and the forms it offers.
typedef VerbQuestion = ({String facet, String prompt, String answer, List<String> options});

/// What a table can honestly say about the cell that was asked for.
///
/// Three answers, because two of them used to share one null and the
/// third did not exist at all. A scheduled cell that a content update
/// removed fell through to the table's first cell, the screen asked
/// about that instead, and the answer was recorded as evidence about
/// a cell nobody had scheduled while the real one stayed due with
/// nothing anywhere saying why. Naming the absence is what lets the
/// screen explain it and record nothing.
sealed class VerbCheck {
  const VerbCheck();
}

/// A question the table supports, about the cell that was asked for —
/// or, where nothing was asked for, about where the table starts.
final class VerbCheckReady extends VerbCheck {
  const VerbCheckReady(this.question);
  final VerbQuestion question;
}

/// A facet was due and the current table no longer holds a form for
/// it, whether the column went away or the cell became an explained
/// absence. The review stays due and unrecorded; there is no honest
/// question to put in its place.
final class VerbCheckMissing extends VerbCheck {
  const VerbCheckMissing(this.facet);
  final String facet;
}

/// The cell is there, or nothing was asked for, but the forms do not
/// differ enough — or cannot be named truthfully enough — to ask
/// about. Reading the table is the whole of this step.
final class VerbCheckNone extends VerbCheck {
  const VerbCheckNone();
}

/// The cell a verb check asks about, and the forms it offers.
///
/// [facet] is what an exercise scheduled (`present|1sg`), so a review asks
/// about the cell the learner actually got wrong rather than opening the
/// whole table and calling that a review. An empty [facet] is a new verb
/// and gets its first cell, which is where its own table starts; a facet
/// the table no longer holds is [VerbCheckMissing], never that first
/// cell wearing its name. Wrong options are the verb's other
/// real forms, so a syncretic form that is also correct here is refused by
/// the same distinctness rule the other sections use.
VerbCheck verbCheck(
  Rec table,
  String facet, {
  required String backCode,
  String? lang,
}) {
  final all = [
    for (final c in table.maps('cells'))
      if (c.s('form') != null && c.s('column') != null && c.s('person') != null) c,
  ];
  if (all.isEmpty) return facet.isEmpty ? const VerbCheckNone() : VerbCheckMissing(facet);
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
  // The one line this function used to be missing. `all` holds only
  // cells with a form, so a cell that became an explained absence
  // lands here beside a column that was removed outright, and both
  // are the same fact for the learner: what was due is not here.
  if (facet.isNotEmpty && scheduled == null) return VerbCheckMissing(facet);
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
    if (!uniform.containsKey(cell.s('column'))) return const VerbCheckNone();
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
  if (wrong.length < 2) return const VerbCheckNone();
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
  return VerbCheckReady((
    facet: '${cell.s('column')}|${cell.s('person')}',
    prompt: [
      ?table.s('base_form'),
      ?label,
      ?pronoun,
    ].join(' · '),
    answer: answer,
    options: shown,
  ));
}
