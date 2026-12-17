part of '../note_editor_screen.dart';

/// Tap a picture in the note: size, side and place change at once, right under your thumb.
extension _NoteImageOptions on _NoteEditorScreenState {
  Future<void> _imageOptions(int line) async {
    var at = line;
    List<String> lines() => _body.text.split('\n');

    void write(List<String> l) {
      final text = l.join('\n');
      _body.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length.clamp(0, text.length)),
      );
    }

    await showAppSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final l = lines();
          if (at >= l.length || NoteImageRefs.lineFull.firstMatch(l[at]) == null) {
            return const SizedBox.shrink();
          }
          final layout = NoteImageRefs.layoutOf(l[at]);
          final rtl = Directionality.of(ctx) == TextDirection.rtl;
          void set(NoteImageLayout n) {
            final next = lines();
            next[at] = NoteImageRefs.withLayout(next[at], n);
            write(next);
            setSheet(() {});
          }

          void move(int d) {
            final next = lines();
            final to = at + d;
            if (to < 0 || to >= next.length) return;
            final tmp = next[to];
            next[to] = next[at];
            next[at] = tmp;
            at = to;
            write(next);
            setSheet(() {});
          }

          Widget side(String code, IconData icon) => IconButton.filledTonal(
            key: Key('imageAlign_$code'),
            isSelected: layout.align == code,
            icon: Icon(icon),
            onPressed: () => set(layout.copyWith(align: code)),
          );
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(ctx.l10n.noteImage, style: ctx.text.titleLarge),
                  Row(
                    children: [
                      const Icon(Icons.photo_size_select_small_rounded),
                      Expanded(
                        child: Slider(
                          key: const Key('imageWidth'),
                          min: NoteImageLayout.minPct.toDouble(),
                          max: 100,
                          divisions: (100 - NoteImageLayout.minPct) ~/ 5,
                          label: ctx.l10n.percentValue(layout.widthPct),
                          value: layout.widthPct.toDouble(),
                          onChanged: (v) => set(layout.copyWith(widthPct: v.round())),
                        ),
                      ),
                      const Icon(Icons.photo_size_select_large_rounded),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      side(
                        's',
                        rtl ? Icons.format_align_right_rounded : Icons.format_align_left_rounded,
                      ),
                      side('c', Icons.format_align_center_rounded),
                      side(
                        'e',
                        rtl ? Icons.format_align_left_rounded : Icons.format_align_right_rounded,
                      ),
                      IconButton.filledTonal(
                        key: const Key('imageUp'),
                        icon: const Icon(Icons.arrow_upward_rounded),
                        onPressed: at > 0 ? () => move(-1) : null,
                      ),
                      IconButton.filledTonal(
                        key: const Key('imageDown'),
                        icon: const Icon(Icons.arrow_downward_rounded),
                        onPressed: at < l.length - 1 ? () => move(1) : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.sm),
                  Row(
                    children: [
                      TextButton.icon(
                        key: const Key('imageDelete'),
                        style: TextButton.styleFrom(foregroundColor: ctx.lux.danger),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text(ctx.l10n.actionDelete),
                        onPressed: () {
                          final next = lines()..removeAt(at);
                          write(next);
                          Navigator.of(ctx).pop();
                        },
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: Text(ctx.l10n.actionDone),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (mounted) await _flush();
  }
}
