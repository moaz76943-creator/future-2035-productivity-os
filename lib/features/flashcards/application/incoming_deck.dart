import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routing/app_router.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/platform/incoming_file.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/widgets/dialogs.dart';
import '../data/flashcards_repository.dart';
import 'flashcards_providers.dart';

final incomingFilePlatformProvider = Provider<IncomingFilePlatform>(
  (ref) => IncomingFilePlatform.create(),
);

/// A deck file sent to the app (opened from a chat or the file manager): it is
/// imported as a new deck and opened. Only this app's own deck format is
/// accepted; anything else shows the usual "could not be imported" notice.
final incomingDeckProvider = Provider<void>((ref) {
  final platform = ref.read(incomingFilePlatformProvider);

  Future<void> handle(String? text) async {
    if (text == null || text.trim().isEmpty) return;
    final context = rootNavigatorKey.currentContext;
    String? deckId;
    var added = 0;
    try {
      final j = jsonDecode(text);
      if (j is! Map || j['format'] != 'future-os-deck' || j['cards'] is! List) {
        throw const FormatException('not a deck');
      }
      final name = '${j['name'] ?? ''}'.trim();
      final repo = ref.read(flashcardsRepositoryProvider);
      deckId = await repo.createDeck(
        name.isEmpty ? 'Deck' : (name.length > 80 ? name.substring(0, 80) : name),
        description: '${j['description'] ?? ''}',
        color: Palette.swatches[(name.hashCode & 0x7fffffff) % Palette.swatches.length].toARGB32(),
      );
      added = (await repo.importCards(deckId, text)).added;
    } on Object {
      deckId = null;
    }
    if (context == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    if (deckId == null) {
      showMessage(context, l10n.importFailed);
      return;
    }
    showMessage(context, l10n.importCardsResult(added));
    unawaited(ref.read(routerProvider).push(Routes.deck(deckId)));
  }

  final sub = platform.opened.listen((t) => unawaited(handle(t)));
  ref.onDispose(() => unawaited(sub.cancel()));
  // After the first frame, so the router is ready.
  WidgetsBinding.instance.addPostFrameCallback((_) async => handle(await platform.take()));
});
