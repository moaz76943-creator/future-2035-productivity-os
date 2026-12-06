import 'package:material_ui/material_ui.dart';

import 'glass_surface.dart';

/// Snowy glass tile with a fixed [aspectRatio] (width / height): [child] (text,
/// counters, rings) is centred inside. No picture is stretched behind it.
class GlassFrameCard extends StatelessWidget {
  const GlassFrameCard({
    super.key,
    required this.child,
    this.aspectRatio = 1,
    this.width,
    this.onTap,
    this.semanticLabel,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final double aspectRatio;
  final double? width;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    Widget card = AspectRatio(
      aspectRatio: aspectRatio,
      child: GlassSurface(
        padding: padding,
        child: Center(child: child),
      ),
    );
    if (width != null) card = SizedBox(width: width, child: card);
    if (onTap == null) return card;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: card),
    );
  }
}

/// The same snowy glass as a full-width row: the content decides the height;
/// [onTap]/[onLongPress] act on the whole card while buttons inside it keep
/// their own taps. In a stretched row it fills the height it is given.
class GlassWideFrameCard extends StatelessWidget {
  const GlassWideFrameCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      onTap: onTap,
      onLongPress: onLongPress,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: GlassSurface(padding: padding, child: child),
      ),
    );
  }
}
