import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/leech_treatment.dart';
import 'storage_screen.dart';

/// The three that are not packs, plus storage.
///
/// The daily path composes downloaded sections, the challenge is a dated
/// exercise session, and dialect comparison pairs two packs by concept, so
/// none of them has a size to download or a row in the manifest.
class BuiltOnPhoneSections extends StatelessWidget {
  const BuiltOnPhoneSections({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = [
      ('daily_path', l10n.learnDailyPath, Icons.today_rounded),
      ('daily_challenge', l10n.learnDailyChallenge, Icons.bolt_rounded),
      // A fixed door, so the list is findable on a day when nothing happens
      // to be held back. The card on the path is the timely one.
      if (leechSurfaceOn())
        ('leech_treatment', l10n.learnLeechTitle, Icons.healing_rounded),
      ('dialect_compare', l10n.secDialectCompare, Icons.compare_arrows_rounded),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Space.md),
        for (final (id, name, icon) in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xs),
            child: Material(
              color: context.lux.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Radii.md),
                side: BorderSide(color: context.lux.hairline),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                key: Key('learnSection_$id'),
                leading: Icon(icon),
                title: Text(name),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    context.push(Routes.learnSection(contentCode, id, back: backTag)),
              ),
            ),
          ),
        TextButton.icon(
          key: const Key('learnStorage'),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const StorageScreen())),
          icon: const Icon(Icons.storage_rounded),
          label: Text(l10n.packStorageTitle),
        ),
      ],
    );
  }
}
