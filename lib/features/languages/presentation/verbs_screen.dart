import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/record_access.dart';
import '../domain/verb_cell_display.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// 1,512 verbs, searched from the index and opened one tier at a time.
///
/// The tables are our own verb data, which is the point: the hand-written
/// rules cover four languages and conjugate vosotros for Spanish, so they
/// had to stop answering for es-419. This screen gives that variety its
/// tables back, in its own pronouns. Each case is a vertical column of
/// pronouns exactly as the data lists them, because which cases a language
/// has is its own business — Arabic has no infinitive column to invent and
/// Japanese has no person to fill in.
class VerbsScreen extends ConsumerWidget {
  const VerbsScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.verbs,
      file: 'verbs_index',
      title: context.l10n.secVerbs,
      levelOf: (_) => null, // tiers are download units, not levels to filter by
      searchText: (r) => '${r.s('base_form') ?? ''} ${r.s('lemma_en') ?? ''}',
      tile: (c, ref, r) {
        final entry = VerbIndexEntry.parse(r);
        if (entry == null) return const SizedBox.shrink();
        return MaterialTile(
          key: Key('learnVerb_${entry.id}'),
          text: entry.baseForm ?? entry.id,
          tag: args.tag,
          meaning: entry.lemmaEn,
          meaningTag: 'en',
          trailing: [
            if (entry.baseForm case final b?) SpeakButton(text: b, tag: args.tag),
            const Icon(Icons.chevron_right_rounded),
          ],
          onTap: () => openDetail(c, VerbTablePage(args: args, entry: entry)),
        );
      },
    );
  }
}

/// Downloads this verb's tier if needed, then shows its table.
final verbTableProvider = FutureProvider.autoDispose
    .family<Rec?, ({String code, String verbId, String tierFile})>((ref, a) async {
      final store = ref.watch(contentStoreProvider);
      final manifest = await ref.watch(contentManifestProvider.future);
      final entry = manifest.of(a.code)[ContentSection.verbs];
      if (entry == null) return null;
      // One tier, not ten megabytes: download(only:) already narrows it.
      // A tier already on the phone at an older size still reads; demanding
      // the new one first broke every downloaded table offline after a
      // content release.
      if (!await store.hasFile(a.code, a.tierFile)) {
        await store.download(a.code, entry, only: {a.tierFile});
      }
      final rows = await store.read(a.code, a.tierFile);
      for (final r in rows) {
        if (r.s('verb_id') == a.verbId) return r;
      }
      return null;
    });

class VerbTablePage extends ConsumerWidget {
  const VerbTablePage({super.key, required this.args, required this.entry});

  final SectionArgs args;
  final VerbIndexEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final table = ref.watch(
      verbTableProvider((
        code: args.contentCode,
        verbId: entry.id,
        tierFile: entry.tierFile,
      )),
    );
    return DetailPage(
      title: entry.baseForm ?? l10n.learnConjugation,
      children: [
        AsyncValueView<Rec?>(
          value: table,
          data: (r) => r == null
              ? Text(l10n.learnNoResults)
              : VerbTableView(args: args, entry: entry, record: r),
        ),
      ],
    );
  }

}

/// One verb's whole table, shared by its page and the lesson player. The
/// player watches [verbTableProvider] itself because its check is built
/// from the same cells, and a check invented before the tier arrives would
/// be a guess.
class VerbTableView extends ConsumerWidget {
  const VerbTableView({super.key, required this.args, required this.entry, required this.record});

  final SectionArgs args;
  final VerbIndexEntry entry;
  final Rec record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = record;
    final l10n = context.l10n;
    final columns = r.maps('columns');
    final cells = r.maps('cells');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.s('base_form_label') case final label?)
          Directed(label, tag: 'ar', style: context.text.bodyMedium),
        const SizedBox(height: Space.sm),
        Row(
          children: [
            Expanded(child: Text(l10n.learnConjugation, style: context.text.titleSmall)),
            RecordActions(
              args: args,
              section: ContentSection.verbs,
              itemId: entry.id,
              front: r.s('base_form') ?? entry.baseForm ?? '',
              back: r.s('lemma_en') ?? '',
              backTextTag: 'en',
            ),
          ],
        ),
        // One column per case, side by side and scrollable, laid out in the
        // verb's direction. A wide table squeezed to a phone would shrink
        // the very forms the learner came to read.
        Directionality(
          textDirection: directionOfTag(args.tag),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final column in columns)
                  _column(context, column, [
                    for (final c in cells)
                      if (c.s('column') == column.s('key')) c,
                  ]),
              ],
            ),
          ),
        ),
        if (r.maps('alternatives').isNotEmpty) ...[
          DetailHeading(l10n.secSynonymsAntonyms),
          for (final a in r.maps('alternatives'))
            DetailCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Directed(a.s('form') ?? '', tag: args.tag)),
                      if (a.s('form') case final f?) SpeakButton(text: f, tag: args.tag),
                    ],
                  ),
                  if (a.s('note') case final n?)
                    Directed(n, tag: 'ar', style: context.text.bodyMedium),
                ],
              ),
            ),
        ],
        if (r.s('note') case final n?) ...[
          const SizedBox(height: Space.md),
          Directed(n, tag: 'ar', style: context.text.bodyMedium),
        ],
      ],
    );
  }

  Widget _column(BuildContext context, Rec column, List<Rec> cells) {
    // Tense names exist in Arabic and English in the data; pronouns and
    // forms stay in the verb's language and are never translated here.
    final label = args.backCode == 'ar'
        ? column.s('label_ar') ?? column.s('label_en') ?? ''
        : column.s('label_en') ?? column.s('label_ar') ?? '';
    final shown = [for (final c in cells) (c, verbCellDisplay(c, lang: args.tag))];
    // An imperative column repeats one absence reason under every person
    // it does not command. Said once at the foot of the column it teaches
    // the rule; said seven times it is wallpaper.
    final absences = <String>{
      for (final (_, d) in shown)
        if (d.text.isEmpty && d.reason != null) d.reason!,
    };
    return Container(
      width: contentColumnWidth(MediaQuery.textScalerOf(context).scale(1)),
      margin: const EdgeInsetsDirectional.only(end: Space.sm),
      child: DetailCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: context.text.titleSmall),
            const SizedBox(height: Space.xs),
            for (final (c, d) in shown) _cell(context, c, d),
            for (final r in absences)
              Directed(
                r,
                tag: 'ar',
                style: context.text.labelMedium?.copyWith(color: context.lux.ink3),
              ),
          ],
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, Rec c, VerbCellDisplay display) {
    // The cell decides what may be shown (verb_cell_display.dart): a
    // pronoun heading only where the phrase proves it belongs to the
    // form, the whole phrase alone where it does not, and the data's own
    // reason where a pronoun is absent on purpose. What the learner
    // reads and what the speaker says cannot drift apart again.
    final muted = context.text.labelMedium?.copyWith(color: context.lux.ink3);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (display.pronoun case final p?) Text(p, style: muted),
                if (display.text.isNotEmpty)
                  Text(display.text, style: context.text.bodyLarge)
                else
                  // Absent on purpose, explained once at the column foot.
                  Text('—', style: muted),
                if (display.text.isNotEmpty && display.reason != null)
                  Directed(display.reason!, tag: 'ar', style: muted),
              ],
            ),
          ),
          // The full phrase is what gets spoken: a bare form out of
          // context is often not a word anyone says.
          if ((c.s('full_phrase') ?? c.s('form')) case final f?)
            SpeakButton(text: f, tag: args.tag),
        ],
      ),
    );
  }
}
