import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/components/app_sheet.dart';
import '../../../shared/widgets/dialogs.dart';
import '../application/reading_player.dart';

Future<void> showMarksSheet(BuildContext context) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _MarksSheet(hostContext: context),
);

/// Saved places and (for books) chapters; a tap jumps there and closes the sheet.
class _MarksSheet extends ConsumerWidget {
  const _MarksSheet({required this.hostContext});

  /// The reader's context, kept so the undo SnackBar can be shown on the
  /// reader after this sheet closes (a SnackBar raised from inside the
  /// modal sheet would sit hidden behind it).
  final BuildContext hostContext;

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
              onPressed: () {
                // One mistaken tap must not lose a saved place for good:
                // snapshot the mark, delete it, and offer undo in place
                // restoring the same offset.
                final snippet = _snippet(state.text, b);
                unawaited(player.setBookmark(b, false));
                Navigator.of(context).pop();
                if (hostContext.mounted) {
                  showUndoSnack(
                    hostContext,
                    '${l10n.readingBookmarks} · $snippet',
                    onUndo: () => unawaited(player.setBookmark(b, true)),
                  );
                }
              },
            ),
            onTap: () => go(b),
          ),
      ],
    );
  }
}
