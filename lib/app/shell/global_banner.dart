import 'dart:io' show Platform;

import 'package:material_ui/material_ui.dart';

import '../../core/ads/bottom_banner_ad_widget.dart';
import '../../core/theme/deep_focus_visuals.dart';
import 'banner_slot.dart';

/// The one ad banner of the whole app. It lives above the navigator, at the very bottom
/// of the screen, so it looks and behaves the same on every page: the five tabs, pages
/// pushed over them (goals, habits, new task, decks, sounds, focus), and any page added
/// later. Pages, sheets and dialogs are laid out above it and can never cover it.
///
/// The banner has one fixed ad, created once, so moving between pages never reloads it
/// or makes it flicker. It takes no space until an ad is really shown (see [BannerSlot]),
/// and steps aside while the keyboard is open. Where ads never run (not Android, tests)
/// the child is returned untouched.
class GlobalBanner extends StatefulWidget {
  const GlobalBanner({super.key, required this.child, this.forceEnabled, this.ad});

  /// The app content (the navigator).
  final Widget child;

  /// Null = decided by the platform; tests force it.
  final bool? forceEnabled;

  /// Tests pass a stand-in for the ad; the app uses the production banner.
  final Widget? ad;

  @override
  State<GlobalBanner> createState() => _GlobalBannerState();
}

class _GlobalBannerState extends State<GlobalBanner> {
  bool _shown = false;

  bool get _enabled => widget.forceEnabled ?? Platform.isAndroid;

  @override
  Widget build(BuildContext context) {
    if (!_enabled) return widget.child;
    final mq = MediaQuery.of(context);
    final keyboardOpen = mq.viewInsets.bottom > 0;
    // The strip under the pages takes the system bottom inset once an ad is shown, so the
    // pages above must not reserve it a second time. The widget tree keeps one shape
    // either way, so the navigator is never rebuilt from scratch.
    final content = MediaQuery(
      data: _shown
          ? mq.copyWith(
              padding: mq.padding.copyWith(bottom: 0),
              viewPadding: mq.viewPadding.copyWith(bottom: 0),
            )
          : mq,
      child: widget.child,
    );
    return Column(
      children: [
        Expanded(child: content),
        Offstage(
          offstage: keyboardOpen,
          child: ColoredBox(
            color: _shown ? DeepFocusVisuals.canvasLight : Colors.transparent,
            child: Padding(
              padding: EdgeInsets.only(bottom: _shown ? mq.viewPadding.bottom : 0),
              child: BannerSlot(
                forceEnabled: true,
                onShownChanged: (shown) {
                  if (mounted && shown != _shown) setState(() => _shown = shown);
                },
                child: widget.ad ?? const BottomBannerAdWidget(useProductionUnit: true),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
