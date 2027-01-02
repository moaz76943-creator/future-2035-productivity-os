import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/code_labels.dart';
import '../domain/content_manifest.dart';
import '../domain/handwriting_trace.dart';
import '../domain/record_access.dart';
import 'handwriting_board.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// How everyday a letter is, when the data says so and the mark is worth
/// showing.
///
/// Only Japanese kana carry a top-level `usage` today: 281 of the 6,421
/// letter records in 31 languages, and 234 of those are `common`, whose
/// label is deliberately null in the table. Marking the ordinary ones would
/// bury the 47 the mark exists for — 35 uncommon and 12 rare, ぢ and ヅ and
/// their kin — so common, absent and unknown all come back null and the row
/// shows nothing at all. Unknown matters here: `codeLabel` never hands a
/// learner a raw code, and an old pack is exactly where one could arrive.
///
/// The label travels with its tag for `MaterialTile`'s explanation slot and
/// the detail page's `Explanation`, which lay it out through `Directed`.
/// It is not a caption fragment, whatever the integration tree did first: a
/// caption is joined in the interface's direction with no locale, and the
/// gloss language can differ from the interface, so an Arabic «نادر» would
/// have ridden beside Japanese example words in a left-to-right string.
/// `codeLabel` answers Arabic only for `ar` and English otherwise, which is
/// the content contract `explained()` already follows, so the tag is that
/// answer's language rather than the interface's.
({String text, String tag})? _usageLine(Rec r, String backCode) {
  final label = codeLabel('letters_usage', r.s('usage'), backCode);
  return label == null ? null : (text: label, tag: backCode == 'ar' ? 'ar' : 'en');
}

/// Letters and script, in the order they are taught.
///
/// The four script teams produced different shapes for good reasons —
/// aksharas are not kana — so the pack contract normalises to a grapheme,
/// its forms and its examples, and keeps the rest in `extra` for the screen
/// to show when it is there. No written pronunciation anywhere: a letter is
/// heard through its example words, in the language's own voice.
class LettersScreen extends ConsumerWidget {
  const LettersScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.letters,
      title: context.l10n.secLetters,
      levelOf: (_) => null,
      searchText: (r) =>
          '${r.s('grapheme') ?? ''} ${r.s('name_native') ?? ''} ${r.s('topic') ?? ''}',
      // The script, then what kind of thing this is. Grouping by script
      // alone put the whole Russian alphabet under one heading that read
      // `Cyrl`; the kind is the grouping a learner can actually use.
      groupOf: (r) => codeCaption([
            codeLabel('script', r.s('script_name'), args.backCode),
            codeLabel('letters_kind', r.s('kind'), args.backCode),
          ]),
      header: Text(context.l10n.learnLettersHint),
      tile: (c, ref, r) => MaterialTile(
        key: Key('learnLetter_${r.s('id')}'),
        // Rule cards explain how the script works and have no grapheme, so
        // they show their own title in its own language instead of a blank.
        text: r.s('grapheme') == null
            ? r.explained('title', args.backCode)?.text ??
                codeLabel('letters_kind', r.s('kind'), args.backCode) ??
                ''
            : {?r.s('upper'), ?r.s('grapheme')}.join('  '),
        tag: r.s('grapheme') == null
            ? r.explained('title', args.backCode)?.tag ?? args.tag
            : args.tag,
        meaning: r.s('name_native'),
        meaningTag: args.tag,
        // codeCaption drops an empty join, so a letter with no examples
        // gets no caption row instead of a blank one. That is most of the
        // marked kana: 42 of the 47 uncommon and rare ones have none.
        caption: codeCaption([
          [for (final e in r.maps('examples')) ?e.s('word')].join(' · '),
        ]),
        explanation: _usageLine(r, args.backCode),
        trailing: const [Icon(Icons.chevron_right_rounded)],
        onTap: () => openDetail(
          c,
          DetailPage(
            title: r.s('grapheme') ?? r.explained('title', args.backCode)?.text ?? '',
            children: letterBody(c, args, r, trace: true),
          ),
        ),
      ),
    );
  }

}

