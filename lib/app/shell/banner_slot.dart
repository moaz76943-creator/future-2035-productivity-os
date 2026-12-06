import 'dart:io' show Platform;

import 'package:material_ui/material_ui.dart';

/// Fixed-size home of the bottom ad banner (layout only; the ad itself lives in
/// `core/ads`). Where ads can show, the slot always keeps the height of a standard
/// 320x50 banner, so the navigation bar and every screen above it keep the exact same
/// size whether the ad is loading, failed, retried or shown: nothing jumps, nothing is
/// squeezed. The ad is centred and clipped to the slot, so it can never spill over the
/// bar or a neighbouring box. Where ads never show (not Android) it takes no space.
class BannerSlot extends StatelessWidget {
  const BannerSlot({super.key, required this.child, this.forceEnabled});

  /// Height of the standard banner (AdSize.banner is 320x50).
  static const height = 50.0;

  final Widget child;

  /// Null = decided by the platform; tests force it.
  final bool? forceEnabled;

  bool get enabled => forceEnabled ?? Platform.isAndroid;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ClipRect(child: Center(child: child)),
    );
  }
}
