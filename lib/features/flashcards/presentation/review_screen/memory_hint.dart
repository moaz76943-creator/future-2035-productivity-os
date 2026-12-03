part of '../review_screen.dart';

/// A word missed this many times (or more) gets the quiet "tricky" note.
const _trickyLapses = 4;

/// Stability (days) at which the line is full: about a year.
const _stabilityFullDays = 365.0;

/// Quiet memory note under the answer: a small text for a tricky word and a
/// thin line for how stable the memory is. No badges, no sharp colours.
class _MemoryHint extends StatelessWidget {
  const _MemoryHint({required this.lapses, required this.stability});

  final int lapses;
  final double stability;

  /// 0..1 on a log scale, so the first days move the line more than the last.
  double get _fill {
    if (stability <= 0) return 0;
    return (math.log(1 + stability) / math.log(1 + _stabilityFullDays)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final tricky = lapses >= _trickyLapses;
    if (!tricky && stability <= 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Space.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tricky)
            Text(
              context.l10n.reviewTrickyWord,
              key: const Key('trickyWordHint'),
              style: context.text.labelMedium?.copyWith(color: lux.ink2),
            ),
          if (stability > 0) ...[
            if (tricky) const SizedBox(height: Space.sm),
            // Decorative: the same information is not needed by screen readers.
            ExcludeSemantics(
              child: SizedBox(
                key: const Key('stabilityLine'),
                width: 72,
                height: 2,
                child: Stack(
                  children: [
                    Container(color: lux.hairline),
                    FractionallySizedBox(
                      widthFactor: _fill,
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(color: lux.ink2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
