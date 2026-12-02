part of '../dashboard_screen.dart';

/// Four big glass cards: new task, new note, agenda (add event) and new goal.
class _QuickActions extends ConsumerWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final height = wide ? 190.0 : 156.0;
    Widget action(
      String key,
      IconData fallback,
      String label,
      String asset,
      Future<void> Function() onTap,
    ) => Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Container(
          key: Key(key),
          height: height,
          decoration: DeepFocusVisuals.glassCard(radius: 28),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(27),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Full-bleed illustrated scene; the label sits on a soft glass strip.
                Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(fallback, size: 56, color: DeepFocusVisuals.tealPrimary),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: Space.xs, horizontal: Space.xs),
                    color: Colors.white.withValues(alpha: 0.38),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall?.copyWith(
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: DeepFocusVisuals.textDark,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(onTap: onTap),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Future<void> go(String route) async {
      await context.push<void>(route);
    }

    Widget row(List<Widget> cards) => Row(
      children: [cards[0], const SizedBox(width: Space.sm), cards[1]],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, 0),
      child: Column(
        children: [
          row([
            action(
              'dashActionTask',
              Icons.add_task_rounded,
              l10n.quickAddTask,
              DeepFocusAssets.quickTask,
              () => go(Routes.taskNew),
            ),
            action('dashActionNote', Icons.edit_note_rounded, l10n.quickAddNote, DeepFocusAssets.quickNote,
                () async {
              final id = await ref.read(notesRepositoryProvider).create();
              if (context.mounted) await context.push<void>(Routes.note(id));
            }),
          ]),
          const SizedBox(height: Space.sm),
          row([
            action(
              'dashActionAgenda',
              Icons.event_rounded,
              l10n.dashAgenda,
              DeepFocusAssets.quickEvent,
              () => go(Routes.eventNew),
            ),
            action(
              'dashActionGoal',
              Icons.track_changes_rounded,
              l10n.goalNew,
              DeepFocusAssets.quickGoal,
              () async {
                await showGoalEditor(context);
              },
            ),
          ]),
        ],
      ),
    );
  }
}
