import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// A text file the phone opened with this app or sent to it (a shared deck).
/// The text is read once by the phone side (at most 5 MB) and never kept there.
abstract class IncomingFilePlatform {
  /// The file that launched the app, once.
  Future<String?> take();

  /// Files received while the app is running.
  Stream<String> get opened;

  void dispose();

  static IncomingFilePlatform create() =>
      Platform.isAndroid ? ChannelIncomingFile() : MemoryIncomingFile();
}

class ChannelIncomingFile implements IncomingFilePlatform {
  ChannelIncomingFile() {
    _owner = this;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'opened' && call.arguments is String) {
        _opened.add(call.arguments as String);
      }
    });
  }

  static ChannelIncomingFile? _owner;
  static const _channel = MethodChannel('future_os/incoming');
  final _opened = StreamController<String>.broadcast();

  @override
  Future<String?> take() async {
    try {
      return await _channel.invokeMethod<String>('take');
    } on Object {
      return null;
    }
  }

  @override
  Stream<String> get opened => _opened.stream;

  @override
  void dispose() {
    if (identical(_owner, this)) {
      _channel.setMethodCallHandler(null);
      _owner = null;
    }
    unawaited(_opened.close());
  }
}

/// Tests and desktop.
class MemoryIncomingFile implements IncomingFilePlatform {
  String? launch;
  final _opened = StreamController<String>.broadcast();

  void receive(String text) => _opened.add(text);

  @override
  Future<String?> take() async {
    final t = launch;
    launch = null;
    return t;
  }

  @override
  Stream<String> get opened => _opened.stream;

  @override
  void dispose() {
    unawaited(_opened.close());
  }
}
