import 'package:material_ui/material_ui.dart';

import '../../design_system/app_theme.dart';

/// The inks of anything that sits on a colour card: white, softer for details.
LuxColors onToneInks(LuxColors base) => LuxColors(
  background: base.background,
  surface: base.surface,
  surfaceRaised: base.surfaceRaised,
  recessed: base.recessed,
  hairline: base.hairline,
  ink: Colors.white,
  ink2: Colors.white.withValues(alpha: 0.92),
  ink3: Colors.white.withValues(alpha: 0.85),
  glass: base.glass,
  glassBorder: base.glassBorder,
  shadow: base.shadow,
  success: base.success,
  warning: base.warning,
  danger: const Color(0xFFFFF1F1),
  isDark: false,
);

/// A card that is plain white by default and, when the user picks a [tone],
/// takes the Review-section look: a bright tone gradient, pearl rim, sheen and
/// a tinted shadow. Everything inside reads white on a tone (texts, icons and
/// `context.lux` inks switch together), so any row can be dropped in unchanged.
///
/// Pass [onTap] to make the whole card a button (ripple included).
class GlassToneSurface extends StatelessWidget {
  const GlassToneSurface({
    super.key,
    required this.child,
    this.tone,
    this.onTap,
    this.done = false,
    this.radius = 22,
    this.padding = const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
  });

  final Widget child;
  final Color? tone;
  final VoidCallback? onTap;

  /// A finished item: the colour is washed out and the shadow lighter.
  final bool done;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.extension<LuxColors>()?.isDark ?? false;
    final t = dark ? null : tone;
    final border = BorderRadius.circular(radius);
    final washed = done ? 0.35 : 0.0;
    final top = t == null
        ? Colors.white
        : Color.lerp(Color.lerp(t, Colors.white, 0.22), Colors.white, washed)!;
    final bottom = t == null ? const Color(0xFFF7FBFA) : Color.lerp(t, Colors.white, washed)!;
    final shadow = t ?? const Color(0xFF1FA6A0);
    Widget content = Padding(padding: padding, child: child);
    if (t != null) {
      final inks = onToneInks(theme.extension<LuxColors>()!);
      content = Theme(
        data: theme.copyWith(
          extensions: [inks],
          iconTheme: theme.iconTheme.copyWith(color: Colors.white),
          textTheme: theme.textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white),
        ),
        child: content,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: border,
        boxShadow: [
          BoxShadow(
            color: shadow.withValues(alpha: t == null ? 0.10 : (done ? 0.14 : 0.28)),
            blurRadius: t == null ? 14 : 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: border,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: border,
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [top, bottom],
                  ),
                  border: Border.all(
                    color: t == null
                        ? const Color(0xFFDDEFEA)
                        : Colors.white.withValues(alpha: 0.8),
                    width: 1.2,
                  ),
                ),
              ),
            ),
            if (t != null)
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
                          Colors.white.withValues(alpha: 0.26),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Material(
              type: MaterialType.transparency,
              child: onTap == null ? content : InkWell(onTap: onTap, child: content),
            ),
          ],
        ),
      ),
    );
  }
}

/// A colour banner at the top of a form sheet or editor: a glass icon tile, the
/// [title] (and optional [subtitle]) in white on the [tone] gradient. Pass the
/// colour the user is choosing so the banner follows it live.
class GlassSheetHeader extends StatelessWidget {
  const GlassSheetHeader({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.tone = const Color(0xFF22A88E),
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Color tone;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const shadow = Shadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1));
    final radius = BorderRadius.circular(24);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color.lerp(tone, Colors.white, 0.22)!, tone],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: tone.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: Colors.white.withValues(alpha: 0.9),
              border: Border.all(color: Colors.white, width: 1.2),
            ),
            child: Icon(icon, size: 26, color: tone),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    shadows: const [shadow],
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.95),
                      shadows: const [shadow],
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
