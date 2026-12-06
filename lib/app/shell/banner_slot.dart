import 'dart:io' show Platform;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Home of the bottom ad banner under the navigation bar (layout only; the ad itself
/// lives in `core/ads`). The slot is as tall as a standard 320x50 banner only while an ad
/// is really on screen. Until then (loading, no consent, no fill, offline) it takes no
/// space, so the navigation bar sits where it normally does instead of floating above an
/// empty strip. It grows and shrinks smoothly, and is clipped, so an ad can never spill
/// over the bar or a neighbouring box. Where ads never show (not Android) it stays at zero.
///
/// The slot learns whether an ad is shown by measuring its child (an ad that is not
/// loaded renders nothing), so the ads code itself is not touched.
class BannerSlot extends StatefulWidget {
  const BannerSlot({super.key, required this.child, this.forceEnabled, this.onShownChanged});

  /// Height of the standard banner (AdSize.banner is 320x50).
  static const height = 50.0;

  final Widget child;

  /// Null = decided by the platform; tests force it.
  final bool? forceEnabled;

  /// Told after layout whenever an ad appears or disappears, so pages can adapt
  /// their bottom space to the real bar height.
  final ValueChanged<bool>? onShownChanged;

  bool get enabled => forceEnabled ?? Platform.isAndroid;

  @override
  State<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<BannerSlot> {
  final _probe = GlobalKey();
  bool _shown = false;
  bool _scheduled = false;

  /// One measurement per frame, after layout, so it never runs while building.
  void _scheduleMeasure() {
    if (_scheduled) return;
    _scheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;
      final box = _probe.currentContext?.findRenderObject();
      final shown = box is RenderBox && box.hasSize && box.size.height > 0;
      if (shown == _shown) return;
      setState(() => _shown = shown);
      widget.onShownChanged?.call(shown);
    });
  }

  @override
  void initState() {
    super.initState();
    _scheduleMeasure();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();
    return NotificationListener<SizeChangedLayoutNotification>(
      onNotification: (_) {
        _scheduleMeasure();
        return false;
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        width: double.infinity,
        height: _shown ? BannerSlot.height : 0,
        child: ClipRect(
          child: OverflowBox(
            minWidth: 0,
            minHeight: 0,
            maxHeight: BannerSlot.height,
            child: SizeChangedLayoutNotifier(
              child: KeyedSubtree(key: _probe, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
