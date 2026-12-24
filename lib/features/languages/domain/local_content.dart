import 'content_manifest.dart';

/// Which sections the phone can open with no manifest at all.
///
/// The manifest is how the app learns sizes and updates, and it used to
/// be the only door as well: a first open offline, a 404, or a cached
/// manifest lost with the sections still on disk all ended at an error
/// page with a retry button, over content that was sitting right there.
/// The section screens themselves never needed the manifest — they read
/// their file — so what was missing was only this: a truthful list of
/// what the disk holds.
///
/// Truthful is the load-bearing word. A section is listed when every
/// file its screen reads is present, not when its own file alone is:
/// words pair with the meaning language and the shared concepts, and
/// sentences pair by id, so offering either without its partner would
/// trade an honest error page for a broken section. Verbs need their
/// index here; a tier the phone lacks is that table's own download, and
/// a tier it holds now reads without asking the network first.
Set<ContentSection> locallyOpenableSections({
  required Set<String> files,
  required Set<String> meaningFiles,
  required Set<String> sharedFiles,
  required bool sameLanguage,
}) {
  bool paired(String file) => sameLanguage || meaningFiles.contains(file);
  return {
    for (final section in ContentSection.values)
      if (files.contains(section == ContentSection.verbs ? 'verbs_index' : section.id) &&
          switch (section) {
            ContentSection.words => sharedFiles.contains('concepts') && paired('words'),
            ContentSection.sentences => paired('sentences'),
            _ => true,
          })
        section,
  };
}
