import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/security/secret_store.dart';
import 'package:future_os/features/assistant/data/remote_assistant.dart';
import 'package:future_os/features/settings/data/settings_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AssistantEndpoint', () {
    test('accepts only absolute https URLs and builds the chat URL', () {
      expect(
        AssistantEndpoint.chatCompletionsUrl('https://api.example.com/v1').toString(),
        'https://api.example.com/v1/chat/completions',
      );
      expect(
        AssistantEndpoint.chatCompletionsUrl('https://api.example.com').toString(),
        'https://api.example.com/v1/chat/completions',
      );
      expect(
        AssistantEndpoint.chatCompletionsUrl(' https://h.example/openai/v1/chat/completions/ ')
            .toString(),
        'https://h.example/openai/v1/chat/completions',
      );
      expect(AssistantEndpoint.host('HTTPS://API.Example.com/v1'), 'api.example.com');
      for (final bad in [
        '',
        'http://api.example.com/v1',
        'ftp://api.example.com',
        'api.example.com/v1',
        'https://',
        'https://user:pass@api.example.com',
        'javascript:alert(1)',
        'https://example.org?api_key=private',
        'https://example.org?access%5Ftoken=private',
        'https://example.org?X-Amz-Signature=private',
        'https://example.org?subscription-key=private',
        'https://example.org?refresh_token=private',
        'https://example.org#private',
        'https://example.org:99999',
      ]) {
        expect(AssistantEndpoint.isValid(bad), isFalse, reason: bad);
      }
    });
  });

  group('RemoteAssistant', () {
    late MemorySecretStore secrets;
    late List<http.Request> requests;
    late int status;
    late String responseBody;

    RemoteAssistant build() => RemoteAssistant(
      secrets: secrets,
      client: MockClient((req) async {
        requests.add(req);
        return http.Response.bytes(utf8.encode(responseBody), status);
      }),
    );

    const configured = AppSettings(
      assistantEnabled: true,
      assistantEndpoint: 'https://api.example.com/v1',
      assistantModel: 'test-model',
    );

    setUp(() async {
      secrets = MemorySecretStore();
      requests = [];
      status = 200;
      responseBody = jsonEncode({
        'choices': [
          {
            'message': {'role': 'assistant', 'content': ' • Short summary '},
          },
        ],
      });
      await secrets.write(SecretKeys.assistantApiKey, 'sk-test');
    });

    test('saved credentials cannot follow another provider or port', () async {
      final remote = build();
      await remote.saveKey('example-key', endpoint: configured.assistantEndpoint);
      expect(await remote.hasKey(endpoint: 'https://api.example.com:443/v1?api-version=1'), isTrue);
      for (final endpoint in ['https://other.example.com', 'https://api.example.com:8443']) {
        final changed = configured.copyWith(
          assistantEndpoint: endpoint,
          assistantRemoteConsent: true,
        );
        expect(await remote.isConfigured(changed), isFalse);
        await expectLater(
          remote.summarize(
            text: 'private',
            settings: changed,
            askConsent: (_) async => ConsentDecision.once,
          ),
          throwsA(isA<AssistantNotConfigured>()),
        );
      }
      expect(requests, isEmpty);
      await remote.summarize(
        text: 'note',
        settings: configured,
        askConsent: (_) async => ConsentDecision.once,
      );
      expect(requests.single.headers['Authorization'], 'Bearer example-key');
    });

    test('legacy consent requires confirming the destination before binding', () async {
      final remote = build();
      final restored = configured.copyWith(
        assistantEndpoint: 'https://api.example.com:8443',
        assistantRemoteConsent: true,
      );
      await remote.summarize(
        text: 'note',
        settings: restored,
        askConsent: (host) async {
          expect(host, 'api.example.com:8443');
          return ConsentDecision.always;
        },
      );
      expect(requests, hasLength(1));
      expect(await remote.isConfigured(configured), isFalse);
      expect(await remote.isConfigured(restored), isTrue);
    });

    test('one-time approval cannot reactivate consent from restored settings', () async {
      final remote = build();
      final restored = configured.copyWith(assistantRemoteConsent: true);
      await remote.summarize(
        text: 'note',
        settings: restored,
        askConsent: (_) async => ConsentDecision.once,
      );
      await expectLater(
        remote.summarize(text: 'next', settings: restored, askConsent: (_) async => null),
        throwsA(isA<AssistantConsentDeclined>()),
      );
      expect(requests, hasLength(1));
    });

    test('deleting the key during consent stops the request and migration', () async {
      final remote = build();
      await expectLater(
        remote.summarize(
          text: 'note',
          settings: configured,
          askConsent: (_) async {
            await remote.deleteKey();
            return ConsentDecision.once;
          },
        ),
        throwsA(isA<AssistantNotConfigured>()),
      );
      expect(requests, isEmpty);
      expect(await remote.hasKey(), isFalse);
    });

    test('declined consent sends no request', () async {
      final r = build();
      final asked = <String>[];
      await expectLater(
        r.summarize(
          text: 'private note',
          settings: configured,
          askConsent: (host) async {
            asked.add(host);
            return null;
          },
        ),
        throwsA(isA<AssistantConsentDeclined>()),
      );
      expect(asked, ['api.example.com']);
      expect(requests, isEmpty);
    });

    test('consent once sends exactly one well-formed request', () async {
      final r = build();
      final (summary, decision) = await r.summarize(
        text: 'my note',
        settings: configured,
        askConsent: (_) async => ConsentDecision.once,
      );
      expect(summary, '• Short summary');
      expect(decision, ConsentDecision.once);
      expect(requests, hasLength(1));
      final req = requests.single;
      expect(req.url.toString(), 'https://api.example.com/v1/chat/completions');
      expect(req.method, 'POST');
      expect(req.headers['Authorization'], 'Bearer sk-test');
      final body = jsonDecode(req.body) as Map<String, Object?>;
      expect(body['model'], 'test-model');
      final messages = body['messages'] as List;
      expect((messages.last as Map)['content'], 'my note');
    });

    test('stored "do not ask again" skips the dialog', () async {
      final r = build();
      await r.saveKey('sk-test', endpoint: configured.assistantEndpoint);
      var asked = false;
      await r.summarize(
        text: 'x',
        settings: configured.copyWith(assistantRemoteConsent: true),
        askConsent: (_) async {
          asked = true;
          return null;
        },
      );
      expect(asked, isFalse);
      expect(requests, hasLength(1));
    });

    test('no request without https endpoint or key', () async {
      final r = build();
      Future<ConsentDecision?> yes(String _) async => ConsentDecision.once;
      await expectLater(
        r.summarize(
          text: 'x',
          settings: configured.copyWith(assistantEndpoint: 'http://api.example.com/v1'),
          askConsent: yes,
        ),
        throwsA(isA<AssistantNotConfigured>()),
      );
      await r.deleteKey();
      expect(await r.hasKey(), isFalse);
      await expectLater(
        r.summarize(text: 'x', settings: configured, askConsent: yes),
        throwsA(isA<AssistantNotConfigured>()),
      );
      expect(requests, isEmpty);
    });

    test('server errors and malformed bodies become AssistantUnavailable', () async {
      final r = build();
      Future<ConsentDecision?> yes(String _) async => ConsentDecision.once;
      status = 500;
      await expectLater(
        r.summarize(text: 'x', settings: configured, askConsent: yes),
        throwsA(isA<AssistantUnavailable>()),
      );
      status = 200;
      responseBody = '{"nope": true}';
      await expectLater(
        r.summarize(text: 'x', settings: configured, askConsent: yes),
        throwsA(isA<AssistantUnavailable>()),
      );
    });

    test('network failures and timeouts become AssistantUnavailable', () async {
      final failing = RemoteAssistant(
        secrets: secrets,
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      await expectLater(
        failing.summarize(
          text: 'x',
          settings: configured,
          askConsent: (_) async => ConsentDecision.once,
        ),
        throwsA(isA<AssistantUnavailable>()),
      );
      final slow = RemoteAssistant(
        secrets: secrets,
        timeout: const Duration(milliseconds: 20),
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
          return http.Response('{}', 200);
        }),
      );
      await expectLater(
        slow.summarize(
          text: 'x',
          settings: configured,
          askConsent: (_) async => ConsentDecision.once,
        ),
        throwsA(isA<AssistantUnavailable>()),
      );
    });

    test('API key never appears in settings JSON', () async {
      final r = build();
      await r.saveKey('  sk-secret  ');
      expect(await secrets.read(SecretKeys.assistantApiKey), 'sk-secret');
      expect(jsonEncode(configured.toJson()), isNot(contains('sk-')));
    });
  });
}
