import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/tokens.dart';
import '../../sections/section_style.dart';
import '../../sections/section_tree.dart';

/// The glowing square that carries a section's emoji (colour of its main group).
class SectionBadge extends StatelessWidget {
  const SectionBadge({super.key, required this.emoji, required this.groupId, this.size = 52});

  final String emoji;
  final String groupId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (top, bottom) = sectionBadge(groupId);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.34),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: bottom.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}

/// One section as a wide, calm card. Tapping the card goes in; tapping its square (or the arrow)
/// slides the sub-sections down inside the same card, tap one to go straight to it. Dragging is
/// started by the parent list (a long press anywhere on the card).
class SectionTile extends StatelessWidget {
  const SectionTile({
    super.key,
    required this.view,
    required this.groupId,
    required this.onOpen,
    required this.onMenu,
    this.expanded = false,
    this.onToggle,
    this.onOpenChild,
  });

  final SectionView view;
  final String groupId;
  final VoidCallback onOpen;
  final VoidCallback onMenu;

  /// Null when the card has no sub-sections to slide down.
  final VoidCallback? onToggle;
  final bool expanded;
  final ValueChanged<SectionView>? onOpenChild;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final accent = sectionAccent(groupId);
    final count = context.fmt.number(view.stats.total);
    final canExpand = onToggle != null && view.children.isNotEmpty;
    final material = MaterialLocalizations.of(context);
    return Semantics(
      container: true,
      label: '${view.title}, $count',
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [sectionTint(groupId), lux.surface],
          ),
          borderRadius: BorderRadius.circular(Radii.lg),
          border: Border.all(color: sectionEdge(groupId)),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.10),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.lg),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              InkWell(
                onTap: onOpen,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(Space.sm, Space.sm, Space.xxs, Space.sm),
                  child: Row(
                    children: [
                      GestureDetector(
                        key: Key('sectionBadge_${view.uid}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: canExpand ? onToggle : onOpen,
                        child: SectionBadge(emoji: view.emoji, groupId: groupId),
                      ),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              view.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                if (view.pinned) ...[
                                  Icon(Icons.push_pin_rounded, size: 14, color: accent),
                                  const SizedBox(width: Space.xxs),
                                ],
                                Flexible(
                                  child: Text(
                                    count,
                                    style: context.text.labelMedium?.copyWith(
                                      color: lux.ink2,
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: Space.xxs),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(Radii.pill),
                              child: LinearProgressIndicator(
                                value: view.stats.progress,
                                minHeight: 4,
                                color: accent,
                                backgroundColor: lux.hairline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (canExpand)
                        IconButton(
                          key: Key('sectionExpand_${view.uid}'),
                          tooltip: expanded ? material.expandedIconTapHint : material.collapsedIconTapHint,
                          onPressed: onToggle,
                          icon: AnimatedRotation(
                            turns: expanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 220),
                            child: Icon(Icons.keyboard_arrow_down_rounded, color: accent),
                          ),
                        ),
                      IconButton(
                        tooltip: context.l10n.actionMore,
                        onPressed: onMenu,
                        icon: Icon(Icons.more_horiz_rounded, color: lux.ink2),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: canExpand && expanded
                    ? Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(Space.sm, 0, Space.sm, Space.sm),
                        child: Column(
                          children: [
                            for (final c in view.children)
                              _ChildRow(
                                view: c,
                                groupId: groupId,
                                onTap: () => onOpenChild?.call(c),
                              ),
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildRow extends StatelessWidget {
  const _ChildRow({required this.view, required this.groupId, required this.onTap});

  final SectionView view;
  final String groupId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    return Padding(
      padding: const EdgeInsets.only(top: Space.xxs),
      child: Material(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(Radii.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(Space.xs, Space.xs, Space.sm, Space.xs),
            child: Row(
              children: [
                SectionBadge(emoji: view.emoji, groupId: groupId, size: 34),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: Text(
                    view.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                ),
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
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  size: 20,
                  color: lux.ink2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
