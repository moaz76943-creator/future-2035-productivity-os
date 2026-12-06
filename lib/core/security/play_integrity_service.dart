import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Client-side Play Integrity attestation with backend verification support.
///
/// Full trust requires a backend: generate a nonce on the server, pass it here,
/// then send the returned token to your backend which calls the Google Play
/// Integrity API to verify it. Client-only checks are useful for basic detection
/// but can be bypassed by a determined attacker.
///
/// High fortification: Use this to gate premium features, prevent modding, and
/// ensure app integrity before sensitive operations (backup, sync, AI calls).
class PlayIntegrityService {
  static const _channel = MethodChannel('future_os/integrity');

  /// Requests an integrity token. [nonce] should be a cryptographically random
  /// value obtained from your backend (base64-url, 16-500 bytes).
  Future<String?> requestToken({required String nonce}) async {
    try {
      final token = await _channel.invokeMethod<String>('requestIntegrityToken', {'nonce': nonce});
      return token;
    } on PlatformException {
      // No Play services, no network, or attestation refused: treat as unknown.
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Convenience helper that generates a local nonce (for demo / offline detection only).
  /// Prefer a server-generated nonce for real protection.
  Future<String?> requestTokenWithLocalNonce() async {
    // Cryptographically random 32 bytes, base64url without padding.
    final r = Random.secure();
    final nonce = base64Url
        .encode(List<int>.generate(32, (_) => r.nextInt(256)))
        .replaceAll('=', '');
    return requestToken(nonce: nonce);
  }

  /// Verifies integrity with backend (recommended for production).
  /// Returns true only if backend confirms valid attestation (device/app integrity).
  /// Use SSL pinning on the HTTP client for additional security.
  Future<bool> verifyWithBackend({
    required String backendUrl,
    required String sessionNonce,
  }) async {
    final token = await requestToken(nonce: sessionNonce);
    if (token == null) return false;

    try {
      final response = await http.post(
        Uri.parse('$backendUrl/verify-integrity'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'token': token, 'nonce': sessionNonce}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['valid'] == true;
      }
    } catch (_) {
      // Network error or timeout: fail closed for security.
    }
    return false;
  }

  /// Gates a sensitive feature. Call before enabling premium or data-export features.
  Future<bool> isFeatureAllowed({String? backendUrl}) async {
    if (backendUrl != null) {
      // In production, fetch nonce from backend first.
      final nonce = await requestTokenWithLocalNonce(); // placeholder
      if (nonce == null) return false;
      return verifyWithBackend(backendUrl: backendUrl, sessionNonce: nonce);
    }
    // Fallback local check (weaker).
    final token = await requestTokenWithLocalNonce();
    return token != null;
  }
}

final playIntegrityServiceProvider = Provider<PlayIntegrityService>(
  (ref) => PlayIntegrityService(),
);
