import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/text/apostrophe_fold.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/learn_providers.dart';
import '../application/level_providers.dart';
import '../domain/content_levels.dart';
import '../domain/content_manifest.dart';
import '../domain/record_access.dart';
import 'level_filter.dart';
import 'search_field.dart';
import 'section_common.dart';

/// Search, level chips and a lazy list, shared by every section. Words and
/// sentences keep their own screens because they pair two languages; the
/// rest differ only in what a row says. The six browsing levels organise
/// every section here, including the ones CEFR never reached; content
/// downloaded before the levels file existed keeps its CEFR chips, and
/// the two never appear together.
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
    this.filter,
    this.recordsOverride,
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

  /// A hard narrowing applied before search and levels, unlike the
  /// level chip search deliberately looks past. Family-safe stories
  /// are the case: a guard a search box can walk around is not a
  /// guard, so a filtered-out record is absent from search results,
  /// level counts and the list alike. Null keeps every record.
  final bool Function(Rec)? filter;

  /// Records the caller already composed (listening derives its pool
  /// from two packs), instead of the section file read here. Null keeps
  /// the file, with its loading and error states, exactly as before.
  final List<Rec>? recordsOverride;

  @override
  ConsumerState<SectionList> createState() => _SectionListState();
}

class _SectionListState extends ConsumerState<SectionList> {
  String? _level;
  final _search = TextEditingController();
  String _query = '';

  /// Search matches the word, not the keyboard that typed its apostrophe.
  String _fold(String s) => foldApostrophes(s.toLowerCase(), lang: widget.args.contentCode);

  /// Folded search text per record text, computed once instead of on
  /// every keystroke over up to 5,000 records. Keyed by the text, so
  /// changed content never serves a stale fold; bounded in size.
  final _folded = <String, String>{};

  String _foldCached(String s) {
    final hit = _folded[s];
    if (hit != null) return hit;
    if (_folded.length > 20000) _folded.clear();
    return _folded[s] = _fold(s);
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
    final records = widget.recordsOverride != null
        ? AsyncData(widget.recordsOverride!)
        : ref.watch(
            sectionRecordsProvider((
              code: widget.args.contentCode,
              file: widget.file ?? widget.section.id,
            )),
          );
    final levels = ref.watch(levelIndexProvider(widget.args.contentCode)).value;
    final chosen = ref.watch(browseLevelProvider(widget.args.contentCode)).value;
    return ModuleScaffold(
      title: widget.title,
      hue: ModuleHue.flashcards,
      slivers: [
        sectionPageSliver(
        SliverAsyncValueView<List<Rec>>(
          value: records,
          onRetry: widget.recordsOverride != null
              ? null
              : () => ref.invalidate(
                  sectionRecordsProvider((
                    code: widget.args.contentCode,
                    file: widget.file ?? widget.section.id,
                  )),
                ),
          data: (records) {
            final filter = widget.filter;
            final all = filter == null
                ? records
                : [for (final r in records) if (filter(r)) r];
            final levelOf = widget.levelOf ?? (r) => r.cefr;
            final cefr = <String>{for (final r in all) ?levelOf(r)}.toList()..sort();
            final browse = levels == null
                ? null
                : LevelBrowse(all, (r) => levels.index.rowsFor(widget.section.id, r));
            final byLevel = browse != null && browse.hasLevels ? browse : null;
            final selected = byLevel?.effective(chosen);
            // Search looks through everything, library and duplicates
            // included, whatever chip is lit. A learner searching for a
            // word they just heard does not know its level, and a search
            // that answered "no results" because of a chip they set in
            // another section would be lying about the content.
            final shown = _query.isNotEmpty
                ? [for (final r in all) if (_foldCached(widget.searchText(r)).contains(_query)) r]
                : byLevel != null
                ? byLevel.at(selected)
                : [for (final r in all) if (_level == null || levelOf(r) == _level) r];
            Widget tile(BuildContext c, Rec r) => _query.isEmpty || byLevel == null
                ? widget.tile(c, ref, r)
                : withLevelBadge(widget.tile(c, ref, r), byLevel.rowsOf(r), levels!.definitions);
            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.header case final h?) ...[h, const SizedBox(height: Space.md)],
                      SectionSearchField(
                        fieldKey: Key('learnSearch_${widget.section.id}'),
                        controller: _search,
                        hint: l10n.learnSearchInSection(widget.title),
                        hasQuery: _query.isNotEmpty,
                        onChanged: (v) => setState(() => _query = _fold(v.trim())),
                        onClear: _clearSearch,
                      ),
                      const SizedBox(height: Space.sm),
                      if (byLevel != null)
                        LevelFilterBar(
                          contentCode: widget.args.contentCode,
                          sectionId: widget.section.id,
                          definitions: levels!.definitions,
                          counts: byLevel.counts,
                          selected: selected,
                        )
                      else
                        CefrFilterBar(
                          sectionId: widget.section.id,
                          levels: cefr,
                          selected: _level,
                          onSelected: (v) => setState(() => _level = v),
                        ),
                      const SizedBox(height: Space.md),
                      if (shown.isEmpty) SearchNoResults(onClear: _clearSearch),
                    ],
                  ),
                ),
                if (_query.isEmpty && byLevel != null && selected != null)
                  ...levelUnitSlivers(context, byLevel, selected, (r) => tile(context, r))
                else
                  ..._groups(shown, tile),
              ],
            );
          },
        ),
        ),
      ],
    );
  }

  List<Widget> _groups(List<Rec> shown, Widget Function(BuildContext, Rec) tile) {
    final groupOf = widget.groupOf;
    if (groupOf == null) return [_list(shown, tile)];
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
        _list(byGroup[g]!, tile),
      ],
    ];
  }

  Widget _list(List<Rec> rows, Widget Function(BuildContext, Rec) tile) => SliverList.builder(
    itemCount: rows.length,
    itemBuilder: (c, i) => tile(c, rows[i]),
  );
}

