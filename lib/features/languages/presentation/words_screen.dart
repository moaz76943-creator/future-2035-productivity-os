import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/text/apostrophe_fold.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../../flashcards/application/section_edits_provider.dart';
import '../../flashcards/application/section_names.dart';
import '../application/learn_providers.dart';
import '../application/level_providers.dart';
import '../domain/content_levels.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/language_codes.dart';
import 'add_to_study.dart';
import 'learn_widgets.dart';
import 'level_filter.dart';
import 'search_field.dart';
import 'word_image.dart';

/// The words of one language, by topic, with meanings in the language the
/// learner chose.
///
/// Topics are the taxonomy the app already has, with its translated titles,
/// because most of the concept matrix lands in it. A quarter of it does not
/// yet: 3,718 concepts sit in `world.common_02`, and they appear under
/// "General" rather than being hidden or given a topic nobody assigned.
/// Classifying common_02 is content work; this screen will simply show
/// more topics when it lands.
///
/// Levels arrived as their own assignment layer rather than as a filter
/// invented here, and the distinction matters: the matrix still carries
/// no CEFR, so a word's level is its concept's frequency band, a shared
/// order across languages and prior-only in the tail. The row says so in
/// its basis, the library holds the tail and the identical duplicates
/// openly, and "all" is still every word this pair has.
class WordsScreen extends ConsumerStatefulWidget {
  const WordsScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  ConsumerState<WordsScreen> createState() => _WordsScreenState();
}

class _WordsScreenState extends ConsumerState<WordsScreen> {
  String? _topic; // taxonomy section id, '' for general words, null for all
  final _search = TextEditingController();
  String _query = '';

  /// Folded value+meaning per word, computed once: re-folding up to
  /// 15,000 words on every keystroke is main-isolate work a weak phone
  /// feels. Keyed by the text itself, so a changed word never serves
  /// stale folded text; bounded so the cache cannot grow without limit.
  final _folded = <(String, String), (String, String)>{};

  (String, String) _foldWord(WordItem w) {
    final key = (w.value, w.meaning ?? '');
    final hit = _folded[key];
    if (hit != null) return hit;
    if (_folded.length > 20000) _folded.clear();
    final folded = (
      foldApostrophes(w.value.toLowerCase(), lang: widget.contentCode),
      foldApostrophes((w.meaning ?? '').toLowerCase(), lang: widget.contentCode),
    );
    return _folded[key] = folded;
  }

  void _clearSearch() => setState(() {
    _search.clear();
    _query = '';
  });

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final backCode = codesForTag(widget.backTag).content;
    final words = ref.watch(wordsProvider((learn: widget.contentCode, back: backCode)));
    final taxonomy = ref.watch(taxonomyProvider).value;
    final names =
        ref.watch(sectionNamesProvider(sectionNamesCode(Localizations.localeOf(context)))).value ??
        const {};
    final titles = taxonomy == null
        ? const <String, String>{}
        : {...taxonomy.englishNames, ...taxonomy.localTitles(names)};
    final tag = languageOfContent(widget.contentCode)?.tag ?? widget.contentCode;
    final inStudy =
        ref
            .watch(inStudyProvider((code: widget.contentCode, section: ContentSection.words)))
            .value ??
        const {};

    String topicOf(WordItem w) {
      final c = w.concept;
      if (c == null || taxonomy == null) return '';
      return taxonomy.sectionOfKey('${c.branch}.${c.id}') ?? '';
    }

