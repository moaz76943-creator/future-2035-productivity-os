import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Gap kept between a sheet's last control and the system navigation bar
/// (gesture bar or three buttons) or the keyboard.
const double kSheetBottomGap = 12;

/// Smallest bottom space a sheet keeps, even on phones that report no
/// navigation bar inset.
const double kSheetMinBottom = 16;

/// Space a sheet keeps free at its bottom: the keyboard when open, otherwise
/// the navigation bar (never less than [kSheetMinBottom]), plus a small gap.
///
/// Uses `viewPadding`, not `padding`: inside a modal route `padding` can be
/// zeroed, `viewPadding` always holds the real system bar.
double sheetSafeBottom(MediaQueryData mq) =>
    math.max(mq.viewInsets.bottom, math.max(mq.viewPadding.bottom, kSheetMinBottom)) +
    kSheetBottomGap;

/// `showModalBottomSheet` for the whole app: opens on the root navigator (above
/// the app's floating bar) and keeps every sheet's content above the system
/// navigation bar and the keyboard on every phone size.
///
/// The content is wrapped in [SheetBottomGuard], which pads the bottom once and
/// then clears that inset from the content's `MediaQuery`, so sheets that also
/// pad with `sheetBottomInset` are never padded twice.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = true,
  bool? showDragHandle,
  bool isDismissible = true,
  bool enableDrag = true,
  BoxConstraints? constraints,
  Color? backgroundColor,
  ShapeBorder? shape,
  Clip? clipBehavior,
  Color? barrierColor,
  RouteSettings? routeSettings,
}) =>
    showModalBottomSheet<T>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      showDragHandle: showDragHandle,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      constraints: constraints,
      backgroundColor: backgroundColor,
      shape: shape,
      clipBehavior: clipBehavior,
      barrierColor: barrierColor,
      routeSettings: routeSettings,
      builder: (c) => SheetBottomGuard(child: builder(c)),
    );

/// Keeps [child] above the navigation bar and keyboard (see [sheetSafeBottom]).
class SheetBottomGuard extends StatelessWidget {
  const SheetBottomGuard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: sheetSafeBottom(mq)),
      child: MediaQuery(
        data: mq.copyWith(
          padding: mq.padding.copyWith(bottom: 0),
          viewPadding: mq.viewPadding.copyWith(bottom: 0),
          viewInsets: mq.viewInsets.copyWith(bottom: 0),
        ),
        child: child,
      ),
    );
  }
}
