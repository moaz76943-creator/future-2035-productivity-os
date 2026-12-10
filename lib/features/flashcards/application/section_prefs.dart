import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';

/// Look of the cards screen: statistics on top are off by default (a calm one-line progress
/// shows instead), and the user may prefer the flat list of all words over the sections.
class SectionPrefs {
  const SectionPrefs({
    this.showStats = false,
    this.allWords = false,
    this.listMode = false,
    this.phrases = false,
  });

  final bool showStats;
  final bool allWords;

  /// Sections as one-line rows instead of cards.
  final bool listMode;

  /// The phrase sections instead of the word sections on the first screen.
  final bool phrases;

  static const storeKey = 'flash.sections.prefs';

  SectionPrefs copyWith({bool? showStats, bool? allWords, bool? listMode, bool? phrases}) => SectionPrefs(
    showStats: showStats ?? this.showStats,
    allWords: allWords ?? this.allWords,
    listMode: listMode ?? this.listMode,
    phrases: phrases ?? this.phrases,
  );

  String encode() => jsonEncode({'stats': showStats, 'all': allWords, 'list': listMode, 'phrases': phrases});

  static SectionPrefs decode(String? raw) {
    if (raw == null) return const SectionPrefs();
    try {
      final j = jsonDecode(raw);
      if (j is! Map) return const SectionPrefs();
      return SectionPrefs(
        showStats: j['stats'] == true,
        allWords: j['all'] == true,
        listMode: j['list'] == true,
        phrases: j['phrases'] == true,
      );
    } on Object {
      return const SectionPrefs();
    }
  }
}

class SectionPrefsNotifier extends AsyncNotifier<SectionPrefs> {
  @override
  Future<SectionPrefs> build() async =>
      SectionPrefs.decode(await ref.read(databaseProvider).readValue(SectionPrefs.storeKey));

  Future<void> edit(SectionPrefs Function(SectionPrefs) change) async {
    final next = change(state.value ?? const SectionPrefs());
    state = AsyncData(next);
    await ref.read(databaseProvider).writeValue(SectionPrefs.storeKey, next.encode());
  }
}

final sectionPrefsProvider = AsyncNotifierProvider<SectionPrefsNotifier, SectionPrefs>(
  SectionPrefsNotifier.new,
);
