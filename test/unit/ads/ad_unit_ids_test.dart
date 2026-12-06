import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/ads/bottom_banner_ad_widget.dart';

/// Ids copied from the AdMob console (app "com.deepfocus.study", unit "bottom_banner").
const _consoleBannerUnit = 'ca-app-pub-1427592517924252/6106996237';
const _consoleAppId = 'ca-app-pub-1427592517924252~6873282990';
const _googleTestBannerUnit = 'ca-app-pub-3940256099942544/6300978111';

void main() {
  group('banner unit id', () {
    test('Release with the production flag requests the AdMob console unit', () {
      expect(
        BottomBannerAdWidget.unitIdFor(production: true, releaseMode: true),
        _consoleBannerUnit,
      );
    });

    test('Debug and Profile always use Google test unit, even when production is asked', () {
      expect(
        BottomBannerAdWidget.unitIdFor(production: true, releaseMode: false),
        _googleTestBannerUnit,
      );
    });

    test('without the production flag the test unit is used in every mode', () {
      for (final release in [true, false]) {
        expect(
          BottomBannerAdWidget.unitIdFor(production: false, releaseMode: release),
          _googleTestBannerUnit,
        );
      }
    });
  });

  group('sources', () {
    test('Android manifest keeps the AdMob app id', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('android:value="$_consoleAppId"'));
    });

    test('the old, wrong unit id is gone and the console unit is the only production unit', () {
      final source = File('lib/core/ads/bottom_banner_ad_widget.dart').readAsStringSync();
      expect(source, isNot(contains('7991944943')));
      expect(RegExp('ca-app-pub-1427592517924252/\\d+').allMatches(source).map((m) => m[0]), [
        _consoleBannerUnit,
      ]);
    });
  });
}
