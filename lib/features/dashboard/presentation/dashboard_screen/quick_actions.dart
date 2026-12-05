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

/// 720x468 art that already carries its own frame and glow. The label sits
/// in white on a soft teal band under the picture (never dark),
/// one line, like the Focus card below.
class _ActionArt extends StatelessWidget {
  const _ActionArt({super.key, required this.asset, required this.label, required this.onTap});

  final String asset;
  final String label;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final radius = BorderRadius.circular(Radii.xl);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(color: Color(0x2414B8A6), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: 720 / 468,
                  child: Image.asset(
                    asset,
                    filterQuality: FilterQuality.high,
                    isAntiAlias: true,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => ColoredBox(color: lux.surface),
                  ),
                ),
                // The label band under the picture: soft teal glass, white text.
                DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF3CBDB6), Color(0xFF1FA6A0)],
                    ),
                  ),
                  // One fixed band height whatever the script or font, so all four
                  // cards stay the same size.
                  child: SizedBox(
                    width: double.infinity,
                    height: MediaQuery.textScalerOf(context).scale(15) * 1.4 + 18,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: context.text.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            shadows: const [
                              Shadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
