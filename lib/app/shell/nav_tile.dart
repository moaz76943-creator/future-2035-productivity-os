import 'package:material_ui/material_ui.dart';

import '../../core/widgets/glass_kit/glass_tint_card.dart';
import 'nav_icons.dart';

/// The tone of each bottom-navigation tab: the same bright palette as the
/// Review cards, so the bar, the cards and the editors speak one colour language.
Color navTone(NavGlyphKind kind) => switch (kind) {
  NavGlyphKind.home => GlassTintCard.green,
  NavGlyphKind.tasks => GlassTintCard.blue,
  NavGlyphKind.cards => GlassTintCard.rose,
  NavGlyphKind.focus => GlassTintCard.teal,
  NavGlyphKind.spaces => GlassTintCard.violet,
  NavGlyphKind.calendar => GlassTintCard.violet,
};

/// One tab icon, drawn in code: a soft glass tile with the tab's colour glyph;
/// the selected tab fills with its colour (gradient, sheen, coloured glow) and
/// the glyph turns white. No direction, so RTL/LTR only reorders the tabs.
class NavTile extends StatelessWidget {
  const NavTile({super.key, required this.kind, required this.selected});

  final NavGlyphKind kind;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tone = navTone(kind);
    final radius = BorderRadius.circular(16);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: selected ? 52 : 44,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: selected
              ? [Color.lerp(tone, Colors.white, 0.22)!, tone]
              : [Colors.white.withValues(alpha: 0.95), Color.lerp(tone, Colors.white, 0.88)!],
        ),
        border: Border.all(
          color: selected ? Colors.white.withValues(alpha: 0.85) : tone.withValues(alpha: 0.28),
          width: selected ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: tone.withValues(alpha: selected ? 0.34 : 0.10),
            blurRadius: selected ? 12 : 6,
            offset: Offset(0, selected ? 4 : 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (selected)
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.topCenter,
                  heightFactor: 0.5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.3),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            NavGlyph(kind, color: selected ? Colors.white : tone, size: 22, selected: selected),
          ],
        ),
      ),
    );
  }
}
