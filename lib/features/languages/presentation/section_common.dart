import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/content_srs.dart';
import '../domain/content_records.dart';
import '../domain/language_codes.dart';
import '../domain/record_access.dart';
import 'add_to_study.dart';
import 'learn_widgets.dart';

/// The pair every section screen opens with, so no screen re-derives a code
/// and drifts from the table in language_codes.dart.
class SectionArgs {
  SectionArgs(this.contentCode, this.backTag);

  final String contentCode;
  final String backTag;

  String get backCode => codesForTag(backTag).content;
  String get tag => languageOfContent(contentCode)?.tag ?? contentCode;
}

/// Search, level chips and a lazy list, shared by every section. Words and
/// sentences keep their own screens because they pair two languages; the
/// rest differ only in what a row says. Levels come from the records: a
/// section without CEFR shows no chips rather than an invented filter.
class SectionList extends ConsumerStatefulWidget {
  const SectionList({
    super.key,
    required this.args,
    required this.section,
    required this.title,
    required this.searchText,
    required this.tile,
    this.file,
    this.levelOf,
    this.header,
    this.groupOf,
  });

  final SectionArgs args;
  final ContentSection section;
  final String title;
  final String? file;
  final String Function(Rec) searchText;
  final Widget Function(BuildContext, WidgetRef, Rec) tile;
  final String? Function(Rec)? levelOf;
  final Widget? header;

  /// Optional grouping (numbers by kind, prepositions stay flat). Groups
  /// keep the data's own order; sorting numbers alphabetically would put
  /// currency before counting.
  final String? Function(Rec)? groupOf;

  @override
  ConsumerState<SectionList> createState() => _SectionListState();
}

class _SectionListState extends ConsumerState<SectionList> {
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
    final records = ref.watch(
      sectionRecordsProvider((
        code: widget.args.contentCode,
        file: widget.file ?? widget.section.id,
      )),
    );
    return ModuleScaffold(
      title: widget.title,
      hue: ModuleHue.flashcards,
      slivers: [
        SliverAsyncValueView<List<Rec>>(
          value: records,
          data: (all) {
            final levelOf = widget.levelOf ?? (r) => r.cefr;
            final levels = <String>{
              for (final r in all)
                if (levelOf(r) case final l?) l,
            }.toList()..sort();
            final shown = [
              for (final r in all)
                if ((_level == null || levelOf(r) == _level) &&
                    (_query.isEmpty ||
                        widget.searchText(r).toLowerCase().contains(_query)))
                  r,
            ];
            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.header case final h?) ...[h, const SizedBox(height: Space.md)],
                      TextField(
                        key: Key('learnSearch_${widget.section.id}'),
                        controller: _search,
                        decoration: InputDecoration(
                          hintText: l10n.learnSearchInSection(widget.title),
                          prefixIcon: const Icon(Icons.search_rounded),
                        ),
                        onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                      ),
                      if (levels.length > 1) ...[
                        const SizedBox(height: Space.sm),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ChoiceChip(
                                label: Text(l10n.learnAllLevels),
                                selected: _level == null,
                                onSelected: (_) => setState(() => _level = null),
                              ),
                              for (final level in levels) ...[
                                const SizedBox(width: Space.xs),
                                ChoiceChip(
                                  key: Key('learnLevel_${widget.section.id}_$level'),
                                  label: Text(l10n.learnLevel(level)),
                                  selected: _level == level,
                                  onSelected: (_) => setState(() => _level = level),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: Space.md),
                      if (shown.isEmpty) Text(l10n.learnNoResults),
                    ],
                  ),
                ),
                ..._groups(shown),
              ],
            );
          },
        ),
      ],
    );
  }

  List<Widget> _groups(List<Rec> shown) {
    final groupOf = widget.groupOf;
    if (groupOf == null) return [_list(shown)];
    final order = <String>[];
    final byGroup = <String, List<Rec>>{};
    for (final r in shown) {
      final g = groupOf(r) ?? '';
      if (!byGroup.containsKey(g)) order.add(g);
      byGroup.putIfAbsent(g, () => []).add(r);
    }
    return [
      for (final g in order) ...[
        if (g.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: Space.md, bottom: Space.xs),
              child: Text(g, style: context.text.titleSmall),
            ),
          ),
        _list(byGroup[g]!),
      ],
    ];
  }

  Widget _list(List<Rec> rows) => SliverList.builder(
    itemCount: rows.length,
    itemBuilder: (c, i) => widget.tile(c, ref, rows[i]),
  );
}

