import 'package:future_os/app/shell/app_shell.dart';
import 'package:future_os/app/shell/banner_slot.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 360, child: child),
  ),
);

void main() {
  testWidgets('takes no space until an ad is really shown', (tester) async {
    await tester.pumpWidget(_host(const BannerSlot(forceEnabled: true, child: SizedBox.shrink())));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(BannerSlot)).height, 0);
  });

  testWidgets('opens to one banner height, even for a misbehaving creative', (tester) async {
    for (final ad in <Widget>[
      const SizedBox(width: 320, height: 50),
      const SizedBox(width: 900, height: 300),
    ]) {
      final shown = <bool>[];
      await tester.pumpWidget(
        _host(
          BannerSlot(
            key: UniqueKey(), // a fresh slot per creative
            forceEnabled: true,
            onShownChanged: shown.add,
            child: ad,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(BannerSlot)), const Size(360, BannerSlot.height));
      expect(shown, [true]);
    }
  });

  testWidgets('grows when an ad loads and shrinks back when it goes', (tester) async {
    final loaded = ValueNotifier<bool>(false);
    addTearDown(loaded.dispose);
    final shown = <bool>[];
    await tester.pumpWidget(
      _host(
        BannerSlot(
          forceEnabled: true,
          onShownChanged: shown.add,
          child: ValueListenableBuilder<bool>(
            valueListenable: loaded,
            builder: (_, on, _) =>
                on ? const SizedBox(width: 320, height: 50) : const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(BannerSlot)).height, 0);

    loaded.value = true;
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(BannerSlot)).height, BannerSlot.height);

    loaded.value = false;
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(BannerSlot)).height, 0);
    expect(shown, [true, false]);
  });

  testWidgets('takes no space where ads never show', (tester) async {
    await tester.pumpWidget(
      _host(const BannerSlot(forceEnabled: false, child: SizedBox(width: 320, height: 50))),
    );
    expect(tester.getSize(find.byType(BannerSlot)).height, 0);
  });

  testWidgets('pages reserve the bar, plus the banner only while an ad is shown', (tester) async {
    final shown = ValueNotifier<bool>(false);
    addTearDown(shown.dispose);
    late double height;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ShellScope(
          notifier: shown,
          child: Builder(
            builder: (context) {
              height = ShellScope.navHeightOf(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(height, ShellScope.barHeight);
    shown.value = true;
    await tester.pump();
    expect(height, ShellScope.barHeight + BannerSlot.height);
  });

  testWidgets('outside the shell nothing is reserved', (tester) async {
    late double height;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          height = ShellScope.navHeightOf(context);
          return const SizedBox();
        },
      ),
    );
    expect(height, 0);
  });
}
