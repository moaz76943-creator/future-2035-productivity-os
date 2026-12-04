import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/calendar/presentation/calendar_screen.dart';
import 'package:future_os/features/calendar/presentation/event_editor_screen.dart';
import 'package:future_os/features/calendar/presentation/time_grid.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../widget_helpers.dart';
import 'calendar_test_helpers.dart';

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(CalendarScreen)));

void main() {
  test('Calendar artwork ships as WebP files', () {
    for (final name in ['calendar_header_bg', 'calendar_empty_state']) {
      final f = File('assets/images/calendar/$name.webp');
      expect(f.existsSync(), isTrue, reason: name);
      final head = f.readAsBytesSync().sublist(0, 12);
      expect(String.fromCharCodes(head.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(head.sublist(8, 12)), 'WEBP');
    }
  });

  for (final tag in ['ar', 'en']) {
    final rtl = tag == 'ar';

    testWidgets('empty day shows the luminous empty state without overflow ($tag)', (tester) async {
      final env = TestEnv();
      await pumpScreen(tester, routed(), localeTag: tag, env: env);
      await settle(tester);
      final l10n = _l10n(tester);
      final ctx = tester.element(find.byType(CalendarScreen));
      expect(Directionality.of(ctx), rtl ? TextDirection.rtl : TextDirection.ltr);

      expect(find.byKey(const Key('calendarMonthCard')), findsOneWidget);
      expect(find.byKey(const Key('calendarDayCard')), findsOneWidget);
      expect(find.text(l10n.calendarNoEvents), findsOneWidget);
      expect(find.text(l10n.calendarNoEventsHint), findsOneWidget);
      expect(find.text(l10n.eventNew), findsOneWidget);
      final art = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName.endsWith('calendar_empty_state.webp'),
      );
      expect(art, findsOneWidget);
      // Western digits only in the date pill and the grid.
      expect(find.textContaining(RegExp('[٠-٩]')), findsNothing);
      expect(tester.takeException(), isNull);

      // Title badge sits on the start side, + and Today on the end side.
      final title = tester.getCenter(find.text(l10n.calendarTitle));
      final today = tester.getCenter(find.text(l10n.calendarToday));
      expect(rtl ? title.dx > today.dx : title.dx < today.dx, isTrue);
      await env.dispose();
    });

    testWidgets('month / week / day / agenda switching keeps the header ($tag)', (tester) async {
      final env = TestEnv();
      await pumpScreen(tester, routed(), localeTag: tag, env: env);
      await settle(tester);
      final l10n = _l10n(tester);

      for (final (key, label) in [
        ('week', l10n.calendarWeek),
        ('day', l10n.calendarDay),
        ('agenda', l10n.calendarAgenda),
        ('month', l10n.calendarMonth),
      ]) {
        await tester.tap(find.byKey(Key('calendarView-$key')));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: key);
        expect(find.text(label), findsOneWidget, reason: key);
        expect(find.text(l10n.calendarTitle), findsOneWidget, reason: key);
        expect(find.byKey(const Key('calendarNewEvent')), findsOneWidget, reason: key);
        expect(find.byTooltip(l10n.calendarNext), findsOneWidget, reason: key);
        expect(
          find.byType(TimeGrid),
          key == 'week' || key == 'day' ? findsOneWidget : findsNothing,
          reason: key,
        );
        expect(
          find.byKey(const Key('calendarMonthCard')),
          key == 'month' ? findsOneWidget : findsNothing,
          reason: key,
        );
      }
      await env.dispose();
    });
  }

  testWidgets('narrow phone with large text does not overflow (ar, empty agenda)', (tester) async {
    final env = TestEnv();
    await pumpScreen(
      tester,
      scaled(routed(), 1.6),
      localeTag: 'ar',
      env: env,
      size: const Size(320, 640),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
    final l10n = _l10n(tester);
    await tester.tap(find.byKey(const Key('calendarView-agenda')));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.calendarNoEvents), findsOneWidget);
    await env.dispose();
  });

  testWidgets('the new-event button of the empty state opens the editor', (tester) async {
    final env = TestEnv();
    await pumpScreen(tester, routed(), env: env);
    await settle(tester);
    final btn = find.byKey(const Key('calendarEmptyNewEvent'));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await settle(tester);
    await tester.tap(btn);
    await settle(tester);
    expect(find.byType(EventEditorScreen), findsOneWidget);
    await env.dispose();
  });
}
