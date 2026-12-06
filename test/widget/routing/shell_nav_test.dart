import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/localization/app_locales.dart';
import 'package:future_os/app/routing/app_router.dart';
import 'package:future_os/core/design_system/app_theme.dart';
import 'package:future_os/core/providers/core_providers.dart';
import 'package:future_os/core/security/secret_store.dart';
import 'package:future_os/app/shell/nav_icons.dart';
import 'package:future_os/app/shell/nav_tile.dart';
import 'package:future_os/features/notifications/application/notification_providers.dart';
import 'package:future_os/features/settings/application/settings_providers.dart';
import 'package:future_os/features/settings/data/settings_repository.dart';
import 'package:future_os/l10n/gen/app_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers.dart';
import '../../unit/notifications/fake_notification_service.dart';
import '../widget_helpers.dart';

void main() {
  testWidgets('bottom bar has five tabs with Flashcards in the centre', (tester) async {
    await initializeDateFormatting();
    final env = TestEnv();
    tester.view.physicalSize = const Size(412, 915) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(env.db),
          clockProvider.overrideWithValue(env.clock),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
          notificationServiceProvider.overrideWithValue(FakeNotificationService()),
          initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true)),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            supportedLocales: AppLocales.locales,
            localizationsDelegates: AppLocales.delegates,
            theme: AppTheme.build(brightness: Brightness.light, locale: const Locale('en')),
            routerConfig: ref.watch(routerProvider),
          ),
        ),
      ),
    );
    await settle(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(NavigationBar)));
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.destinations.length, 5);
    final labels = bar.destinations.cast<NavigationDestination>().map((d) => d.label).toList();
    expect(labels, [l10n.navHome, l10n.navTasks, l10n.navCards, l10n.navFocus, l10n.navSpaces]);
    expect(labels[bar.destinations.length ~/ 2], l10n.navCards);
    expect(bar.selectedIndex, 0);
    // Every tab wears its own colour tile (drawn in code), the home one selected.
    final tiles = tester.widgetList<NavTile>(find.byType(NavTile)).toList();
    expect(
      tiles.map((t) => t.kind).toSet(),
      NavGlyphKind.values.toSet()..remove(NavGlyphKind.calendar),
    );
    expect(tiles.where((t) => t.selected).single.kind, NavGlyphKind.home);
    await env.dispose();
  });
}
