import 'package:material_ui/material_ui.dart';

import 'glass_tint_card.dart';

/// The card tones a user can pick for a task (and any other box that wants the
/// Review-section look). Every tone is light enough for white text; `null` is
/// the plain white card.
abstract final class GlassTones {
  static const Color amber = Color(0xFFE8A13A);
  static const Color coral = Color(0xFFE9776A);

  static const List<Color> palette = [
    GlassTintCard.blue,
    GlassTintCard.teal,
    GlassTintCard.green,
    GlassTintCard.violet,
    GlassTintCard.rose,
    amber,
    coral,
  ];

  /// The palette tone matching a stored ARGB value, or null for "white".
  static Color? fromValue(int? value) => value == null ? null : Color(value);
}

/// Row of round swatches: white first (the default, shown with a hairline), then
/// the [GlassTones.palette]. Exactly one is selected; the choice is a nullable
/// ARGB int (null = white).
class GlassTonePicker extends StatelessWidget {
  const GlassTonePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.labelOf,
  });

  final int? value;
  final ValueChanged<int?> onChanged;

  /// Accessible name of the swatch at [index] (0 = white).
  final String Function(int index) labelOf;

  @override
  Widget build(BuildContext context) {
    final options = <Color?>[null, ...GlassTones.palette];
    final selected = value == null ? 0 : _nearest(value!);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < options.length; i++)
          Semantics(
            button: true,
            selected: i == selected,
            label: labelOf(i + 1),
            excludeSemantics: true,
            child: InkResponse(
              key: Key('glassTone$i'),
              onTap: () => onChanged(options[i]?.toARGB32()),
              radius: 26,
              child: _Swatch(tone: options[i], selected: i == selected),
            ),
          ),
      ],
    );
  }

  /// Exact match, else the closest palette entry (index into the option list).
  static int _nearest(int argb) {
    final c = Color(argb);
    var best = 1;
    var bestD = double.infinity;
    for (var i = 0; i < GlassTones.palette.length; i++) {
      final p = GlassTones.palette[i];
      final d = _sq(p.r - c.r) + _sq(p.g - c.g) + _sq(p.b - c.b);
      if (d < bestD) {
        bestD = d;
        best = i + 1;
      }
    }
    return best;
  }

  static double _sq(double v) => v * v;
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.tone, required this.selected});

  final Color? tone;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final base = tone ?? Colors.white;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color.lerp(base, Colors.white, tone == null ? 0 : 0.22)!, base],
        ),
        border: Border.all(
          color: selected
              ? (tone ?? const Color(0xFF9FB4C7))
              : (tone == null ? const Color(0xFFD5E1EA) : Colors.white.withValues(alpha: 0.9)),
          width: selected ? 3 : 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: base.withValues(alpha: selected ? 0.4 : 0.22),
            blurRadius: selected ? 12 : 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: selected
          ? Icon(
              Icons.check_rounded,
              size: 24,
              color: tone == null ? const Color(0xFF6B8396) : Colors.white,
            )
          : null,
    );
  }
}
