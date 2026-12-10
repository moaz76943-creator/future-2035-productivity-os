import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/reading_ambient.dart';
import '../data/reading_repository.dart';
import '../data/reading_speaker.dart';
import '../domain/reading_prefs.dart';
import '../domain/reading_style.dart';

final readingRepositoryProvider = Provider<ReadingRepository>(
  (ref) => ReadingRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final readingLibraryProvider = StreamProvider.autoDispose<List<ReadingSummary>>(
  (ref) => ref.watch(readingRepositoryProvider).watchAll(),
);

/// The phone's speech engine on Android; a silent stand-in elsewhere (tests, desktop).
final readingSpeakerProvider = Provider<ReadingSpeaker>((ref) {
  final s = Platform.isAndroid ? ChannelReadingSpeaker() : MemoryReadingSpeaker();
  ref.onDispose(s.dispose);
  return s;
});

final readingAmbientProvider = Provider<ReadingAmbient>(
  (ref) => Platform.isAndroid ? const ChannelReadingAmbient() : MemoryReadingAmbient(),
);

/// Stored value in `key_values`, loaded after start and saved shortly after
/// the last change (sliders do not write on every tick).
abstract class _StoredController<T> extends Notifier<T> {
  String get storageKey;
  T decode(String? raw);
  String encode(T value);
  T get fallback;

  Timer? _timer;

  @override
  T build() {
    ref.onDispose(() => _timer?.cancel());
    unawaited(_load());
    return fallback;
  }

  Future<void> _load() async {
    final raw = await ref.read(databaseProvider).readValue(storageKey);
    if (ref.mounted && raw != null) state = decode(raw);
  }

  void set(T value) {
    state = value;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), () {
      if (ref.mounted) unawaited(ref.read(databaseProvider).writeValue(storageKey, encode(state)));
    });
  }
}

class ReadingStyleController extends _StoredController<ReadingStyle> {
  @override
  String get storageKey => 'reading.style';
  @override
  ReadingStyle decode(String? raw) => ReadingStyle.decode(raw);
  @override
  String encode(ReadingStyle value) => value.encode();
  @override
  ReadingStyle get fallback => const ReadingStyle();
}

class ReadingPrefsController extends _StoredController<ReadingPrefs> {
  @override
  String get storageKey => 'reading.prefs';
  @override
  ReadingPrefs decode(String? raw) => ReadingPrefs.decode(raw);
  @override
  String encode(ReadingPrefs value) => value.encode();
  @override
  ReadingPrefs get fallback => const ReadingPrefs();
}

final readingStyleProvider = NotifierProvider<ReadingStyleController, ReadingStyle>(
  ReadingStyleController.new,
);

final readingPrefsProvider = NotifierProvider<ReadingPrefsController, ReadingPrefs>(
  ReadingPrefsController.new,
);
