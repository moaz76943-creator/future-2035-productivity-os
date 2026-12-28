import 'dart:io';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/ads/bottom_banner_ad_widget.dart';

/// Ids copied from the AdMob console (app "com.deepfocus.study", unit "bottom_banner").
const _consoleBannerUnit = 'ca-app-pub-1427592517924252/6106996237';
const _consoleAppId = 'ca-app-pub-1427592517924252~6873282990';
const _googleTestBannerUnit = 'ca-app-pub-3940256099942544/6300978111';

/// The wrong unit that used to ship; it must never come back.
const _retiredUnitSuffix = '7991944943';

final _adId = RegExp(r'ca-app-pub-\d+[~/]\d+');

Iterable<File> _sources() => [
  for (final dir in ['lib', 'android/app/src'])
    ...Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => const ['.dart', '.kt', '.java', '.xml'].any(f.path.endsWith)),
];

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

    test('a test run is never a Release build, so it can never request the real unit', () {
      expect(kReleaseMode, isFalse);
      expect(
        BottomBannerAdWidget.unitIdFor(production: true, releaseMode: kReleaseMode),
        _googleTestBannerUnit,
      );
    });

    test('the production unit and the test unit are different ids', () {
      expect(_consoleBannerUnit, isNot(_googleTestBannerUnit));
      expect(
        BottomBannerAdWidget.unitIdFor(production: true, releaseMode: true),
        isNot(BottomBannerAdWidget.unitIdFor(production: true, releaseMode: false)),
      );
    });
  });

  group('ids in the sources', () {
    test('Android manifest declares the AdMob app id exactly once', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('android:value="$_consoleAppId"'));
      expect(
        RegExp('com.google.android.gms.ads.APPLICATION_ID').allMatches(manifest),
        hasLength(1),
      );
    });

    test('the retired unit id appears nowhere in lib/ or android/', () {
      for (final f in _sources()) {
        expect(
          f.readAsStringSync(),
          isNot(contains(_retiredUnitSuffix)),
          reason: '${f.path} still carries the retired banner unit',
        );
      }
    });

    test('only the pinned AdMob ids exist in lib/ and android/', () {
      final found = <String>{
        for (final f in _sources()) ..._adId.allMatches(f.readAsStringSync()).map((m) => m[0]!),
      };
      expect(found, {_consoleAppId, _consoleBannerUnit, _googleTestBannerUnit});
    });

    test('the app-wide banner asks for the production unit (Release decides which is used)', () {
      final banner = File('lib/app/shell/global_banner.dart').readAsStringSync();
      expect(banner, contains('BottomBannerAdWidget(useProductionUnit: true, visible: !hidden)'));
    });

    test('exactly one banner exists, and the app puts it under every page', () {
      final users = _sources()
          .where((f) => f.readAsStringSync().contains('BottomBannerAdWidget('))
          .map((f) => f.path.split('/').last)
          .toSet();
      expect(users, {'global_banner.dart', 'bottom_banner_ad_widget.dart'});
      expect(File('lib/app/app.dart').readAsStringSync(), contains('GlobalBanner('));
    });
  });
}
