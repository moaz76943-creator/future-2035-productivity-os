import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/app_sheet.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/widgets/glass_kit/glass_kit.dart';
import '../application/backup_status.dart';
import 'auto_backup_sheet.dart';
import 'backup_flows.dart';

const _green = Color(0xFF34B88A);
const _amber = Color(0xFFE8A13A);

/// The one place for everything about backups: when the last file was saved,
/// save a new one, restore, and the automatic copies on the phone.
Future<void> showBackupCenter(BuildContext context) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _BackupCenterSheet(),
);

/// "Last backup: …" for a saved file, or the plain promise when there is none.
String backupStatusLine(BuildContext context, DateTime? last) => last == null
    ? context.l10n.settingsBackupDesc
    : context.l10n.backupLast(context.fmt.dateTime(last));

class _BackupCenterSheet extends ConsumerWidget {
  const _BackupCenterSheet();

  /// Closes the sheet, then runs [action] on the page underneath.
  void _run(BuildContext context, WidgetRef ref, Future<void> Function() action) {
    final nav = Navigator.of(context);
    final host = nav.context;
    nav.pop();
    // The flows open their own dialogs: wait for the sheet to leave first.
    Future<void>.delayed(const Duration(milliseconds: 250), () {
      if (host.mounted) action();
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final last = ref.watch(lastBackupProvider).value;
    final stale = backupIsStale(last, ref.watch(clockProvider).now());
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassSheetHeader(
              title: l10n.settingsBackup,
              subtitle: backupStatusLine(context, last),
              icon: stale ? Icons.shield_outlined : Icons.verified_user_rounded,
              tone: stale ? _amber : _green,
            ),
            const SizedBox(height: Space.md),
            FilledButton.icon(
              key: const Key('backupCenterNow'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              icon: const Icon(Icons.lock_rounded),
              label: Text(l10n.settingsBackup),
              onPressed: () => _run(context, ref, () => createBackupFlow(context, ref)),
            ),
            const SizedBox(height: Space.sm),
            _CenterRow(
              key: const Key('backupCenterRestore'),
              icon: Icons.settings_backup_restore_rounded,
              title: l10n.settingsRestore,
              subtitle: l10n.settingsRestoreDesc,
              onTap: () => _run(context, ref, () => restoreBackupFlow(context, ref)),
            ),
            const SizedBox(height: Space.sm),
            _CenterRow(
              key: const Key('backupCenterAuto'),
              icon: Icons.history_rounded,
              title: l10n.autoBackupTitle,
              subtitle: l10n.autoBackupDesc,
              onTap: () => _run(context, ref, () => showAutoBackups(context)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterRow extends StatelessWidget {
  const _CenterRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassToneSurface(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: context.lux.ink2),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: context.text.titleSmall),
                Text(subtitle, style: context.text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A card that always shows the backup state (green with a check while a recent
/// file exists, amber when none was saved lately); one tap opens the backup
/// center. Placed on Spaces and at the top of Settings.
class BackupStatusCard extends ConsumerWidget {
  const BackupStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final last = ref.watch(lastBackupProvider).value;
    final stale = backupIsStale(last, ref.watch(clockProvider).now());
    return GlassToneSurface(
      key: const Key('backupStatusCard'),
      tone: stale ? _amber : _green,
      onTap: () => showBackupCenter(context),
      child: Row(
        children: [
          Icon(stale ? Icons.shield_outlined : Icons.verified_user_rounded, size: 34),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.settingsBackup,
                  style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(backupStatusLine(context, last), style: context.text.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
