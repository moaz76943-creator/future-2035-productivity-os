part of '../tasks_screen.dart';

/// Top of the page: the jasmine branch behind, then the title with its golden
/// swoosh at the reading start and three pearl-glass buttons (search, filter,
/// sort) at the end. A long title scales down instead of overflowing.
class _TasksHeader extends ConsumerWidget {
  const _TasksHeader({required this.filterActive});

  final bool filterActive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Stack(
      children: [
        if (!context.lux.isDark)
          const PositionedDirectional(top: 0, end: 0, child: _JasmineBranch()),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(Space.page, top + 18, Space.sm, Space.xs),
          child: Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: IntrinsicWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.tasksTitle,
                            maxLines: 1,
                            style: context.text.displaySmall?.copyWith(
                              color: _titleInk,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 14,
                          child: CustomPaint(painter: GoldSwooshPainter(rtl: rtl)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: Space.sm),
              _GlassIconButton(
                key: const Key('tasksSearch'),
                icon: Icons.search_rounded,
                tooltip: l10n.tasksSearchTooltip,
                onPressed: () => context.push(Routes.search),
              ),
              _GlassIconButton(
                key: const Key('tasksFilter'),
                icon: Icons.tune_rounded,
                tooltip: l10n.filterTitle,
                active: filterActive,
                onPressed: () => showAppSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => const _FilterSheet(),
                ),
              ),
              _SortMenu(onTransfer: () => showTasksTransfer(context, ref)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Rounded-square pearl glass face (the look of the three header buttons).
class _GlassFace extends StatelessWidget {
  const _GlassFace({required this.icon, this.active = false});

  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 48,
      child: Center(
        child: DecoratedBox(
          decoration: _glassDecoration(radius: 16),
          child: SizedBox.square(
            dimension: 42,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 23, color: _bodyInk),
                if (active)
                  const PositionedDirectional(
                    top: 7,
                    end: 7,
                    child: SizedBox.square(
                      dimension: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: _tealBottom, shape: BoxShape.circle),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        onTap: onPressed,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: _GlassFace(icon: icon, active: active),
        ),
      ),
    );
  }
}

/// Sort button: the five sort orders (current one ticked) and, last, import and export.
class _SortMenu extends ConsumerWidget {
  const _SortMenu({required this.onTransfer});

  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(taskFilterProvider).sort;
    String label(TaskSort s) => switch (s) {
      TaskSort.smart => l10n.sortSmart,
      TaskSort.dueDate => l10n.sortDueDate,
      TaskSort.priority => l10n.sortPriority,
      TaskSort.created => l10n.sortCreated,
      TaskSort.title => l10n.sortTitle,
    };
    return PopupMenuButton<Object>(
      key: const Key('tasksSortMenu'),
      tooltip: l10n.actionSort,
      padding: EdgeInsets.zero,
      onSelected: (v) {
        if (v is TaskSort) {
          final ctrl = ref.read(taskFilterProvider.notifier);
          ctrl.set(ref.read(taskFilterProvider).copyWith(sort: v));
        } else if (v == 'share') {
          unawaited(shareText(context, tasksShareText(l10n)));
        } else {
          onTransfer();
        }
      },
      itemBuilder: (_) => [
        for (final s in TaskSort.values)
          CheckedPopupMenuItem<Object>(value: s, checked: s == current, child: Text(label(s))),
        const PopupMenuDivider(),
        PopupMenuItem<Object>(
          key: const Key('tasksShare'),
          value: 'share',
          child: Row(
            children: [
              const Icon(Icons.ios_share_rounded, size: 20),
              const SizedBox(width: Space.sm),
              Flexible(child: Text(l10n.actionShare)),
            ],
          ),
        ),
        PopupMenuItem<Object>(
          key: const Key('tasksTransfer'),
          value: 'transfer',
          child: Row(
            children: [
              const Icon(Icons.import_export_rounded, size: 20),
              const SizedBox(width: Space.sm),
              Flexible(child: Text(l10n.transferTitle)),
            ],
          ),
        ),
      ],
      child: const _GlassFace(icon: Icons.swap_vert_rounded),
    );
  }
}
