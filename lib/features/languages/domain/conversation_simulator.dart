/// A branching conversation practice built only from dialogues already
/// downloaded for the language being learned, in every one of the 81
/// languages and varieties the packs carry.
///
/// The learner plays the first role. At each of their turns they choose
/// what to say from their real line and two real lines borrowed from
/// other dialogues of the same section in the same language, so every
/// choice is written in that language's own script and register and no
/// line is ever invented or borrowed from another language. A wrong
/// choice is a branch, not a failure: the conversation repairs itself
/// with a key phrase from the same dialogue and asks again, and the
/// scripted partner only ever answers the line the dialogue actually
/// contains. Finishing offers other situations from the same section,
/// so the route through situations branches too.
///
/// Absence stays absence. A dialogue with fewer than two roles, fewer
/// than two learner turns, an empty turn, or a pack too small to lend
/// two distinct distractors builds nothing, and the screen says so
/// instead of inventing material. The clean-content guard reads the
/// language-independent scenario metadata (`section_sub` and the
/// English scenario title the builder ships in every pack), so one
/// verdict covers all 81 copies of a scenario: a romance, dating,
/// alcohol or religious scenario is refused in every language at once,
/// by name, rather than filtered language by language.
library;

import 'record_access.dart';

/// What one choice did to the conversation.
enum SimBranch {
  /// The right line; the partner answers and the dialogue moves on.
  advance,

  /// A borrowed line; the conversation repairs and asks again.
  repair,

  /// The right line, and it was the last one.
  complete,

  /// No choice was waiting: the conversation is already finished.
  absent,
}

/// One line as the learner has seen it so far.
typedef SimLine = ({bool mine, String label, String text});

class _Step {
  const _Step(this.partnerLines, this.answer, this.choices);

  /// Partner lines shown before this choice, in dialogue order.
  final List<String> partnerLines;
  final String answer;
  final List<String> choices;
}

/// Scenario words that keep a dialogue out of practice in every
/// language. Matched as whole tokens of the shared scenario metadata,
/// never as substrings, so `barcode` cannot trip `bar`.
const _refusedTokens = {
  'romance',
  'romantic',
  'dating',
  // Not 'date': changing a ticket date and asking an exam date are
  // calendar dialogues, measured in the packs as D0007 and D0107.
  'kiss',
  'alcohol',
  'wine',
  'beer',
  'bar',
  'pub',
  'prayer',
  'religion',
  'religious',
  'church',
  'mosque',
  'temple',
  'synagogue',
  'priest',
  'imam',
  'rabbi',
  'monk',
  'nun',
  'yoga',
  'meditation',
  'horoscope',
  'astrology',
  'gambling',
  'casino',
  'lottery',
};

bool _refused(Rec record) {
  final meta = '${record.s('section_main') ?? ''} ${record.s('section_sub') ?? ''} '
      '${record.s('scenario_title_en') ?? ''}';
  final tokens = meta.toLowerCase().split(RegExp('[^a-z]+'));
  return tokens.any(_refusedTokens.contains);
}

/// A stable hash, so the same dialogue offers the same choices on
/// every phone and every run; a test can name the branch it took.
int _hash(String seed) {
  var h = 0x811c9dc5;
  for (final unit in seed.codeUnits) {
    h = ((h ^ unit) * 0x01000193) & 0x7fffffff;
  }
  return h;
}

class ConversationSim {
  ConversationSim._(
    this.dialogueId,
    this.title,
    this.learnerLabel,
    this.partnerLabel,
    this.keyExpressions,
    this._steps,
    this._closingLines,
  ) {
    _revealPartner();
  }

  final String dialogueId;
  final String title;
  final String learnerLabel;
  final String partnerLabel;
  final List<String> keyExpressions;
  final List<_Step> _steps;

  /// Partner lines after the learner's last turn, shown on completion.
  final List<String> _closingLines;

  final List<SimLine> _seen = [];
  var _index = 0;
  var _attempted = false;

  /// Wrong branches taken; each one repaired and asked again.
  var branches = 0;

  /// Turns answered right before any repair branch.
  var firstTry = 0;

  bool get done => _index >= _steps.length;
  int get total => _steps.length;
  int get answered => _index;
  List<SimLine> get seen => List.unmodifiable(_seen);

  /// The lines to choose from now, or empty when finished.
  List<String> get choices => done ? const [] : _steps[_index].choices;

  /// A key phrase from this dialogue, offered on a repair branch.
  String? get repairHint => keyExpressions.isEmpty ? null : keyExpressions.first;

  void _revealPartner() {
    if (done) return;
    for (final line in _steps[_index].partnerLines) {
      _seen.add((mine: false, label: partnerLabel, text: line));
    }
  }

  /// Takes one choice and reports which branch it opened.
  SimBranch choose(String text) {
    if (done) return SimBranch.absent;
    final step = _steps[_index];
    if (text != step.answer) {
      branches++;
      _attempted = true;
      return SimBranch.repair;
    }
    if (!_attempted) firstTry++;
    _attempted = false;
    _seen.add((mine: true, label: learnerLabel, text: step.answer));
    _index++;
    if (done) {
      for (final line in _closingLines) {
        _seen.add((mine: false, label: partnerLabel, text: line));
      }
      return SimBranch.complete;
    }
    _revealPartner();
    return SimBranch.advance;
  }

