import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../domain/focus_timer_state.dart';

/// A timer setup the user liked: the kind and its length in minutes (the focus
/// length for a pomodoro, the whole timer for a countdown; 0 when the kind has
/// no length). Two plans with the same kind and minutes are the same plan.
class FocusPlan {
  const FocusPlan(this.mode, this.minutes);

  final FocusMode mode;
  final int minutes;

  String get id => '${mode.name}:$minutes';

  Map<String, Object> toJson() => {'mode': mode.name, 'minutes': minutes};

  static FocusPlan? tryFrom(Object? j) {
    if (j is! Map) return null;
    final mode = FocusMode.values.where((m) => m.name == j['mode']).firstOrNull;
    final minutes = j['minutes'];
    if (mode == null || minutes is! int || minutes < 0 || minutes > 600) return null;
    return FocusPlan(mode, minutes);
  }
}

/// The saved plans and which one opens by default when the app starts.
class FocusPlans {
  const FocusPlans({this.saved = const [], this.defaultId});

  final List<FocusPlan> saved;
  final String? defaultId;

  FocusPlan? get defaultPlan => saved.where((p) => p.id == defaultId).firstOrNull;

  bool isDefault(FocusPlan p) => p.id == defaultId;
  bool contains(FocusPlan p) => saved.any((s) => s.id == p.id);

  Map<String, Object?> toJson() => {
    'saved': [for (final p in saved) p.toJson()],
    'default': defaultId,
  };

  static FocusPlans fromJson(Map<String, Object?> j) {
    final saved = <FocusPlan>[];
    if (j['saved'] is List) {
      for (final e in j['saved']! as List) {
        final p = FocusPlan.tryFrom(e);
        if (p != null && !saved.any((s) => s.id == p.id)) saved.add(p);
      }
    }
    final d = j['default'];
    return FocusPlans(
      saved: saved,
      defaultId: d is String && saved.any((p) => p.id == d) ? d : null,
    );
  }
}

class FocusPlansNotifier extends AsyncNotifier<FocusPlans> {
  static const key = 'focus.plans';

  @override
  Future<FocusPlans> build() async {
    final raw = await ref.read(databaseProvider).readValue(key);
    if (raw == null) return const FocusPlans();
    try {
      return FocusPlans.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
    } on Object {
      return const FocusPlans();
    }
  }

  Future<void> _save(FocusPlans next) async {
    state = AsyncData(next);
    await ref.read(databaseProvider).writeValue(key, jsonEncode(next.toJson()));
  }

  FocusPlans get _now => state.value ?? const FocusPlans();

  /// The heart: a plan that is already the default is removed; a saved one
  /// becomes the default; a new one is saved and becomes the default.
  /// Returns true when the plan is now the default.
  Future<bool> toggleDefault(FocusPlan p) async {
    final cur = _now;
    if (cur.isDefault(p)) {
      await _save(
        FocusPlans(
          saved: [
            for (final s in cur.saved)
              if (s.id != p.id) s,
          ],
        ),
      );
      return false;
    }
    final saved = cur.contains(p) ? cur.saved : [...cur.saved, p];
    await _save(FocusPlans(saved: saved, defaultId: p.id));
    return true;
  }

  /// Marks [p] as the plan that opens at start (it must be saved), or clears
  /// the mark when [p] is already the default or null.
  Future<void> setDefault(FocusPlan? p) async {
    final cur = _now;
    final id = p != null && cur.contains(p) && !cur.isDefault(p) ? p.id : null;
    await _save(FocusPlans(saved: cur.saved, defaultId: id));
  }

  Future<void> remove(FocusPlan p) async {
    final cur = _now;
    await _save(
      FocusPlans(
        saved: [
          for (final s in cur.saved)
            if (s.id != p.id) s,
        ],
        defaultId: cur.defaultId == p.id ? null : cur.defaultId,
      ),
    );
  }

  /// Undo of [remove]: puts [p] back where it was, and back as the default
  /// when it was one and nothing else took the mark meanwhile.
  Future<void> restore(FocusPlan p, {required int index, required bool wasDefault}) async {
    final cur = _now;
    if (cur.contains(p)) return;
    final saved = [...cur.saved]..insert(index.clamp(0, cur.saved.length), p);
    await _save(
      FocusPlans(
        saved: saved,
        defaultId: wasDefault && cur.defaultId == null ? p.id : cur.defaultId,
      ),
    );
  }
}

final focusPlansProvider = AsyncNotifierProvider<FocusPlansNotifier, FocusPlans>(
  FocusPlansNotifier.new,
);
