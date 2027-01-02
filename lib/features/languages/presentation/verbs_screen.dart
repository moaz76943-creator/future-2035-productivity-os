import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../application/learn_providers.dart';
import '../data/content_store.dart';
import '../domain/content_links.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/record_access.dart';
import '../domain/verb_cell_display.dart';
import 'leech_extras.dart';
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
      // One tier, not ten megabytes: download(only:) already narrows it.
      // A tier already on the phone at an older size still reads; demanding
      // the new one first broke every downloaded table offline after a
      // content release. The manifest belongs inside that same condition:
      // asking for it first meant a downloaded table still needed the
      // network to open, which is the failure the comment claimed to fix.
      if (!await store.hasFile(a.code, a.tierFile)) {
        final manifest = await ref.watch(contentManifestProvider.future);
        final entry = manifest.of(a.code)[ContentSection.verbs];
        if (entry == null) return null;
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
          onRetry: () => ref.invalidate(
            verbTableProvider((code: args.contentCode, verbId: entry.id, tierFile: entry.tierFile)),
          ),
          data: (r) => r == null
              ? Text(l10n.learnNoResults)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    VerbTableView(args: args, entry: entry, record: r),
                    _VerbGrammar(args: args, verbId: entry.id),
                  ],
                ),
        ),
      ],
    );
  }

}

/// The grammar that names this verb, under its table.
///
/// The Italian spelling card is the case that asked for this: GR-it-G13.3
/// explains the h in cerchi and the dropped i in cominciamo, and since
/// 2026-12-20 its `verb_ids` name all 219 verbs the rule governs, yet a
/// learner reading one of those tables had no way to know the card
/// existed. The field was never Italian-only, though — twelve languages
/// carry links today, the Arabic and English cores among them — so this
/// reads the field wherever the data filled it and invents no rule of
/// its own for any language.
///
/// Nothing here downloads anything. The section comes off the disk
/// through `presentRecordsProvider`, which answers null for a section
/// nobody downloaded, and a verb tap must not pull phone data down
/// behind the learner's back; whether it ever should is a product
/// decision, not a screen's to make quietly. Absence therefore renders
/// as absence, and each absence is its own: while the disk is still
/// answering this contributes nothing, a phone without the grammar shows
/// the table alone with no heading and no apology, and a verb no card
/// names looks exactly as it did before. The table never waits for any
/// of this, because the table is what the learner came for.
///
/// This stands on the verb page and not inside [VerbTableView], which the
/// lesson player shares. Titles are cheap on a page somebody opened to
/// look a verb up, but the worst measured case is seventeen of them
/// under Arabic كتب, and seventeen rows between a lesson's table and its
/// check would bury the check the step exists for. A card opened from
/// here records no progress, for the same reason a text's grammar does
/// not: looking a rule up is not finishing a grammar item.
class _VerbGrammar extends ConsumerWidget {
  const _VerbGrammar({required this.args, required this.verbId});

  final SectionArgs args;
  final String verbId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Every verb page asks the disk, because the verb record itself
    // carries no pointer to skip the question with. The section is 120
    // cards unpacked off the UI thread, and a phone that never downloaded
    // it answers with a missing file rather than any unpacking at all.
    final grammar = ref.watch(presentRecordsProvider((code: args.contentCode, file: 'grammar')));
    if (grammar.isLoading) return const SizedBox.shrink();
    final section = grammar.value;
    final cards = verbGrammar(verbId, section);
    if (cards.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: textGrammarTiles(
        context,
        args,
        // The whole section rides along, not just these cards, so a card
        // opened from here can still end with its neighbours.
        section ?? const [],
        cards,
        heading: context.l10n.learnRelatedGrammar,
      ),
    );
  }
}

/// One verb's whole table, shared by its page and the lesson player. The
/// player watches [verbTableProvider] itself because its check is built
/// from the same cells, and a check invented before the tier arrives would
/// be a guess.
class VerbTableView extends ConsumerWidget {
  const VerbTableView({
    super.key,
    required this.args,
    required this.entry,
    required this.record,
    this.highlightFacet,
  });

  final SectionArgs args;
  final VerbIndexEntry entry;
  final Rec record;

  /// The one cell the learner arrived for, `present|1sg`, where a sentence
  /// proved it. Null everywhere else, because a table somebody looked up
  /// has no cell to point at.
  final String? highlightFacet;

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
    final highlighted =
        highlightFacet != null && highlightFacet == '${c.s('column')}|${c.s('person')}';
    final row = Padding(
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
    if (!highlighted) return row;
    // Colour is never the only signal, the same rule the checks follow:
    // the wash says where, the marker says it again for anyone the wash
    // does not reach.
    return Container(
      key: const Key('learnVerbHighlightedCell'),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      padding: const EdgeInsetsDirectional.only(start: Space.xs),
      child: Row(
        children: [
          const Icon(Icons.arrow_right_rounded, size: 18),
          Expanded(child: row),
        ],
      ),
    );
  }
}
