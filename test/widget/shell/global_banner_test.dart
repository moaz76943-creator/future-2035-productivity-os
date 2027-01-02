import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/shell/banner_slot.dart';
import 'package:future_os/app/shell/global_banner.dart';

const _adKey = Key('ad');
const _pageKey = Key('page');

Widget _app({
  required Widget ad,
  bool? enabled = true,
  EdgeInsets padding = EdgeInsets.zero,
  EdgeInsets insets = EdgeInsets.zero,
  Widget? page,
  String? location,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 360,
      height: 800,
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(360, 800),
          padding: padding,
          viewPadding: padding,
          viewInsets: insets,
        ),
        child: GlobalBanner(
          forceEnabled: enabled,
          ad: ad,
          location: location,
          child: page ?? const SizedBox.expand(key: _pageKey),
        ),
      ),
    ),
  ),
);

void _test(String name, Future<void> Function(WidgetTester tester) body) {
  testWidgets(name, (tester) async {
    // A phone-sized screen, so the numbers below do not depend on the default test surface.
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await body(tester);
  });
}

void main() {
  _test('without an ad the page keeps the whole screen', (tester) async {
    await tester.pumpWidget(_app(ad: const SizedBox.shrink()));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(_pageKey)), const Size(360, 800));
  });

  _test('with an ad it sits at the very bottom and the page ends above it', (tester) async {
    await tester.pumpWidget(_app(ad: const SizedBox(key: _adKey, width: 320, height: 50)));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(_pageKey)).height, 800 - BannerSlot.height);
    expect(tester.getBottomLeft(find.byKey(_adKey)).dy, 800);
    expect(tester.getCenter(find.byKey(_adKey)).dx, 180);
  });

  _test('the banner takes the system bottom inset, the page above does not repeat it', (
    tester,
  ) async {
    double? pageInset;
    await tester.pumpWidget(
      _app(
        ad: const SizedBox(key: _adKey, width: 320, height: 50),
        padding: const EdgeInsets.only(bottom: 24),
        page: Builder(
          builder: (context) {
            pageInset = MediaQuery.paddingOf(context).bottom;
            return const SizedBox.expand(key: _pageKey);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(pageInset, 0);
    expect(tester.getBottomLeft(find.byKey(_adKey)).dy, 800 - 24);
    expect(tester.getSize(find.byKey(_pageKey)).height, 800 - 24 - BannerSlot.height);
  });

  _test('without an ad the system inset still reaches the page', (tester) async {
    double? pageInset;
    await tester.pumpWidget(
      _app(
        ad: const SizedBox.shrink(),
        padding: const EdgeInsets.only(bottom: 24),
        page: Builder(
          builder: (context) {
            pageInset = MediaQuery.paddingOf(context).bottom;
            return const SizedBox.expand(key: _pageKey);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(pageInset, 24);
  });

  _test('the banner steps aside while the keyboard is open and returns after', (tester) async {
    const ad = SizedBox(key: _adKey, width: 320, height: 50);
    await tester.pumpWidget(_app(ad: ad));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(_pageKey)).height, 750);

    await tester.pumpWidget(_app(ad: ad, insets: const EdgeInsets.only(bottom: 300)));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(_pageKey)).height, 800);

    await tester.pumpWidget(_app(ad: ad));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(_pageKey)).height, 750);
  });

  _test('the page keeps its state when the ad appears or goes away', (tester) async {
    final shown = ValueNotifier<bool>(false);
    addTearDown(shown.dispose);
    var inits = 0;
    final page = _Probe(onInit: () => inits++);
    await tester.pumpWidget(
      _app(
        page: page,
        ad: ValueListenableBuilder<bool>(
          valueListenable: shown,
          builder: (_, on, _) =>
              on ? const SizedBox(key: _adKey, width: 320, height: 50) : const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    shown.value = true;
    await tester.pumpAndSettle();
    shown.value = false;
    await tester.pumpAndSettle();
    expect(inits, 1);
  });

  _test('T27: the last action of a long page scrolls clear of banner and inset', (tester) async {
    // The geometry above proves the page ends above the banner. This is
    // the learner's version of the same fact: scrolling a long lesson to
    // its end leaves the last button wholly on screen, not half under
    // the ad. Whether a banner belongs under a lesson at all is Omran's
    // open decision; that it cannot cover the work is not.
    await tester.pumpWidget(
      _app(
        ad: const SizedBox(key: _adKey, width: 320, height: 50),
        padding: const EdgeInsets.only(bottom: 24),
        page: ListView(
          children: [
            for (var i = 0; i < 40; i++) SizedBox(height: 60, child: Text('row $i')),
            const SizedBox(key: Key('lastAction'), height: 56, child: Text('done')),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    scroll.position.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    final last = tester.getRect(find.byKey(const Key('lastAction')));
    final ad = tester.getRect(find.byKey(_adKey));
    expect(last.bottom, lessThanOrEqualTo(ad.top));
    expect(last.height, 56); // whole, not clipped to what fit
  });

  _test('the banner steps aside on focus, immersive, review and game', (tester) async {
    const ad = SizedBox(key: _adKey, width: 320, height: 50);
    for (final location in [
      '/focus',
      '/focus-immersive',
      '/flashcards-daily',
      '/flashcards/deck1/review',
      '/flashcards/deck1/game',
    ]) {
      await tester.pumpWidget(_app(ad: ad, location: location));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(_pageKey)).height,
        800,
        reason: 'no banner strip under $location',
      );
    }
    // And it is back on an ordinary page, ad still loaded.
    await tester.pumpWidget(_app(ad: ad, location: '/learn/de/words'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(_pageKey)).height, 750);
  });

  _test('a lesson surface suppresses the banner while it is mounted', (tester) async {
    const ad = SizedBox(key: _adKey, width: 320, height: 50);
    await tester.pumpWidget(
      _app(ad: ad, page: const BannerSuppressed(child: SizedBox.expand(key: _pageKey))),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(_pageKey)).height, 800);
    expect(bannerSuppression.value, 1);

    await tester.pumpWidget(_app(ad: ad));
    await tester.pumpAndSettle();
    expect(bannerSuppression.value, 0);
    expect(tester.getSize(find.byKey(_pageKey)).height, 750);
  });

  _test('the ad mounts only while visible and stays mounted stepped aside', (tester) async {
    // Regression contract for the emulator semantics crash: the ad (a
    // platform view) must never be mounted, nor its semantics branch
    // excluded/unexcluded, while the strip is stepped aside. It mounts
    // on the first visible frame, then stays mounted, collapsed,
    // touch-ignored and semantics-hidden while stepped aside.
    final handle = tester.ensureSemantics();
    final ad = Semantics(
      label: 'ad',
      child: const SizedBox(key: _adKey, width: 320, height: 50),
    );
    await tester.pumpWidget(_app(ad: ad, location: '/focus'));
    await tester.pumpAndSettle();
    expect(find.byKey(_adKey), findsNothing, reason: 'not mounted while stepped aside');
    expect(find.bySemanticsLabel('ad'), findsNothing);
    expect(tester.getSize(find.byKey(_pageKey)).height, 800);

    await tester.pumpWidget(_app(ad: ad, location: '/'));
    await tester.pumpAndSettle();
    expect(find.byKey(_adKey), findsOneWidget);
    expect(find.bySemanticsLabel('ad'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('ad')).flagsCollection.isHidden,
      isFalse,
    );
    expect(tester.getSize(find.byKey(_pageKey)).height, 750);

    await tester.pumpWidget(_app(ad: ad, location: '/focus'));
    await tester.pumpAndSettle();
    expect(find.byKey(_adKey), findsOneWidget, reason: 'stays mounted, no reload');
    expect(
      tester.getSemantics(find.bySemanticsLabel('ad')).flagsCollection.isHidden,
      isTrue,
      reason: 'semantics hidden, not excluded, while stepped aside',
    );
    expect(tester.getSize(find.byKey(_pageKey)).height, 800);
    handle.dispose();
  });

  _test('where ads never run the child is returned untouched', (tester) async {
    await tester.pumpWidget(
      _app(ad: const SizedBox(key: _adKey, width: 320, height: 50), enabled: false),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BannerSlot), findsNothing);
    expect(tester.getSize(find.byKey(_pageKey)), const Size(360, 800));
  });
}

class _Probe extends StatefulWidget {
  const _Probe({required this.onInit});
  final VoidCallback onInit;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand(key: _pageKey);
}
