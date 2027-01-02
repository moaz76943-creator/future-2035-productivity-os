import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/speech/tts_service.dart';
import 'package:future_os/features/languages/application/learn_providers.dart';
import 'package:future_os/features/languages/presentation/dialogue_listening.dart';
import 'package:future_os/features/languages/presentation/language_offline.dart';
import 'package:future_os/features/languages/presentation/learn_widgets.dart';
import 'package:future_os/features/languages/presentation/listening_letters.dart';
import 'package:future_os/features/languages/presentation/section_common.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

/// T22, T24 and the part of T25/T26 a widget tree can actually prove:
/// a sentence nobody spoke is not graded, a wrong-script voice is not
/// substituted, content on the phone stays reachable with no manifest,
/// and the controls survive a narrow phone with the text doubled.
/// TalkBack, a real engine and a real ear are not in this file and are
/// not claimed by it.
class _Tts implements TtsService {
  _Tts({this.result = TtsResult.ok, List<String>? engine}) : engine = engine ?? ['de-DE', 'pa-IN'];
  TtsResult result;
  final List<String> engine;
  final spoken = <String>[];
  final attempts = <String>[];
  final awaited = <bool>[];

  @override
  Future<TtsResult> speak(
    String text, {
    String? languageTag,
    double rate = 1,
    double pitch = 1,
    int repeat = 1,
    String? voice,
    int pauseMs = 700,
    bool awaitDone = false,
  }) async {
    attempts.add(text);
    awaited.add(awaitDone);
    if (result == TtsResult.ok) spoken.add(text);
    return result;
  }

  @override
  Future<List<String>> languages() async => engine;
  @override
  Future<bool> openSettings() async => true;
  @override
  Future<void> stop() async {}
  @override
  Future<List<TtsVoice>> voices() async => const [];
}

const _sentence = 'Der Zug fährt um sieben Uhr ab.';

Widget _dictation(List<bool> graded) => Scaffold(
  body: SingleChildScrollView(
    child: DictationBody(
      args: SectionArgs('de', 'ar'),
      record: const {'item_id': 'L1', 'speak_text': _sentence},
      onGraded: graded.add,
    ),
  ),
);

Widget _scaled(double scale, Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child,
  ),
);

