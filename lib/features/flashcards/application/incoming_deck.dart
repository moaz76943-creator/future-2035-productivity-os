import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routing/app_router.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/platform/incoming_file.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../notifications/data/notification_service.dart' show notificationL10n;
import '../../settings/application/settings_providers.dart';
import '../data/flashcards_repository.dart';
import '../domain/deck_file.dart';
import 'flashcards_providers.dart';

final incomingFilePlatformProvider = Provider<IncomingFilePlatform>((ref) {
  final platform = IncomingFilePlatform.create();
  ref.onDispose(platform.dispose);
  return platform;
});

/// A deck file sent to the app (opened from a chat or the file manager): it is
/// imported as a new deck and opened. Only this app's own deck format is
/// accepted; anything else shows the usual "could not be imported" notice.
final incomingDeckProvider = Provider<void>((ref) {
  final platform = ref.read(incomingFilePlatformProvider);

  Future<void> handle(String? text) async {
    if (!ref.mounted || text == null || text.trim().isEmpty) return;
    final context = rootNavigatorKey.currentContext;
    String? deckId;
    FlashcardsRepository? repo;
    var added = 0, similar = 0;
    try {
      final info = parseDeckFile(
        text,
        fallbackName: (context != null && context.mounted
                ? AppLocalizations.of(context)
                : notificationL10n(ref.read(settingsProvider)))
            .untitled,
      );
      if (info == null) throw const FormatException('not a deck');
      final repository = ref.read(flashcardsRepositoryProvider);
      repo = repository;
      deckId = await repository.createDeck(
        info.name,
        description: info.description,
        color: Palette.swatches[(info.name.hashCode & 0x7fffffff) % Palette.swatches.length]
            .toARGB32(),
      );
      if (info.frontLang.isNotEmpty || info.backLang.isNotEmpty) {
        await repository.setDeckLanguages(deckId, front: info.frontLang, back: info.backLang);
      }
      final r = await repository.importCards(deckId, text);
      added = r.added;
      similar = r.similar;
    } on Object {
      // Roll the new deck back: a failed import must not leave an empty or
      // half-filled deck behind while telling the user it failed.
      if (deckId != null && repo != null) {
        try {
          await repo.deleteDeck(deckId);
        } on Object {
          // Nothing more can be done; the failure notice still shows.
        }
      }
      deckId = null;
    }
    if (!ref.mounted || context == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    if (deckId == null) {
      showMessage(context, l10n.importFailed);
      return;
    }
    final result = l10n.importCardsResult(added);
    showMessage(
      context,
      similar == 0 ? result : '$result · ${l10n.flashcardsDuplicateTitle}: $similar',
    );
    unawaited(ref.read(routerProvider).push(Routes.deck(deckId)));
  }

  final sub = platform.opened.listen((t) => unawaited(handle(t)));
  ref.onDispose(() => unawaited(sub.cancel()));
  // After the first frame, so the router is ready.
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    if (ref.mounted) await handle(await platform.take());
  });
});
