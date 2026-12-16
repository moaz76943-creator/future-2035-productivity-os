import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/security/play_integrity_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('future_os/integrity');
  late PlayIntegrityService service;

  setUp(() {
    service = PlayIntegrityService();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('PlayIntegrityService', () {
    test('requestToken returns token from platform channel', () async {
      const expectedToken = 'integrity-token-abc123';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'requestIntegrityToken');
        expect(call.arguments, {'nonce': 'test-nonce-123'});
        return expectedToken;
      });

      final token = await service.requestToken(nonce: 'test-nonce-123');
      expect(token, expectedToken);
    });

    test('requestToken returns null on PlatformException', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'UNAVAILABLE', message: 'Play services missing');
      });

      final token = await service.requestToken(nonce: 'any');
      expect(token, isNull);
    });

    test('requestToken returns null on MissingPluginException', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        throw MissingPluginException('not implemented');
      });

      final token = await service.requestToken(nonce: 'any');
      expect(token, isNull);
    });

    test('requestTokenWithLocalNonce generates a nonce and calls the channel', () async {
      String? receivedNonce;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        receivedNonce = (call.arguments as Map)['nonce'] as String;
        return 'token-for-local';
      });

      final token = await service.requestTokenWithLocalNonce();
      expect(token, 'token-for-local');
      expect(receivedNonce, isNotNull);
      expect(receivedNonce!.length, greaterThan(20)); // base64url of 32 bytes
    });
  });
}
