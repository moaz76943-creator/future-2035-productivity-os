import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/time/clock.dart';
import '../application/learn_providers.dart';
import '../data/leech_treatment_repository.dart';
import '../domain/content_srs.dart';

/// The accounting around a treatment item, shared by every door into it.
///
/// The graded answer is recorded by the record's own body, once. This
/// only logs when the item was opened and acknowledges it when the
/// answer succeeded, using B5's own rating rules so a partial
/// comprehension check is hard rather than a miss and an item with
/// nothing to ask acknowledges nothing. The manual session on the leech
/// screen and the automatic remedial dose at the head of today's lesson
/// are the same treatment through two doors, so the accounting lives
/// once: two copies are how one door would stop acknowledging and start
/// re-serving a word the learner already answered for.
class TreatmentCallbacks {
  TreatmentCallbacks(WidgetRef ref)
    : _repo = ref.read(leechTreatmentRepositoryProvider),
      _clock = ref.read(clockProvider),
      _session = ref.read(leechTreatmentRepositoryProvider).newSession();

  final LeechTreatmentRepository _repo;
  final Clock _clock;
  final String _session;
  final _logs = <String, String?>{};
  final _opened = <String, DateTime>{};

  int? _elapsed(ContentRef item) => _opened[item.key] == null
      ? null
      : _clock.now().difference(_opened[item.key]!).inMilliseconds;

  void onShown(ContentRef item) {
    _opened[item.key] = _clock.now();
    unawaited(_repo.start(_session, item).then((id) => _logs[item.key] = id));
  }

  void onFinished(ContentRef item, int correct, int total) {
    final rating = total <= 0
        ? null
        : total == 1
        ? ContentSrs.ratingFromAnswer(correct: correct == 1)
        : ContentSrs.ratingFromExposure(questionsTotal: total, questionsCorrect: correct);
    unawaited(_repo.finish(_logs[item.key], item, rating, elapsedMs: _elapsed(item)));
  }

  void onSkipped(ContentRef item) =>
      unawaited(_repo.skip(_logs[item.key], item, elapsedMs: _elapsed(item)));
}
