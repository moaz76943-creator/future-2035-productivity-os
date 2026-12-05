import 'package:material_ui/material_ui.dart';

import 'glass_art.dart';
import 'glass_nine_slice.dart';

/// Glass tile frame with a content area inside: the frame keeps its own
/// ratio, [child] (text, counters, rings) sits in the clear centre.
class GlassFrameCard extends StatelessWidget {
  const GlassFrameCard({
    super.key,
    required this.child,
    this.art = GlassArt.cardFrame,
    this.width,
    this.onTap,
    this.semanticLabel,
  });

  /// The clear centre of the frame art, as a share of its width.
  static const double innerInset = 0.17;

  final Widget child;
  final GlassArt art;
  final double? width;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget card = AspectRatio(
      aspectRatio: art.aspectRatio,
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              art.asset,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.high,
              isAntiAlias: true,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
            Padding(
              padding: EdgeInsets.all(box.maxWidth * innerInset),
              child: Center(child: child),
            ),
          ],
        ),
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

/// The same glass frame stretched to a full-width row: the rounded corners and
/// the glowing rim keep their drawing, only the flat glass grows. The content
/// decides the height; [onTap]/[onLongPress] act on the whole card while
/// buttons inside it keep their own taps.
class GlassWideFrameCard extends StatelessWidget {
  const GlassWideFrameCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final card = GlassNineSlice(
      art: GlassArt.cardFrame,
      inset: const EdgeInsets.all(190),
      scale: 5.5,
      padding: padding,
      child: child,
    );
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
        child: card,
      ),
    );
  }
}
