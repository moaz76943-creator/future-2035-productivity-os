import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/text/apostrophe_fold.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/learn_providers.dart';
import '../application/level_providers.dart';
import '../domain/code_labels.dart';
import '../domain/content_levels.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/language_codes.dart';
import 'add_to_study.dart';
import 'learn_widgets.dart';
import 'level_filter.dart';
import 'section_common.dart';
import 'sentence_verb_page.dart';

/// 5,000 sentences, filtered by level and heard in the language itself.
///
/// Ids match one to one across all 81 languages, so the meaning under a
/// sentence is that sentence in the language the learner chose, not a gloss
/// written for one pair. The register note travels with the sentence
/// because it belongs to this language: where a language draws its formal
/// line is its own business, and a label translated from another language's
/// manners would teach the wrong thing politely.
///
/// A sentence that proves a verb cell carries a chip for it, and most
/// sentences do not. The generator measured that minority in all 81
/// languages before the chip existed, because a path designed around a
/// link that is always there would look broken in most rows; here absence
/// is simply a sentence, with its meaning and its voice, exactly as it
/// was. Opening the chip pushes the table and its one question, so coming
/// back finds this list with its level, its search and its scroll where
/// the learner left them.
class SentencesScreen extends ConsumerStatefulWidget {
  const SentencesScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  ConsumerState<SentencesScreen> createState() => _SentencesScreenState();
}

class _SentencesScreenState extends ConsumerState<SentencesScreen> {
  String? _level;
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
    final sentences = ref.watch(sentencesProvider((learn: widget.contentCode, back: backCode)));
    final tag = languageOfContent(widget.contentCode)?.tag ?? widget.contentCode;
    final inStudy =
        ref
            .watch(inStudyProvider((code: widget.contentCode, section: ContentSection.sentences)))
            .value ??
        const {};
    final levels = ref.watch(levelIndexProvider(widget.contentCode)).value;
    final chosen = ref.watch(browseLevelProvider(widget.contentCode)).value;
    return ModuleScaffold(
      title: l10n.secSentences,
      hue: ModuleHue.flashcards,
      slivers: [
        sectionPageSliver(
        SliverAsyncValueView<List<SentenceItem>>(
          value: sentences,
          data: (all) {
            final cefr = <String>{
              for (final s in all)
                if (s.cefr != null) s.cefr!,
            }.toList()..sort();
            final browse = levels == null
                ? null
                : LevelBrowse(all, (s) {
                    final r = levels.index.row('sentences', s.id);
                    return r == null ? const <LevelRow>[] : [r];
                  });
            final byLevel = browse != null && browse.hasLevels ? browse : null;
            final selected = byLevel?.effective(chosen);
            // Search looks through all 5,000, whatever chip is lit.
            final shown = _query.isNotEmpty
                ? [
                    for (final s in all)
                      if (foldApostrophes(s.text.toLowerCase(), lang: widget.contentCode)
                              .contains(_query) ||
                          foldApostrophes((s.meaning ?? '').toLowerCase(), lang: widget.contentCode)
                              .contains(_query))
                        s,
                  ]
                : byLevel != null
                ? byLevel.at(selected)
                : [for (final s in all) if (_level == null || s.cefr == _level) s];
            Widget tile(SentenceItem s) {
              final key = contentKey(
                contentCode: widget.contentCode,
                sectionId: ContentSection.sentences.id,
                itemId: s.id,
                backCode: backCode,
              );
              final caption = [
                ?s.cefr,
                ?codeLabel('topic', s.topic, backCode),
                ?s.registerNote,
              ].where((v) => v.isNotEmpty).join(' · ');
              return MaterialTile(
                key: Key('learnSentence_${s.id}'),
                text: s.text,
                tag: tag,
                meaning: s.meaning,
                meaningTag: widget.backTag,
                caption: caption.isEmpty ? null : caption,
                footer: s.verbLinks.isEmpty
                    ? null
                    : Wrap(
                        spacing: Space.xs,
                        runSpacing: Space.xxs,
                        children: [
                          for (final link in s.verbLinks)
                            ActionChip(
                              key: Key('learnSentenceVerb_${s.id}_${link.verbId}'),
                              avatar: const Icon(Icons.table_chart_rounded, size: 18),
                              // The section's own name, already translated
                              // 81 ways, and the surface as the sentence
                              // spells it. A new key for "verb in this
                              // sentence" would buy 81 values to say what
                              // the chip's place already says.
                              label: Text('${l10n.secVerbs} · ${link.surface}'),
                              onPressed: () => openDetail(
                                context,
                                SentenceVerbPage(
                                  args: SectionArgs(widget.contentCode, widget.backTag),
                                  sentence: s,
                                  link: link,
                                ),
                              ),
                            ),
                        ],
                      ),
                trailing: [
                  SpeakButton(text: s.text, tag: tag),
                  SpeakButton(text: s.text, tag: tag, slow: true),
                  AddToStudyButton(
                    inStudy: inStudy.contains(key),
                    onAdd: () => unawaited(
                      addContentToStudy(
                        context,
                        ref,
                        contentCode: widget.contentCode,
                        section: ContentSection.sentences,
                        itemId: s.id,
                        front: s.text,
                        back: s.meaning ?? '',
                        backTag: widget.backTag,
                        tags: [?s.cefr, ?codeLabel('topic', s.topic, backCode)].join(' '),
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
                      TextField(
                        key: const Key('learnSentencesSearch'),
                        controller: _search,
                        decoration: InputDecoration(
                          hintText: l10n.learnSearchInSection(l10n.secSentences),
                          prefixIcon: const Icon(Icons.search_rounded),
                        ),
                        onChanged: (v) => setState(
                          () => _query =
                              foldApostrophes(v.trim().toLowerCase(), lang: widget.contentCode),
                        ),
                      ),
                      const SizedBox(height: Space.sm),
                      if (byLevel != null)
                        LevelFilterBar(
                          contentCode: widget.contentCode,
                          sectionId: 'sentences',
                          definitions: levels!.definitions,
                          counts: byLevel.counts,
                          selected: selected,
                        )
                      else
                        CefrFilterBar(
                          sectionId: '',
                          levels: cefr,
                          selected: _level,
                          onSelected: (v) => setState(() => _level = v),
                        ),
                      const SizedBox(height: Space.md),
                      if (shown.isEmpty) Text(l10n.learnNoResults),
                    ],
                  ),
                ),
                if (_query.isEmpty && byLevel != null && selected != null)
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
