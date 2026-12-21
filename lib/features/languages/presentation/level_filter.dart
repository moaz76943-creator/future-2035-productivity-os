import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../application/level_providers.dart';
import '../domain/content_levels.dart';

/// The level chips at the head of a section: everything first, then the
/// levels this section actually has, the library named among them.
///
/// "All levels" leads and is the default, because organising content is
/// not a reason to hide any of it. The extended library is an ordinary
/// chip with its own name and count rather than a hidden filter, and a
/// level with nothing in this section gets no chip instead of one that
/// opens an empty page. Nothing here is locked, suggested or tested: the
/// learner taps a level, and the choice is saved for this language so the
/// next section opens where they left off.
///
/// Names come from the manifest beside the translated word for "level"
/// the app already has in 81 files. They exist in Arabic and English
/// today; the ARB keys that should replace them are listed in
/// df_addons/levels/arb_keys.md, and until that pass lands an English name
/// beside a translated "Level 4" is the honest interim, where 79 names
/// invented in Dart would not be.
class LevelFilterBar extends ConsumerWidget {
  const LevelFilterBar({
    super.key,
    required this.contentCode,
    required this.sectionId,
    required this.definitions,
    required this.counts,
    required this.selected,
  });

  final String contentCode;
  final String sectionId;
  final List<LevelDefinition> definitions;

  /// Level -> rows that chip opens, from what is on the phone.
  final Map<int, int> counts;

  /// The level this section is showing, which is the saved choice where
  /// the section can honour it and null where it cannot.
  final int? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final language = Localizations.localeOf(context).languageCode;
    final levels = counts.keys.toList()..sort();
    if (levels.length < 2) return const SizedBox.shrink();
    final hint = selected == null
        ? null
        : definitions.where((d) => d.level == selected).firstOrNull?.hintFor(language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                key: Key('learnLevelsAll_$sectionId'),
                label: Text(l10n.learnAllLevels),
                selected: selected == null,
                onSelected: (_) => unawaited(saveBrowseLevel(ref, contentCode, null)),
              ),
              for (final level in levels) ...[
                const SizedBox(width: Space.xs),
                ChoiceChip(
                  key: Key('learnLevels_${sectionId}_$level'),
                  // The library carries a shelf icon as well as its name,
                  // so it stays findable at the end of a long row of chips
                  // in either direction.
                  avatar: level == 6 ? const Icon(Icons.local_library_rounded, size: 18) : null,
                  label: Text(
                    '${l10n.learnLevel(fmt.number(level))} · '
                    '${definitions.firstWhere((d) => d.level == level).nameFor(language)} · '
                    '${fmt.number(counts[level]!)}',
                  ),
                  selected: selected == level,
                  onSelected: (_) => unawaited(saveBrowseLevel(ref, contentCode, level)),
                ),
              ],
            ],
          ),
        ),
        if (hint != null) ...[
          const SizedBox(height: Space.xs),
          Text(hint, style: context.text.bodySmall),
        ],
      ],
    );
  }
}

/// Where a record sits, shown where the learner did not ask for a level.
///
/// Search looks through everything, library and identical duplicates
/// included, so a result has to say which level it came from or the
/// library would quietly look like the path. A duplicate word keeps its
/// level and gains the library's name beside it, which is the whole of
/// what its shelf means to a reader.
class LevelBadge extends StatelessWidget {
  const LevelBadge({super.key, required this.rows, required this.definitions});

  final List<LevelRow> rows;
  final List<LevelDefinition> definitions;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty || definitions.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final fmt = context.fmt;
    final language = Localizations.localeOf(context).languageCode;
    String name(int level) =>
        definitions.where((d) => d.level == level).firstOrNull?.nameFor(language) ?? '';
    final parts = <String>{
      for (final r in rows) '${l10n.learnLevel(fmt.number(r.level))} · ${name(r.level)}',
      if (rows.any((r) => r.inLibrary && r.level != 6)) name(6),
    };
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: Space.xs, bottom: Space.xxs),
      child: Row(
        children: [
          const Icon(Icons.layers_rounded, size: 14),
          const SizedBox(width: Space.xxs),
          Expanded(child: Text(parts.join(' · '), style: context.text.labelSmall)),
        ],
      ),
    );
  }
}

/// A tile with its level badge above it, or the tile alone.
Widget withLevelBadge(Widget tile, List<LevelRow> rows, List<LevelDefinition> definitions) =>
    rows.isEmpty
    ? tile
    : Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LevelBadge(rows: rows, definitions: definitions),
          tile,
        ],
      );

/// One level's records in its own order, under their browsing units.
///
/// The heading is the unit's number and the span it covers, and nothing
/// more: where the order is a frequency rank there is no topic to claim,
/// and a heading that invented one would teach a grouping the data never
/// made. The number carries no word yet either, because the app's only
/// "unit" is a goal's unit of measure (単位 in Japanese, not a lesson),
/// and the key this needs is in arb_keys.md with the level names.
List<Widget> levelUnitSlivers<T>(
  BuildContext context,
  LevelBrowse<T> browse,
  int level,
  Widget Function(T) tile,
) {
  final fmt = context.fmt;
  final units = browse.units(level);
  return [
    for (final unit in units) ...[
      if (units.length > 1 && unit.unit > 0)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: Space.md, bottom: Space.xs),
            child: Row(
              children: [
                const Icon(Icons.menu_book_rounded, size: 18),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: Text(
                    '${fmt.number(unit.unit)} · ${fmt.number(unit.from)}–${fmt.number(unit.to)}',
                    style: context.text.titleSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      SliverList.builder(
        itemCount: unit.items.length,
        itemBuilder: (_, i) => tile(unit.items[i]),
      ),
    ],
  ];
}

/// The authored CEFR chips, for content that has no levels yet.
///
/// A phone whose sections were downloaded before the levels file existed,
/// or one reading an older manifest, keeps the filter it always had
/// rather than losing a control to a feature it has not downloaded. The
/// two never appear together: CEFR is one of the signals the six levels
/// were built from, and offering both would ask the learner to reconcile
/// two answers to the same question.
class CefrFilterBar extends StatelessWidget {
  const CefrFilterBar({
    super.key,
    required this.sectionId,
    required this.levels,
    required this.selected,
    required this.onSelected,
  });

  final String sectionId;
  final List<String> levels;
  final String? selected;
  final void Function(String?) onSelected;

  @override
  Widget build(BuildContext context) {
    if (levels.length < 2) return const SizedBox.shrink();
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: Text(l10n.learnAllLevels),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final level in levels) ...[
            const SizedBox(width: Space.xs),
            ChoiceChip(
              key: Key(sectionId.isEmpty ? 'learnLevel_$level' : 'learnLevel_${sectionId}_$level'),
              label: Text(l10n.learnLevel(level)),
              selected: selected == level,
              onSelected: (_) => onSelected(level),
            ),
          ],
        ],
      ),
    );
  }
}
