import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/tokens.dart';
import '../../sections/section_style.dart';
import '../../sections/section_tree.dart';

/// One clean section card: emoji, title, word count and a small progress ring. All cards share
/// one height, one radius and the colour of their main group (lighter for deeper levels).
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.view,
    required this.groupId,
    required this.onTap,
    required this.onMenu,
    this.depth = 0,
  });

  final SectionView view;
  final String groupId;
  final int depth;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final accent = sectionAccent(groupId);
    final count = context.fmt.number(view.stats.total);
    return Semantics(
      button: true,
      label: '${view.title}, $count',
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [sectionTint(groupId, depth: depth), lux.surface],
            ),
            borderRadius: BorderRadius.circular(Radii.lg),
            border: Border.all(color: sectionEdge(groupId)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.lg),
            onTap: onTap,
            onLongPress: onMenu,
            child: Padding(
              padding: const EdgeInsets.all(Space.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(view.emoji, style: const TextStyle(fontSize: 28))),
                      const Spacer(),
                      if (view.pinned)
                        Icon(Icons.push_pin_rounded, size: 16, color: accent)
                      else
                        const SizedBox.shrink(),
                      const SizedBox(width: Space.xxs),
                      SizedBox(
                        width: 26,
                        height: 26,
                        child: CustomPaint(
                          painter: _RingPainter(view.stats.progress, accent, lux.hairline),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    view.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    count,
                    style: context.text.labelMedium?.copyWith(
                      color: lux.ink2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.track);

  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 3.5;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(arc, 0, math.pi * 2, false, base);
    if (value <= 0) return;
    base
      ..color = color
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arc, -math.pi / 2, math.pi * 2 * value.clamp(0.0, 1.0), false, base);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// The same section as one calm row (list mode).
class SectionRow extends StatelessWidget {
  const SectionRow({
    super.key,
    required this.view,
    required this.groupId,
    required this.onTap,
    required this.onMenu,
  });

  final SectionView view;
  final String groupId;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final accent = sectionAccent(groupId);
    return Semantics(
      button: true,
      label: '${view.title}, ${context.fmt.number(view.stats.total)}',
      child: Material(
        color: sectionTint(groupId, depth: 1),
        borderRadius: BorderRadius.circular(Radii.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.md),
          onTap: onTap,
          onLongPress: onMenu,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(Space.sm, Space.xs, Space.xs, Space.xs),
            child: Row(
              children: [
                Flexible(flex: 0, child: Text(view.emoji, style: const TextStyle(fontSize: 24))),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: Text(
                    view.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                ),
                if (view.pinned) Icon(Icons.push_pin_rounded, size: 16, color: accent),
                const SizedBox(width: Space.xs),
                Flexible(
                  flex: 0,
                  child: Text(
                    context.fmt.number(view.stats.total),
                    style: context.text.labelMedium?.copyWith(
                      color: lux.ink2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: Space.xs),
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CustomPaint(
                    painter: _RingPainter(view.stats.progress, accent, lux.hairline),
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.actionMore,
                  onPressed: onMenu,
                  icon: const Icon(Icons.more_horiz_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
