import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/notes/presentation/note_editor_screen.dart';
import 'package:future_os/features/projects/data/projects_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';
import 'notes_test.dart' show db, repoOf, routed;

/// The project picker had no door: a note could only join a project by
/// being created inside one, and could never leave. Both places that
/// already move a note between notebooks now offer the project too.
void main() {
  testWidgets('the editor puts a note in a project and takes it out again', (tester) async {
    final env = TestEnv();
    final repo = repoOf(env);
    final nb = await db(tester, () => repo.createNotebook('Physics', 0xFF6C4CFF));
    final pid = await db(
      tester,
      () => ProjectsRepository(
        env.db,
        env.clock,
      ).create(const ProjectDraft(name: 'Thesis', color: 0xFF6C4CFF)),
    );
    final id = await db(tester, () => repo.create(title: 'Waves', body: 'x', notebookId: nb));
    await pumpScreen(tester, NoteEditorScreen(noteId: id), env: env);
    await settle(tester);

    Future<void> choose(String label) async {
      await tester.tap(find.byType(PopupMenuButton<String>));
      await settle(tester);
      await tester.tap(find.byKey(const Key('noteProjectItem')));
      await settle(tester);
      await tester.tap(find.text(label));
      await settle(tester);
    }

    await choose('Thesis');
    var row = (await db(tester, () => repo.byId(id)))!;
    expect(row.projectId, pid);
    expect(row.notebookId, nb, reason: 'moveTo writes both columns; the notebook rides along');

    await choose('No project');
    row = (await db(tester, () => repo.byId(id)))!;
    expect(row.projectId, isNull, reason: 'leaving a project is a real answer');
    expect(row.notebookId, nb);
    expect(row.title, 'Waves');
    await closeEnv(tester, env);
  });

  testWidgets('long press in the list offers the same picker', (tester) async {
    final env = TestEnv();
    final repo = repoOf(env);
    final pid = await db(
      tester,
      () => ProjectsRepository(
        env.db,
        env.clock,
      ).create(const ProjectDraft(name: 'Thesis', color: 0xFF6C4CFF)),
    );
    final id = await db(tester, () => repo.create(title: 'Waves', body: 'x'));
    await pumpScreen(tester, routed(), env: env);
    await settle(tester);
    await tester.longPress(find.text('Waves'));
    await settle(tester);
    expect(find.byKey(const Key('noteProjectAction')), findsOneWidget);
    await tester.tap(find.byKey(const Key('noteProjectAction')));
    await settle(tester);
    await tester.tap(find.text('Thesis'));
    await settle(tester);
    expect((await db(tester, () => repo.byId(id)))!.projectId, pid);
    await closeEnv(tester, env);
  });
}
