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
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/language_codes.dart';
import 'add_to_study.dart';
import 'learn_widgets.dart';

/// The words of one language, by topic, with meanings in the language the
/// learner chose.
///
/// Topics are the taxonomy the app already has, with its translated titles,
/// because most of the concept matrix lands in it. A quarter of it does not
/// yet: 3,718 concepts sit in `world.common_02`, and they appear under
/// "General" rather than being hidden or given a topic nobody assigned.
/// There is no level filter, for the same reason — the matrix carries no
/// CEFR level, and inventing one from frequency would be a claim the data
/// does not make. Classifying common_02 is content work; this screen will
/// simply show more topics when it lands.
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

    return ModuleScaffold(
      title: l10n.secWords,
      hue: ModuleHue.flashcards,
      slivers: [
        SliverAsyncValueView<List<WordItem>>(
          value: words,
          data: (all) {
            final byTopic = <String, List<WordItem>>{};
            for (final w in all) {
              byTopic.putIfAbsent(topicOf(w), () => []).add(w);
            }
            final topics = byTopic.keys.toList()
              ..sort((a, b) => a.isEmpty ? 1 : (b.isEmpty ? -1 : a.compareTo(b)));
            final shown = [
              for (final w in _topic == null ? all : byTopic[_topic] ?? const <WordItem>[])
                if (_query.isEmpty ||
                    foldApostrophes(w.value.toLowerCase(), lang: widget.contentCode)
                        .contains(_query) ||
                    foldApostrophes((w.meaning ?? '').toLowerCase(), lang: widget.contentCode)
                        .contains(_query))
                  w,
            ];
            String titleOf(String id) {
              if (id.isEmpty) return l10n.settingsGeneral;
              final group = taxonomy?.groupOfSection(id);
              return titles['$group.$id'] ?? taxonomy?.section(id)?.en ?? id;
            }

            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        key: const Key('learnWordsSearch'),
                        controller: _search,
                        decoration: InputDecoration(
                          hintText: l10n.learnSearchInSection(l10n.secWords),
                          prefixIcon: const Icon(Icons.search_rounded),
                        ),
                        onChanged: (v) => setState(
                          () => _query = foldApostrophes(
                            v.trim().toLowerCase(),
                            lang: widget.contentCode,
                          ),
                        ),
                      ),
                      const SizedBox(height: Space.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: Text(l10n.sectionsAll),
                              selected: _topic == null,
                              onSelected: (_) => setState(() => _topic = null),
                            ),
                            for (final id in topics) ...[
                              const SizedBox(width: Space.xs),
                              ChoiceChip(
                                key: Key('learnTopic_$id'),
                                label: Text('${titleOf(id)} · ${byTopic[id]!.length}'),
                                selected: _topic == id,
                                onSelected: (_) => setState(() => _topic = id),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: Space.md),
                      if (shown.isEmpty) Text(l10n.learnNoResults),
                    ],
                  ),
                ),
                SliverList.builder(
                  itemCount: shown.length,
                  itemBuilder: (_, i) {
                    final w = shown[i];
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
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