    final levels = ref.watch(levelIndexProvider(widget.contentCode)).value;
    final chosen = ref.watch(browseLevelProvider(widget.contentCode)).value;
    return ModuleScaffold(
      title: l10n.secWords,
      hue: ModuleHue.flashcards,
      slivers: [
        sectionPageSliver(
        SliverAsyncValueView<List<WordItem>>(
          value: words,
          onRetry: () =>
              ref.invalidate(wordsProvider((learn: widget.contentCode, back: backCode))),
          data: (all) {
            final browse = levels == null
                ? null
                : LevelBrowse(all, (w) {
                    final r = levels.index.row('words', w.id);
                    return r == null ? const <LevelRow>[] : [r];
                  });
            final byLevel = browse != null && browse.hasLevels ? browse : null;
            final selected = byLevel?.effective(chosen);
            // Topics count what the chosen level holds, so a chip never
            // promises words the level above it has already set aside.
            final inLevel = byLevel?.at(selected) ?? all;
            final byTopic = <String, List<WordItem>>{};
            for (final w in inLevel) {
              byTopic.putIfAbsent(topicOf(w), () => []).add(w);
            }
            final topics = byTopic.keys.toList()
              ..sort((a, b) => a.isEmpty ? 1 : (b.isEmpty ? -1 : a.compareTo(b)));
            final topic = _topic != null && byTopic.containsKey(_topic) ? _topic : null;
            // Search looks through every word, library included, whatever
            // chips are lit; see SectionList for why.
            final shown = _query.isNotEmpty
                ? [
                    for (final w in all)
                      if (_foldWord(w).$1.contains(_query) || _foldWord(w).$2.contains(_query)) w,
                  ]
                : topic == null
                ? inLevel
                : byTopic[topic]!;
            String titleOf(String id) {
              if (id.isEmpty) return l10n.settingsGeneral;
              final group = taxonomy?.groupOfSection(id);
              return titles['$group.$id'] ?? taxonomy?.section(id)?.en ?? id;
            }

            Widget tile(WordItem w) {
              final key = contentKey(
                contentCode: widget.contentCode,
                sectionId: ContentSection.words.id,
                itemId: w.id,
                backCode: backCode,
              );
              return MaterialTile(
                key: Key('learnWord_${w.id}'),
                text: w.value,
                tag: tag,
                meaning: w.meaning,
                meaningTag: widget.backTag,
                leading: WordImage(
                  conceptKey: w.concept?.pictureKey,
                  label: w.value,
                  frontTag: tag,
                  backTag: widget.backTag,
                ),
                trailing: [
                  SpeakButton(text: w.value, tag: tag),
                  AddToStudyButton(
                    inStudy: inStudy.contains(key),
                    onAdd: () => unawaited(
                      addContentToStudy(
                        context,
                        ref,
                        contentCode: widget.contentCode,
                        section: ContentSection.words,
                        itemId: w.id,
                        front: w.value,
                        back: w.meaning ?? '',
                        backTag: widget.backTag,
                        tags: titleOf(topicOf(w)),
                        conceptKey: w.concept?.pictureKey,
                      ),
                    ),
                  ),
                ],
              );
            }
            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionSearchField(
                        fieldKey: const Key('learnWordsSearch'),
                        controller: _search,
                        hint: l10n.learnSearchInSection(l10n.secWords),
                        hasQuery: _query.isNotEmpty,
                        onChanged: (v) => setState(
                          () => _query =
                              foldApostrophes(v.trim().toLowerCase(), lang: widget.contentCode),
                        ),
                        onClear: _clearSearch,
                      ),
                      if (byLevel != null) ...[
                        const SizedBox(height: Space.sm),
                        LevelFilterBar(
                          contentCode: widget.contentCode,
                          sectionId: 'words',
                          definitions: levels!.definitions,
                          counts: byLevel.counts,
                          selected: selected,
                        ),
                      ],
                      const SizedBox(height: Space.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: Text(l10n.sectionsAll),
                              selected: topic == null,
                              onSelected: (_) => setState(() => _topic = null),
                            ),
                            for (final id in topics) ...[
                              const SizedBox(width: Space.xs),
                              ChoiceChip(
                                key: Key('learnTopic_$id'),
                                label: Text('${titleOf(id)} · ${byTopic[id]!.length}'),
                                selected: topic == id,
                                onSelected: (_) => setState(() => _topic = id),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: Space.md),
                      if (shown.isEmpty) SearchNoResults(onClear: _clearSearch),
                    ],
                  ),
                ),
                if (_query.isEmpty && byLevel != null && selected != null && topic == null)
                  ...levelUnitSlivers(context, byLevel, selected, tile)
                else
                  SliverList.builder(
                    itemCount: shown.length,
                    itemBuilder: (_, i) => _query.isEmpty || byLevel == null
                        ? tile(shown[i])
                        : withLevelBadge(tile(shown[i]), byLevel.rowsOf(shown[i]), levels!.definitions),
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
