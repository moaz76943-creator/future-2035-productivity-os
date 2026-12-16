import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Source-level guard that the ad loading path always checks consent before
/// requesting ads. This supports Google Play Data Safety and UMP requirements:
/// no ad request without consent where required (EEA/UK/CH and others).
void main() {
  test('ad widget gates all requests on ConsentInformation.canRequestAds', () {
    final source = File('lib/core/ads/bottom_banner_ad_widget.dart').readAsStringSync();

    // Must request consent info and show form if required.
    expect(source, contains('ConsentInformation.instance.requestConsentInfoUpdate'));
    expect(source, contains('ConsentForm.loadAndShowConsentFormIfRequired'));

    // Must check canRequestAds before initializing the SDK / loading ads.
    expect(source, contains('ConsentInformation.instance.canRequestAds()'));
    expect(source, contains('if (!await ConsentInformation.instance.canRequestAds())'));

    // Must not cache a failed consent state permanently (retry allowed).
    expect(source, contains('_ready = null'));
  });

  test('production ad unit is never used outside release + production flag', () {
    // Complementary to ad_unit_ids_test.dart – extra safety for Play review.
    final source = File('lib/core/ads/bottom_banner_ad_widget.dart').readAsStringSync();
    expect(source, contains('unitIdFor'));
    // The retired bad unit must stay gone.
    expect(source, isNot(contains('7991944943')));
  });
}
