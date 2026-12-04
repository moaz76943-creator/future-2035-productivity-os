part of '../card_game_screen.dart';

enum _TileState { idle, selected, wrong, done }

/// One tappable word or meaning. The text is never cut: it wraps, and its
/// direction follows its own script (an Arabic tile inside an English app
/// reads right to left, and the reverse).
class _GameTile extends StatelessWidget {
  const _GameTile({super.key, required this.text, required this.state, required this.onTap});
  final String text;
  final _TileState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final accent = _hue.a;
    final (bg, border, fg) = switch (state) {
      _TileState.idle => (lux.surface, lux.hairline, lux.ink),
      _TileState.selected => (accent.withValues(alpha: 0.14), accent, lux.ink),
      _TileState.wrong => (lux.danger.withValues(alpha: 0.12), lux.danger, lux.ink),
      _TileState.done => (
        lux.success.withValues(alpha: 0.10),
        lux.success.withValues(alpha: 0.4),
        lux.ink3,
      ),
    };
    final radius = BorderRadius.circular(Radii.md);
    return Semantics(
      button: true,
      selected: state == _TileState.selected,
      enabled: onTap != null,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: border, width: state == _TileState.selected ? 2 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
              child: Center(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  textDirection: GameRules.isRtl(text) ? TextDirection.rtl : TextDirection.ltr,
                  style: context.text.titleMedium?.copyWith(color: fg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
