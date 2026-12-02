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
            child: LuminousGlassCard(
              key: Key(key),
              padding: EdgeInsets.zero,
              onTap: onTap,
              child: _ActionArt(asset: asset, label: label),
            ),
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

/// 720x560 illustration filling the card edge to edge (nothing is cropped:
/// the art is authored at exactly this ratio) with the label on a bright
/// frosted strip so it stays readable over any part of the picture. Uses
/// directional alignment only, so RTL and LTR both stay centred.
class _ActionArt extends StatelessWidget {
  const _ActionArt({required this.asset, required this.label});

  final String asset;
  final String label;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Radii.lg - 1),
      child: AspectRatio(
        aspectRatio: 720 / 560,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              asset,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => ColoredBox(color: lux.surface),
            ),
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.0),
                      Colors.white.withValues(alpha: 0.82),
                      Colors.white.withValues(alpha: 0.92),
                    ],
                    stops: const [0.0, 0.35, 1.0],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    Space.xs,
                    Space.sm,
                    Space.xs,
                    Space.xs,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(height: 1.2, color: lux.ink),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
