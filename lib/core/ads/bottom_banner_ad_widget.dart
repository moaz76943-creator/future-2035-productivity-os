import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show debugPrint, kReleaseMode, visibleForTesting;
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

class BottomBannerAdWidget extends StatefulWidget {
  const BottomBannerAdWidget({
    super.key,
    this.useProductionUnit = false,
    this.enableAds = const bool.fromEnvironment('ENABLE_ADS', defaultValue: true),
    this.visible = true,
  });

  final bool useProductionUnit;
  final bool enableAds;

  /// Whether the strip is on screen right now. The ad still loads while
  /// stepped aside, but its platform view is only inserted while visible:
  /// inserting it into a collapsed, semantics-hidden strip and later
  /// revealing it crashes Flutter semantics geometry (Null check in
  /// _updateSemanticsNodeGeometry, emulator runs 52106951848 and later).
  /// Once inserted it stays inserted; hiding is collapse and clip only.
  final bool visible;

  static const String _testBannerUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const String _prodBannerUnitId = 'ca-app-pub-1427592517924252/6106996237';

  /// The unit that is requested: the real one only in a Release build, Google's
  /// test unit in Debug and Profile, so our own runs never count as real traffic.
  @visibleForTesting
  static String unitIdFor({required bool production, required bool releaseMode}) =>
      production && releaseMode ? _prodBannerUnitId : _testBannerUnitId;

  /// Ad failures are logged (never shown to the user) so a missing banner can be
  /// diagnosed from `adb logcat | grep BannerAd`. Contains no user data.
  static void _log(String message) => debugPrint('BannerAd: $message');

  @override
  State<BottomBannerAdWidget> createState() => _BottomBannerAdWidgetState();
}

class _BottomBannerAdWidgetState extends State<BottomBannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  /// Latched when the loaded ad's platform view first enters the tree
  /// (only while visible); reset when that ad fails or is replaced, so a
  /// fresh ad is again inserted only while visible.
  bool _inserted = false;
  int _attempts = 0;
  Timer? _retry;

  // The real phone only: widget tests run on the host, where the ads plugin
  // does not exist (defaultTargetPlatform says "android" there too).
  bool get _canShowAds => widget.enableAds && Platform.isAndroid;

  String get _adUnitId => BottomBannerAdWidget.unitIdFor(
    production: widget.useProductionUnit,
    releaseMode: kReleaseMode,
  );

  @override
  void initState() {
    super.initState();
    if (_canShowAds) {
      unawaited(_loadAd());
    }
  }

  /// Runs once per app start: asks for ad consent where the law needs it
  /// (Google's consent form, shown only in regions that require one), then
  /// starts the ads SDK. Ads load only when consent allows them.
  static Future<bool>? _ready;
  static Future<bool> _prepare() async {
    final consent = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((error) {
        if (error != null) {
          BottomBannerAdWidget._log('consent form error ${error.errorCode}: ${error.message}');
        }
        consent.complete();
      }),
      (error) {
        BottomBannerAdWidget._log('consent info error ${error.errorCode}: ${error.message}');
        consent.complete();
      },
    );
    await consent.future;
    if (!await ConsentInformation.instance.canRequestAds()) {
      BottomBannerAdWidget._log('consent does not allow ad requests yet');
      return false;
    }
    await MobileAds.instance.initialize();
    BottomBannerAdWidget._log('SDK initialized');
    return true;
  }

  Future<void> _loadAd() async {
    try {
      final ready = await (_ready ??= _prepare());
      if (!ready) {
        _ready = null; // Not cached: a later retry may find consent granted.
        _scheduleRetry();
        return;
      }
    } on Object catch (e) {
      BottomBannerAdWidget._log('SDK/consent setup failed: $e');
      _ready = null; // No consent service or SDK right now: try again later.
      _scheduleRetry();
      return;
    }
    if (!mounted) return;
    BottomBannerAdWidget._log('requesting $_adUnitId (release build: $kReleaseMode)');
    final ad = BannerAd(
      adUnitId: _adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          BottomBannerAdWidget._log('loaded');
          _attempts = 0; // A success earns the next failure a fresh set of retries.
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _bannerAd = ad as BannerAd;
            _isLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          BottomBannerAdWidget._log(
            'failed to load: code ${error.code}, domain ${error.domain}, ${error.message}',
          );
          ad.dispose();
          if (mounted) {
            setState(() {
              _bannerAd = null;
              _isLoaded = false;
              _inserted = false;
            });
            _scheduleRetry();
          }
        },
      ),
    );
    // A failed load must never reach the user as an error; the banner just stays hidden.
    unawaited(
      ad.load().catchError((Object e) {
        BottomBannerAdWidget._log('load() threw: $e');
        return ad.dispose();
      }),
    );
  }

  /// A recoverable failure (no network, no fill) must not hide the banner for
  /// the whole session: retry up to 4 times with growing delays (30s, 60s, ...).
  void _scheduleRetry() {
    if (!mounted || _attempts >= 4) return;
    _attempts++;
    _retry?.cancel();
    _retry = Timer(Duration(seconds: 30 * _attempts), () {
      if (mounted) unawaited(_loadAd());
    });
  }

  @override
  void dispose() {
    _retry?.cancel();
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_canShowAds || !_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }
    if (!widget.visible && !_inserted) {
      // Loaded while stepped aside: keep the platform view out of the
      // tree until the strip is visible again (see [visible]).
      return const SizedBox.shrink();
    }
    _inserted = true;
    return SizedBox(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
