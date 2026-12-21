import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/speech/tts_service.dart';
import '../domain/content_manifest.dart';
import '../domain/language_codes.dart';
import '../domain/record_access.dart';
import '../domain/who_said_it.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// A whole dialogue, heard before it is read, and one fair question.
///
/// A tenth of the listening pack is this mode, and it carries no
/// `speak_text` at all, so the dictation page would have played silence for
/// every one of them. Turns play one after another with the engine asked to
/// wait.
///
/// Where the builder found a turn whose content identifies its speaker, the
/// body grades who said it. The order is the fairness, not decoration: the
/// phone speaks both people in one voice, so the learner hears the whole
/// dialogue first, then hears that one turn again and chooses between the
/// two named people. The transcript stays hidden until the answer, because
/// printed beside the question it would be the answer. A dialogue with no
/// fair turn — two friends who could swap lines, a conversation of
/// courtesies — stays plain listening with the transcript on request, and
/// nothing is scheduled for it.
class DialogueListeningBody extends ConsumerStatefulWidget {
  const DialogueListeningBody({
    super.key,
    required this.args,
    required this.record,
    this.popOnDone = false,
    this.onGraded,
  });

  final SectionArgs args;
  final Rec record;

  /// True on its own page. Inside the lesson player the player owns the
  /// way onwards, so this body shows no button that would pop the lesson.
  final bool popOnDone;

  /// Reports the one graded answer. The recording already happened here,
  /// against the conversation the pack names in `srs_ref`.
  final void Function(bool correct)? onGraded;

  @override
  ConsumerState<DialogueListeningBody> createState() =>
      _DialogueListeningBodyState();
}

class _DialogueListeningBodyState extends ConsumerState<DialogueListeningBody> {
  var _shown = false;
  var _playing = false;
  var _heard = false;
  var _lineHeard = false;
  String? _picked;

