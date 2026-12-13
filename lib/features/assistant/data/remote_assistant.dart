import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/security/secret_store.dart';
import '../../settings/data/settings_repository.dart';

/// Thrown when no usable provider is configured (no endpoint, invalid
/// endpoint or no API key).
class AssistantNotConfigured implements Exception {
  const AssistantNotConfigured();
}

/// Thrown when the user declines the consent dialog. No request was made.
class AssistantConsentDeclined implements Exception {
  const AssistantConsentDeclined();
}

/// Thrown for network errors, timeouts, non-2xx responses or malformed
/// responses. Never contains user content.
class AssistantUnavailable implements Exception {
  const AssistantUnavailable(this.reason);
  final String reason;
  @override
  String toString() => 'AssistantUnavailable($reason)';
}

/// Result of the consent dialog.
enum ConsentDecision { once, always }

typedef ConsentPrompt = Future<ConsentDecision?> Function(String host);

/// Validation helpers for OpenAI-compatible endpoints.
abstract final class AssistantEndpoint {
  /// Parses [raw] and returns the chat-completions URL, or null when the
  /// value is not an absolute `https://` URL with a host. Accepted forms:
  /// `https://host`, `https://host/v1`, `https://host/v1/chat/completions`.
  static Uri? chatCompletionsUrl(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return null;
    final u = Uri.tryParse(v);
    if (u == null || u.scheme.toLowerCase() != 'https' || u.host.isEmpty) return null;
    if (u.userInfo.isNotEmpty || u.hasFragment || u.port < 1 || u.port > 65535) return null;
    // The endpoint is persisted in ordinary settings. Credentials belong only
    // in the separate secure key field. Preserve provider API-version options.
    try {
      for (final name in u.queryParameters.keys) {
        final field = name.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
        if (const {
          'key',
          'apikey',
          'xapikey',
          'xgoogapikey',
          'token',
          'accesstoken',
          'auth',
          'authorization',
          'password',
          'secret',
          'clientsecret',
          'sig',
          'signature',
          'xamzsignature',
          'xamzcredential',
          'xamzsecuritytoken',
          'subscriptionkey',
          'ocpapimsubscriptionkey',
          'refreshtoken',
          'idtoken',
          'bearer',
        }.contains(field)) {
          return null;
        }
      }
    } on FormatException {
      return null;
    }
    var path = u.path;
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    if (!path.endsWith('/chat/completions')) {
      path = path.endsWith('/v1') ? '$path/chat/completions' : '$path/v1/chat/completions';
    }
    return Uri(
      scheme: 'https',
      host: u.host,
      port: u.hasPort ? u.port : null,
      path: path,
      query: u.query.isEmpty ? null : u.query,
    );
  }

  static bool isValid(String raw) => chatCompletionsUrl(raw) != null;

  static String? origin(String raw) => chatCompletionsUrl(raw)?.origin;

  static String? host(String raw) => chatCompletionsUrl(raw)?.host;
}

/// Client for an optional, user-chosen OpenAI-compatible provider.
///
/// Privacy guarantees enforced here (and unit-tested):
/// * No request without a valid HTTPS endpoint and an API key from
///   [SecretStore].
/// * No request unless the user consented: either the stored
///   "do not ask again" flag is set, or [ConsentPrompt] returns a decision.
/// * The API key is read from secure storage per request and never logged.
class RemoteAssistant {
  RemoteAssistant({
    required this.client,
    required this.secrets,
    this.timeout = const Duration(seconds: 30),
  });

  final http.Client client;
  final SecretStore secrets;
  final Duration timeout;

  static const maxResponseBytes = 1024 * 1024;

  static const maxInputChars = 16000;

  // Keep the destination and key in one atomic secure-storage value.
  // A restored settings file must not redirect a saved credential.
  // Serialize migration with replacement and deletion, including across
  // provider rebuilds. Never hold the queue while waiting for user input.
  static Future<void> _pending = Future<void>.value();

  Future<void> _editKey(Future<void> Function() edit) {
    final result = _pending.then((_) => edit());
    _pending = result.catchError((Object _) {});
    return result;
  }

  Future<({String key, bool bound})?> _readKey(Uri? url) async {
    final stored = await secrets.read(SecretKeys.assistantApiKey);
    if (stored == null || stored.trim().isEmpty) return null;
    final split = stored.indexOf('\n');
    if (split < 0) return (key: stored, bound: false);
    if (url != null && stored.substring(0, split) != url.origin) return null;
    final key = stored.substring(split + 1);
    if (key.trim().isEmpty || key.contains(RegExp(r'[\r\n]'))) return null;
    return (key: key, bound: true);
  }

