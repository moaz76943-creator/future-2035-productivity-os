import 'package:material_ui/material_ui.dart';

import 'glass_art.dart';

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
