import 'package:future_os/app/shell/nav_icons.dart';
import 'package:future_os/app/shell/nav_tile.dart';
import 'package:future_os/features/goals/data/goals_repository.dart';
import 'package:future_os/features/goals/presentation/goals_screen.dart';
import 'package:future_os/features/goals/presentation/widgets/goal_editor_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:future_os/features/dashboard/presentation/dashboard_screen.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/features/flashcards/presentation/decks_screen.dart';
import 'package:future_os/core/widgets/glass_kit/glass_kit.dart';
import 'package:future_os/features/focus/presentation/focus_screen.dart';
import 'package:future_os/features/reading/data/reading_repository.dart';
import 'package:future_os/features/reading/presentation/reader_screen.dart';
import 'package:future_os/features/reading/presentation/reading_library_screen.dart';
import 'package:future_os/features/sounds/presentation/sounds_screen.dart';
import 'package:future_os/features/spaces/presentation/spaces_screen.dart';
import 'package:future_os/features/tasks/data/tasks_repository.dart';
import 'package:future_os/features/tasks/presentation/tasks_screen.dart';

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
  'dashboard_screen': PreviewTarget(() => const DashboardScreen(), _seedHome),
  'focus_screen': PreviewTarget(() => const FocusScreen()),
  'sounds_screen': PreviewTarget(() => const SoundsScreen()),
  'spaces_screen': PreviewTarget(() => const SpacesScreen()),
  'tasks_screen': PreviewTarget(() => const TasksScreen(), _seedTasks),
  'goals_screen': PreviewTarget(() => const GoalsScreen(), _seedGoals),
  'goal_editor': PreviewTarget(() => const Scaffold(body: SafeArea(child: GoalEditorSheet()))),
  'reading_library': PreviewTarget(() => const ReadingLibraryScreen(), _seedReading),
  'reader_screen': PreviewTarget(() => const ReaderScreen(textId: 'preview'), _seedReader),
  'nav_tiles': const PreviewTarget(_navTiles),
};

Future<void> _seedReading(TestEnv env) async {
  final repo = ReadingRepository(env.db, env.clock);
  await repo.create(title: 'The quiet river', body: 'The river was quiet. Birds sang softly.', language: 'en');
  await repo.create(title: 'مرحبا بالعالم', body: 'مرحبا بالعالم. هذا نص للقراءة.', language: 'ar');
}

Future<void> _seedReader(TestEnv env) async {
  final repo = ReadingRepository(env.db, env.clock);
  final id = await repo.create(
    title: 'The quiet river',
    body: 'The river was quiet this morning. Birds sang softly in the trees. '
        'A light wind moved across the water, and the day began slowly.',
    language: 'en',
  );
  await env.db.customStatement("UPDATE reading_texts SET id = 'preview' WHERE id = ?", [id]);
}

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

/// A white task and one of each tone, due today so the Today view lists them.
Future<void> _seedTasks(TestEnv env) async {
  final repo = TasksRepository(env.db, env.clock);
  final today = DateTime(2026, 11, 16);
  final tones = <int?>[null, ...GlassTones.palette.map((c) => c.toARGB32())];
  final names = ['White (default)', 'Blue', 'Teal', 'Green', 'Violet', 'Rose'];
  for (var i = 0; i < names.length; i++) {
    await repo.create(
      TaskDraft(title: names[i], dueAt: today, priority: i == 1 ? 2 : 0, color: tones[i]),
    );
  }
}

/// Home with today's tasks, goals and decks, so every section shows a real card.
Future<void> _seedHome(TestEnv env) async {
  await _seedTasks(env);
  await _seedGoals(env);
  await _seedDecks(env);
}

Future<void> _seedGoals(TestEnv env) async {
  final repo = GoalsRepository(env.db, env.clock);
  await repo.create(title: 'Read every day', period: GoalPeriod.daily, color: 0xFF34B88A);
  await repo.create(title: 'Walk more', period: GoalPeriod.weekly);
  await repo.create(title: 'Save for the trip', period: GoalPeriod.monthly, color: 0xFFD9689A);
  await repo.create(title: 'Learn a language', period: GoalPeriod.longTerm, color: 0xFF7D70E0);
}

Widget _navTiles() => Scaffold(
  body: Align(
    alignment: Alignment.bottomCenter,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final k in [
            NavGlyphKind.home,
            NavGlyphKind.tasks,
            NavGlyphKind.cards,
            NavGlyphKind.focus,
            NavGlyphKind.spaces,
          ])
            NavTile(kind: k, selected: k == NavGlyphKind.tasks),
        ],
      ),
    ),
  ),
);
