part of '../decks_screen.dart';

/// One quiet button: continue studying the deck last studied, straight into
/// its review. Hidden when nothing is left to review there.
class _ResumeButton extends ConsumerWidget {
  const _ResumeButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deck = ref.watch(resumeDeckProvider).value;
    if (deck == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(Space.page, 0, Space.page, Space.sm),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          key: const Key('resumeStudyButton'),
          onPressed: () => context.push(Routes.review(deck.id)),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(
            '${context.l10n.actionResume} · ${deck.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
