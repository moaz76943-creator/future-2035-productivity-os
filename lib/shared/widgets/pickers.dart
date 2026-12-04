import 'package:material_ui/material_ui.dart';

import '../../app/localization/app_format.dart';
import '../../core/design_system/tokens.dart';
import 'glass_color_orb.dart';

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

/// Row of glass colour orbs from [Palette.swatches]; exactly one is selected.
class ColorSwatchPicker extends StatelessWidget {
  const ColorSwatchPicker({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Palette.swatches;
    // First match only, so a duplicate value could never light two orbs.
    final selected = colors.indexWhere((c) => c.toARGB32() == value);
    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        for (var i = 0; i < colors.length; i++)
          Semantics(
            button: true,
            selected: i == selected,
            label: l10n.a11yColor(i + 1),
            excludeSemantics: true,
            child: GlassColorOrb(
              color: colors[i],
              selected: i == selected,
              onTap: () => onChanged(colors[i].toARGB32()),
            ),
          ),
      ],
    );
  }
}
