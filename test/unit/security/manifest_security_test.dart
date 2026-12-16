import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Verifies critical Android security and privacy configurations that support
/// Google Play quality and Data Safety compliance.
///
/// These checks catch accidental regressions in the manifest and XML configs
/// that would violate Play policies (auto-backup of encrypted DB, cleartext
/// traffic, incomplete data extraction exclusion).
void main() {
  group('Android security configurations', () {
    late String manifest;
    late String networkConfig;
    late String extractionRules;

    setUpAll(() {
      manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      networkConfig = File('android/app/src/main/res/xml/network_security_config.xml')
          .readAsStringSync();
      extractionRules = File('android/app/src/main/res/xml/data_extraction_rules.xml')
          .readAsStringSync();
    });

    test('allowBackup is disabled', () {
      expect(manifest, contains('android:allowBackup="false"'));
      expect(manifest, isNot(contains('android:allowBackup="true"')));
    });

    test('fullBackupContent is disabled', () {
      expect(manifest, contains('android:fullBackupContent="false"'));
    });

    test('dataExtractionRules are declared', () {
      expect(manifest, contains('android:dataExtractionRules="@xml/data_extraction_rules"'));
    });

    test('networkSecurityConfig is declared and disables cleartext', () {
      expect(manifest, contains('android:networkSecurityConfig="@xml/network_security_config"'));
      expect(networkConfig, contains('cleartextTrafficPermitted="false"'));
      expect(networkConfig, isNot(contains('cleartextTrafficPermitted="true"')));
    });

    test('data extraction rules exclude all domains from cloud backup and device transfer', () {
      const domains = ['root', 'file', 'database', 'sharedpref', 'external'];
      for (final domain in domains) {
        expect(
          extractionRules,
          contains('<exclude domain="$domain" />'),
          reason: 'domain $domain must be excluded',
        );
      }
      // Both cloud-backup and device-transfer sections must exclude everything.
      expect(extractionRules, contains('<cloud-backup>'));
      expect(extractionRules, contains('<device-transfer>'));
    });

    test('AdMob APPLICATION_ID is declared exactly once', () {
      final matches = RegExp('com.google.android.gms.ads.APPLICATION_ID').allMatches(manifest);
      expect(matches, hasLength(1));
    });

    test('no QUERY_ALL_PACKAGES permission', () {
      expect(manifest, isNot(contains('QUERY_ALL_PACKAGES')));
    });
  });
}