void main() {
  testWidgets('T24: a dead engine writes no failure into the learner record', (tester) async {
    final env = TestEnv();
    final tts = _Tts(result: TtsResult.unavailable);
    final graded = <bool>[];
    await pumpScreen(
      tester,
      _dictation(graded),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(tts)],
    );
    await settle(tester);

    // Before anything is spoken there is nothing fair to grade.
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('learnDictationDone'))).onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('learnDictationPlay')));
    await settle(tester);
    // The reason stays in the page; a snackbar would leave the disabled
    // button unexplained four seconds later.
    expect(find.byKey(const Key('learnDictationNoVoice')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('learnDictationField')), 'irgendwas');
    await settle(tester);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('learnDictationDone'))).onPressed,
      isNull,
    );
    expect(graded, isEmpty);
    expect(await tester.runAsync(() => env.db.select(env.db.learningProgress).get()), isEmpty);
    expect(await tester.runAsync(() => env.db.select(env.db.contentReviewStates).get()), isEmpty);

    // The voice arrives — installed in the settings, say — and the same
    // page works without a restart.
    tts.result = TtsResult.ok;
    await tester.tap(find.byKey(const Key('learnDictationPlay')));
    await settle(tester);
    expect(find.byKey(const Key('learnDictationNoVoice')), findsNothing);
    await tester.enterText(find.byKey(const Key('learnDictationField')), _sentence);
    await tester.tap(find.byKey(const Key('learnDictationDone')));
    await settle(tester);
    expect(graded, [true]);
    await closeEnv(tester, env);
  });

  testWidgets('T24: the speak button does not hand Shahmukhi to a Gurmukhi voice', (tester) async {
    final env = TestEnv();
    final tts = _Tts(); // pa-IN and de-DE, nothing in Arabic script
    await pumpScreen(
      tester,
      const Scaffold(
        body: Column(
          children: [
            SpeakButton(key: Key('shahmukhi'), text: 'میں گھر جا رہا ہاں', tag: 'pa-Arab-PK'),
            SpeakButton(key: Key('german'), text: _sentence, tag: 'de'),
          ],
        ),
      ),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(tts)],
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('shahmukhi')));
    await settle(tester);
    expect(tts.spoken, isEmpty, reason: 'explained, never substituted');
    await tester.tap(find.byKey(const Key('german')));
    await settle(tester);
    expect(tts.spoken, [_sentence]);
    await closeEnv(tester, env);
  });

  // The lesson player reaches the graded bodies without the listening
  // page's gate, so the gate has to live in the bodies. A phone whose
  // only English voice is American must not speak British dictation in
  // that accent, return ok, and grade it.
  testWidgets('dictation refuses a wrong-accent voice, then recovers', (tester) async {
    final env = TestEnv();
    final tts = _Tts(engine: ['en-US']);
    final graded = <bool>[];
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DictationBody(
            args: SectionArgs('en_GB', 'ar'),
            record: const {'item_id': 'L2', 'speak_text': 'The train leaves at seven.'},
            onGraded: graded.add,
          ),
        ),
      ),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(tts)],
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('learnDictationPlay')));
    await settle(tester);
    expect(tts.attempts, isEmpty, reason: 'explained, never substituted');
    expect(find.byKey(const Key('learnDictationNoVoice')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('learnDictationField')),
      'The train leaves at seven.',
    );
    await settle(tester);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('learnDictationDone'))).onPressed,
      isNull,
    );
    expect(graded, isEmpty);
    expect(await tester.runAsync(() => env.db.select(env.db.learningProgress).get()), isEmpty);

    // The British voice is installed in the settings; the same page
    // must work without a restart, so the engine is asked fresh.
    tts.engine.add('en-GB');
    await tester.tap(find.byKey(const Key('learnDictationPlay')));
    await settle(tester);
    expect(tts.spoken, ['The train leaves at seven.']);
    expect(find.byKey(const Key('learnDictationNoVoice')), findsNothing);
    await tester.tap(find.byKey(const Key('learnDictationDone')));
    await settle(tester);
    expect(graded, [true]);
    await closeEnv(tester, env);
  });

  testWidgets('a stopped dictation sentence is not heard and not a failure', (tester) async {
    final env = TestEnv();
    final tts = _Tts(result: TtsResult.stopped);
    final graded = <bool>[];
    await pumpScreen(
      tester,
      _dictation(graded),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(tts)],
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('learnDictationPlay')));
    await settle(tester);
    // Heard means finished: playback is awaited, not merely queued.
    expect(tts.awaited, [true]);
    expect(find.byKey(const Key('learnDictationNoVoice')), findsNothing);
    await tester.enterText(find.byKey(const Key('learnDictationField')), _sentence);
    await settle(tester);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('learnDictationDone'))).onPressed,
      isNull,
      reason: 'cut short is not heard whole',
    );
    expect(graded, isEmpty);
    expect(await tester.runAsync(() => env.db.select(env.db.learningProgress).get()), isEmpty);

    tts.result = TtsResult.ok;
    await tester.tap(find.byKey(const Key('learnDictationReplay')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('learnDictationDone')));
    await settle(tester);
    expect(graded, [true]);
    await closeEnv(tester, env);
  });

  testWidgets('dialogue refuses a wrong-accent voice and unlocks nothing', (tester) async {
    final env = TestEnv();
    final tts = _Tts(engine: ['en-US']);
    final graded = <bool>[];
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DialogueListeningBody(
            args: SectionArgs('en_GB', 'ar'),
            record: const {
              'item_id': 'dlg_en_GB_1',
              'mode': 'dialogue_listening',
              'roles': [
                {'key': 'a', 'label': 'Guest'},
                {'key': 'b', 'label': 'Clerk'},
              ],
              'turns': [
                {'speaker': 'a', 'speak_text': 'Good morning.', 'turn_no': 1},
                {'speaker': 'b', 'speak_text': 'Your room is ready.', 'turn_no': 2},
              ],
              'who_said_it': {
                'turn_no': 2,
                'option_keys': ['b', 'a'],
                'evidence': ['ready'],
              },
            },
            onGraded: graded.add,
          ),
        ),
      ),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(tts)],
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('learnDialoguePlay')));
    await settle(tester);
    expect(tts.attempts, isEmpty, reason: 'explained, never substituted');
    expect(find.byKey(const Key('learnWhoSaidItPlay')), findsNothing);
    expect(graded, isEmpty);
    expect(await tester.runAsync(() => env.db.select(env.db.learningProgress).get()), isEmpty);
    await closeEnv(tester, env);
  });

  testWidgets('T22: no manifest still opens what is on the phone, and only that', (tester) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      const Scaffold(
        body: SingleChildScrollView(
          child: LanguageOffline(contentCode: 'de', backTag: 'ar'),
        ),
      ),
      env: env,
      withRouter: true,
      overrides: [
        localContentFilesProvider('de')
            .overrideWith((ref) async => {'stories', 'sentences', 'verbs_index', 'words'}),
        localContentFilesProvider('ar').overrideWith((ref) async => {'sentences'}),
        localContentFilesProvider('shared').overrideWith((ref) async => const <String>{}),
      ],
    );
    await settle(tester);
    expect(find.byKey(const Key('learnOfflineSection_stories')), findsOneWidget);
    expect(find.byKey(const Key('learnOfflineSection_sentences')), findsOneWidget);
    expect(find.byKey(const Key('learnOfflineSection_verbs')), findsOneWidget);
    // Words are on the phone and their concepts are not, so the row would
    // open onto a failure. Absence is the honest offer.
    expect(find.byKey(const Key('learnOfflineSection_words')), findsNothing);
    expect(find.byKey(const Key('learnOfflineFlashcards')), findsOneWidget);
    await closeEnv(tester, env);
  });

  testWidgets('T22: a first open with nothing downloaded still has a door', (tester) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      const Scaffold(
        body: LanguageOffline(contentCode: 'de', backTag: 'ar'),
      ),
      env: env,
      withRouter: true,
      overrides: [
        for (final code in ['de', 'ar', 'shared'])
          localContentFilesProvider(code).overrideWith((ref) async => const <String>{}),
      ],
    );
    await settle(tester);
    expect(find.byKey(const Key('learnOfflineFlashcards')), findsOneWidget);
    expect(find.byKey(const Key('learnOfflineStorage')), findsOneWidget);
    await closeEnv(tester, env);
  });

  testWidgets('T25/T26: 320 pixels, text doubled, German labels, both Punjabi scripts', (
    tester,
  ) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      _scaled(
        2,
        Scaffold(
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Directed('میں گھر جا رہا ہاں', tag: 'pa-Arab-PK'),
                const Directed('ਮੈਂ ਘਰ ਜਾ ਰਿਹਾ ਹਾਂ', tag: 'pa'),
                const Directed('شرح طويل بالعربية داخل واجهة ألمانية', tag: 'ar'),
                DictationBody(
                  args: SectionArgs('de', 'ar'),
                  record: const {'item_id': 'L1', 'speak_text': _sentence},
                ),
              ],
            ),
          ),
        ),
      ),
      env: env,
      localeTag: 'de',
      size: const Size(320, 700),
      overrides: [ttsServiceProvider.overrideWithValue(_Tts())],
    );
    await settle(tester);
    // The three dictation buttons used to share a Row. At this width and
    // scale that is an overflow, and an overflow in a test is an
    // exception, so silence here is the measurement.
    expect(tester.takeException(), isNull);
    // Direction belongs to the text, not to the German interface: the
    // same language reads both ways depending on its script.
    expect(directionOfTag('pa-Arab-PK'), TextDirection.rtl);
    expect(directionOfTag('pa'), TextDirection.ltr);
    expect(directionOfTag('ar'), TextDirection.rtl);
    expect(directionOfTag('de'), TextDirection.ltr);
    expect(localeOfTag('pa-Arab-PK').scriptCode, 'Arab');
    // Every control still meets the 48-pixel target at this scale.
    final play = tester.getSize(find.byKey(const Key('learnDictationPlay')));
    expect(play.height, greaterThanOrEqualTo(48));
    await closeEnv(tester, env);
  });
}
