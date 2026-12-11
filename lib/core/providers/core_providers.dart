import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../time/clock.dart';

/// Overridden in `bootstrap.dart` with the opened encrypted database and
/// in tests with an in-memory database. Never auto-dispose — it owns the
/// encrypted connection and must be closed explicitly on failure paths.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// Cheap, pure time source. Auto-dispose keeps the provider graph lean
/// during long sessions and in tests without affecting correctness.
final clockProvider = Provider.autoDispose<Clock>((ref) => const SystemClock());
