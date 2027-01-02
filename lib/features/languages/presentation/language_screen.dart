import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/learn_providers.dart';
import '../data/content_store.dart';
import '../domain/content_manifest.dart';
import '../domain/language_codes.dart';
import 'language_built_on_phone.dart';
import 'language_offline.dart';
import 'learn_widgets.dart';
import 'section_order.dart';

/// One language and everything it offers, section by section.
///
/// Counts and sizes come from the manifest, so the screen is honest before
/// anything is downloaded: a learner on mobile data sees that conversations
/// cost 90KB and verbs cost more, and chooses. A section this language does
/// not have still appears, with the reason, because a gap nobody can see
/// looks like a bug. A section whose explanations are in another language
/// says which one instead of opening in Arabic inside a German interface.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = languageOfContent(contentCode);
    final manifest = ref.watch(contentManifestProvider);
    return ModuleScaffold(
      title: language?.nativeName ?? contentCode,
      hue: ModuleHue.flashcards,
      slivers: [
        manifest.when(
          loading: () =>
              SliverToBoxAdapter(child: LoadingState(label: context.l10n.stateLoading)),
          error: (e, _) => SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ErrorState(
                  title: context.l10n.errorGenericTitle,
                  message: _failureText(context, e),
                  retryLabel: context.l10n.actionRetry,
                  onRetry: () => ref.invalidate(contentManifestProvider),
                ),
                // Not the whole answer: what is on the phone stays readable.
                LanguageOffline(contentCode: contentCode, backTag: backTag),
              ],
            ),
          ),
          data: (m) {
            final sections = m.of(contentCode);
            final done = ref.watch(doneCountsProvider(contentCode)).value ?? const {};
            final tag = language?.tag ?? contentCode;
            // Listening is hidden, not disabled, where the phone has no
            // voice: four of the 81 have none, and a grey row teaches
            // nothing. A query in flight is not a voice either — `?? true`
            // showed the row everywhere, then took it away under the
            // learner's finger. It appears when a voice is proven.
            final voice = ref.watch(voiceAvailableProvider(tag)).value ?? false;
            // Words, sentences, verbs, stories, then the rest in their old
            // order: the entrance names those four, so they are the first
            // four rows here (section_order.dart says why nothing drops).
            final shown = languageDisplaySections(voice: voice);
            return SliverMainAxisGroup(
              slivers: [
                if (ref.watch(contentStoreProvider).newerContentNeedsApp)
                  SliverToBoxAdapter(child: Text(context.l10n.packNeedsNewerApp)),
                if (showNativeReviewNotice && !m.nativeReviewed)
                  const SliverToBoxAdapter(child: NativeReviewNotice()),
                SliverList.builder(
                  itemCount: shown.length,
                  itemBuilder: (_, i) => _SectionTile(
                    contentCode: contentCode,
                    backTag: backTag,
                    section: shown[i],
                    entry: sections[shown[i]],
                    done: done[shown[i].id] ?? 0,
                  ),
                ),
                SliverToBoxAdapter(
                  child: BuiltOnPhoneSections(contentCode: contentCode, backTag: backTag),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

String _failureText(BuildContext context, Object e) {
  final l10n = context.l10n;
  if (e is ContentException) {
    return switch (e.failure) {
      ContentFailure.checksum => l10n.packChecksumFailed,
      ContentFailure.needsNewerApp => l10n.packNeedsNewerApp,
      ContentFailure.storage => l10n.storageLow,
      ContentFailure.network || ContentFailure.missing => l10n.wordPacksFailed,
    };
  }
  return l10n.wordPacksFailed;
}

class _SectionTile extends ConsumerStatefulWidget {
  const _SectionTile({
    required this.contentCode,
    required this.backTag,
    required this.section,
    required this.entry,
    required this.done,
  });

  final String contentCode;
  final String backTag;
  final ContentSection section;
  final SectionEntry? entry;
  final int done;

  @override
  ConsumerState<_SectionTile> createState() => _SectionTileState();
}

class _SectionTileState extends ConsumerState<_SectionTile> {
  double? _progress;

  /// The files a tap needs. Verbs take their index now and a tier when a
  /// table actually opens; everything else is one file.
  Set<String>? get _firstFiles =>
      widget.section == ContentSection.verbs ? {'verbs_index'} : null;

  Future<bool> _download(SectionEntry entry, {Set<String>? only}) async {
    setState(() => _progress = 0);
    try {
      final store = ref.read(contentStoreProvider);
      // The meaning language's copy of a paired section is part of opening
      // it, so it comes down in the same tap rather than failing later.
      final m = await ref.read(contentManifestProvider.future);
      final backCode = codesForTag(widget.backTag).content;
      final backEntry = m.of(backCode)[widget.section];
      await store.download(
        widget.contentCode,
        entry,
        only: only ?? _firstFiles,
        onProgress: (f) {
          if (mounted) setState(() => _progress = f);
        },
      );
      // Words and sentences pair two languages by id, and those two are
      // the only sections that need the meaning language's copy. The old
      // test was "explains in nothing", which also matches dictation and
      // graded texts, so opening German dictation would have downloaded
      // the Arabic dictation pack beside it for no reason a learner could
      // see on their data bill.
      const paired = {ContentSection.words, ContentSection.sentences};
      if (paired.contains(widget.section) &&
          backEntry != null &&
          backCode != widget.contentCode) {
        await store.download(backCode, backEntry, only: _firstFiles);
      }
      // The levels come with the first section, once per language, in the
      // same tap. A failure here does not undo the section: the screen
      // asks again when it opens, and until then it browses as it always
      // did, because organising content is never a condition for it.
      final levels = m.levelFiles[widget.contentCode];
      if (levels != null) {
        try {
          await store.downloadLevels(widget.contentCode, levels);
        } on Object {
          // Retried by levelIndexProvider; see above.
        }
      }
      ref.read(contentDiskProvider.notifier).changed();
      return true;
    } on Object catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_failureText(context, e))));
      }
      return false;
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  Future<void> _remove(SectionEntry entry) async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.packRemoveDownload),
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
    if (sure != true || !mounted) return;
    await ref.read(contentStoreProvider).remove(widget.contentCode, entry);
    ref.read(contentDiskProvider.notifier).changed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final entry = widget.entry;
    final name = sectionName(l10n, widget.section);
    // Absent, `error` and `not_applicable` all land here: nothing to
    // download, nothing to open, and the row says it is still being
    // prepared rather than vanishing or offering a download of zero
    // files that would read as installed. The status itself stays in
    // the manifest entry for anything that needs to tell them apart.
    if (entry == null || !entry.downloadable) {
      final language = languageOfContent(widget.contentCode);
      return _card(
        ListTile(
          leading: Icon(sectionIcon(widget.section)),
          title: Text(name),
          subtitle: Text(l10n.learnSectionEmpty(language?.nativeName ?? widget.contentCode)),
          enabled: false,
        ),
      );
    }
    final have =
        ref
            .watch(downloadedFilesProvider((code: widget.contentCode, section: widget.section)))
            .value ??
        const {};
    final present =
        ref
            .watch(presentFilesProvider((code: widget.contentCode, section: widget.section)))
            .value ??
        const {};
    // An older copy still opens. The update is offered, never forced, and
    // it never touches a card or a progress row when it lands. Ready means
    // the files a tap needs are here: any file at all used to count, so a
    // verbs section holding only a tier opened straight into an error.
    final needed = _firstFiles ?? entry.files.keys.toSet();
    final ready = needed.every(present.contains);
    final outdated = present.difference(have);
    final updateAvailable = outdated.isNotEmpty;
    final onDisk =
        ref
            .watch(presentBytesProvider((code: widget.contentCode, section: widget.section)))
            .value ??
        0;
    // The levels ride along with the first section this language
    // downloads, in this same tap, so their bytes belong in the size
    // until the phone holds them. Leaving them out promised a smaller
    // download than the tap actually made.
    final levelsBytes = ref.watch(pendingLevelsBytesProvider(widget.contentCode)).value ?? 0;
    final backCode = codesForTag(widget.backTag).content;
    final notes = <String>[
      l10n.packItemCount(entry.records),
      // A `partial` section opens with what shipped, and says so: the
      // count above is what is here, not what was planned.
      if (entry.status == SectionStatus.partial)
        l10n.learnSectionEmpty(
          languageOfContent(widget.contentCode)?.nativeName ?? widget.contentCode,
        ),
      if (widget.done > 0) l10n.learnProgressCount(widget.done, entry.records),
      if (entry.explanationLangs.isNotEmpty)
        entry.explainedIn(backCode)
            ? l10n.packExplanationsIn(
                AppLocales.byTag(widget.backTag)?.nativeName ?? widget.backTag,
              )
            : l10n.packNoExplanationsYet(
                AppLocales.byTag(widget.backTag)?.nativeName ?? widget.backTag,
              ),
    ];
    return _card(
      Column(
        children: [
          ListTile(
            key: Key('learnSection_${widget.section.id}'),
            leading: Icon(sectionIcon(widget.section)),
            title: Text(name),
            subtitle: Text(notes.join(' · ')),
            trailing: _progress != null
                ? SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(value: _progress == 0 ? null : _progress),
                  )
                : ready
                ? const Icon(Icons.chevron_right_rounded)
                : const Icon(Icons.download_rounded),
            onTap: _progress != null
                ? null
                : () => unawaited(() async {
                    if (!ready && !await _download(entry)) return;
                    if (!context.mounted) return;
                    if (sectionsWithScreens.contains(widget.section)) {
                      await context.push(
                        Routes.learnSection(
                          widget.contentCode,
                          widget.section.id,
                          back: widget.backTag,
                        ),
                      );
                    }
                  }()),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(Space.md, 0, Space.sm, Space.xs),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _progress != null
                        ? l10n.packDownloading(fmt.percent(_progress!))
                        : updateAvailable
                        ? l10n.packUpdateAvailable
                        : ready
                        ? l10n.packOnDevice(contentSize(fmt, onDisk))
                        : l10n.packDownloadWithSize(contentSize(fmt, entry.bytes + levelsBytes)),
                    style: context.text.labelMedium?.copyWith(color: context.lux.ink2),
                  ),
                ),
                if (updateAvailable)
                  TextButton(
                    // Update the files that are actually outdated. The
                    // first-files default never requests a verb tier, so
                    // that update button could not ever clear itself.
                    onPressed: () => unawaited(_download(entry, only: outdated)),
                    child: Text(l10n.packUpdate),
                  ),
                if (present.isNotEmpty)
                  TextButton(
                    onPressed: () => unawaited(_remove(entry)),
                    child: Text(l10n.packRemoveDownload),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: Space.xs),
    child: Material(
      color: context.lux.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: BorderSide(color: context.lux.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}
