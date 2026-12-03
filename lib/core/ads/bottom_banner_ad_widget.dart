import 'dart:async';
import 'dart:io' show Platform;

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

class BottomBannerAdWidget extends StatefulWidget {
  const BottomBannerAdWidget({
    super.key,
    this.useProductionUnit = false,
    this.enableAds = const bool.fromEnvironment('ENABLE_ADS', defaultValue: true),
  });

  final bool useProductionUnit;
  final bool enableAds;

  static const String _testBannerUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const String _prodBannerUnitId = 'ca-app-pub-1427592517924252/7991944943';

  @override
  State<BottomBannerAdWidget> createState() => _BottomBannerAdWidgetState();
}

class _BottomBannerAdWidgetState extends State<BottomBannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  int _attempts = 0;
  Timer? _retry;

  // The real phone only: widget tests run on the host, where the ads plugin
  // does not exist (defaultTargetPlatform says "android" there too).
  bool get _canShowAds => widget.enableAds && Platform.isAndroid;

  String get _adUnitId => widget.useProductionUnit
      ? BottomBannerAdWidget._prodBannerUnitId
      : BottomBannerAdWidget._testBannerUnitId;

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
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => consent.complete()),
      (_) => consent.complete(),
    );
    await consent.future;
    if (!await ConsentInformation.instance.canRequestAds()) return false;
    await MobileAds.instance.initialize();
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
    } on Object {
      _ready = null; // No consent service or SDK right now: try again later.
      _scheduleRetry();
      return;
    }
    if (!mounted) return;
    final ad = BannerAd(
      adUnitId: _adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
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
          ad.dispose();
          if (mounted) {
            setState(() {
              _bannerAd = null;
              _isLoaded = false;
            });
            _scheduleRetry();
          }
        },
      ),
    );
    // A failed load must never reach the user as an error; the banner just stays hidden.
    unawaited(ad.load().catchError((Object _) => ad.dispose()));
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
    return SizedBox(
      width: _bannerAd!.size.width.toDouble(),
      height: _bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