/// Opens a detail page. Details are pushed rather than routed because the
/// record is already in memory and a deep link to one verb cell would need
/// the pack downloaded to mean anything.
void openDetail(BuildContext context, Widget page) {
  unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)));
}

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.title, required this.children, this.actions = const []});

  final String title;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => ModuleScaffold(
    title: title,
    hue: ModuleHue.flashcards,
    actions: actions,
    slivers: [
      SliverToBoxAdapter(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
    ],
  );
}

/// Text in its own direction, whatever the interface is doing.
class Directed extends StatelessWidget {
  const Directed(this.text, {super.key, required this.tag, this.style});

  final String text;
  final String tag;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: directionOfTag(tag),
    child: Text(text, style: style ?? context.text.bodyLarge),
  );
}

/// An explanation, in the language the data has it in.
class Explanation extends StatelessWidget {
  const Explanation(this.value, {super.key});

  final ({String text, String tag})? value;

  @override
  Widget build(BuildContext context) {
    final v = value;
    if (v == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Directed(v.text, tag: v.tag, style: context.text.bodyMedium),
    );
  }
}

class DetailHeading extends StatelessWidget {
  const DetailHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.lg, bottom: Space.xs),
    child: Text(text, style: context.text.titleSmall),
  );
}

/// Speak and add-to-study for one record, with the study tick wired.
class RecordActions extends ConsumerWidget {
  const RecordActions({
    super.key,
    required this.args,
    required this.section,
    required this.itemId,
    required this.front,
    required this.back,
    this.speak,
    this.tags = '',
    this.backTextTag,
  });

  final SectionArgs args;
  final ContentSection section;
  final String itemId;
  final String front;
  final String back;
  final String? speak;
  final String tags;

  /// What language [back] actually is, when it is not the meaning language:
  /// an English lemma, an Arabic explanation, the target itself. It drives
  /// the deck's back voice and the content key, so Arabic explanations are
  /// never read in a German voice just because meanings are German.
  final String? backTextTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inStudy =
        ref.watch(inStudyProvider((code: args.contentCode, section: section))).value ?? const {};
    final key = contentKey(
      contentCode: args.contentCode,
      sectionId: section.id,
      itemId: itemId,
      backCode: codesForTag(backTextTag ?? args.backTag).content,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if ((speak ?? front).trim().isNotEmpty)
          SpeakButton(text: speak ?? front, tag: args.tag),
        // A card needs both faces. Where the data has no meaning for this
        // pair, the button is absent rather than making a one-sided card.
        if (front.trim().isNotEmpty && back.trim().isNotEmpty)
          AddToStudyButton(
            inStudy: inStudy.contains(key),
            onAdd: () => unawaited(
              addContentToStudy(
                context,
                ref,
                contentCode: args.contentCode,
                section: section,
                itemId: itemId,
                front: front,
                back: back,
                backTag: backTextTag ?? args.backTag,
                tags: tags,
              ),
            ),
          ),
      ],
    );
  }
}

/// Records progress, and schedules the item only when the learner actually
/// answered something. [total] is the whole rule: a graded answer schedules,
/// having been displayed does not. [srsRef] names the sentence or verb cell
/// an exercise was built from, because repeating the exercise itself would
/// mostly teach where its answer sat.
void recordProgress(
  WidgetRef ref,
  SectionArgs args,
  ContentSection section,
  String itemId, {
  String state = 'done',
  int correct = 0,
  int total = 0,
  Map<String, Object?> data = const {},
  Rec? srsRef,
}) {
  if (itemId.isEmpty) return;
  unawaited(
    ref
        .read(learningRepositoryProvider)
        .record(
          contentCode: args.contentCode,
          section: section,
          itemId: itemId,
          state: state,
          correct: correct,
          total: total,
          data: data,
          contentVersion: ref.read(contentManifestProvider).value?.version ?? 0,
        ),
  );
  if (total <= 0) return;
  final target = ContentRef(
    args.contentCode,
    srsRef?.s('section') ?? section.id,
    srsRef?.s('item_id') ?? itemId,
    srsRef?.s('facet') ?? '',
  );
  final srs = ref.read(contentSrsRepositoryProvider);
  // One answer is an answer; several are a comprehension check, and the two
  // are not judged the same way (B5 §5).
  unawaited(
    total == 1
        ? srs.recordAnswer(target, correct: correct == 1)
        : srs.recordExposure(target, correct: correct, total: total),
  );
}

/// A light card around arbitrary detail content.
class DetailCard extends StatelessWidget {
  const DetailCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.xs),
    child: Material(
      color: context.lux.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: BorderSide(color: context.lux.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: const EdgeInsets.all(Space.md), child: child),
    ),
  );
}
