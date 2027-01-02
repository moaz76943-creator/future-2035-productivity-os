import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/speech/tts_service.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/learn_providers.dart';
import '../domain/answer_scoring.dart';
import '../domain/code_labels.dart';
import '../domain/content_manifest.dart';
import '../domain/listening_deep.dart';
import '../domain/record_access.dart';
import 'dialogue_listening.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// Dictation and dialogue listening. Letters moved to letters_screen.dart
/// when both grew past one file's worth of reading.
///
/// Listening exists only where the phone can actually speak the language.
/// Four of the 81 have no documented voice at all and any phone may lack
/// more, so the screen asks the engine and says so plainly instead of
/// playing Cebuano in a Filipino voice and calling it listening practice.
class ListeningScreen extends ConsumerWidget {
  const ListeningScreen({super.key, required this.contentCode, required this.backTag});

  final String contentCode;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = SectionArgs(contentCode, backTag);
    final voice = ref.watch(voiceAvailableProvider(args.tag));
    // The deep pool: every downloaded sentence becomes dictation, gap
    // variants overlaid. No sentences pack, no change from before.
    final listening = ref.watch(
      sectionRecordsProvider((code: contentCode, file: 'listening')),
    );
    final sentences = ref.watch(
      presentRecordsProvider((code: contentCode, file: 'sentences')),
    );
    final pool = listening.value == null || sentences.isLoading
        ? null
        : deriveListeningPool(
            contentCode: contentCode,
            sentences: sentences.value ?? const [],
            listening: listening.value!,
          );
    final counts = pool == null ? null : dictationLevelCounts(pool);
    final fmt = context.fmt;
    return voice.when(
      loading: () => ModuleScaffold(
        title: context.l10n.secListening,
        hue: ModuleHue.flashcards,
        slivers: const [SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))],
      ),
      error: (_, _) => _noVoice(context, args),
      data: (has) => has
          ? SectionList(
              args: args,
              section: ContentSection.listening,
              title: context.l10n.secListening,
              recordsOverride: pool,
              levelOf: (r) => r.s('level'),
              searchText: (r) => '${r.s('topic') ?? ''} ${r.s('title') ?? ''}',
              groupOf: (r) => r.s('mode') == 'dialogue_listening'
                  ? context.l10n.secConversations
                  : codeLabel('topic', r.s('topic'), args.backCode),
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.learnDictationHint),
                  if (counts != null) ...[
                    const SizedBox(height: Space.xs),
                    // The ladder's size, level by level.
                    Text(
                      [
                        for (final l in dictationLevels)
                          '$l ${fmt.number(counts[l] ?? 0)}',
                      ].join(' · '),
                      key: const Key('learnDictationLevels'),
                      style: context.text.labelLarge,
                    ),
                  ],
                ],
              ),
              tile: (c, ref, r) => MaterialTile(
                key: Key('learnDictation_${r.s('item_id')}'),
                // The sentence is the answer, so the row cannot show it. A
                // dialogue has a title, which is not the answer to anything.
                text: r.s('title') ?? c.l10n.learnDictationHint,
                tag: r.s('title') == null ? args.backTag : args.tag,
                caption: codeCaption([
                  r.s('level'),
                  codeLabel('topic', r.s('topic'), args.backCode),
                ]),
                trailing: const [Icon(Icons.headphones_rounded)],
                onTap: () => openDetail(
                  c,
                  DetailPage(
                    title: r.s('mode') == 'dialogue_listening'
                        ? r.s('title') ?? c.l10n.secListening
                        : c.l10n.secListening,
                    children: [
                      r.s('mode') == 'dialogue_listening'
                          ? DialogueListeningBody(args: args, record: r, popOnDone: true)
                          : DictationBody(args: args, record: r),
                    ],
                  ),
                ),
              ),
            )
          : _noVoice(context, args),
    );
  }

  Widget _noVoice(BuildContext context, SectionArgs args) => ModuleScaffold(
    title: context.l10n.secListening,
    hue: ModuleHue.flashcards,
    slivers: [
      SliverToBoxAdapter(
        child: DetailCard(
          child: Text(
            context.l10n.learnNoVoice(AppLocales.byTag(args.tag)?.nativeName ?? args.tag),
          ),
        ),
      ),
    ],
  );
}

