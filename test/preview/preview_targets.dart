import 'package:flutter/widgets.dart';
import 'package:future_os/features/dashboard/presentation/dashboard_screen.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/presentation/decks_screen.dart';

import '../helpers.dart';

/// A screen the preview tool can draw: the widget and the data it is seeded
/// with (so lists are not empty). Add a line to [previewTargets] to make a new
/// screen previewable: `PREVIEW_TARGET=<name> bash tool/ui_snap.sh`.
class PreviewTarget {
  const PreviewTarget(this.build, [this.seed]);

  final Widget Function() build;
  final Future<void> Function(TestEnv env)? seed;
}

final previewTargets = <String, PreviewTarget>{
  'decks_screen': PreviewTarget(() => const DecksScreen(), _seedDecks),
  'dashboard_screen': PreviewTarget(() => const DashboardScreen()),
};

Future<void> _seedDecks(TestEnv env) async {
  final repo = FlashcardsRepository(env.db, env.clock);
  Future<void> deck(String name, String lang, int cards) async {
    final id = await repo.createDeck(name, color: 0xFF2EC4B6);
    await repo.setDeckLanguages(id, front: lang, back: 'ar');
    for (var i = 0; i < cards; i++) {
      await repo.addCard(id, 'word $i', 'meaning $i');
    }
  }

  await deck('English', 'en', 8);
  await deck('English · A1', 'en', 5);
  await deck('English · B2', 'en', 2);
  await deck('中文 · HSK2', 'zh', 4);
}
