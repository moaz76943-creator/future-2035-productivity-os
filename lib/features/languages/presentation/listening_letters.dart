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
import '../domain/code_labels.dart';
import '../domain/content_manifest.dart';
import '../domain/language_codes.dart';
import '../domain/record_access.dart';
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
              levelOf: (r) => r.s('level'),
              searchText: (r) => '${r.s('topic') ?? ''} ${r.s('title') ?? ''}',
              groupOf: (r) => r.s('mode') == 'dialogue_listening'
                  ? context.l10n.secConversations
                  : codeLabel('topic', r.s('topic'), args.backCode),
              header: Text(context.l10n.learnDictationHint),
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
            context.l10n.learnNoVoice(
              AppLocales.byTag(args.tag)?.nativeName ?? args.tag,
            ),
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

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  String get _text => widget.record.s('speak_text') ?? '';

  Future<void> _play(double rate) async {
    final result = await ref
        .read(ttsServiceProvider)
        .speak(_text, languageTag: codesForTag(widget.args.tag).speech, rate: rate);
    if (!mounted || result == TtsResult.ok) return;
    // The engine said it had the language and then would not speak it.
    // Say that, rather than leaving a button that does nothing.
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

  /// Case and spacing are not listening. Punctuation stays, because where a
  /// sentence ends is something you hear.
  static String _norm(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gap = widget.record.nested('gap_variant');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.learnDictationHint),
        const SizedBox(height: Space.md),
        Row(
          children: [
            FilledButton.icon(
              key: const Key('learnDictationPlay'),
              onPressed: () => unawaited(_play(1)),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.learnPlayAudio),
            ),
            const SizedBox(width: Space.xs),
            OutlinedButton.icon(
              onPressed: () => unawaited(_play(1)),
              icon: const Icon(Icons.replay_rounded),
              label: Text(l10n.learnPlayAgain),
            ),
            const SizedBox(width: Space.xs),
            OutlinedButton(
              onPressed: () => unawaited(_play(0.75)),
              child: Text(l10n.learnSlowPlayback),
            ),
          ],
        ),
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
            onPressed: () {
              if (_typed.text.trim().isEmpty) return; // unanswered, not wrong
              final want = _gap ? gap?.s('answer') ?? _text : _text;
              final ok = _norm(_typed.text) == _norm(want);
              setState(() => _ok = ok);
              recordProgress(
                ref,
                widget.args,
                ContentSection.listening,
                widget.record.s('item_id') ?? '',
                correct: ok ? 1 : 0,
                total: 1,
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
                Expanded(child: Directed(_text, tag: widget.args.tag)),
                SpeakButton(text: _text, tag: widget.args.tag, slow: true),
              ],
            ),
          ),
      ],
    );
  }
}

/// A whole dialogue, heard before it is read.
///
/// A tenth of the listening pack is this mode, and it carries no
/// `speak_text` at all, so the dictation page would have played silence for
/// every one of them. Turns play one after another with the engine asked to
/// wait, the transcript stays hidden until the learner asks for it, and
/// nothing is scheduled: there is no graded answer here, and the data's
/// suggested tasks (dictate a turn, order the turns) are not built yet.
/// Marking it done is progress, not a review.
class DialogueListeningBody extends ConsumerStatefulWidget {
  const DialogueListeningBody({
    super.key,
    required this.args,
    required this.record,
    this.popOnDone = false,
  });

  final SectionArgs args;
  final Rec record;

  /// True on its own page. Inside the lesson player the player owns the
  /// way onwards, so this body shows no button that would pop the lesson.
  final bool popOnDone;

  @override
  ConsumerState<DialogueListeningBody> createState() => _DialogueListeningBodyState();
}

class _DialogueListeningBodyState extends ConsumerState<DialogueListeningBody> {
  var _shown = false;
  var _playing = false;

  @override
  void dispose() {
    // The loop only checks mounted between turns; without this the current
    // turn kept speaking after the learner left the page.
    unawaited(ref.read(ttsServiceProvider).stop());
    super.dispose();
  }

  Future<void> _play(double rate) async {
    if (_playing) return;
    setState(() => _playing = true);
    final tts = ref.read(ttsServiceProvider);
    final tag = codesForTag(widget.args.tag).speech;
    for (final turn in widget.record.maps('turns')) {
      if (!mounted) return;
      final result = await tts.speak(
        turn.s('speak_text') ?? '',
        languageTag: tag,
        rate: rate,
        awaitDone: true,
      );
      if (result != TtsResult.ok && result != TtsResult.empty) break;
    }
    if (mounted) setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final turns = widget.record.maps('turns');
    final first = turns.firstOrNull?.s('speaker');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            FilledButton.icon(
              key: const Key('learnDialoguePlay'),
              onPressed: _playing ? null : () => unawaited(_play(1)),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.learnPlayAudio),
            ),
            const SizedBox(width: Space.xs),
            OutlinedButton(
              onPressed: _playing ? null : () => unawaited(_play(0.75)),
              child: Text(l10n.learnSlowPlayback),
            ),
          ],
        ),
        const SizedBox(height: Space.md),
        if (!_shown)
          OutlinedButton(
            key: const Key('learnDialogueShowText'),
            onPressed: () => setState(() => _shown = true),
            child: Text(l10n.studyShowText),
          )
        else ...[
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
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Directed(turn.s('speak_text') ?? '', tag: widget.args.tag)),
                      SpeakButton(text: turn.s('speak_text') ?? '', tag: widget.args.tag),
                    ],
                  ),
                ),
              ),
            ),
            ),
          if (widget.popOnDone) ...[
            const SizedBox(height: Space.md),
            FilledButton(
              onPressed: () {
                recordProgress(
                  ref,
                  widget.args,
                  ContentSection.listening,
                  widget.record.s('item_id') ?? '',
                );
                Navigator.of(context).pop();
              },
              child: Text(l10n.actionDone),
            ),
          ],
        ],
      ],
    );
  }
}

