import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/code_labels.dart';
import '../domain/common_error_display.dart';
import '../domain/content_manifest.dart';
import '../domain/record_access.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// Similar and opposite words, common mistakes, everyday expressions and
/// prepositions. Arabic has no mistakes or expressions section because it
/// is the language they are explained to; the language screen says that,
/// so nothing here has to special-case it.
class SynonymsScreen extends ConsumerWidget {
  const SynonymsScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.synonymsAntonyms,
      title: context.l10n.secSynonymsAntonyms,
      levelOf: (_) => null,
      searchText: (r) => '${r.s('a') ?? ''} ${r.s('b') ?? ''} ${r.s('a_en') ?? ''}',
      groupOf: (r) => codeLabel('synonyms', r.s('type'), args.backCode),
      tile: (c, ref, r) => synonymCard(c, args, r),
    );
  }
}

/// One similar-or-opposite pair, for the list and the lesson player.
Widget synonymCard(BuildContext context, SectionArgs args, Rec r) => DetailCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Both words get their own speaker. A pair read in one utterance
            // teaches a phrase nobody says.
            for (final (word, gloss) in [(r.s('a'), r.s('a_en')), (r.s('b'), r.s('b_en'))])
              if (word != null)
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Directed(word, tag: args.tag, style: context.text.titleMedium),
                          if (gloss != null)
                            Text(gloss, style: context.text.bodyMedium),
                        ],
                      ),
                    ),
                    SpeakButton(text: word, tag: args.tag),
                  ],
                ),
            if ((r.s('lang_note_ar') ?? r.s('note_ar')) case final n?)
              Directed(n, tag: 'ar', style: context.text.bodyMedium),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: RecordActions(
                args: args,
                section: ContentSection.synonymsAntonyms,
                itemId: r.s('id') ?? '',
                front: r.s('a') ?? '',
                back: r.s('b') ?? '',
                backTextTag: args.tag,
                speak: '',
                tags: codeLabel('synonyms', r.s('type'), args.backCode) ?? '',
              ),
            ),
          ],
        ),
      );

class CommonErrorsScreen extends ConsumerWidget {
  const CommonErrorsScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.commonErrors,
      title: context.l10n.secCommonErrors,
      searchText: (r) => '${r.s('correct_form') ?? ''} ${r.s('wrong_form') ?? ''}',
      groupOf: (r) => codeLabel('errors', r.s('category'), args.backCode),
      tile: (c, ref, r) => commonErrorCard(c, args, r),
    );
  }
}

/// One common mistake, marked as a mistake wherever it appears.
Widget commonErrorCard(BuildContext c, SectionArgs args, Rec r) => DetailCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _marked(c, Icons.close_rounded, c.lux.danger, r.s('wrong_form') ?? '', args.tag, false),
            Row(
              children: [
                Expanded(
                  child: _marked(
                    c,
                    Icons.check_rounded,
                    c.lux.success,
                    r.s('correct_form') ?? '',
                    args.tag,
                    true,
                  ),
                ),
                // Only the correct form is spoken or carded. Hearing the
                // mistake in a clear voice is a way of learning it.
                RecordActions(
                  args: args,
                  section: ContentSection.commonErrors,
                  itemId: r.s('id') ?? '',
                  front: r.s('example_correct') ?? r.s('correct_form') ?? '',
                  back: r.s('explanation_ar') ?? '',
                  backTextTag: 'ar',
                ),
              ],
            ),
            if (r.s('explanation_ar') case final e?)
              Directed(e, tag: 'ar', style: c.text.bodyMedium),
            // The example only where it is not the correct form again. On
            // roughly nine cards in twenty the reviewed example sentence
            // became the form itself, because the phrase it replaced carried
            // no mistake, and printing both put one sentence on the card
            // twice with the explanation between its copies. The flashcard
            // front above still prefers the example: a front has no form
            // beside it to repeat, and the sentence is the better prompt.
            if (distinctExample(r.s('correct_form'), r.s('example_correct'), lang: args.tag) case final e?)
              Padding(
                padding: const EdgeInsets.only(top: Space.xs),
                child: Directed(e, tag: args.tag),
              ),
          ],
        ),
      );

Widget _marked(BuildContext c, IconData icon, Color color, String text, String tag, bool good) =>
      Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: Space.xs),
          Expanded(
            child: Directed(
              text,
              tag: tag,
              style: good
                  ? c.text.titleMedium
                  : c.text.bodyMedium?.copyWith(color: c.lux.ink3),
            ),
          ),
        ],
      );

