import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/domain/content_manifest.dart';
import 'package:future_os/features/languages/domain/local_content.dart';

/// T22's list: what a phone may open when no manifest can be had. The
/// danger here is generosity — a row whose screen then fails on a file
/// nobody checked for is worse than the error page it replaced.
void main() {
  Set<ContentSection> open({
    Set<String> files = const {},
    Set<String> meaning = const {},
    Set<String> shared = const {},
    bool same = false,
  }) => locallyOpenableSections(
    files: files,
    meaningFiles: meaning,
    sharedFiles: shared,
    sameLanguage: same,
  );

  test('nothing on disk offers nothing, rather than every row broken', () {
    expect(open(), isEmpty);
  });

  test('a self-contained section needs only its own file', () {
    expect(open(files: {'stories', 'grammar'}), {
      ContentSection.stories,
      ContentSection.grammar,
    });
  });

  test('verbs open on their index, and a lone tier is not an index', () {
    expect(open(files: {'verbs_index'}), {ContentSection.verbs});
    expect(open(files: {'verbs_tier1', 'verbs_tier2'}), isEmpty);
  });

  test('words wait for the concepts and for the meaning language', () {
    expect(open(files: {'words'}, meaning: {'words'}), isEmpty);
    expect(open(files: {'words'}, shared: {'concepts'}), isEmpty);
    expect(open(files: {'words'}, meaning: {'words'}, shared: {'concepts'}), {
      ContentSection.words,
    });
  });

  test('sentences pair by id, so one side alone is not a section', () {
    expect(open(files: {'sentences'}), isEmpty);
    expect(open(files: {'sentences'}, meaning: {'sentences'}), {ContentSection.sentences});
    // Learning a language through itself needs no partner to exist.
    expect(open(files: {'sentences', 'words'}, shared: {'concepts'}, same: true), {
      ContentSection.sentences,
      ContentSection.words,
    });
  });
}
