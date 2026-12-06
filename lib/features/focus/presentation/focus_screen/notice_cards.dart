part of '../focus_screen.dart';

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.notice, required this.onClose});
  final FocusNotice notice;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _InfoBanner(
      icon: switch (notice) {
        FocusNotice.recovered => Icons.history_rounded,
        FocusNotice.completedWhileAway => Icons.check_circle_rounded,
        FocusNotice.seriesComplete => Icons.emoji_events_rounded,
      },
      message: switch (notice) {
        FocusNotice.recovered => l10n.focusRecovered,
        FocusNotice.completedWhileAway => l10n.focusCompletedWhileAway,
        FocusNotice.seriesComplete => l10n.focusSeriesComplete,
      },
      actionLabel: l10n.actionClose,
      onAction: onClose,
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });
  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: Space.sm),
      child: LuminousGlassCard(
        accentColor: ModuleHue.focus.a,
        elevated: false,
        accent: ModuleHue.focus.a,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: ModuleHue.focus.a, size: 22),
                const SizedBox(width: Space.sm),
                Expanded(child: Text(message, style: context.text.bodyMedium)),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(onPressed: onAction, child: Text(actionLabel)),
            ),
          ],
        ),
      ),
    );
  }
}
