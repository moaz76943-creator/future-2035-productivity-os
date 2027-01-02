import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// What is on the phone, by language, and how to free it.
///
/// Nothing is pruned automatically. A learner who downloaded a language
/// before a flight did that on purpose, and the only person who knows the
/// flight is over is them.
class StorageScreen extends ConsumerWidget {
  const StorageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final storage = ref.watch(storageProvider);
    final manifest = ref.watch(contentManifestProvider).value;
    return ModuleScaffold(
      title: l10n.packStorageTitle,
      hue: ModuleHue.flashcards,
      slivers: [
        SliverToBoxAdapter(
          child: storage.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Text(l10n.packNotDownloaded),
            data: (byLanguage) {
              final codes = byLanguage.keys.where((c) => c != 'shared').toList()
                ..sort((a, b) => byLanguage[b]!.compareTo(byLanguage[a]!));
              if (codes.isEmpty) return Text(l10n.packNotDownloaded);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final code in codes)
                    DetailCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  languageOfContent(code)?.nativeName ?? code,
                                  style: context.text.titleMedium,
                                ),
                              ),
                              Text(l10n.packOnDevice(contentSize(context.fmt, byLanguage[code]!))),
                            ],
                          ),
                          const SizedBox(height: Space.xs),
                          for (final entry in (manifest?.of(code) ?? const <ContentSection, SectionEntry>{}).values)
                            _SectionRow(code: code, entry: entry),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SectionRow extends ConsumerWidget {
  const _SectionRow({required this.code, required this.entry});

  final String code;
  final SectionEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final present =
        ref.watch(presentFilesProvider((code: code, section: entry.section))).value ?? const {};
    if (present.isEmpty) return const SizedBox.shrink();
    final onDisk =
        ref.watch(presentBytesProvider((code: code, section: entry.section))).value ?? 0;
    return ListTile(
      dense: true,
      leading: Icon(sectionIcon(entry.section)),
      title: Text(sectionName(context.l10n, entry.section)),
      subtitle: Text(contentSize(context.fmt, onDisk)),
      trailing: TextButton(
        onPressed: () => unawaited(_remove(context, ref)),
        child: Text(context.l10n.packRemoveDownload),
      ),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.packRemoveDownload),
        // Cards and progress stay. That promise is the architecture, and
        // the dialog is where a learner needs to hear it.
        content: Text(l10n.packRemoveConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.actionCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.packRemoveDownload),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await ref.read(contentStoreProvider).remove(code, entry);
    ref.read(contentDiskProvider.notifier).changed();
  }
}
