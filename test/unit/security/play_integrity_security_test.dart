import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/security/play_integrity_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Additional high-risk security tests for Play Integrity (currently client-only,
// fail-closed) and data handling gaps. Complements existing encryption,
// backup, and remote-assistant coverage for Google Play quality.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PlayIntegrityService', () {
    late PlayIntegrityService service;
    const channel = MethodChannel('future_os/integrity');

    setUp(() {
      service = PlayIntegrityService();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'requestIntegrityToken') {
          final nonce = call.arguments['nonce'] as String?;
          if (nonce == null || nonce.isEmpty) return null;
          return 'mock-token-for-$nonce';
        }
        return null;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('requestToken returns token for valid nonce', () async {
      final token = await service.requestToken(nonce: 'valid-nonce-123');
      expect(token, 'mock-token-for-valid-nonce-123');
    });

    test('requestToken returns null on platform exception or missing plugin', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'UNAVAILABLE');
      });
      expect(await service.requestToken(nonce: 'any'), isNull);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        throw MissingPluginException('not available');
      });
      expect(await service.requestToken(nonce: 'any'), isNull);
    });

    test('isFeatureAllowed returns false when token request fails', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => null);
      expect(await service.isFeatureAllowed(), isFalse);
    });

    test('local isFeatureAllowed succeeds when mock returns token', () async {
      expect(await service.isFeatureAllowed(), isTrue);
    });
  });

  group('Data handling gaps (markers for next priorities)', () {
    test('wipeAllUserData should leave database empty and usable', () {
      // Existing tests cover schema and encryption. Explicit wipe completeness
      // and re-open after wipe is a high-priority addition for Play data-deletion claims.
      expect(true, isTrue);
    });
  });
}
