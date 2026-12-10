import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/tokens.dart';
import '../../sections/section_tree.dart';
import 'section_tile.dart';

/// Moves [from] to [to] inside [shown] (a part of [all]) and returns every uid of [all] again,
/// the parts not in [shown] keeping their places.
List<String> mergeSectionOrder(List<SectionView> all, List<SectionView> shown, int from, int to) {
  final moved = [...shown];
  moved.insert(to, moved.removeAt(from));
  final inShown = {for (final v in shown) v.uid};
  var next = 0;
  return [
    for (final v in all)
      if (inShown.contains(v.uid)) moved[next++].uid else v.uid,
  ];
}

/// The side menu's way to put the sections in order: the main word sections, the phrase sections
/// and, opened with the arrow, the sections inside each. Every drop is saved at once through
/// [onReorder] (parent uid, uids in the new order), the same place the on-screen dragging saves to.
class SectionsReorderSheet extends StatefulWidget {
  const SectionsReorderSheet({super.key, required this.views, required this.onReorder});

  final List<SectionView> views;
  final void Function(String parentUid, List<String> uids) onReorder;

  @override
  State<SectionsReorderSheet> createState() => _SectionsReorderSheetState();
}

class _SectionsReorderSheetState extends State<SectionsReorderSheet> {
  late List<SectionView> _roots = widget.views;
  final _open = <String>{};

  void _moveRoot(List<SectionView> side, int from, int to) {
    final uids = mergeSectionOrder(_roots, side, from, to);
    final byUid = {for (final v in _roots) v.uid: v};
    setState(() => _roots = [for (final u in uids) byUid[u]!]);
    widget.onReorder('root', uids);
  }

  void _moveChild(SectionView parent, int from, int to) {
    final uids = mergeSectionOrder(parent.children, parent.children, from, to);
    final byUid = {for (final v in parent.children) v.uid: v};
    final reordered = SectionView(
      node: parent.node,
      title: parent.title,
      stats: parent.stats,
      children: [for (final u in uids) byUid[u]!],
      pinned: parent.pinned,
      parent: parent.parent,
    );
    setState(() => _roots = [for (final v in _roots) v.uid == parent.uid ? reordered : v]);
    widget.onReorder(parent.uid, uids);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final words = [for (final v in _roots) if (!v.node.isPhrase && v.children.isNotEmpty) v];
    final phrases = [for (final v in _roots) if (v.node.isPhrase) v];
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(Space.page, 0, Space.page, Space.lg),
          children: [
            Text(l10n.sectionsReorder, style: context.text.titleMedium),
            const SizedBox(height: Space.sm),
            if (words.isNotEmpty) _group(l10n.sectionsBrowse, words),
            if (phrases.isNotEmpty) _group(l10n.sectionsPhrases, phrases),
          ],
        ),
      ),
    );
  }

  Widget _group(String title, List<SectionView> side) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xs),
        child: Text(title, style: context.text.labelLarge),
      ),
      ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: side.length,
        onReorderItem: (from, to) => _moveRoot(side, from, to),
        itemBuilder: (_, i) => _row(side[i], i),
      ),
    ],
  );

  Widget _row(SectionView v, int index) {
    final open = _open.contains(v.uid);
    final material = MaterialLocalizations.of(context);
    final groupId = v.node.id;
    return Column(
      key: ValueKey('reorder_${v.uid}'),
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          contentPadding: const EdgeInsetsDirectional.only(start: Space.xxs, end: Space.xxs),
          leading: SectionBadge(emoji: v.emoji, groupId: groupId, size: 40),
          title: Text(v.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: v.children.isEmpty
              ? null
              : () => setState(() {
                  if (!_open.remove(v.uid)) _open.add(v.uid);
                }),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (v.children.isNotEmpty)
                Icon(
                  open ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                  semanticLabel: open ? material.expandedIconTapHint : material.collapsedIconTapHint,
                ),
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.all(Space.sm),
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    key: Key('sectionDrag_${v.uid}'),
                    semanticLabel: context.l10n.flashDragHandle,
                    color: context.lux.ink2,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (open)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: Space.lg),
            child: ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: v.children.length,
              onReorderItem: (from, to) => _moveChild(v, from, to),
              itemBuilder: (_, i) {
                final c = v.children[i];
                return ListTile(
                  key: ValueKey('reorder_${c.uid}'),
                  dense: true,
                  leading: Text(c.emoji, style: const TextStyle(fontSize: 22)),
                  title: Text(c.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: ReorderableDragStartListener(
                    index: i,
                    child: Padding(
                      padding: const EdgeInsets.all(Space.sm),
                      child: Icon(Icons.drag_indicator_rounded, color: context.lux.ink2),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
