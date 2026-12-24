import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../application/learn_providers.dart';
import '../domain/language_codes.dart';
import '../domain/local_content.dart';
import 'learn_widgets.dart';
import 'section_order.dart';
import 'storage_screen.dart';

/// What a language still offers when no manifest can be had.
///
/// Two different phones land here and they need different answers. One
/// has downloaded sections and has lost the manifest — offline before
/// the cache existed, or a cache that did not survive — and its content
/// must stay readable, because the section screens read their files and
/// never needed the manifest to open. The other is a first open with
/// nothing on disk, where a retry button over an empty page is not a
/// plan: the learner's own flashcards and the storage screen both work
/// without a network, and this says so with doors rather than advice.
///
/// No sizes, no counts and no update buttons appear here. Those are the
/// manifest's facts, and inventing them from file names would be exactly
/// the kind of confident wrongness the error above this widget refuses.
class LanguageOffline extends ConsumerWidget {
  const LanguageOffline({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backCode = codesForTag(backTag).content;
    final files = ref.watch(localContentFilesProvider(contentCode)).value;
    final meaning = ref.watch(localContentFilesProvider(backCode)).value;
    final shared = ref.watch(localContentFilesProvider('shared')).value;
    // Until the disk has answered, claim nothing about it.
    if (files == null || meaning == null || shared == null) return const SizedBox.shrink();
    final openable = locallyOpenableSections(
      files: files,
      meaningFiles: meaning,
      sharedFiles: shared,
      sameLanguage: backCode == contentCode,
    );
    // The order the learner already knows from the full screen. Listening
    // stays in the list here because its screen is the one that asks the
    // engine and explains a missing voice in place.
    final shown = [
      for (final s in languageDisplaySections(voice: true))
        if (openable.contains(s)) s,
    ];
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final section in shown)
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
                key: Key('learnOfflineSection_${section.id}'),
                leading: Icon(sectionIcon(section)),
                title: Text(sectionName(l10n, section)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    context.push(Routes.learnSection(contentCode, section.id, back: backTag)),
              ),
            ),
          ),
        const SizedBox(height: Space.sm),
        // The learner's own cards need no manifest and no network, which
        // makes them the one study door a first open offline can honestly
        // offer. Wrap, not Row: at 320 logical pixels with the text
        // doubled, two labelled buttons do not fit side by side in every
        // language, and a clipped alternative is no alternative.
        Wrap(
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            OutlinedButton.icon(
              key: const Key('learnOfflineFlashcards'),
              onPressed: () => context.go(Routes.flashcards),
              icon: const Icon(Icons.style_rounded),
              label: Text(l10n.flashTitle),
            ),
            TextButton.icon(
              key: const Key('learnOfflineStorage'),
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => const StorageScreen())),
              icon: const Icon(Icons.storage_rounded),
              label: Text(l10n.packStorageTitle),
            ),
          ],
        ),
      ],
    );
  }
}
