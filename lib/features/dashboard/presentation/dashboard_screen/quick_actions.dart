part of '../dashboard_screen.dart';

/// Four big glass cards: new task, new note, agenda (add event) and new goal.
class _QuickActions extends ConsumerWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    Widget action(String key, String label, String asset, Future<void> Function() onTap) =>
        Expanded(
          child: Semantics(
            button: true,
            label: label,
            excludeSemantics: true,
            child: _ActionArt(key: Key(key), asset: asset, label: label, onTap: onTap),
          ),
        );
    Future<void> go(String route) async {
      await context.push<void>(route);
    }

    Widget row(List<Widget> cards) => Row(
      children: [
        cards[0],
        const SizedBox(width: Space.sm),
        cards[1],
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, 0),
      child: Center(
        // Keeps the 720x560 art crisp and balanced on tablets / landscape.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              row([
                action(
                  'dashActionTask',
                  l10n.quickAddTask,
                  DeepFocusAssets.quickTask,
                  () => go(Routes.taskNew),
                ),
                action('dashActionNote', l10n.quickAddNote, DeepFocusAssets.quickNote, () async {
                  final id = await ref.read(notesRepositoryProvider).create();
                  if (context.mounted) await context.push<void>(Routes.note(id));
                }),
              ]),
              const SizedBox(height: Space.sm),
              row([
                action(
                  'dashActionAgenda',
                  l10n.dashAgenda,
                  DeepFocusAssets.quickEvent,
                  () => go(Routes.eventNew),
                ),
                action('dashActionGoal', l10n.goalNew, DeepFocusAssets.quickGoal, () async {
                  await showGoalEditor(context);
                }),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// 720x468 art that already carries its own frame and glow, so it is drawn
/// without a second card border. The label sits below it, centred.
class _ActionArt extends StatelessWidget {
  const _ActionArt({super.key, required this.asset, required this.label, required this.onTap});

  final String asset;
  final String label;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final style = (context.text.titleSmall ?? const TextStyle()).copyWith(
      height: 1.2,
      color: lux.ink,
    );
    return InkWell(
      borderRadius: BorderRadius.circular(Radii.lg),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 720 / 468,
            child: Image.asset(
              asset,
              filterQuality: FilterQuality.high,
              isAntiAlias: true,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => ColoredBox(color: lux.surface),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            // Always two lines tall, so every card has the same height whatever the language.
            child: SizedBox(
              height: MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) * 1.2 * 2,
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
