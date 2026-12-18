import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/learn_providers.dart';
import '../data/content_store.dart';
import '../domain/content_manifest.dart';
import '../domain/dialect_compare.dart';
import '../domain/language_codes.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// Two varieties side by side, from the family file the builder measured.
///
/// This screen used to pair two downloaded word packs by concept, because
/// nothing read the packed comparisons. That could only ever show words,
/// it needed both packs on the phone, and it grouped varieties by the part
/// of the tag before the hyphen — so Bokmål and Nynorsk, which share no
/// base tag, were never offered at all, and Shahmukhi sat beside Gurmukhi
/// only by accident of spelling.
///
/// Now the family comes from the manifest and the rows come from
/// `shared/dialect_<family>.jsonl.gz`: the same sentences in each variety,
/// kept only where they really differ and only where the builder judged the
/// difference worth teaching. Nothing is aligned here that the data did not
/// align. Punjabi shows both scripts whole and claims no word pairing,
/// because pairing them needs the written pronunciation this app refuses,
/// and a pair of English varieties with no measured diff list shows its two
/// sentences without borrowing the base language's chips.
///
/// Only differing sentences are in the file, so the screen says that out
/// loud. A list of differences with no such sentence teaches that the
/// varieties are further apart than they are.
class DialectCompareScreen extends ConsumerStatefulWidget {
  const DialectCompareScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  ConsumerState<DialectCompareScreen> createState() => _DialectCompareScreenState();
}

class _DialectCompareScreenState extends ConsumerState<DialectCompareScreen> {
  String? _other;
  String? _level;
  var _downloading = false;

  Future<void> _download(DialectFamily family) async {
    setState(() => _downloading = true);
    try {
      await ref.read(contentStoreProvider).downloadDialectFamily(family);
      ref.read(contentDiskProvider.notifier).changed();
    } on Object catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is ContentException && e.failure == ContentFailure.checksum
                  ? context.l10n.packChecksumFailed
                  : context.l10n.wordPacksFailed,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final manifest = ref.watch(contentManifestProvider);
    return ModuleScaffold(
      title: context.l10n.secDialectCompare,
      hue: ModuleHue.flashcards,
      slivers: [
        manifest.when(
          loading: () =>
              const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
          error: (_, _) => SliverToBoxAdapter(child: Text(context.l10n.wordPacksFailed)),
          data: (m) {
            final family = m.familyOf(widget.contentCode);
            if (family == null) {
              return SliverToBoxAdapter(
                child: DetailCard(child: Text(context.l10n.learnDialectNoFamily)),
              );
            }
            return _family(context, family);
          },
        ),
      ],
    );
  }

