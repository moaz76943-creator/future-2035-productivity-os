import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/backup/backup_service.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import 'backup_dialogs.dart';

/// What the user chose for one backup: an optional password ('' = none) and
/// where the file goes.
class BackupChoice {
  const BackupChoice(this.password, this.destination);
  final String password;
  final BackupDestination destination;
}

/// One dialog for the whole choice. The backup needs no password by default:
/// press Save or Share and it is done. A password is an extra the user opens
/// on purpose ("Backup password"), with a confirmation and the minimum length.
Future<BackupChoice?> askBackupOptions(BuildContext context) =>
    showDialog<BackupChoice>(context: context, builder: (_) => const _OptionsDialog());

class _OptionsDialog extends StatefulWidget {
  const _OptionsDialog();

  @override
  State<_OptionsDialog> createState() => _OptionsDialogState();
}

class _OptionsDialogState extends State<_OptionsDialog> {
  final _form = GlobalKey<FormState>();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  bool _protect = false;
  bool _obscure = true;

  @override
  void dispose() {
    _pw.dispose();
    _pw2.dispose();
    super.dispose();
  }

  void _done(BackupDestination d) {
    if (_protect && !(_form.currentState?.validate() ?? false)) return;
    Navigator.pop(context, BackupChoice(_protect ? _pw.text : '', d));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.backupTitle),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.cloud_upload_outlined, size: 20, color: context.lux.ink2),
                  const SizedBox(width: Space.xs),
                  Expanded(child: Text(l10n.backupDriveHint, style: context.text.bodyMedium)),
                ],
              ),
              const SizedBox(height: Space.sm),
              SwitchListTile(
                key: const Key('backupProtect'),
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.lock_outline_rounded),
                title: Text(l10n.backupPassword),
                value: _protect,
                onChanged: (v) => setState(() => _protect = v),
              ),
              if (_protect) ...[
                TextFormField(
                  key: const ValueKey('backup-password'),
                  controller: _pw,
                  obscureText: _obscure,
                  autofocus: true,
                  enableSuggestions: false,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: l10n.backupPassword,
                    helperText: l10n.backupPasswordOptionalHint(BackupService.minPasswordLength),
                    helperMaxLines: 3,
                    suffixIcon: IconButton(
                      tooltip: _obscure ? l10n.backupShowPassword : l10n.backupHidePassword,
                      icon: Icon(
                        _obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => (v ?? '').length < BackupService.minPasswordLength
                      ? l10n.backupPasswordShort
                      : null,
                ),
                const SizedBox(height: Space.sm),
                TextFormField(
                  key: const ValueKey('backup-password-confirm'),
                  controller: _pw2,
                  obscureText: _obscure,
                  enableSuggestions: false,
                  autocorrect: false,
                  decoration: InputDecoration(labelText: l10n.backupPasswordConfirm),
                  validator: (v) => v != _pw.text ? l10n.backupPasswordMismatch : null,
                ),
              ],
            ],
          ),
        ),
      ),
      actionsOverflowButtonSpacing: Space.xs,
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.actionCancel)),
        OutlinedButton.icon(
          key: const Key('backupShare'),
          icon: const Icon(Icons.ios_share_rounded),
          label: Text(l10n.actionShare),
          onPressed: () => _done(BackupDestination.share),
        ),
        FilledButton.icon(
          key: const Key('backupSave'),
          icon: const Icon(Icons.download_rounded),
          label: Text(l10n.actionSave),
          onPressed: () => _done(BackupDestination.save),
        ),
      ],
    );
  }
}
