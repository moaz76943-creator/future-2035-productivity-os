import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/app/shell/banner_slot.dart';
import 'package:future_os/core/ads/bottom_banner_ad_widget.dart';

const _adKey = Key('ad');

/// A 360-wide column like the shell's bottom bar: a 68-high "bar", then the banner slot.
Widget _shell(TextDirection dir, Widget slotChild, {ValueChanged<bool>? onShown}) => Directionality(
  textDirection: dir,
  child: Align(
    alignment: AlignmentDirectional.topStart,
    child: SizedBox(
      width: 360,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(key: Key('bar'), height: 68),
          BannerSlot(forceEnabled: true, onShownChanged: onShown, child: slotChild),
        ],
      ),
    ),
  ),
);

void main() {
  for (final dir in TextDirection.values) {
    group('in ${dir.name.toUpperCase()}', () {
      testWidgets('no ad: no gap under the bar', (tester) async {
        await tester.pumpWidget(_shell(dir, const SizedBox.shrink()));
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(BannerSlot)).height, 0);
        expect(tester.getSize(find.byType(Column)).height, 68);
      });

      testWidgets('an ad opens the slot below the bar and centres itself; the bar never moves', (
        tester,
      ) async {
        final loaded = ValueNotifier<bool>(false);
        addTearDown(loaded.dispose);
        final shown = <bool>[];
        await tester.pumpWidget(
          _shell(
            dir,
            ValueListenableBuilder<bool>(
              valueListenable: loaded,
              builder: (_, on, _) => on
                  ? const SizedBox(key: _adKey, width: 320, height: 50)
                  : const SizedBox.shrink(),
            ),
            onShown: shown.add,
          ),
        );
        await tester.pumpAndSettle();
        final barTop = tester.getTopLeft(find.byKey(const Key('bar')));

        loaded.value = true;
        await tester.pumpAndSettle();

        expect(tester.getSize(find.byType(BannerSlot)), const Size(360, BannerSlot.height));
        expect(tester.getSize(find.byType(Column)).height, 68 + BannerSlot.height);
        expect(tester.getTopLeft(find.byKey(const Key('bar'))), barTop);
        // Same centre in both directions: the banner is not pushed to one side.
        expect(
          tester.getCenter(find.byKey(_adKey)).dx - tester.getTopLeft(find.byType(Column)).dx,
          180,
        );
        expect(tester.getTopLeft(find.byKey(_adKey)).dy, 68);

        loaded.value = false;
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(Column)).height, 68);
        expect(shown, [true, false]);
      });

      testWidgets('a banner wider than the slot stays clipped inside it', (tester) async {
        await tester.pumpWidget(_shell(dir, const SizedBox(key: _adKey, width: 900, height: 300)));
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(BannerSlot)), const Size(360, BannerSlot.height));
        expect(find.byType(ClipRect), findsWidgets);
      });
    });
  }

  testWidgets('the real ad widget shows nothing and asks for nothing where ads cannot run', (
    tester,
  ) async {
    // The host is not an Android phone, so the ads plugin is never touched.
    for (final enable in [true, false]) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: BannerSlot(
              key: UniqueKey(),
              forceEnabled: true,
              child: BottomBannerAdWidget(useProductionUnit: true, enableAds: enable),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(BannerSlot)).height, 0);
      expect(tester.takeException(), isNull);
    }
  });
}
