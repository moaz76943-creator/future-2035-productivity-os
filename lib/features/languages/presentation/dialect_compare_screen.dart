import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/learn_providers.dart';
import '../domain/record_access.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// Two varieties side by side, from their own downloaded packs.
///
/// B6 measured the families and found the honest shape of this: most rows
/// agree, and a comparison that only shows differences teaches that the
/// varieties are further apart than they are. So agreement is a row too,
/// said out loud. Nothing is precomputed here, because words pair by
/// concept and sentences by id across all 81, which means any two
/// downloaded varieties can be compared and no pack has to anticipate the
/// pair. Punjabi is the exception B6 blocked: comparing Gurmukhi with
/// Shahmukhi word by word needs the written pronunciation this app refuses,
/// so the screen shows both scripts as they are and claims no alignment.
class DialectCompareScreen extends ConsumerStatefulWidget {
  const DialectCompareScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  ConsumerState<DialectCompareScreen> createState() => _DialectCompareScreenState();
}

class _DialectCompareScreenState extends ConsumerState<DialectCompareScreen> {
  String? _other;
  var _differencesOnly = false;

  /// Varieties of the same base language, from the registered 81.
  List<SupportedLanguage> get _family {
    final base = widget.contentCode.split(RegExp('[-_]')).first;
    return [
      for (final l in AppLocales.all)
        if (l.tag.split('-').first == base) l,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final args = SectionArgs(widget.contentCode, widget.backTag);
    final family = _family;
    final other = _other;
    return ModuleScaffold(
      title: l10n.secDialectCompare,
      hue: ModuleHue.flashcards,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.learnDialectPickTwo, style: context.text.titleSmall),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                children: [
                  for (final l in family)
                    ChoiceChip(
                      key: Key('learnDialect_${l.tag}'),
                      label: Text(l.nativeName),
                      selected: l.tag == args.tag || l.tag == other,
                      onSelected: l.tag == args.tag
                          ? null
                          : (_) => setState(() => _other = l.tag),
                    ),
                ],
              ),
              if (family.length < 2) Text(l10n.learnNoResults),
              if (other != null)
                SwitchListTile(
                  title: Text(l10n.secDialectCompare),
                  subtitle: Text(l10n.learnDialectSameInBoth),
                  value: !_differencesOnly,
                  onChanged: (v) => setState(() => _differencesOnly = !v),
                ),
              const SizedBox(height: Space.md),
            ],
          ),
        ),
        if (other != null) _comparison(context, args, other),
      ],
    );
  }

  Widget _comparison(BuildContext context, SectionArgs args, String otherTag) {
    final otherCode = SectionArgs('', otherTag).backCode;
    final mine = ref.watch(presentRecordsProvider((code: args.contentCode, file: 'words')));
    final theirs = ref.watch(presentRecordsProvider((code: otherCode, file: 'words')));
    if (mine.isLoading || theirs.isLoading) {
      return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
    }
    final a = mine.value;
    final b = theirs.value;
    if (a == null || b == null) {
      // A comparison needs both packs; saying which is missing beats an
      // empty list that looks like agreement.
      return SliverToBoxAdapter(
        child: DetailCard(
          child: Text(
            '${context.l10n.packNotDownloaded} · '
            '${a == null ? args.tag : otherTag}',
          ),
        ),
      );
    }
    final rows = compareWords(a, b);
    final shown = [for (final r in rows) if (!_differencesOnly || !r.same) r];
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: Text(
              '${context.l10n.learnDialectSameInBoth}: '
              '${rows.where((r) => r.same).length} / ${rows.length}',
              style: context.text.titleSmall,
            ),
          ),
        ),
        SliverList.builder(
          itemCount: shown.length,
          itemBuilder: (c, i) {
            final r = shown[i];
            return DetailCard(
              child: r.same
                  ? Row(
                      children: [
                        Expanded(child: Directed(r.a, tag: args.tag)),
                        Text(
                          c.l10n.learnDialectSameInBoth,
                          style: c.text.labelMedium?.copyWith(color: c.lux.ink3),
                        ),
                        SpeakButton(text: r.a, tag: args.tag),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _side(c, r.a, args.tag)),
                        const SizedBox(width: Space.sm),
                        Expanded(child: _side(c, r.b, otherTag)),
                      ],
                    ),
            );
          },
        ),
      ],
    );
  }

  Widget _side(BuildContext context, String word, String tag) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        AppLocales.byTag(tag)?.nativeName ?? tag,
        style: context.text.labelMedium?.copyWith(color: context.lux.ink3),
      ),
      Row(
        children: [
          Expanded(child: Directed(word, tag: tag)),
          // Each side in its own voice, with its own full tag.
          SpeakButton(text: word, tag: tag),
        ],
      ),
    ],
  );
}

/// Concepts both varieties have, in the first one's order. A concept one
/// side lacks is not a difference between varieties; it is a gap in our
/// data, and it stays out rather than posing as dialectology.
List<({String id, String a, String b, bool same})> compareWords(List<Rec> a, List<Rec> b) {
  final other = <String, String>{};
  for (final r in b) {
    final id = r.s('id');
    if (id != null) other[id] = r.s('value') ?? '';
  }
  return [
    for (final r in a)
      if (r.s('id') case final id?)
        if (other[id] case final o? when o.isNotEmpty && (r.s('value') ?? '').isNotEmpty)
          (id: id, a: r.s('value')!, b: o, same: r.s('value') == o),
  ];
}
