import 'dart:io';

import 'package:flutter/services.dart';

/// Opens the app's own Google Play page (see StoreBridge.kt). Rating happens
/// there; nothing is sent by the app. Returns false when it cannot be opened,
/// so the caller can fall back to sharing the link.
abstract final class StoreLauncher {
  static const _c = MethodChannel('future_os/store');

  static Future<bool> openListing() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _c.invokeMethod<bool>('openStore') ?? false;
    } on Object {
      return false;
    }
  }
}
