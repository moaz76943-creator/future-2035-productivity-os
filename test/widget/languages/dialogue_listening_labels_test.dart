import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/speech/tts_service.dart';
import 'package:future_os/features/languages/presentation/dialogue_listening.dart';
import 'package:future_os/features/languages/presentation/reading_screens.dart';
import 'package:future_os/features/languages/presentation/section_common.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';

/// The phone speaks both sides of a dialogue in one voice, so the speaker
/// label over a bubble is the only thing that says who is talking. The
/// listening pack shipped 4,838 dialogue items with no roles at all, and
/// the a/b keys were all that remained; these tests keep the letters off
/// the screen whether or not a pack carries labels.

class _Tts implements TtsService {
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
  }) async => TtsResult.ok;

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
const _roles = [
  {'key': 'a', 'label': _guest},
  {'key': 'b', 'label': _clerk},
];
const _turns = [
  {'speaker': 'a', 'speak_text': 'صباح الخير، عندي حجز باسم سامر.', 'turn_no': 1},
  {'speaker': 'b', 'speak_text': 'أهلاً بك، هل معك بطاقة الهوية؟', 'turn_no': 2},
  {'speaker': 'a', 'speak_text': 'نعم، تفضل، وهذه بطاقة الحجز أيضاً.', 'turn_no': 3},
];

Map<String, dynamic> _listening({bool labelled = true}) => {
  'item_id': 'dlg_ar_D0031',
  'mode': 'dialogue_listening',
  'title': 'في الفندق',
  if (labelled) 'roles': _roles,
  'turns': _turns,
};

/// Every visible string, so a letter cannot hide inside a longer finder.
void _noLetters(WidgetTester tester) {
  for (final t in tester.widgetList<Text>(find.byType(Text))) {
    expect(
      (t.data ?? '').trim().toLowerCase(),
      isNot(anyOf('a', 'b')),
      reason: 'a speaker key reached the screen as text',
    );
  }
  expect(find.text('a'), findsNothing);
  expect(find.text('b'), findsNothing);
}

void main() {
  testWidgets('the listening transcript names both speakers, in their own direction', (
    tester,
  ) async {
    final env = TestEnv();
    final args = SectionArgs('ar', 'en');
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DialogueListeningBody(args: args, record: _listening()),
        ),
      ),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(_Tts())],
    );
    await settle(tester);

    // Hidden until asked for, labels included: the transcript is the answer.
    expect(find.text(_guest), findsNothing);
    await tester.tap(find.byKey(const Key('learnDialogueShowText')));
    await settle(tester);

    expect(find.text(_guest), findsNWidgets(2));
    expect(find.text(_clerk), findsOneWidget);
    _noLetters(tester);
    // The label is content in the learned language, so it carries that
    // language's tag and direction inside an English interface.
    final labels = tester
        .widgetList<Directed>(find.byType(Directed))
        .where((d) => d.text == _guest || d.text == _clerk)
        .toList();
    expect(labels, hasLength(3));
    expect(labels.map((d) => d.tag).toSet(), {args.tag});
    await closeEnv(tester, env);
  });

  testWidgets('a pack built before roles shipped shows no label, not a letter', (tester) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: DialogueListeningBody(args: SectionArgs('ar', 'en'), record: _listening(labelled: false)),
        ),
      ),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(_Tts())],
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('learnDialogueShowText')));
    await settle(tester);

    expect(find.text(_guest), findsNothing);
    _noLetters(tester);
    await closeEnv(tester, env);
  });

  testWidgets('the reading dialogue labels carry the language tag too', (tester) async {
    final env = TestEnv();
    final args = SectionArgs('ar', 'en');
    final record = <String, dynamic>{
      'dialogue_id': 'D0031',
      'title': 'في الفندق',
      'roles': _roles,
      'turns': [
        for (final t in _turns) {'speaker': t['speaker'], 'text': t['speak_text']},
      ],
    };
    await pumpScreen(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: dialogueBody(context, args, record),
            ),
          ),
        ),
      ),
      env: env,
      overrides: [ttsServiceProvider.overrideWithValue(_Tts())],
    );
    await settle(tester);

    expect(find.text(_guest), findsNWidgets(2));
    expect(find.text(_clerk), findsOneWidget);
    _noLetters(tester);
    final labels = tester
        .widgetList<Directed>(find.byType(Directed))
        .where((d) => d.text == _guest || d.text == _clerk)
        .toList();
    expect(labels, hasLength(3), reason: 'a bare Text label takes the interface direction');
    expect(labels.map((d) => d.tag).toSet(), {args.tag});
    await closeEnv(tester, env);
  });
}