class IdiomsScreen extends ConsumerWidget {
  const IdiomsScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.idioms,
      title: context.l10n.secIdioms,
      searchText: (r) => '${r.s('idiom') ?? ''} ${r.s('meaning_ar') ?? ''}',
      groupOf: (r) => codeLabel('topic', r.s('topic'), args.backCode),
      tile: (c, ref, r) => MaterialTile(
        key: Key('learnIdiom_${r.s('id')}'),
        text: r.s('idiom') ?? '',
        tag: args.tag,
        meaning: r.s('meaning_ar'),
        meaningTag: 'ar',
        // expression_type is absent in 51 files; absent stays absent.
        caption: codeCaption([
          r.cefr,
          codeLabel('expression', r.s('expression_type'), args.backCode),
          r.s('meaning_plain'),
        ]),
        trailing: [
          RecordActions(
            args: args,
            section: ContentSection.idioms,
            itemId: r.s('id') ?? '',
            front: r.s('idiom') ?? '',
            back: r.s('meaning_ar') ?? r.s('meaning_plain') ?? '',
            backTextTag: r.s('meaning_ar') != null ? 'ar' : args.tag,
          ),
        ],
        onTap: () => openDetail(
          c,
          DetailPage(title: r.s('idiom') ?? '', children: idiomBody(c, args, r)),
        ),
      ),
    );
  }
}

/// One everyday expression, shared by its page and the lesson player.
List<Widget> idiomBody(BuildContext context, SectionArgs args, Rec r) => [
              if (r.s('meaning_plain') case final m?) Directed(m, tag: args.tag),
              if (r.s('meaning_ar') case final m?) Directed(m, tag: 'ar'),
              if (r.s('example') case final e?)
                DetailCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Directed(e, tag: args.tag)),
                          SpeakButton(text: e, tag: args.tag),
                          SpeakButton(text: e, tag: args.tag, slow: true),
                        ],
                      ),
                      if (r.s('example_ar') case final a?)
                        Directed(a, tag: 'ar', style: context.text.bodyMedium),
                    ],
                  ),
                ),
              if (r.nested('equivalence')?.s('text') case final t?)
                DetailCard(child: Directed(t, tag: 'ar')),
    ];

class PrepositionsScreen extends ConsumerWidget {
  const PrepositionsScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    return SectionList(
      args: args,
      section: ContentSection.prepositions,
      title: context.l10n.secPrepositions,
      searchText: (r) => '${r.s('adposition') ?? ''} ${r.s('case_government') ?? ''}',
      tile: (c, ref, r) => MaterialTile(
        key: Key('learnPreposition_${r.s('id')}'),
        text: r.s('adposition') ?? '',
        tag: args.tag,
        // Particles and case endings live here too, so case government is
        // genuinely optional rather than a gap to paper over.
        // Case government is an Arabic explanation, not a code, and it can
        // run to a paragraph; the detail page is where it belongs.
        caption: codeCaption([
          r.cefr,
          codeLabel('prep_type', r.s('type'), args.backCode),
        ]),
        trailing: [
          SpeakButton(text: r.s('adposition') ?? '', tag: args.tag),
          const Icon(Icons.chevron_right_rounded),
        ],
        onTap: () => openDetail(
          c,
          DetailPage(title: r.s('adposition') ?? '', children: prepositionBody(c, args, r)),
        ),
      ),
    );
  }

}

/// One adposition with its usages, shared by its page and the player.
List<Widget> prepositionBody(BuildContext context, SectionArgs args, Rec r) => [
      if (r.s('case_government') case final g?)
        Directed(g, tag: args.tag, style: context.text.bodyMedium),
      for (final u in r.maps('usages'))
        DetailCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (codeLabel('sense', u.s('sense'), args.backCode) case final s?)
                Text(s, style: context.text.labelMedium?.copyWith(color: context.lux.ink3)),
              if (u.s('explanation_ar') case final e?) Directed(e, tag: 'ar'),
              if (u.s('example') case final e?)
                Row(
                  children: [
                    Expanded(child: Directed(e, tag: args.tag)),
                    RecordActions(
                      args: args,
                      section: ContentSection.prepositions,
                      itemId: u.s('usage_id') ?? '${r.s('id')}#${u.s('sense')}',
                      front: e,
                      back: u.s('example_translation') ?? u.s('explanation_ar') ?? '',
                    backTextTag: 'ar',
                    ),
                  ],
                ),
              if (u.s('example_translation') case final t?)
                Directed(t, tag: 'ar', style: context.text.bodyMedium),
            ],
          ),
        ),
      if (r.strings('collocations').isNotEmpty) ...[
        DetailHeading(context.l10n.secCollocations),
        for (final x in r.strings('collocations'))
          MaterialTile(
            text: x,
            tag: args.tag,
            trailing: [SpeakButton(text: x, tag: args.tag)],
          ),
      ],
      if (r.strings('common_errors_ar_learner').isNotEmpty) ...[
        DetailHeading(context.l10n.secCommonErrors),
        for (final x in r.strings('common_errors_ar_learner'))
          DetailCard(child: Directed(x, tag: 'ar')),
      ],
    ];
