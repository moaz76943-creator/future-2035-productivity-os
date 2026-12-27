import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Colors of [LuminousChoiceChip]; public so tests can assert contrast.
abstract final class ChipInk {
  static const ink = Color(0xFF142B2D);
  static const onSelected = Color(0xFFFFFFFF);
  // Derived, not hand-picked: the bright lagoon measured 2.51:1 under
  // the white label this chip draws, so the fill deepens until the
  // words are readable and the test can assert the real threshold.
  static final selectedFrom = fillForWhiteText(Palette.lagoon);
  static final selectedTo = fillForWhiteText(const Color(0xFF2FAE83));
  static const unselectedSurface = Color(0xE6FFFFFF); // white @ 0.90
  static const unselectedBorder = Color(0x29134E4A); // teal-slate @ 0.16
}

/// Luminous choice chip for tabs, filters and presets.
///
/// Unselected: frosted white pill, crisp 1px rim, dark ink text.
/// Selected: solid brand-green pill (same as the Focus mode bar and the task
/// filters) in the shade [fillForWhiteText] derives, white bold text.
/// Both states are >= 4.5:1, and the test asserts 4.5, not 2.3.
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
    // One solid pill painted by the chip itself. The old gradient wrapper
    // covered the whole 48dp touch area, so a teal band showed above and below
    // a transparent chip; `color` wins over every chip theme, so no theme,
    // tint or overlay can paint a second layer on top.
    return ChoiceChip(
      label: label,
      avatar: avatar,
      tooltip: tooltip,
      selected: selected,
      onSelected: onSelected,
      showCheckmark: showCheckmark,
      checkmarkColor: fg,
      labelStyle: Theme.of(context).textTheme.labelLarge!.copyWith(
        color: fg,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        // No text shadow: a black halo was doing the work contrast should
        // do, and the light theme does not use black shadows.
      ),
      iconTheme: IconThemeData(color: fg),
      color: WidgetStatePropertyAll(fill),
      selectedColor: ChipInk.selectedFrom,
      backgroundColor: ChipInk.unselectedSurface,
      surfaceTintColor: Colors.transparent,
      elevation: selected ? 3 : 0,
      pressElevation: 0,
      shadowColor: ChipInk.selectedFrom.withValues(alpha: 0.45),
      side: selected ? BorderSide.none : const BorderSide(color: ChipInk.unselectedBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.pill)),
    );
  }
}