  Widget _family(BuildContext context, DialectFamily family) {
    final l10n = context.l10n;
    final others = [
      for (final c in family.languages)
        if (c != widget.contentCode) c,
    ];
    // Two varieties need no choosing. English has eight, so it does.
    final other = _other ?? (others.length == 1 ? others.single : null);
    final records = ref.watch(dialectFamilyProvider(family.fileName));
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.learnDialectOnlyDifferences, style: context.text.bodyMedium),
              const SizedBox(height: Space.sm),
              if (others.length > 1) ...[
                Text(l10n.learnDialectPickTwo, style: context.text.titleSmall),
                const SizedBox(height: Space.xs),
                Wrap(
                  spacing: Space.xs,
                  runSpacing: Space.xs,
                  children: [
                    for (final code in others)
                      ChoiceChip(
                        key: Key('learnDialect_$code'),
                        label: Text(languageOfContent(code)?.nativeName ?? code),
                        selected: code == other,
                        onSelected: (_) => setState(() {
                          _other = code;
                          _level = null;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: Space.sm),
              ],
            ],
          ),
        ),
        records.when(
          loading: () =>
              const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
          error: (_, _) => SliverToBoxAdapter(child: Text(l10n.wordPacksFailed)),
          data: (rows) => rows == null
              ? SliverToBoxAdapter(child: _notDownloaded(context, family))
              : other == null
              ? const SliverToBoxAdapter(child: SizedBox.shrink())
              : _rows(context, dialectRows(rows, widget.contentCode, other), other),
        ),
      ],
    );
  }

  /// The cost before the tap, as every section shows it.
  Widget _notDownloaded(BuildContext context, DialectFamily family) => DetailCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.l10n.packNotDownloaded),
        const SizedBox(height: Space.sm),
        FilledButton(
          key: const Key('learnDialectDownload'),
          onPressed: _downloading ? null : () => unawaited(_download(family)),
          child: _downloading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator())
              : Text(
                  context.l10n.packDownloadWithSize(contentSize(context.fmt, family.file.bytes)),
                ),
        ),
      ],
    ),
  );

  Widget _rows(BuildContext context, List<DialectRow> all, String other) {
    final levels = dialectLevels(all);
    final shown = [
      for (final r in all)
        if (_level == null || r.level == _level) r,
    ];
    // An explanation is a rule, and a rule repeated under 4,098 Punjabi
    // rows is wallpaper. Each one appears where it first applies.
    final explainAt = <String, int>{};
    for (final (i, r) in shown.indexed) {
      for (final d in r.diffs) {
        if (d.explanationAr case final e?) explainAt.putIfAbsent(e, () => i);
      }
    }
    final mineTag = languageOfContent(widget.contentCode)?.tag ?? widget.contentCode;
    final otherTag = languageOfContent(other)?.tag ?? other;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l10n.packItemCount(shown.length), style: context.text.titleSmall),
              if (levels.length > 1)
                Wrap(
                  spacing: Space.xs,
                  children: [
                    ChoiceChip(
                      label: Text(context.l10n.learnAllLevels),
                      selected: _level == null,
                      onSelected: (_) => setState(() => _level = null),
                    ),
                    for (final l in levels)
                      ChoiceChip(
                        key: Key('learnDialectLevel_$l'),
                        label: Text(l),
                        selected: _level == l,
                        onSelected: (_) => setState(() => _level = l),
                      ),
                  ],
                ),
              const SizedBox(height: Space.sm),
            ],
          ),
        ),
        SliverList.builder(
          itemCount: shown.length,
          itemBuilder: (c, i) => _card(c, shown[i], i, mineTag, otherTag, explainAt),
        ),
      ],
    );
  }

  Widget _card(
    BuildContext context,
    DialectRow r,
    int index,
    String mineTag,
    String otherTag,
    Map<String, int> explainAt,
  ) {
    // Explanations exist in Arabic only. A learner whose meaning language
    // is Arabic gets them; nobody gets a machine translation of a rule.
    final arabic = codesForTag(widget.backTag).content == 'ar';
    final chips = [
      for (final d in r.diffs)
        if (d.hasFragments) d,
    ];
    return DetailCard(
      key: Key('learnDialectRow_${r.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _side(context, r.a, mineTag),
          const SizedBox(height: Space.xs),
          _side(context, r.b, otherTag),
          if (chips.isNotEmpty) ...[
            const SizedBox(height: Space.sm),
            Directionality(
              textDirection: directionOfTag(mineTag),
              child: Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                children: [
                  for (final d in chips)
                    Chip(
                      // The learner's own fragment first, whichever way the
                      // builder measured it.
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text((r.diffsReversed ? d.to : d.from) ?? '—'),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: Space.xxs),
                            child: Icon(Icons.arrow_forward_rounded, size: 14),
                          ),
                          Text((r.diffsReversed ? d.from : d.to) ?? '—'),
                        ],
                      ),
                      backgroundColor: context.lux.recessed,
                      side: BorderSide(color: context.lux.hairline),
                    ),
                ],
              ),
            ),
          ],
          if (arabic)
            for (final d in r.diffs)
              if (d.explanationAr case final e? when explainAt[e] == index)
                Padding(
                  padding: const EdgeInsets.only(top: Space.xs),
                  child: Directed(e, tag: 'ar', style: context.text.bodyMedium),
                ),
        ],
      ),
    );
  }

  /// Stacked, not in two columns. Sentences are long, and Punjabi puts a
  /// left-to-right script above a right-to-left one, which columns would
  /// squeeze into ribbons.
  Widget _side(BuildContext context, String text, String tag) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        languageOfContent(codesForTag(tag).content)?.nativeName ?? tag,
        style: context.text.labelMedium?.copyWith(color: context.lux.ink3),
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Directed(text, tag: tag)),
          // Each side in its own voice, with its own full tag.
          SpeakButton(text: text, tag: tag),
        ],
      ),
    ],
  );
}
