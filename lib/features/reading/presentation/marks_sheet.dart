import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/components/app_sheet.dart';
import '../application/reading_player.dart';

Future<void> showMarksSheet(BuildContext context) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _MarksSheet(),
);

/// Saved places and (for books) chapters; a tap jumps there and closes the sheet.
class _MarksSheet extends ConsumerWidget {
  const _MarksSheet();

  String _snippet(String text, int at) {
    final end = (at + 60).clamp(0, text.length);
    return text.substring(at.clamp(0, text.length), end).replaceAll('\n', ' ').trim();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(readingPlayerProvider);
    final player = ref.read(readingPlayerProvider.notifier);
    void go(int offset) {
      Navigator.of(context).pop();
      unawaited(player.seekOffset(offset, play: false));
    }

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      children: [
        if (state.chapters.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
            child: Text(l10n.readingChapters, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final c in state.chapters)
            ListTile(
              dense: true,
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(c.$1, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => go(c.$2),
            ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Text(l10n.readingBookmarks, style: Theme.of(context).textTheme.titleMedium),
        ),
        for (final b in state.bookmarks)
          ListTile(
            dense: true,
            leading: const Icon(Icons.bookmark_rounded),
            title: Text(_snippet(state.text, b), maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              tooltip: l10n.actionDelete,
              icon: const Icon(Icons.close_rounded),
              onPressed: () async {
                final was = ref.read(readingPlayerProvider).start;
                await player.seekOffset(b, play: false);
                await player.toggleBookmark();
                await player.seekOffset(was, play: false);
              },
            ),
            onTap: () => go(b),
          ),
      ],
    );
  }
}
