import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/content_store.dart';
import '../domain/content_levels.dart';
import 'learn_providers.dart';

/// A language's level assignments and the names to show them under, or
/// null where either half is missing.
///
/// The manifest comes first because the level names live in it alone,
/// and the store serves its cached copy where the network is gone, so a
/// phone with its sections and its levels downloaded still browses them
/// offline. A levels file already on the phone is then read as it stands
/// rather than re-downloaded for a newer checksum: updating content is
/// the language screen's offer, never a section's surprise.
///
/// Null is an ordinary answer here, never an error a screen has to draw.
/// Content downloaded before levels existed, a manifest built before
/// them, a download that failed: all three leave a section that browses
/// exactly as it did before, because organising content must never become
/// a condition for reaching it.
final levelIndexProvider = FutureProvider.autoDispose
    .family<({LevelIndex index, List<LevelDefinition> definitions})?, String>((ref, code) async {
      ref.watch(contentDiskProvider);
      final store = ref.watch(contentStoreProvider);
      try {
        final manifest = await ref.watch(contentManifestProvider.future);
        if (!manifest.hasLevels(code)) {
          // No file in this manifest. A copy on disk from a later one is
          // not used without names to label it, and there are none here.
          return null;
        }
        if (!await store.hasFile(code, 'levels')) {
          await store.downloadLevels(code, manifest.levelFiles[code]!);
        }
        final index = LevelIndex.parse(await store.read(code, 'levels'));
        return index.isEmpty
            ? null
            : (index: index, definitions: manifest.levelDefinitions);
      } on Object {
        return null;
      }
    });

/// The level the learner chose to browse this language at, or null for
/// everything.
///
/// Null is the default and stays the default until they choose otherwise:
/// nothing tests them, nothing infers a level from what they answered,
/// and the daily path's own chosen CEFR is a different fact in a different
/// row, because a learner may well study at A2 and browse the library.
/// One row per language, read with a default, so an older install works
/// unchanged and a value a later version wrote cannot crash this one.
String browseLevelKey(String contentCode) => 'learn.levels.$contentCode';

final browseLevelProvider = StreamProvider.autoDispose.family<int?, String>(
  (ref, code) => ref
      .watch(databaseProvider)
      .watchValue(browseLevelKey(code))
      .map((raw) => switch (int.tryParse(raw ?? '')) {
        final int level when level >= 1 && level <= 6 => level,
        _ => null,
      }),
);

/// Saves the choice, or clears it back to everything. Deleting rather
/// than writing a sentinel is what keeps "never chose" and "chose all"
/// the same state, which they are.
Future<void> saveBrowseLevel(WidgetRef ref, String contentCode, int? level) {
  final db = ref.read(databaseProvider);
  return level == null
      ? db.deleteValue(browseLevelKey(contentCode))
      : db.writeValue(browseLevelKey(contentCode), '$level');
}