  Future<bool> hasKey({String? endpoint}) async {
    final url = endpoint == null ? null : AssistantEndpoint.chatCompletionsUrl(endpoint);
    if (endpoint != null && url == null) return false;
    return await _readKey(url) != null;
  }

  Future<void> saveKey(String key, {String? endpoint}) async {
    final value = key.trim();
    final origin = endpoint == null ? null : AssistantEndpoint.origin(endpoint);
    if ((endpoint != null && origin == null) ||
        value.isEmpty ||
        value.contains(RegExp(r'[\r\n]'))) {
      throw const AssistantNotConfigured();
    }
    await _editKey(
      () => secrets.write(SecretKeys.assistantApiKey, origin == null ? value : '$origin\n$value'),
    );
  }

  Future<void> deleteKey() => _editKey(() => secrets.delete(SecretKeys.assistantApiKey));

  /// Whether a provider is fully configured (endpoint + key).
  Future<bool> isConfigured(AppSettings s) async => await hasKey(endpoint: s.assistantEndpoint);

  /// Summarizes [text]. [askConsent] is called unless the user already
  /// chose "do not ask again" for the configured provider. Returns the
  /// decision so callers can persist [ConsentDecision.always].
  Future<(String, ConsentDecision?)> summarize({
    required String text,
    required AppSettings settings,
    required ConsentPrompt askConsent,
  }) async {
    final url = AssistantEndpoint.chatCompletionsUrl(settings.assistantEndpoint);
    if (url == null) throw const AssistantNotConfigured();
    final credential = await _readKey(url);
    if (credential == null) throw const AssistantNotConfigured();

    ConsentDecision? decision;
    // A legacy key has no trusted destination. A consent flag restored
    // from settings alone cannot authorize its first use.
    if (!credential.bound || !settings.assistantRemoteConsent) {
      decision = await askConsent(url.authority);
      if (decision == null) throw const AssistantConsentDeclined();
      await _editKey(() async {
        if (await _readKey(url) != credential) throw const AssistantNotConfigured();
        // One-time consent must never activate an old "always" preference.
        if (!credential.bound &&
            (!settings.assistantRemoteConsent || decision == ConsentDecision.always)) {
          await secrets.write(SecretKeys.assistantApiKey, '${url.origin}\n${credential.key}');
        }
      });
    }
    final key = credential.key;

    final input = text.length > maxInputChars ? text.substring(0, maxInputChars) : text;
    final body = jsonEncode({
      if (settings.assistantModel.trim().isNotEmpty) 'model': settings.assistantModel.trim(),
      'temperature': 0.3,
      'messages': [
        {
          'role': 'system',
          'content':
              'Summarize the user\'s note in a few short bullet points. '
              'Reply in the same language as the note. Do not add facts.',
        },
        {'role': 'user', 'content': input},
      ],
    });

    final int status;
    final List<int> responseBytes;
    try {
      final request = http.Request('POST', url)
        ..followRedirects = false
        ..headers.addAll({
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${key.trim()}',
        })
        ..body = body;
      final streamed = await client.send(request).timeout(timeout);
      status = streamed.statusCode;
      // Bounded read: a misbehaving endpoint cannot make the app buffer an
      // unlimited response.
      final out = <int>[];
      await for (final chunk in streamed.stream.timeout(timeout)) {
        out.addAll(chunk);
        if (out.length > maxResponseBytes) throw const AssistantUnavailable('too large');
      }
      responseBytes = out;
    } on TimeoutException {
      throw const AssistantUnavailable('timeout');
    } on AssistantUnavailable {
      rethrow;
    } on Object {
      throw const AssistantUnavailable('network');
    }
    if (status < 200 || status >= 300) {
      throw AssistantUnavailable('http $status');
    }
    try {
      final json = jsonDecode(utf8.decode(responseBytes)) as Map<String, Object?>;
      final choices = json['choices'] as List;
      final message = (choices.first as Map)['message'] as Map;
      final content = (message['content'] as String).trim();
      if (content.isEmpty) throw const FormatException('empty');
      return (content, decision);
    } on Object {
      throw const AssistantUnavailable('format');
    }
  }
}
