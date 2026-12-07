import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps the screen on during the full-screen timer.
abstract interface class FocusTools {
  Future<void> keepAwake(bool on);
}

class ChannelFocusTools implements FocusTools {
  static const _m = MethodChannel('future_os/focus_tools');

  @override
  Future<void> keepAwake(bool on) async {
    try {
      await _m.invokeMethod<bool>('keepAwake', {'on': on});
    } on Object {
      // Older build without the bridge: the screen simply follows the system timeout.
    }
  }
}

/// For tests: records keep-awake calls.
class MemoryFocusTools implements FocusTools {
  final awake = <bool>[];

  @override
  Future<void> keepAwake(bool on) async => awake.add(on);
}

final focusToolsProvider = Provider<FocusTools>(
  (ref) => Platform.isAndroid ? ChannelFocusTools() : MemoryFocusTools(),
);