/// One letter with its shapes and examples, shared by page and player.
///
/// [trace] adds the handwriting board, and only the letter page asks for
/// it: the lesson player shows the same body inside a timed step, where
/// a drawing surface would fight the step's own gestures and grading.
/// The board appears only for a real grapheme in a non-Latin script —
/// the script the record names, or the language table's when the record
/// is silent — so rule cards and Latin letters never get one.
List<Widget> letterBody(
  BuildContext context,
  SectionArgs args,
  Rec r, {
  bool trace = false,
}) => [
      if (r.s('grapheme') case final g?)
        Center(child: Directed(g, tag: args.tag, style: context.text.displayLarge)),
      if (r.s('name_native') case final n?)
        Center(child: Directed(n, tag: args.tag, style: context.text.titleMedium)),
      // The same usage mark as the row, because tapping a rare kana should
      // not be what loses it. letterBody also serves the lesson player, so
      // a lesson says it too, from this one helper rather than a second copy.
      Explanation(_usageLine(r, args.backCode)),
      // A component's hint, and a rule card's explanation, in the language
      // the data has them in.
      Explanation(r.nested('extra')?.explained('hint', args.backCode)),
      Explanation(r.explained('explanation', args.backCode)),
      Explanation(r.nested('extra')?.explained('note', args.backCode)),
      // The stroke legend: codes the sequences below are written in.
      if (r.nested('codes') case final codes?)
        for (final e in codes.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xxs),
            child: Row(
              children: [
                SizedBox(width: 32, child: Text(e.key, style: context.text.titleMedium)),
                Expanded(
                  child: Text(
                    // Content is data, not a promise: a non-map code entry
                    // used to crash the whole letters page on a cast.
                    e.value is Map
                        ? '${(e.value as Map)[args.backCode == 'ar' ? 'ar' : 'en'] ?? ''}'
                        : '${e.value}',
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
      // Characters a component appears in. Shown, not spoken: the data
      // gives a word to say for the component itself, and a lone character
      // read by an engine is a guess at which reading was meant.
      if (r.nested('extra')?.maps('example_characters') case final chars?
          when chars.isNotEmpty)
        Wrap(
          spacing: Space.sm,
          children: [
            for (final c in chars)
              Directed(c.s('char') ?? '', tag: args.tag, style: context.text.headlineMedium),
          ],
        ),
      if (r.s('tts_text') case final say?)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SpeakButton(text: say, tag: args.tag),
        ),
      if (trace &&
          r.s('grapheme') != null &&
          isTraceableScript(
            r.s('script_name') ?? AppLocales.byTag(args.tag)?.script,
          )) ...[
        const SizedBox(height: Space.md),
        HandwritingBoard(grapheme: r.s('grapheme')!, tag: args.tag),
      ],
      const SizedBox(height: Space.md),
      // Positional forms where the script has them, named by the data.
      if (r.nested('forms') case final forms?)
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final e in forms.entries)
              DetailCard(
                child: Column(
                  children: [
                    Directed('${e.value}', tag: args.tag, style: context.text.headlineMedium),
                    // A matra glyph names itself; a position needs a word.
                    Text(
                      codeLabel('forms', e.key, args.backCode) ?? e.key,
                      style: context.text.labelMedium,
                    ),
                  ],
                ),
              ),
          ],
        ),
      for (final e in r.maps('examples'))
        MaterialTile(
          text: e.s('word') ?? '',
          tag: args.tag,
          meaning: e.explained('gloss', args.backCode)?.text,
          meaningTag: e.explained('gloss', args.backCode)?.tag ?? 'en',
          trailing: [SpeakButton(text: e.s('word') ?? '', tag: args.tag)],
        ),
      // Stroke order is structural and unverified for several scripts, so
      // it is shown as the sequence the data claims, not animated into an
      // authority nobody reviewed.
      if (r.nested('writing')?.strings('strokes') case final strokes? when strokes.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: Space.md),
          child: Text(
            [
              for (final s in strokes)
                ?codeLabel('strokes', s, args.backCode),
            ].join(' → '),
            style: context.text.bodyMedium,
          ),
        ),
    ];
