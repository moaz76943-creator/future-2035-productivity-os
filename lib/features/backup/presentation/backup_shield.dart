import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/widgets/glass_kit/glass_kit.dart';
import '../application/backup_status.dart';
import 'backup_center.dart';
import 'backup_flows.dart';

const _amber = Color(0xFFE8A13A);

/// A round glass shield for the corner of a screen: green with a check while a
/// recent backup file exists, amber with a dot when none was saved lately. One
/// tap opens the backup center (status, back up now, restore, automatic copies).
class BackupShieldButton extends ConsumerWidget {
  const BackupShieldButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final last = ref.watch(lastBackupProvider).value;
    final stale = backupIsStale(last, ref.watch(clockProvider).now());
    return GlassCircleButton(
      key: const Key('backupShield'),
      semanticLabel: l10n.settingsBackup,
      onPressed: () => showBackupCenter(context, ref),
      icon: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Icon(
            stale ? Icons.shield_outlined : Icons.verified_user_rounded,
            color: stale ? _amber : GlassTintCard.green,
          ),
          if (stale)
            const PositionedDirectional(
              top: -1,
              end: -1,
              child: SizedBox.square(
                dimension: 9,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: _amber, shape: BoxShape.circle),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A slim reminder card on the home page while no recent backup file exists.
class BackupNudgeBanner extends ConsumerWidget {
  const BackupNudgeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!(ref.watch(backupNudgeProvider).value ?? false)) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(Space.md, Space.sm, Space.md, 0),
      child: GlassToneSurface(
        key: const Key('backupNudge'),
        tone: _amber,
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 4, 10),
        onTap: () => createBackupFlow(context, ref),
        child: Row(
          children: [
            const Icon(Icons.shield_outlined, size: 30),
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
                  Text(l10n.settingsBackupDesc, style: context.text.bodySmall),
                ],
              ),
            ),
            IconButton(
              key: const Key('backupNudgeClose'),
              tooltip: l10n.actionClose,
              icon: const Icon(Icons.close_rounded, size: 20),
              onPressed: () async {
                await snoozeBackupNudge(ref.read(databaseProvider), ref.read(clockProvider).now());
                ref.invalidate(backupNudgeProvider);
              },
            ),
          ],
        ),
      ),
    );
  }
}