  /// Builds a practice from [record] using [pack], the same language's
  /// downloaded conversations, or null where the material cannot
  /// honestly support one. [pack] is never another language's: the
  /// caller loads it by content code, and distractors inherit that
  /// language's script and register by construction.
  static ConversationSim? build(Rec record, List<Rec> pack) {
    if (_refused(record)) return null;
    final roles = record.maps('roles');
    if (roles.length != 2) return null;
    final learnerKey = roles[0].s('key');
    final learnerLabel = roles[0].s('label')?.trim();
    final partnerLabel = roles[1].s('label')?.trim();
    if (learnerKey == null ||
        learnerLabel == null ||
        learnerLabel.isEmpty ||
        partnerLabel == null ||
        partnerLabel.isEmpty ||
        learnerLabel == partnerLabel) {
      return null;
    }
    final turns = record.maps('turns');
    if (turns.length < 4) return null;
    final mine = <String>[];
    final partnerBefore = <List<String>>[];
    var pending = <String>[];
    for (final turn in turns) {
      final text = turn.s('text')?.trim();
      if (text == null || text.isEmpty) return null;
      if (turn.s('speaker') == learnerKey) {
        mine.add(text);
        partnerBefore.add(pending);
        pending = [];
      } else {
        pending.add(text);
      }
    }
    if (mine.length < 2) return null;

    final steps = <_Step>[];
    for (var i = 0; i < mine.length; i++) {
      final distractors = _distractors(record, pack, mine[i], i);
      if (distractors.length < 2) return null;
      final choices = [mine[i], ...distractors]
        ..sort((a, b) => _hash('${record.s('dialogue_id')}|$i|$a')
            .compareTo(_hash('${record.s('dialogue_id')}|$i|$b')));
      steps.add(_Step(partnerBefore[i], mine[i], choices));
    }
    return ConversationSim._(
      record.s('dialogue_id') ?? '',
      record.s('title') ?? '',
      learnerLabel,
      partnerLabel,
      record.strings('key_expressions'),
      steps,
      pending,
    );
  }

  /// Two borrowed learner lines: same section first, similar length
  /// first, then the stable hash, so a choice is never given away by
  /// being the only long line on the screen.
  static List<String> _distractors(Rec record, List<Rec> pack, String answer, int step) {
    final section = record.s('section_main');
    final sameSection = <String>[];
    final elsewhere = <String>[];
    for (final other in pack) {
      if (other.s('dialogue_id') == record.s('dialogue_id') || _refused(other)) continue;
      final roles = other.maps('roles');
      if (roles.length != 2) continue;
      final key = roles[0].s('key');
      for (final turn in other.maps('turns')) {
        final text = turn.s('text')?.trim();
        if (turn.s('speaker') != key || text == null || text.isEmpty || text == answer) {
          continue;
        }
        (other.s('section_main') == section ? sameSection : elsewhere).add(text);
      }
    }
    List<String> ranked(List<String> pool) {
      final unique = pool.toSet().toList()
        ..sort((a, b) {
          final byLength = (a.length - answer.length)
              .abs()
              .compareTo((b.length - answer.length).abs());
          return byLength != 0
              ? byLength
              : _hash('${record.s('dialogue_id')}|$step|$a')
                  .compareTo(_hash('${record.s('dialogue_id')}|$step|$b'));
        });
      // Hash order inside the closest lengths, so the same two lines
      // do not follow a learner from dialogue to dialogue.
      final close = unique.take(24).toList()
        ..sort((a, b) => _hash('pick|${record.s('dialogue_id')}|$step|$a')
            .compareTo(_hash('pick|${record.s('dialogue_id')}|$step|$b')));
      return close;
    }

    final picked = <String>[];
    for (final text in [...ranked(sameSection), ...ranked(elsewhere)]) {
      if (!picked.contains(text)) picked.add(text);
      if (picked.length == 2) break;
    }
    return picked;
  }

  /// Other situations in the same section to branch into after this
  /// one, in a stable order. Empty where the section has nothing else
  /// that can be practised, which the screen renders as no offer.
  static List<Rec> nextSituations(Rec record, List<Rec> pack, {int count = 3}) {
    final section = record.s('section_main');
    final options = [
      for (final other in pack)
        if (other.s('dialogue_id') != record.s('dialogue_id') &&
            other.s('section_main') == section &&
            (other.s('title') ?? '').isNotEmpty &&
            !_refused(other))
          other,
    ]..sort((a, b) => _hash('${record.s('dialogue_id')}|next|${a.s('dialogue_id')}')
        .compareTo(_hash('${record.s('dialogue_id')}|next|${b.s('dialogue_id')}')));
    return options.take(count).toList();
  }

  /// How many of [pack]'s dialogues can honestly be practised. The
  /// measured coverage number, per language, with no borrowing from a
  /// neighbour language to fill a gap.
  static int usableCount(List<Rec> pack) =>
      pack.where((r) => build(r, pack) != null).length;
}
