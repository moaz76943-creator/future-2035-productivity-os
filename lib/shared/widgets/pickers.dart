import 'package:material_ui/material_ui.dart';

import '../../app/localization/app_format.dart';
import '../../core/design_system/tokens.dart';

/// Date picker that respects the app locale and text direction.
Future<DateTime?> pickDate(BuildContext context, {DateTime? initial, DateTime? first}) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initial ?? now,
    firstDate: first ?? DateTime(now.year - 5),
    lastDate: DateTime(now.year + 20),
  );
}

Future<TimeOfDay?> pickTime(BuildContext context, {TimeOfDay? initial}) => showTimePicker(
  context: context,
  initialTime: initial ?? TimeOfDay.now(),
  // Keep Western digits in every locale.
  builder: (ctx, child) => MediaQuery(
    data: MediaQuery.of(ctx)
        .copyWith(alwaysUse24HourFormat: MediaQuery.of(ctx).alwaysUse24HourFormat),
    child: child!,
  ),
);

/// Picks a date and then a time; returns a local DateTime.
Future<DateTime?> pickDateTime(BuildContext context, {DateTime? initial}) async {
  final d = await pickDate(context, initial: initial);
  if (d == null || !context.mounted) return null;
  final t = await pickTime(
    context,
    initial: initial == null ? null : TimeOfDay.fromDateTime(initial),
  );
  if (t == null) return null;
  return DateTime(d.year, d.month, d.day, t.hour, t.minute);
}

/// Row of glass orb swatches from [Palette.swatches]. Exactly one is selected.
class ColorSwatchPicker extends StatelessWidget {
  const ColorSwatchPicker({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Exactly one orb lights up; legacy colours map to the nearest swatch.
    final selected = Palette.swatchIndexFor(value);
    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        for (var i = 0; i < Palette.swatches.length; i++)
          Semantics(
            button: true,
            selected: i == selected,
            label: l10n.a11yColor(i + 1),
            child: InkResponse(
              onTap: () => onChanged(Palette.swatches[i].toARGB32()),
              radius: 26,
              child: _Orb(color: Palette.swatches[i], selected: i == selected),
            ),
          ),
      ],
    );
  }
}

/// Frosted glass pill holding a glossy colour orb; the selected one gets a
/// colour ring and a white check on the orb.
class _Orb extends StatelessWidget {
  const _Orb({required this.color, required this.selected});
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Motion.fast,
      width: kMinTouchTarget,
      height: kMinTouchTarget,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: selected ? 0.92 : 0.7),
        border: Border.all(
          color: selected ? color : Colors.white.withValues(alpha: 0.9),
          width: selected ? 3 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: selected ? 0.4 : 0.16),
            blurRadius: selected ? 14 : 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(color, Colors.white, 0.35)!, color],
          ),
        ),
        child: selected
            ? const Icon(
                Icons.check_rounded,
                size: 20,
                color: Colors.white,
                shadows: [Shadow(color: Color(0x66000000), blurRadius: 3)],
              )
            : null,
      ),
    );
  }
}
