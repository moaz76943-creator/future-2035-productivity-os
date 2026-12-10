import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';

/// Newer focus choices, kept as one small JSON value in the settings store so
/// more can be added without touching the main settings schema.
class FocusPrefs {
  const FocusPrefs({
    this.calmPacing = false,
    this.immersiveScene = 'night',
    this.timerBg = 'default',
  });

  /// Hide the ticking seconds: show whole minutes and the ring only.
  final bool calmPacing;

  /// The photo behind the immersive clock (a nature sound's name).
  final String immersiveScene;

  /// Behind the timer card: 'default' (the Deep Focus picture), `c` plus the AARRGGBB hex (a solid colour)
  /// or `s` plus a nature sound's name (that sound's photo).
  final String timerBg;

  FocusPrefs copyWith({bool? calmPacing, String? immersiveScene, String? timerBg}) => FocusPrefs(
    calmPacing: calmPacing ?? this.calmPacing,
    immersiveScene: immersiveScene ?? this.immersiveScene,
    timerBg: timerBg ?? this.timerBg,
  );

  Map<String, Object> toJson() => {
    'calmPacing': calmPacing,
    'immersiveScene': immersiveScene,
    'timerBg': timerBg,
  };

  static FocusPrefs fromJson(Map<String, Object?> j) => FocusPrefs(
    calmPacing: j['calmPacing'] == true,
    immersiveScene: j['immersiveScene'] is String ? j['immersiveScene']! as String : 'night',
    timerBg: j['timerBg'] is String ? j['timerBg']! as String : 'default',
  );
}

class FocusPrefsNotifier extends AsyncNotifier<FocusPrefs> {
  static const key = 'focus.prefs';

  @override
  Future<FocusPrefs> build() async {
    final raw = await ref.read(databaseProvider).readValue(key);
    if (raw == null) return const FocusPrefs();
    try {
      return FocusPrefs.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
    } on Object {
      return const FocusPrefs();
    }
  }

  Future<void> change(FocusPrefs Function(FocusPrefs) edit) async {
    final next = edit(state.value ?? const FocusPrefs());
    state = AsyncData(next);
    await ref.read(databaseProvider).writeValue(key, jsonEncode(next.toJson()));
  }
}

final focusPrefsProvider = AsyncNotifierProvider<FocusPrefsNotifier, FocusPrefs>(
  FocusPrefsNotifier.new,
);
