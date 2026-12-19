import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/code_labels.dart';
import '../domain/content_manifest.dart';
import '../domain/record_access.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// Word combinations, grammar in small steps, numbers, and word families.
///
/// Explanations keep the language the data has them in, with its direction.
/// The language screen already told the learner which language that is, so
/// these screens neither hide Arabic from a German interface nor pretend
/// it is German.
class CollocationsScreen extends ConsumerWidget {
  const CollocationsScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.collocations,
      title: context.l10n.secCollocations,
      searchText: (r) => '${r.s('form') ?? ''} ${r.s('meaning_ar') ?? ''} ${r.s('meaning_en') ?? ''}',
      tile: (c, ref, r) {
        final meaning = r.explained('meaning', args.backCode);
        return MaterialTile(
          key: Key('learnCollocation_${r.s('collocation_id')}'),
          text: r.s('form') ?? '',
          tag: args.tag,
          meaning: meaning?.text,
          meaningTag: meaning?.tag,
          caption: [?r.cefr, ?r.s('example')].join(' · '),
          trailing: [
            RecordActions(
              args: args,
              section: ContentSection.collocations,
              itemId: r.s('collocation_id') ?? '',
              front: r.s('form') ?? '',
              back: meaning?.text ?? '',
              backTextTag: meaning?.tag,
            ),
          ],
          onTap: () => openDetail(
            c,
            DetailPage(title: r.s('form') ?? '', children: collocationBody(c, args, r)),
          ),
        );
      },
    );
  }

}

/// One word combination, shared by its page and the lesson player so the
/// two cannot drift apart.
List<Widget> collocationBody(BuildContext context, SectionArgs args, Rec r) => [
      Explanation(r.explained('meaning', args.backCode)),
      if (r.s('example') case final e?)
        DetailCard(
          child: Row(
            children: [
              Expanded(child: Directed(e, tag: args.tag)),
              SpeakButton(text: e, tag: args.tag),
              SpeakButton(text: e, tag: args.tag, slow: true),
            ],
          ),
        ),
      if (r.s('register_note') case final n?) Directed(n, tag: 'ar'),
      for (final a in r.maps('alternatives'))
        DetailCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Directed(a.s('form') ?? '', tag: args.tag),
              if (a.s('note') case final n?)
                Directed(n, tag: 'ar', style: context.text.bodyMedium),
            ],
          ),
        ),
    ];

class GrammarScreen extends ConsumerWidget {
  const GrammarScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.grammar,
      title: context.l10n.secGrammar,
      searchText: (r) =>
          '${r.s('title_target') ?? ''} ${r.s('title_ar') ?? ''} ${r.s('title_en') ?? ''}',
      groupOf: (r) => codeLabel('grammar', r.s('section_main'), args.backCode),
      tile: (c, ref, r) => MaterialTile(
        key: Key('learnGrammar_${r.s('card_id')}'),
        text: r.s('title_target') ?? r.explained('title', args.backCode)?.text ?? '',
        tag: args.tag,
        meaning: r.explained('title', args.backCode)?.text,
        meaningTag: r.explained('title', args.backCode)?.tag,
        caption: r.cefr,
        trailing: const [Icon(Icons.chevron_right_rounded)],
        onTap: () => openDetail(c, _GrammarPage(args: args, record: r)),
      ),
    );
  }
}

class _GrammarPage extends ConsumerWidget {
  const _GrammarPage({required this.args, required this.record});

  final SectionArgs args;
  final Rec record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = record;
    return DetailPage(
      title: r.s('title_target') ?? '',
      children: [
        ...grammarBody(context, args, r),
        const SizedBox(height: Space.md),
        FilledButton(
          onPressed: () {
            recordProgress(ref, args, ContentSection.grammar, r.s('card_id') ?? '');
            Navigator.of(context).pop();
          },
          child: Text(context.l10n.actionDone),
        ),
      ],
    );
  }
}

/// One grammar card without its page furniture. The lesson player adds its
/// own way onwards; a card carries no comprehension questions in the data,
/// so neither place schedules it (B5: exposure without a check is not a
/// review).
List<Widget> grammarBody(BuildContext context, SectionArgs args, Rec r) => [
        Explanation(r.explained('title', args.backCode)),
        Explanation(r.explained('explanation', args.backCode)),
        if (r.s('rule_formula') case final f?)
          DetailCard(
            child: Directionality(
              textDirection: TextDirection.ltr, // a formula, not a sentence
              child: Text(f, style: context.text.titleSmall),
            ),
          ),
        for (final e in r.maps('examples'))
          DetailCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Directed(e.s('text') ?? '', tag: args.tag)),
                    SpeakButton(text: e.s('text') ?? '', tag: args.tag),
                  ],
                ),
                Explanation(e.explained('translation', args.backCode)),
              ],
            ),
          ),
        // The mistake is shown as a mistake, marked, never as material to
        // memorise; only the correct form can become a card.
        for (final e in r.maps('common_errors'))
          DetailCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.close_rounded, size: 18, color: context.lux.danger),
                    const SizedBox(width: Space.xs),
                    Expanded(
                      child: Directed(
                        e.s('wrong') ?? '',
                        tag: args.tag,
                        style: context.text.bodyMedium?.copyWith(color: context.lux.ink3),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.check_rounded, size: 18, color: context.lux.success),
                    const SizedBox(width: Space.xs),
                    Expanded(child: Directed(e.s('correct') ?? '', tag: args.tag)),
                    SpeakButton(text: e.s('correct') ?? '', tag: args.tag),
                  ],
                ),
                Explanation(e.explained('note', args.backCode)),
              ],
            ),
          ),
        Explanation(r.explained('exceptions_note', args.backCode)),
        Explanation(r.explained('register_note', args.backCode)),
    ];

