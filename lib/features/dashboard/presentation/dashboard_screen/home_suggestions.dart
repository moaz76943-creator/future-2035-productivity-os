part of '../dashboard_screen.dart';

/// Under the daily suggestion: keep the data safe, and tell friends. Both look
/// like the other home cards (colour gradient, white text) and are always shown.
class _HomeSuggestions extends StatelessWidget {
  const _HomeSuggestions();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_BackupSuggestion(), SizedBox(height: Space.sm), _InviteSuggestion()],
    ),
  );
}

/// Amber until a backup file was saved in the last two weeks, then green with a
/// check. One tap opens the backup center (back up, restore, automatic copies).
class _BackupSuggestion extends ConsumerWidget {
  const _BackupSuggestion();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final last = ref.watch(lastBackupProvider).value;
    final stale = backupIsStale(last, ref.watch(clockProvider).now());
    return GlassTintCard(
      key: const Key('homeBackup'),
      tone: stale ? GlassTintCard.amber : GlassTintCard.green,
      icon: stale ? Icons.shield_outlined : Icons.verified_user_rounded,
      title: l10n.settingsBackup,
      subtitle: backupStatusLine(context, last),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white),
      onTap: () => showBackupCenter(context, ref),
    );
  }
}

/// Shares the app name, a short invitation and the store link.
class _InviteSuggestion extends StatelessWidget {
  const _InviteSuggestion();

  @override
  Widget build(BuildContext context) => GlassTintCard(
    key: const Key('homeInvite'),
    tone: GlassTintCard.violet,
    icon: Icons.person_add_alt_1_rounded,
    title: context.l10n.inviteFriendTitle,
    trailing: const Icon(Icons.ios_share_rounded, color: Colors.white),
    onTap: () => shareApp(context),
  );
}
