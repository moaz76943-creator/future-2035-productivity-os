import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/record_access.dart';
import '../domain/word_links.dart';
import 'daily_path_catalog.dart';
import 'explanation_screens.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// A stuck word met again inside real sentences, where our corpus has any.
///
/// Most words return an empty list here, and the session has to read well
/// that way: the card above and the check below are the treatment, and an
/// example is help that sometimes exists. Nothing is invented to fill the
/// space, no heading stands over an empty list, and a section the learner
/// never downloaded stays absent rather than becoming a download button in
/// the middle of a session. The inferred parallel layer is not shown at
/// all — `wordExamples` keeps it off until an independent reader has
/// judged it — so every sentence below really contains the word in the
/// form the card gives, which is the only reason the word can be picked
/// out in bold without lying about where it stands.
///
/// The headings are the sections' own names, already translated in every
/// interface language. A new "example sentences" key would have bought a
/// slightly warmer title at the price of seventy-one fresh translations
/// nobody native has read, and the sentences here are sentences.
List<Widget> treatmentWordExtras(
  BuildContext context,
  SectionArgs args,
  DailyCatalog catalog,
  Rec record,
) {
  final examples = wordExamples(
    record,
    recordOf: catalog.record,
    meanings: catalog.meanings,
  ).take(3).toList();
  final collocation = wordCollocation(record, recordOf: catalog.record);
  return [
    if (examples.isNotEmpty) ...[
      DetailHeading(context.l10n.secSentences),
      for (final example in examples)
        DetailCard(
          key: Key('learnWordExample_${example.section}_${example.itemId}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _highlighted(context, args, example)),
                  SpeakButton(text: example.text, tag: args.tag),
                ],
              ),
              if (example.meaning case final meaning?) ...[
                const SizedBox(height: Space.xs),
                Directed(
                  meaning,
                  tag: args.backTag,
                  style: context.text.bodyMedium?.copyWith(color: context.lux.ink3),
                ),
              ],
            ],
          ),
        ),
    ],
    if (collocation != null) ...[
      DetailHeading(context.l10n.secCollocations),
      DetailCard(
        key: const Key('learnWordCollocation'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Directed(
                    collocation.s('form') ?? '',
                    tag: args.tag,
                    style: context.text.titleMedium,
                  ),
                ),
                SpeakButton(text: collocation.s('form') ?? '', tag: args.tag),
              ],
            ),
            // The section's own body, shared with its page. A second
            // rendering written for treatment would drift from the first
            // within a content version or two.
            ...collocationBody(context, args, collocation),
          ],
        ),
      ),
    ],
  ];
}

/// The example with the word itself picked out, in its own direction.
///
/// Only an observed span reaches this — the reader has already proved the
/// surface still stands there on this phone — and the whole line keeps the
/// language's locale, because bolding three characters is no reason for
/// Japanese material to take Chinese glyph shapes.
Widget _highlighted(BuildContext context, SectionArgs args, WordExample example) {
  final style = context.text.bodyLarge;
  final start = example.start, length = example.length;
  if (start == null || length == null) {
    return Directed(example.text, tag: args.tag, style: style);
  }
  return Directionality(
    textDirection: directionOfTag(args.tag),
    child: Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: example.text.substring(0, start)),
          TextSpan(
            text: example.text.substring(start, start + length),
            style: style?.copyWith(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: example.text.substring(start + length)),
        ],
      ),
      locale: localeOfTag(args.tag),
    ),
  );
}
