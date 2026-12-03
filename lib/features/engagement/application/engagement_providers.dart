import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../flashcards/application/flashcards_providers.dart';
import '../data/engagement_repository.dart';
import '../data/pride_repository.dart';
import '../domain/milestones.dart';

final engagementRepositoryProvider = Provider<EngagementRepository>(
  (ref) => EngagementRepository(ref.watch(databaseProvider)),
);

final prideRepositoryProvider = Provider<PrideRepository>(
  (ref) => PrideRepository(ref.watch(databaseProvider)),
);

/// The milestone to celebrate now (3/7/14/30 day streak, 5 focus hours,
/// 100 cards), or null. Follows today's study activity.
final pendingMilestoneProvider = FutureProvider.autoDispose<(Milestone, int)?>((ref) async {
  final streak = (await ref.watch(todayActivityProvider.future)).streak;
  final m = await ref.read(prideRepositoryProvider).pending(streak: streak);
  return m == null ? null : (m, streak);
});
