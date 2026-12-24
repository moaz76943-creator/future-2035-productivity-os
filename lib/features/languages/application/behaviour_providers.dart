import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/behaviour_repository.dart';
import '../domain/local_behaviour.dart';

/// The on-device behaviour counters. Local only by construction: the
/// repository writes two database slots and nothing in this feature
/// imports a network client, an analytics package or an identifier.
final behaviourRepositoryProvider = Provider<BehaviourRepository>(
  (ref) => BehaviourRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

/// The counters as stored, for the day a screen earns the right to show
/// them. Recording does not publish through here: a counter changing
/// under a settings screen nobody opened would rebuild it for nothing,
/// so readers load fresh and writers write.
final localBehaviourProvider = FutureProvider<LocalBehaviour>(
  (ref) => ref.watch(behaviourRepositoryProvider).load(),
);
