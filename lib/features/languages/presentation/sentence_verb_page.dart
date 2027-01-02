import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/ids.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../application/behaviour_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/local_behaviour.dart';
import '../domain/record_access.dart';
import '../domain/sentence_verb_links.dart';
import '../domain/verb_check.dart';
import 'learn_widgets.dart';
import 'lesson_check_card.dart';
import 'section_common.dart';
import 'verbs_screen.dart';

/// From a sentence to the verb cell it proves, and back by the same door.
///
/// The page is pushed, never routed, and that choice is the return half of
/// the journey. The sentences screen stays mounted underneath with its
/// level chip, its search text and its scroll position exactly as the
/// learner left them, because Navigator keeps the route below alive; a
/// routed page would have had to carry the filter and the offset through
/// query parameters and restore them by hand, and hand restoration is
/// where a filter quietly becomes a different filter. Two sentences with
/// the same text and different meanings cannot merge here either: the
/// sentence travels as itself, by id, and nothing looks it up again by
/// its words.
///
/// The check is batch 2's, unchanged. `verbCheck` answers ready, missing
/// or none, and this page renders all three without inventing a fourth:
/// a cell a content update removed is explained with the table to read
/// and nothing recorded, a table whose forms do not differ enough is
/// reading alone, and a real question records its progress and schedule
/// in one transaction under one attempt identity. Looking a verb up is
/// not answering anything, so opening this page writes nothing at all.
///
/// The table stands before the question, as it does for a new verb in a
/// lesson. The learner has just read the surface in the sentence at the
/// top of this page, so hiding the table would not make the question a
/// test of memory; it would only make the page coy about the thing it
/// exists to show. The scheduled review later is where the answer is
/// hidden until the attempt, and the lesson player already owns that.
class SentenceVerbPage extends ConsumerStatefulWidget {
  const SentenceVerbPage({
    super.key,
    required this.args,
    required this.sentence,
    required this.link,
  });

  final SectionArgs args;
  final SentenceItem sentence;
  final SentenceVerbLink link;

  @override
  ConsumerState<SentenceVerbPage> createState() => _SentenceVerbPageState();
}

class _SentenceVerbPageState extends ConsumerState<SentenceVerbPage> {
  /// One identity for this visit's answer. The check card answers once,
  /// and the transaction refuses a second write under the same identity
  /// anyway; a fresh visit is a fresh attempt by right.
  final _attemptId = newId();

  late final _behaviour = ref.read(behaviourRepositoryProvider);

  void _count(BehaviourKind kind, String suffix) {
    // On-device aggregate only: opened, answered and returned are three
    // facts about the journey, and none of them names this sentence.
    unawaited(
      _behaviour.record('$_attemptId-$suffix', kind).catchError((Object _) {}),
    );
  }

  @override
  void initState() {
    super.initState();
    _count(BehaviourKind.verbJourneyOpened, 'open');
  }

  @override
  void dispose() {
    _count(BehaviourKind.verbJourneyReturned, 'back');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = widget.args;
    final link = widget.link;
    final entry = VerbIndexEntry(id: link.verbId, tier: link.tier);
    final table = ref.watch(
      verbTableProvider((code: args.contentCode, verbId: link.verbId, tierFile: entry.tierFile)),
    );
    return DetailPage(
      title: context.l10n.secVerbs,
      children: [
        _sentence(context),
        const SizedBox(height: Space.md),
        AsyncValueView<Rec?>(
          value: table,
          onRetry: () => ref.invalidate(
            verbTableProvider((code: args.contentCode, verbId: link.verbId, tierFile: entry.tierFile)),
          ),
          // A tier that is not on the phone and cannot come down, or a verb
          // a later version dropped from it, leaves the sentence standing
          // with its meaning. The link failing is not the sentence failing.
          data: (r) => r == null ? Text(context.l10n.learnNoResults) : _table(context, entry, r),
        ),
      ],
    );
  }

  Widget _sentence(BuildContext context) {
    final args = widget.args;
    final s = widget.sentence;
    final link = widget.link;
    final style = context.text.titleMedium;
    return DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: directionOfTag(args.tag),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: s.text.substring(0, link.start)),
                  TextSpan(
                    text: link.surface,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    ),
                  ),
                  TextSpan(text: s.text.substring(link.start + link.length)),
                ],
              ),
              key: const Key('learnSentenceVerbSource'),
              style: style,
            ),
          ),
          if (s.meaning case final m?) ...[
            const SizedBox(height: Space.xxs),
            Directed(
              m,
              tag: args.backTag,
              style: context.text.bodyMedium?.copyWith(color: context.lux.ink2),
            ),
          ],
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: SpeakButton(text: s.text, tag: args.tag),
          ),
        ],
      ),
    );
  }

  Widget _table(BuildContext context, VerbIndexEntry entry, Rec record) {
    final args = widget.args;
    final view = VerbTableView(
      args: args,
      entry: VerbIndexEntry(
        id: entry.id,
        tier: entry.tier,
        baseForm: record.s('base_form'),
        lemmaEn: record.s('lemma_en'),
      ),
      record: record,
      highlightFacet: widget.link.facet,
    );
    return switch (verbCheck(
      record,
      widget.link.facet,
      backCode: args.backCode,
      lang: args.tag,
    )) {
      VerbCheckMissing() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 20, color: context.lux.ink3),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: Text(
                    context.l10n.learnVerbCellMissing,
                    key: const Key('learnSentenceVerbCellMissing'),
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          view,
        ],
      ),
      VerbCheckNone() => view,
      VerbCheckReady(:final question) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          view,
          const SizedBox(height: Space.md),
          ChoiceCheck(
            key: const ValueKey('sentenceVerbCheck'),
            prompt: question.prompt,
            promptTag: args.tag,
            options: question.options,
            answer: question.answer,
            answerTag: args.tag,
            instruction: context.l10n.exerciseVerbForm,
            onAnswered: (ok) {
              _count(BehaviourKind.verbJourneyAnswered, 'answer');
              recordProgress(
              ref,
              args,
              ContentSection.verbs,
              widget.link.verbId,
              correct: ok ? 1 : 0,
              total: 1,
              srsRef: {
                'section': ContentSection.verbs.id,
                'item_id': widget.link.verbId,
                'facet': question.facet,
              },
                attemptId: _attemptId,
              );
            },
          ),
        ],
      ),
    };
  }
}
