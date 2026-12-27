import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/exercise_grading.dart';
import '../domain/record_access.dart';
import 'learn_widgets.dart';

/// Building one sentence out of tiles, with its first tile already given.
///
/// The fixed tile is not a hint button or a suggestion. Without it, and
/// without the meaning above it, roughly 30 of 42 items in the independent
/// reading had a second order that was simply correct, so the exercise
/// punished people for knowing the language. It sits in the first slot
/// locked, in a different colour and with a lock, and the tray loses exactly
/// one occurrence of it — see [tileTray] for why "exactly one" matters.
///
/// There is no check as tiles land. Checking each placement turns a second
/// correct order into a silent refusal at the first tile, which teaches the
/// learner to guess the app's sentence rather than to build one. The check
/// button wakes up when the tray is empty, and until then any placed tile
/// can go back.
class WordOrderTiles extends StatefulWidget {
  const WordOrderTiles({
    super.key,
    required this.prompt,
    required this.answer,
    required this.tag,
    required this.locked,
    required this.onChecked,
  });

  final Rec prompt;
  final Rec answer;
  final String tag;

  /// True once the answer has been checked, however it came out.
  final bool locked;

  /// Whether the built order is the source order, and the built sentence
  /// itself, because a mismatch has to show the learner their own text.
  final void Function(bool matched, String yours) onChecked;

  @override
  State<WordOrderTiles> createState() => _WordOrderTilesState();
}

class _WordOrderTilesState extends State<WordOrderTiles> {
  final _placed = <String>[];

  String? get _fixed => widget.prompt.s('fixed_first_tile');

  List<String> get _tray =>
      tileTray(tiles: widget.prompt.strings('tiles'), fixedFirst: _fixed, placed: _placed);

  @override
  Widget build(BuildContext context) {
    final tray = _tray;
    final direction = directionOfTag(widget.tag);
    final punctuation = widget.prompt.s('final_punctuation');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The sentence's direction, not the interface's. In Arabic, Persian,
        // Urdu and Shahmukhi the row starts at the right, so the given tile
        // is the rightmost thing here rather than the leftmost.
        Directionality(
          textDirection: direction,
          child: Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (_fixed case final fixed?) _given(context, fixed),
              for (final (i, t) in _placed.indexed)
                InputChip(
                  key: Key('learnTilePlaced_$i'),
                  label: Text(t),
                  // By index, never by value: with two identical tiles
                  // placed, removing the value takes out the first copy
                  // whichever one the learner tapped.
                  onDeleted: widget.locked ? null : () => setState(() => _placed.removeAt(i)),
                ),
              // Fixed after the last slot, as packed. It is not a tile to
              // earn, and 1,205 items honestly have none.
              if (punctuation != null)
                Text(
                  punctuation,
                  key: const Key('learnTilePunctuation'),
                  style: context.text.titleMedium?.copyWith(color: context.lux.ink3),
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.sm),
        Directionality(
          textDirection: direction,
          child: Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              for (final (i, t) in tray.indexed)
                ActionChip(
                  key: Key('learnTileTray_$i'),
                  label: Text(t),
                  onPressed: widget.locked ? null : () => setState(() => _placed.add(t)),
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.sm),
        FilledButton(
          key: const Key('learnTileCheck'),
          onPressed: widget.locked || tray.isNotEmpty
              ? null
              : () {
                  final built = builtOrder(fixedFirst: _fixed, placed: _placed);
                  widget.onChecked(
                    sameOrder(built, widget.answer.strings('tiles')),
                    orderText(built, punctuation),
                  );
                },
          child: Text(context.l10n.studyCheck),
        ),
      ],
    );
  }

  /// Given, not chosen: a lock, a recessed colour, and no delete affordance
  /// at all, so nothing about it suggests it can be dragged away.
  Widget _given(BuildContext context, String tile) => Semantics(
    label: '${context.l10n.exerciseOrderGivenFirst}: $tile',
    child: Chip(
      key: const Key('learnTileGiven'),
      avatar: Icon(Icons.lock_rounded, size: 16, color: context.lux.ink3),
      label: Text(tile),
      backgroundColor: context.lux.recessed,
      side: BorderSide(color: context.lux.hairline),
    ),
  );
}
