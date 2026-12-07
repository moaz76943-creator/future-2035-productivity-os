import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../sections/section_edits.dart';
import '../sections/taxonomy.dart';

/// The fixed section tree (read once from the app's assets).
final taxonomyProvider = FutureProvider<Taxonomy>((_) => Taxonomy.fromAssets());

/// What the user changed on the section tree (rename, hide, pin, order, own sections, merges),
/// kept in the settings store. A missing or damaged value means "no edits": the fixed tree shows.
class SectionEditsNotifier extends AsyncNotifier<SectionEdits> {
  @override
  Future<SectionEdits> build() async =>
      SectionEdits.decode(await ref.read(databaseProvider).readValue(SectionEdits.storeKey));

  Future<void> update(SectionEdits Function(SectionEdits) change) async {
    final next = change(state.value ?? const SectionEdits());
    state = AsyncData(next);
    await ref.read(databaseProvider).writeValue(SectionEdits.storeKey, next.encode());
  }
}

final sectionEditsProvider = AsyncNotifierProvider<SectionEditsNotifier, SectionEdits>(
  SectionEditsNotifier.new,
);
