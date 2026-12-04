import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Colors of [LuminousChoiceChip]; public so tests can assert contrast.
abstract final class ChipInk {
  static const ink = Color(0xFF142B2D);
  static const onSelected = Color(0xFFFFFFFF);
  static const selectedFrom = Color(0xFF0F766E);
  static const selectedTo = Color(0xFF0F8078);
  static const unselectedSurface = Color(0xE6FFFFFF); // white @ 0.90
  static const unselectedBorder = Color(0x29134E4A); // teal-slate @ 0.16
}

/// Luminous choice chip for tabs, filters and presets.
///
/// Unselected: frosted white pill, crisp 1px rim, dark ink text.
/// Selected: solid teal pill (same as the Focus mode bar and the task
/// filters), white bold text and a soft shadow. Both states are >= 4.5:1.
class LuminousChoiceChip extends StatelessWidget {
  const LuminousChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.accentColor,
    this.tooltip,
    this.avatar,
    this.showCheckmark = false,
    this.selectedColor,
  });

  final Widget label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  /// Kept for call-site compatibility; the chip palette is fixed so
  /// contrast never depends on a per-module hue.
  final Color? accentColor;
  final String? tooltip;
  final Widget? avatar;
  final bool showCheckmark;

  /// Kept for call-site compatibility; ignored (fixed accessible palette).
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? ChipInk.onSelected : ChipInk.ink;
    final fill = selected ? ChipInk.selectedFrom : ChipInk.unselectedSurface;
    // Selected: the emerald gradient is painted behind a transparent chip, clipped to the
    // pill and shrink-wrapped (no 48dp band), so no theme tint or pale layer can sit between
    // the fill and the white text/icon. Unselected: the frosted pill painted by the chip.
    final chip = ChoiceChip(
      label: label,
      avatar: avatar == null ? null : IconTheme(data: IconThemeData(color: fg), child: avatar!),
      tooltip: tooltip,
      selected: selected,
      onSelected: onSelected,
      showCheckmark: showCheckmark,
      checkmarkColor: fg,
      labelStyle: TextStyle(
        color: fg,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: fg),
      color: WidgetStatePropertyAll(selected ? Colors.transparent : ChipInk.unselectedSurface),
      selectedColor: Colors.transparent,
      backgroundColor: ChipInk.unselectedSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      pressElevation: 0,
      materialTapTargetSize: selected ? MaterialTapTargetSize.shrinkWrap : null,
      side: selected ? BorderSide.none : const BorderSide(color: ChipInk.unselectedBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.pill)),
    );
    if (!selected) return chip;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.pill),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ChipInk.selectedTo, ChipInk.selectedFrom],
        ),
        boxShadow: [
          BoxShadow(
            color: ChipInk.selectedFrom.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: chip,
    );
  }
}