/// Numbers, time and dates, in the data's own order and groupings.
class NumbersTimeScreen extends ConsumerWidget {
  const NumbersTimeScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.numbersTime,
      title: context.l10n.secNumbersTime,
      levelOf: (_) => null,
      searchText: (r) => '${r.scalar('input') ?? ''} ${r.s('output') ?? ''}',
      groupOf: (r) => codeCaption([
            codeLabel('numbers_main', r.s('section_main'), args.backCode),
            codeLabel('numbers_sub', r.s('section_sub'), args.backCode),
          ]),
      tile: (c, ref, r) => numberTile(args, r),
    );
  }
}

/// One number, time or date as the data gives it, for the list and the
/// lesson player alike.
Widget numberTile(SectionArgs args, Rec r) => MaterialTile(
        key: Key('learnNumber_${r.s('id')}'),
        text: r.s('output') ?? '',
        tag: args.tag,
        // Japanese kana reading is the language's own script saying how its
        // own characters read, which is not the written pronunciation in
        // another alphabet that this app refuses. It appears only where the
        // data carries it.
        meaning: [?r.scalar('input'), ?r.s('written'), ?r.s('reading')].join(' · '),
        meaningTag: args.tag,
        // Gender is a code and gets a name; the variant is a real form in
        // the language being learned, so it stays exactly as written.
        caption: codeCaption([
          codeLabel('gender', r.s('gender'), args.backCode),
          r.s('variant'),
          // Every other real form the data carries, named by what it is
          // for: the digital clock reading, the Levantine month, the
          // counter word and what it counts. The builder normalises
          // thirty local source keys into this one list, and a kind with
          // no name stops the pack, so no code reaches a learner here.
          for (final v in r.maps('variants'))
            if (v.s('form') case final form?)
              [
                codeLabel('numbers_variant', v.s('kind'), args.backCode),
                form,
                v.s('detail'),
              ].whereType<String>().join(': '),
        ]),
        // The record's own explanation where one was written (99 in
        // bg/en_ZA/en_IE/en_GB/ta/da/is/en_AU): which coin is gone, why
        // the euro does not inflect in Bulgarian, that half ten in
        // Ireland is 10:30. explained() picks the language it exists
        // in, and the tag travels with the text, so an Arabic note
        // keeps its direction in a left-to-right interface instead of
        // riding at the end of the caption string.
        explanation: r.explained('note', args.backCode),
        trailing: [
          RecordActions(
            args: args,
            section: ContentSection.numbersTime,
            itemId: r.s('id') ?? '',
            front: r.s('output') ?? '',
            back: r.scalar('input') ?? '',
          ),
        ],
      );

extension on String {
  String? get ifEmpty => isEmpty ? null : this;
}

class WordFamiliesScreen extends ConsumerWidget {
  const WordFamiliesScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.wordFamilies,
      title: context.l10n.secWordFamilies,
      levelOf: (_) => null,
      searchText: (r) =>
          '${r.s('base_form') ?? ''} ${r.maps('members').map((m) => m.s('value') ?? '').join(' ')}',
      tile: (c, ref, r) {
        final head = familyHead(r);
        return MaterialTile(
          key: Key('learnFamily_${r.s('family_id')}'),
          text: head,
          tag: args.tag,
          // No slug fallback: a slug is an id with hyphens, not a meaning.
          meaning: r.s('base_en'),
          meaningTag: 'en',
          caption: c.l10n.packItemCount(r.maps('members').length),
          trailing: const [Icon(Icons.chevron_right_rounded)],
          onTap: () => openDetail(c, DetailPage(title: head, children: familyBody(args, r))),
        );
      },
    );
  }
}

/// 104 of 400 German families have no root, and that is the truth about
/// them. The family opens on its first member instead of a root somebody
/// invented to fill a heading.
String familyHead(Rec r) =>
    r.s('base_form') ?? r.maps('members').firstOrNull?.s('value') ?? '';

/// The members of one family, shared by its page and the lesson player.
List<Widget> familyBody(SectionArgs args, Rec r) => [
                for (final m in r.maps('members'))
                  MaterialTile(
                    text: m.s('value') ?? '',
                    tag: args.tag,
                    meaning: m.s('en'),
                    meaningTag: 'en',
                    caption: codeCaption([
                      codeLabel('family_role', m.s('role'), args.backCode),
                      codeLabel('family_relation', m.s('relation'), args.backCode),
                    ]),
                    // Same class as the number note: an explanation in
                    // its own direction, not a caption fragment. Most
                    // languages explain in Arabic alone and explained()
                    // falls back visibly; de/ru/es/ar/en carry both.
                    explanation: m.explained('note', args.backCode),
                    trailing: [
                      RecordActions(
                        args: args,
                        section: ContentSection.wordFamilies,
                        itemId: '${r.s('family_id')}#${m.s('concept_id') ?? m.s('value')}',
                        front: m.s('value') ?? '',
                        back: m.s('en') ?? '',
                        backTextTag: 'en',
                      ),
                    ],
                  ),
    ];
