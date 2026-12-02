part of '../settings_screen.dart';

/// Privacy and data, trash and about: the last settings groups.
class _DataAboutSection extends ConsumerWidget {
  const _DataAboutSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Section(
          title: l10n.settingsPrivacy,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(Space.md, Space.md, Space.md, Space.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified_user_rounded, color: context.lux.success),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Text(l10n.settingsPrivacyStatement, style: context.text.bodyMedium),
                  ),
                ],
              ),
            ),
            _NavRow(
              key: const ValueKey('settings-backup'),
              icon: Icons.lock_rounded,
              title: l10n.settingsBackup,
              subtitle: l10n.settingsBackupDesc,
              onTap: () => createBackupFlow(context, ref),
            ),
            _NavRow(
              key: const ValueKey('settings-restore'),
              icon: Icons.settings_backup_restore_rounded,
              title: l10n.settingsRestore,
              subtitle: l10n.settingsRestoreDesc,
              onTap: () => restoreBackupFlow(context, ref),
            ),
            _NavRow(
              key: const ValueKey('settings-auto-backup'),
              icon: Icons.history_rounded,
              title: l10n.autoBackupTitle,
              subtitle: l10n.autoBackupDesc,
              onTap: () => showAutoBackups(context),
            ),
            _NavRow(
              key: const ValueKey('settings-erase'),
              icon: Icons.delete_forever_rounded,
              title: l10n.settingsErase,
              subtitle: l10n.settingsEraseDesc,
              danger: true,
              onTap: () => eraseAllDataFlow(context, ref),
            ),
          ],
        ),
        const _CareSection(),
        // ---------------- Trash
        _Section(
          title: l10n.settingsTrash,
          children: [
            _NavRow(
              key: const ValueKey('settings-trash'),
              icon: Icons.delete_outline_rounded,
              title: l10n.moduleTrash,
              subtitle: l10n.settingsTrashDesc,
              onTap: () => context.push(Routes.trash),
            ),
          ],
        ),
        // ---------------- About
        _Section(
          title: l10n.settingsAbout,
          children: [
            ListTile(
              leading: const IconOrb(
                icon: Icons.blur_on_rounded,
                hue: ModuleHue.focus,
                size: 40,
                glow: false,
              ),
              title: Text(l10n.appName),
              subtitle: Text(
                '${l10n.settingsVersion(_displayVersion)}\n${l10n.settingsAboutTagline}',
              ),
              isThreeLine: true,
            ),
            _NavRow(
              key: const ValueKey('settings-invite'),
              icon: Icons.person_add_alt_1_outlined,
              title: l10n.inviteFriendTitle,
              onTap: () => shareText(context, '${l10n.inviteFriendText}\n$appDownloadLink'),
            ),
            _NavRow(
              key: const ValueKey('settings-error-log'),
              icon: Icons.bug_report_outlined,
              title: l10n.errorLogTitle,
              onTap: () => showErrorLog(context),
            ),
            _NavRow(
              icon: Icons.description_outlined,
              title: l10n.settingsLicenses,
              onTap: () => showLicensePage(
                context: context,
                applicationName: l10n.appName,
                applicationVersion: _displayVersion,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
