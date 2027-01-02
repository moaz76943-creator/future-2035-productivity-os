import 'dart:async';

import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/app_shortcuts.dart';
import '../../features/focus/application/focus_controller.dart';
import '../../features/focus/application/focus_draft.dart';
import '../../features/notifications/application/notification_providers.dart';
import '../../features/notifications/data/notification_service.dart';
import '../../features/settings/application/custom_words_provider.dart';
import '../../features/settings/application/settings_providers.dart';
import '../../l10n/gen/app_localizations.dart';
import 'app_router.dart';
import 'routes.dart';

final appShortcutsPlatformProvider = Provider<AppShortcutsPlatform>((ref) {
  final platform = AppShortcutsPlatform.create();
  ref.onDispose(platform.dispose);
  return platform;
});

/// The long-press shortcuts, in the app language.
List<AppShortcut> appShortcuts(AppLocalizations l10n) => [
  AppShortcut(id: 'focus', label: l10n.shortcutFocus, route: Routes.focus),
  AppShortcut(id: 'task', label: l10n.shortcutNewTask, route: Routes.taskNew),
  AppShortcut(id: 'review', label: l10n.shortcutReview, route: Routes.flashcards),
  AppShortcut(id: 'sounds', label: l10n.shortcutSounds, route: Routes.sounds),
];

/// Tabs are switched to; every other screen opens on top of the current one.
const _tabs = {Routes.home, Routes.tasks, Routes.flashcards, Routes.focus, Routes.spaces};

/// Tab screens are switched to (go); others open on top (push).
bool isTabRoute(String path) => _tabs.contains(path);

/// Only in-app paths are followed (never a scheme or another host).
bool isAppRoute(String r) {
  if (r.length >= 300 || !r.startsWith('/') || r.contains('://')) return false;
  try {
    final uri = Uri.parse(r);
    final decoded = Uri.decodeComponent(r);
    return !uri.hasAuthority &&
        !decoded.startsWith('//') &&
        !RegExp(r'[\\\x00-\x1f\x7f]').hasMatch(decoded) &&
        !decoded.split('/').any((part) => part == '.' || part == '..');
  } on FormatException {
    return false;
  } on ArgumentError {
    return false;
  }
}

/// Opens the screen behind a tapped notification or a launcher shortcut, and
/// keeps the shortcut labels in the app language.
final deepLinksProvider = Provider<void>((ref) {
  final shortcuts = ref.read(appShortcutsPlatformProvider);
  final notifications = ref.read(notificationServiceProvider);

  void open(String? route) {
    if (!ref.mounted || route == null || !isAppRoute(route)) return;
    final router = ref.read(routerProvider);
    final uri = Uri.parse(route);
    final path = uri.path;
    // The Quick Settings tile: open Focus and start the session set up there.
    if (path == Routes.focus && uri.queryParameters['start'] == '1') {
      final ctrl = ref.read(focusControllerProvider.notifier);
      final d = ref.read(focusDraftProvider);
      unawaited(
        ctrl.restored.then((_) async {
          if (ref.mounted) await ctrl.start(mode: d.mode, countdownMinutes: d.countdownMinutes);
        }),
      );
      route = Routes.focus;
    }
    if (_tabs.contains(path)) {
      router.go(route);
    } else {
      router.push(route);
    }
  }

  final subs = [notifications.taps.listen(open), shortcuts.opened.listen(open)];
  ref.onDispose(() {
    for (final s in subs) {
      unawaited(s.cancel());
    }
  });

  // After the first frame, so the router is ready.
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    if (!ref.mounted) return;
    open(notifications.launchPayload);
    open(await shortcuts.takeLaunchRoute());
  });

  void label() {
    unawaited(shortcuts.set(appShortcuts(notificationL10n(ref.read(settingsProvider)))));
  }

  ref.listen(settingsProvider.select((s) => s.localeTag), (_, _) => label());
  ref.listen(customWordsProvider, (_, _) => label());
  label();
});
