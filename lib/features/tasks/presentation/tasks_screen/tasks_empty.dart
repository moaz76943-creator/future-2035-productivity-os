part of '../tasks_screen.dart';

/// Nothing to show: the glass dome over the open book, the invitation inside a
/// thin gold frame with a star at each end, and (where adding makes sense) the
/// big turquoise "add new task" button.
class _TasksEmpty extends ConsumerWidget {
  const _TasksEmpty({required this.tab, required this.title, required this.message});

  final TasksTab tab;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final canAdd = tab != TasksTab.completed && tab != TasksTab.archived;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.sm, Space.page, 0),
      child: Column(
        children: [
          Semantics(
            image: true,
            label: title,
            child: ExcludeSemantics(
              child: GlassArtImage(GlassArt.tasksDome, width: math.min(width * 0.78, 420.0)),
            ),
          ),
          const SizedBox(height: Space.md),
          _InviteFrame(text: message),
          if (canAdd) ...[
            const SizedBox(height: Space.xl),
            _AddTaskButton(
              key: const Key('tasksEmptyAdd'),
              label: context.l10n.tasksAddNewButton,
              onPressed: () => context.push(_newTaskRoute(tab, ref.read(clockProvider).now())),
            ),
          ],
        ],
      ),
    );
  }
}

/// The sentence in a pearl capsule with a hairline gold rim. The stars sit on
/// the rim at both ends; a long sentence wraps to extra lines.
class _InviteFrame extends StatelessWidget {
  const _InviteFrame({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
          child: _GoldRim(
            width: 1.2,
            radius: 36,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.82),
                    const Color(0xFFE9F6FD).withValues(alpha: 0.62),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.md),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: context.text.titleMedium?.copyWith(
                      color: _bodyInk,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const PositionedDirectional(start: -2, child: _Sparkle(size: 22)),
        const PositionedDirectional(end: -2, child: _Sparkle(size: 22)),
      ],
    );
  }
}

/// The big turquoise button: gloss on its upper half and a double gold rim.
class _AddTaskButton extends StatelessWidget {
  const _AddTaskButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final style = context.text.titleLarge?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w800,
      shadows: const [Shadow(color: Color(0x55065F66), blurRadius: 3, offset: Offset(0, 1))],
    );
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 250, maxWidth: 420),
          child: _GoldRim(
            width: 2.4,
            glow: true,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.8)),
              child: Padding(
                padding: const EdgeInsets.all(2.2),
                child: _GoldRim(
                  width: 1.1,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(gradient: _tealGradient),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Gloss: a soft white sheen over the upper half.
                        Positioned.fill(
                          child: FractionallySizedBox(
                            heightFactor: 0.5,
                            alignment: Alignment.topCenter,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.34),
                                    Colors.white.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: 14),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.add_rounded, color: Colors.white, size: 30),
                                const SizedBox(width: Space.sm),
                                Text(label, maxLines: 1, style: style),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
