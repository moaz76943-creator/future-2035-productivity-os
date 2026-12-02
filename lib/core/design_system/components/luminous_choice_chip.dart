import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Colors of [LuminousChoiceChip]; public so tests can assert contrast.
abstract final class ChipInk {
  static const ink = Color(0xFF142B2D);
  static const onSelected = Color(0xFFFFFFFF);
  static const selectedFrom = Color(0xFF0F766E);
  static const selectedTo = Color(0xFF14918A);
  static const unselectedSurface = Color(0xE6FFFFFF); // white @ 0.90
  static const unselectedBorder = Color(0x29134E4A); // teal-slate @ 0.16
}

/// Luminous choice chip for tabs, filters and presets.
///
/// Unselected: frosted white pill, crisp 1px rim, dark ink text.
/// Selected: teal gradient (same family as the Focus segmented bar),
/// white bold text and a soft teal glow. Both states are >= 4.5:1.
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
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.pill),
      side: selected
          ? BorderSide.none
          : const BorderSide(color: ChipInk.unselectedBorder),
    );
    final chip = ChoiceChip(
      label: label,
      avatar: avatar,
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
      selectedColor: Colors.transparent,
      backgroundColor: ChipInk.unselectedSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      pressElevation: 0,
      shadowColor: Colors.transparent,
      side: BorderSide.none,
      shape: shape,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.pill),
        gradient: selected
            ? const LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [ChipInk.selectedFrom, ChipInk.selectedTo],
              )
            : null,
        boxShadow: selected
            ? [
                BoxShadow(
                  color: ChipInk.selectedFrom.withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: chip,
    );
  }
}
