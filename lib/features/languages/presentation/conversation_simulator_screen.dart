import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/conversation_simulator.dart';
import '../domain/record_access.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// Practising one downloaded dialogue by choosing what to say.
///
/// Everything on this page comes off the disk: the dialogue, the two
/// borrowed lines beside each answer, the key phrases at the end and
/// the situations offered next are all records of the same language's
/// conversations pack, loaded through `presentRecordsProvider`, which
/// answers null for a pack nobody downloaded. No network is asked, so
/// a learner offline practises exactly what a learner online does,
/// and a language whose pack is absent says so by name instead of
/// falling back to another language's material.
///
/// The page adds no localization keys. Its furniture is the practice
/// title, progress, score, retry and key-phrase strings the app
/// already carries in its 71 complete locales, with the ten regional
/// locales inheriting as they do everywhere else; the dialogue itself
/// is content, in the language being learned, laid out in that
/// language's own direction.
class ConversationSimulatorScreen extends ConsumerStatefulWidget {
  const ConversationSimulatorScreen({super.key, required this.args, required this.record});

  final SectionArgs args;
  final Rec record;

  @override
  ConsumerState<ConversationSimulatorScreen> createState() =>
      _ConversationSimulatorScreenState();
}

class _ConversationSimulatorScreenState
    extends ConsumerState<ConversationSimulatorScreen> {
  ConversationSim? _sim;
  List<Rec> _pack = const [];
  var _built = false;
  var _repairing = false;
  var _recorded = false;

  void _choose(String text) {
    final sim = _sim;
    if (sim == null) return;
    final branch = sim.choose(text);
    setState(() => _repairing = branch == SimBranch.repair);
    if (branch == SimBranch.complete && !_recorded) {
      _recorded = true;
      // A finished conversation is a graded exposure, so it schedules
      // like one: first-try answers over the turns the learner owned.
      recordProgress(
        ref,
        widget.args,
        ContentSection.conversations,
        sim.dialogueId,
        correct: sim.firstTry,
        total: sim.total,
        data: {'sim_branches': sim.branches},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final args = widget.args;
    final records = ref.watch(
      presentRecordsProvider((code: args.contentCode, file: 'conversations')),
    );
    if (!_built && records.hasValue) {
      _built = true;
      _pack = records.value ?? const [];
      _sim = _pack.isEmpty ? null : ConversationSim.build(widget.record, _pack);
    }
    final sim = _sim;
    return DetailPage(
      title: widget.record.s('title') ?? l10n.secConversations,
      children: [
        if (records.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (_pack.isEmpty)
          Text(
            l10n.learnSectionEmpty(
              AppLocales.byTag(args.tag)?.nativeName ?? args.tag,
            ),
            style: context.text.bodyMedium,
          )
        else if (sim == null)
          Text(l10n.learnNoResults, style: context.text.bodyMedium)
        else ...[
          Text(
            l10n.learnProgressCount(sim.answered, sim.total),
            style: context.text.labelMedium?.copyWith(color: context.lux.ink3),
          ),
          const SizedBox(height: Space.md),
          for (final line in sim.seen) _bubble(context, line),
          if (!sim.done) ...[
            if (_repairing) ...[
              Text(l10n.actionRetry, style: context.text.titleSmall),
              if (sim.repairHint case final hint?)
                Directed(hint, tag: args.tag, style: context.text.bodyMedium),
              const SizedBox(height: Space.sm),
            ],
            for (final (i, choice) in sim.choices.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: OutlinedButton(
                  key: Key('simChoice_$i'),
                  onPressed: () => _choose(choice),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Directed(choice, tag: args.tag),
                  ),
                ),
              ),
          ] else ...[
            const SizedBox(height: Space.md),
            Text(
              l10n.learnScore(sim.firstTry, sim.total),
              style: context.text.titleMedium,
            ),
            if (sim.keyExpressions.isNotEmpty) ...[
              DetailHeading(l10n.learnKeyPhrases),
              for (final (i, phrase) in sim.keyExpressions.indexed)
                MaterialTile(
                  key: Key('simKeyPhrase_$i'),
                  text: phrase,
                  tag: args.tag,
                  trailing: [
                    RecordActions(
                      args: args,
                      section: ContentSection.conversations,
                      itemId: '${sim.dialogueId}#k$i',
                      front: phrase,
                      back: widget.record.s('title') ?? '',
                      backTextTag: args.tag,
                    ),
                  ],
                ),
            ],
            for (final next in ConversationSim.nextSituations(widget.record, _pack))
              Padding(
                padding: const EdgeInsets.only(top: Space.sm),
                child: OutlinedButton(
                  key: Key('simNext_${next.s('dialogue_id')}'),
                  onPressed: () => openDetail(
                    context,
                    ConversationSimulatorScreen(args: args, record: next),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Directed(next.s('title') ?? '', tag: args.tag),
                  ),
                ),
              ),
            const SizedBox(height: Space.md),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.actionDone),
            ),
          ],
        ],
      ],
    );
  }

  Widget _bubble(BuildContext context, SimLine line) {
    final args = widget.args;
    return Directionality(
      textDirection: directionOfTag(args.tag),
      child: Align(
        alignment: line.mine
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.centerEnd,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: DetailCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Directed(
                  line.label,
                  tag: args.tag,
                  style: context.text.labelMedium?.copyWith(color: context.lux.ink3),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Directed(line.text, tag: args.tag)),
                    SpeakButton(text: line.text, tag: args.tag),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