/// Dictation itself, shared by its page and the lesson player. The typed
/// answer records itself here, against the sentence the pack names in
/// `srs_ref`; [onGraded] only reports that it did.
class DictationBody extends ConsumerStatefulWidget {
  const DictationBody({super.key, required this.args, required this.record, this.onGraded});

  final SectionArgs args;
  final Rec record;
  final void Function(bool correct)? onGraded;

  @override
  ConsumerState<DictationBody> createState() => _DictationBodyState();
}

class _DictationBodyState extends ConsumerState<DictationBody> {
  final _typed = TextEditingController();
  bool? _ok;
  var _gap = false;
  var _heard = false;
  var _playing = false;
  var _voiceFailed = false;

  /// Whole hearings so far against the level's budget. Past it the
  /// exercise is practice: checked and shown, never recorded.
  var _plays = 0;
  int get _budget =>
      dictationReplayBudget[widget.record.s('level')] ??
      widget.record.i('replays') ??
      3;
  bool get _practice => _plays > _budget;

  // Taken while the widget is alive: ref itself is unsafe in dispose,
  // and the stop below is the one call that has to happen there.
  late final TtsService _tts;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(ttsServiceProvider);
    // A1/A2 start from the gap scaffold; B1/B2 from the whole sentence.
    _gap =
        widget.record.nested('gap_variant') != null &&
        dictationStartsWithGap(widget.record.s('level'));
  }

  @override
  void dispose() {
    // Leaving mid-sentence used to leave the sentence speaking over
    // the next screen; the dialogue beside this file already stops.
    unawaited(_tts.stop());
    _typed.dispose();
    super.dispose();
  }

  String get _text => widget.record.s('speak_text') ?? '';

  Future<void> _play(double rate) async {
    if (_playing) return;
    setState(() => _playing = true);
    // speakFairly, not the engine directly: the lesson player reaches
    // this body without the listening page's voice gate, so a wrong
    // accent or script must be refused here, where the grade is.
    // awaitDone, because ok used to mean queued, not heard: an
    // utterance that then errored or was cut short still unlocked
    // grading for a sentence nobody had finished speaking to them.
    final result = await speakFairly(ref, _text, tag: widget.args.tag, rate: rate, awaitDone: true);
    if (!mounted) return;
    setState(() {
      _playing = false;
      // Playback that worked is a fact the grading below depends on,
      // and so is playback that did not. The dialogue beside this file
      // already refuses to unlock its question on half a dialogue;
      // dictation graded whatever was typed, heard or not, so a missing
      // engine wrote a wrong answer and a schedule into the learner's
      // record for a sentence nobody had spoken to them. A stopped
      // utterance is neither: nothing failed, nothing was heard whole,
      // and play simply stays available.
      if (result == TtsResult.ok) {
        _heard = true;
        _voiceFailed = false;
        // Only a whole hearing counts against the budget. A stopped or
        // refused utterance was not heard, so it spends nothing.
        _plays++;
      } else if (!_heard &&
          (result == TtsResult.unavailable || result == TtsResult.languageUnavailable)) {
        _voiceFailed = true;
      }
    });
  }

  // A final full stop is not something anyone hears, and neither is an
  // Arabic vowel mark the content happened to write, so dictation grades
  // by the shared rule the content tools already used. The words
  // themselves still have to be the words.

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gap = widget.record.nested('gap_variant');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.learnDictationHint),
        const SizedBox(height: Space.md),
        // Wrap, as the dialogue already does: three labelled buttons in
        // a Row overflow a 320-pixel phone long before the text doubles,
        // and German labels get there sooner than English ones.
        Wrap(
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            FilledButton.icon(
              key: const Key('learnDictationPlay'),
              onPressed: _playing ? null : () => unawaited(_play(1)),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.learnPlayAudio),
            ),
            OutlinedButton.icon(
              key: const Key('learnDictationReplay'),
              onPressed: _playing ? null : () => unawaited(_play(1)),
              icon: const Icon(Icons.replay_rounded),
              label: Text(l10n.learnPlayAgain),
            ),
            OutlinedButton(
              key: const Key('learnDictationSlow'),
              onPressed: _playing ? null : () => unawaited(_play(0.75)),
              child: Text(l10n.learnSlowPlayback),
            ),
            // Hearings used against the level's budget.
            Chip(
              key: const Key('learnDictationBudget'),
              avatar: const Icon(Icons.headphones_rounded, size: 18),
              label: Text('${context.fmt.number(_plays)}/${context.fmt.number(_budget)}'),
            ),
          ],
        ),
        if (_voiceFailed) ...[
          const SizedBox(height: Space.md),
          // In the page, not in a snackbar that leaves: the learner is
          // looking at a disabled button and is owed the reason for as
          // long as the reason lasts. Play stays live, because a voice
          // installed in the settings should not need a restart here.
          DetailCard(
            child: Text(
              l10n.learnNoVoice(AppLocales.byTag(widget.args.tag)?.nativeName ?? widget.args.tag),
              key: const Key('learnDictationNoVoice'),
            ),
          ),
        ],
        if (gap != null) ...[
          const SizedBox(height: Space.md),
          SwitchListTile(
            // Gap mode shows the sentence with one content word hidden; the
            // generator never hides a function word, because guessing that
            // from context does not test hearing.
            title: Directed(gap.s('shown') ?? '', tag: widget.args.tag),
            value: _gap,
            onChanged: _ok == null ? (v) => setState(() => _gap = v) : null,
          ),
        ],
        const SizedBox(height: Space.md),
        Directionality(
          textDirection: directionOfTag(widget.args.tag),
          child: TextField(
            key: const Key('learnDictationField'),
            controller: _typed,
            enabled: _ok == null,
            minLines: 2,
            maxLines: 4,
          ),
        ),
        const SizedBox(height: Space.md),
        if (_ok == null)
          FilledButton(
            key: const Key('learnDictationDone'),
            // Nothing is graded until the sentence has actually been
            // spoken once. Skipping stays the lesson player's door, and
            // it records no failure either.
            onPressed: !_heard
                ? null
                : () {
                    if (_typed.text.trim().isEmpty) return; // unanswered, not wrong
                    final want = _gap ? gap?.s('answer') ?? _text : _text;
                    final ok = answerMatches(want, _typed.text, lang: widget.args.tag);
                    setState(() => _ok = ok);
                    recordProgress(
                      ref,
                      widget.args,
                      ContentSection.listening,
                      widget.record.s('item_id') ?? '',
                      correct: ok ? 1 : 0,
                      // Past the replay budget this was practice: the
                      // answer is checked and shown, but total 0
                      // records no grade and moves no schedule.
                      total: _practice ? 0 : 1,
                      srsRef: widget.record.nested('srs_ref'),
                    );
                    widget.onGraded?.call(ok);
                  },
            child: Text(l10n.actionDone),
          )
        else
          DetailCard(
            child: Row(
              children: [
                Icon(
                  _ok! ? Icons.check_rounded : Icons.close_rounded,
                  color: _ok! ? context.lux.success : context.lux.danger,
                ),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Directed(_text, tag: widget.args.tag),
                      const SizedBox(height: Space.xs),
                      // Word by word: missed words in danger colour.
                      // No score number; the words are the feedback.
                      Directionality(
                        textDirection: directionOfTag(widget.args.tag),
                        child: Wrap(
                          key: const Key('learnDictationWords'),
                          spacing: Space.xxs,
                          runSpacing: Space.xxs,
                          children: [
                            for (final w in dictationWords(
                              _gap ? gap?.s('answer') ?? _text : _text,
                              _typed.text,
                              lang: widget.args.tag,
                            ))
                              Chip(
                                label: Text(
                                  w.word,
                                  style: TextStyle(
                                    color: w.caught ? null : context.lux.danger,
                                  ),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SpeakButton(text: _text, tag: widget.args.tag, slow: true),
              ],
            ),
          ),
      ],
    );
  }
}