  // Taken while the widget is alive: ref itself is unsafe in dispose,
  // and the stop below is the one call that has to happen there.
  late final TtsService _tts;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(ttsServiceProvider);
  }

  @override
  void dispose() {
    // The loop only checks mounted between turns; without this the current
    // turn kept speaking after the learner left the page.
    unawaited(_tts.stop());
    super.dispose();
  }

  void _noVoice() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.l10n.learnNoVoice(
            AppLocales.byTag(widget.args.tag)?.nativeName ?? widget.args.tag,
          ),
        ),
      ),
    );
  }

  Future<void> _play(double rate) async {
    if (_playing) return;
    setState(() => _playing = true);
    final tts = ref.read(ttsServiceProvider);
    final tag = codesForTag(widget.args.tag).speech;
    var whole = true;
    for (final turn in widget.record.maps('turns')) {
      if (!mounted) return;
      final result = await tts.speak(
        turn.s('speak_text') ?? '',
        languageTag: tag,
        rate: rate,
        awaitDone: true,
      );
      if (result != TtsResult.ok && result != TtsResult.empty) {
        whole = false;
        break;
      }
    }
    if (!mounted) return;
    setState(() {
      _playing = false;
      // Half a dialogue does not unlock the question. The learner can
      // play it again, and a lesson can always be skipped.
      if (whole) _heard = true;
    });
    if (!whole) _noVoice();
  }

  Future<void> _playLine(WhoSaidIt q, double rate) async {
    if (_playing) return;
    setState(() => _playing = true);
    final result = await ref
        .read(ttsServiceProvider)
        .speak(
          q.text,
          languageTag: codesForTag(widget.args.tag).speech,
          rate: rate,
          awaitDone: true,
        );
    if (!mounted) return;
    setState(() {
      _playing = false;
      if (result == TtsResult.ok) _lineHeard = true;
    });
    if (result != TtsResult.ok && result != TtsResult.empty) _noVoice();
  }

  void _pick(WhoSaidIt q, String key) {
    if (_picked != null) return;
    final ok = key == q.answerKey;
    setState(() {
      _picked = key;
      _shown = true;
    });
    // Exactly once, and the schedule belongs to the conversation itself:
    // a wrong answer brings this dialogue back, not a line of it.
    recordProgress(
      ref,
      widget.args,
      ContentSection.listening,
      widget.record.s('item_id') ?? '',
      correct: ok ? 1 : 0,
      total: 1,
      srsRef: switch (widget.record['srs_ref']) {
        final Map<dynamic, dynamic> m => m.cast<String, dynamic>(),
        _ => null,
      },
    );
    widget.onGraded?.call(ok);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final q = whoSaidIt(widget.record);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (q != null) ...[
          Text(l10n.learnWhoSaidItHint),
          const SizedBox(height: Space.md),
        ],
        Wrap(
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            FilledButton.icon(
              key: const Key('learnDialoguePlay'),
              onPressed: _playing ? null : () => unawaited(_play(1)),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.learnPlayAudio),
            ),
            OutlinedButton(
              onPressed: _playing ? null : () => unawaited(_play(0.75)),
              child: Text(l10n.learnSlowPlayback),
            ),
          ],
        ),
        const SizedBox(height: Space.md),
        if (q != null && _heard) _question(context, q),
        if (q == null && !_shown)
          OutlinedButton(
            key: const Key('learnDialogueShowText'),
            onPressed: () => setState(() => _shown = true),
            child: Text(l10n.studyShowText),
          ),
        if (_shown) ...[
          const SizedBox(height: Space.md),
          ..._transcript(context),
          if (widget.popOnDone) ...[
            const SizedBox(height: Space.md),
            FilledButton(
              key: const Key('learnDialogueDone'),
              onPressed: () {
                // A graded answer already recorded itself; recording the
                // page again would count one dialogue twice.
                if (_picked == null) {
                  recordProgress(
                    ref,
                    widget.args,
                    ContentSection.listening,
                    widget.record.s('item_id') ?? '',
                  );
                }
                Navigator.of(context).pop();
              },
              child: Text(l10n.actionDone),
            ),
          ],
        ],
      ],
    );
  }

  Widget _question(BuildContext context, WhoSaidIt q) {
    final l10n = context.l10n;
    final picked = _picked;
    return DetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.learnWhoSaidIt, style: context.text.titleMedium),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              FilledButton.icon(
                key: const Key('learnWhoSaidItPlay'),
                onPressed: _playing ? null : () => unawaited(_playLine(q, 1)),
                icon: const Icon(Icons.replay_rounded),
                label: Text(l10n.learnPlayLine),
              ),
              OutlinedButton(
                onPressed: _playing
                    ? null
                    : () => unawaited(_playLine(q, 0.75)),
                child: Text(l10n.learnSlowPlayback),
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          for (final (i, option) in q.options.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xxs),
              child: OutlinedButton(
                key: Key('learnWhoSaidItOption_$i'),
                // Colour is never the only signal: the icon says it too,
                // the same rule every other check here follows.
                style: picked == null
                    ? null
                    : OutlinedButton.styleFrom(
                        foregroundColor: option.key == q.answerKey
                            ? context.lux.success
                            : option.key == picked
                            ? context.lux.danger
                            : context.lux.ink3,
                      ),
                // Nobody can answer about a line they have not been given.
                onPressed: picked == null && _lineHeard && !_playing
                    ? () => _pick(q, option.key)
                    : null,
                child: Row(
                  children: [
                    if (picked != null &&
                        (option.key == q.answerKey ||
                            option.key == picked)) ...[
                      Icon(
                        option.key == q.answerKey
                            ? Icons.check_rounded
                            : Icons.close_rounded,
                        size: 18,
                      ),
                      const SizedBox(width: Space.xs),
                    ],
                    Expanded(
                      child: Directed(option.label, tag: widget.args.tag),
                    ),
                  ],
                ),
              ),
            ),
          if (picked != null) ...[
            const SizedBox(height: Space.sm),
            Text(
              picked == q.answerKey ? l10n.studyCorrect : l10n.studyWrong,
              style: context.text.titleSmall,
            ),
            const SizedBox(height: Space.xs),
            // The line in print at last, under its speaker's name, so the
            // correction teaches the words and not only the verdict.
            Directed(
              q.answerLabel,
              tag: widget.args.tag,
              style: context.text.labelMedium?.copyWith(
                color: context.lux.ink3,
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Directed(q.text, tag: widget.args.tag)),
                SpeakButton(text: q.text, tag: widget.args.tag, slow: true),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _transcript(BuildContext context) {
    final turns = widget.record.maps('turns');
    final roles = {
      for (final r in widget.record.maps('roles')) r.s('key'): r.s('label'),
    };
    final first = turns.firstOrNull?.s('speaker');
    return [
      for (final turn in turns)
        Directionality(
          // AlignmentDirectional alone follows the interface, so an
          // Arabic dialogue in a German interface started from the left.
          textDirection: directionOfTag(widget.args.tag),
          child: Align(
            alignment: turn.s('speaker') == first
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: DetailCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The phone speaks both sides in one voice, so the
                    // label is who is talking; the a/b key never shows.
                    // A pack built before roles shipped shows no label
                    // rather than a letter.
                    if (roles[turn.s('speaker')] case final role?)
                      Directed(
                        role,
                        tag: widget.args.tag,
                        style: context.text.labelMedium?.copyWith(
                          color: context.lux.ink3,
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Directed(
                            turn.s('speak_text') ?? '',
                            tag: widget.args.tag,
                          ),
                        ),
                        SpeakButton(
                          text: turn.s('speak_text') ?? '',
                          tag: widget.args.tag,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ];
  }
}
