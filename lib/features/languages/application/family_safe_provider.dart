import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';

/// Family-safe stories, one choice for the whole device.
///
/// A parent turns this on once, not once per language: the child who
/// reads German stories on Monday and Arabic ones on Tuesday is the
/// same child, and a per-language row would leave the other eighty
/// languages unguarded by a choice that was plainly meant for all of
/// them. Off is the default and stays the default until a parent
/// chooses otherwise; nothing infers it from age, level or progress,
/// because the app was never told any of those.
///
/// One key-value row, read with a default, so an older install works
/// unchanged and a value a later version wrote cannot crash this one:
/// only the exact stored `on` turns the mode on.
const familySafeStoriesKey = 'learn.stories.familySafe';

final familySafeStoriesProvider = StreamProvider.autoDispose<bool>(
  (ref) => ref
      .watch(databaseProvider)
      .watchValue(familySafeStoriesKey)
      .map((raw) => raw == 'on'),
);

/// Saves the choice. Turning the mode off deletes the row rather than
/// writing a sentinel, so "never chose" and "chose off" stay the same
/// state, which they are. No progress row is touched either way:
/// the mode narrows the list, it never rewrites what was read.
Future<void> saveFamilySafeStories(WidgetRef ref, bool on) {
  final db = ref.read(databaseProvider);
  return on
      ? db.writeValue(familySafeStoriesKey, 'on')
      : db.deleteValue(familySafeStoriesKey);
}
