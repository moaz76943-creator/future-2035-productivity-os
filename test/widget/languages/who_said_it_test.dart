import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/speech/tts_service.dart';
import 'package:future_os/features/languages/presentation/dialogue_listening.dart';
import 'package:future_os/features/languages/presentation/section_common.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

/// One voice speaks both people, so the order is the fairness: the whole
/// dialogue first, then one line again, then the choice — and the
/// transcript only after the answer, because beside the question it would
/// be the answer.

class _Tts implements TtsService {
  final spoken = <String>[];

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
    spoken.add(text);
    return TtsResult.ok;
  }

  @override
  Future<List<String>> languages() async => const ['ar'];

  @override
  Future<bool> openSettings() async => true;

  @override
  Future<void> stop() async {}

  @override
  Future<List<TtsVoice>> voices() async => const [];
}

const _guest = 'الضيف';
const _clerk = 'موظف خدمة الضيوف';
const _line = 'غرفتك جاهزة في الطابق الثالث، والإفطار يبدأ في السابعة.';

Map<String, dynamic> _record({bool asked = true}) => {
  'item_id': 'dlg_ar_D0031',
  'mode': 'dialogue_listening',
  'title': 'في الفندق',
  'srs_ref': {'section': 'conversations', 'item_id': 'D0031'},
  'roles': [
    {'key': 'a', 'label': _guest},
    {'key': 'b', 'label': _clerk},
  ],
  'turns': [
    {
      'speaker': 'a',
      'speak_text': 'صباح الخير، عندي حجز باسم سامر.',
      'turn_no': 1,
    },
    {'speaker': 'b', 'speak_text': _line, 'turn_no': 2},
    {
      'speaker': 'a',
      'speak_text': 'شكراً لك، سأصعد إلى الغرفة الآن.',
      'turn_no': 3,
    },
  ],
  if (asked)
    'who_said_it': {
      'turn_no': 2,
      'option_keys': ['b', 'a'],
      'evidence': ['جاهزة'],
    },
};

void main() {
  testWidgets('the dialogue comes first, the line second, the text last', (
    tester,
  ) async {
    final env = TestEnv();
    final tts = _Tts();
    final graded = <bool>[];
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DialogueListeningBody(
            args: SectionArgs('ar', 'en'),
            record: _record(),
            onGraded: graded.add,
          ),
        ),
      ),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(tts)],
    );
    await settle(tester);

    // No question and no transcript before the dialogue has been heard.
    expect(find.byKey(const Key('learnWhoSaidItPlay')), findsNothing);
    expect(find.byKey(const Key('learnDialogueShowText')), findsNothing);
    expect(find.text(_line), findsNothing);

    await tester.tap(find.byKey(const Key('learnDialoguePlay')));
    await settle(tester);
    expect(tts.spoken, hasLength(3), reason: 'the whole dialogue, in order');
    expect(find.text(_line), findsNothing, reason: 'still hidden');

    // The buttons wait for the line itself.
    final first = tester.widget<OutlinedButton>(
      find.byKey(const Key('learnWhoSaidItOption_0')),
    );
    expect(first.onPressed, isNull);
    await tester.tap(find.byKey(const Key('learnWhoSaidItPlay')));
    await settle(tester);
    expect(tts.spoken.last, _line);

    // Builder order, names not letters.
    expect(find.text(_clerk), findsOneWidget);
    expect(find.text(_guest), findsOneWidget);
    expect(find.text('a'), findsNothing);
    expect(find.text('b'), findsNothing);

    await tester.tap(find.byKey(const Key('learnWhoSaidItOption_0')));
    await settle(tester);
    expect(graded, [true], reason: 'graded exactly once');
    expect(find.text(_line), findsWidgets, reason: 'correction and transcript');

    // A second tap cannot improve the record.
    await tester.tap(find.byKey(const Key('learnWhoSaidItOption_1')));
    await settle(tester);
    expect(graded, [true]);
    await closeEnv(tester, env);
  });

  testWidgets('a dialogue with no fair turn stays plain listening', (
    tester,
  ) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DialogueListeningBody(
            args: SectionArgs('ar', 'en'),
            record: _record(asked: false),
          ),
        ),
      ),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(_Tts())],
    );
    await settle(tester);
    expect(find.byKey(const Key('learnWhoSaidItPlay')), findsNothing);
    await tester.tap(find.byKey(const Key('learnDialogueShowText')));
    await settle(tester);
    expect(find.text(_line), findsOneWidget);
    await closeEnv(tester, env);
  });

  testWidgets('content carries its own locale, not the interface one', (
    tester,
  ) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      const Scaffold(body: Directed('客', tag: 'ja')),
      env: env,
    );
    await settle(tester);
    final text = tester.widget<Text>(find.text('客'));
    expect(text.locale?.languageCode, 'ja');
    await closeEnv(tester, env);
  });
}
