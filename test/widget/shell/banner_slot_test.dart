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
  testWidgets('keeps one fixed height whether the ad is missing, small or oversized', (
    tester,
  ) async {
    for (final ad in <Widget>[
      const SizedBox.shrink(),
      const SizedBox(width: 320, height: 50),
      const SizedBox(width: 900, height: 300), // a misbehaving creative
    ]) {
      await tester.pumpWidget(_host(BannerSlot(forceEnabled: true, child: ad)));
      expect(tester.getSize(find.byType(BannerSlot)), const Size(360, BannerSlot.height));
    }
  });

  testWidgets('takes no space where ads never show', (tester) async {
    await tester.pumpWidget(
      _host(const BannerSlot(forceEnabled: false, child: SizedBox(width: 320, height: 50))),
    );
    expect(tester.getSize(find.byType(BannerSlot)).height, 0);
  });

  test('pages reserve the navigation bar plus the whole banner slot', () {
    expect(ShellScope.navHeight, greaterThanOrEqualTo(68 + BannerSlot.height));
  });
}
