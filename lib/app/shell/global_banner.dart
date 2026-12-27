import 'dart:io' show Platform;

import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:material_ui/material_ui.dart';

import '../../core/ads/bottom_banner_ad_widget.dart';
import '../../core/theme/deep_focus_visuals.dart';
import 'banner_slot.dart';

/// How many lesson/immersive surfaces are on screen right now. While this
/// is above zero the banner steps aside: a lesson, a review and the
/// immersive focus screen are the learner's work, and an ad strip under
/// them — worse, one that arrives mid-lesson and shifts everything up —
/// is exactly the annoyance the owner ruled out. The ad itself stays
/// loaded offstage, so returning to a normal page shows it at once with
/// no reload and no flicker.
final bannerSuppression = ValueNotifier<int>(0);

/// Wraps a lesson/immersive surface so the banner steps aside while it is
/// mounted, however it was reached (a route, a sheet, a tab body).
class BannerSuppressed extends StatefulWidget {
  const BannerSuppressed({super.key, required this.child});

  final Widget child;

  @override
  State<BannerSuppressed> createState() => _BannerSuppressedState();
}

class _BannerSuppressedState extends State<BannerSuppressed> {
  // The count changes after the frame, never during it: this widget mounts
  // and unmounts inside the navigator the banner wraps, and notifying the
  // banner mid-build (or with the tree locked on dispose) is an error.
  // One frame of banner at the lesson's entrance is the price, and the
  // lesson's own transition covers it.
  bool _counted = false;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _counted) return;
      _counted = true;
      bannerSuppression.value++;
    });
  }

  @override
  void dispose() {
    if (_counted) {
      _counted = false;
      SchedulerBinding.instance.addPostFrameCallback((_) => bannerSuppression.value--);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The one ad banner of the whole app. It lives above the navigator, at the very bottom
/// of the screen, so it looks and behaves the same on every page: the five tabs, pages
/// pushed over them (goals, habits, new task, decks, sounds), and any page added
/// later. Pages, sheets and dialogs are laid out above it and can never cover it.
///
/// The banner has one fixed ad, created once, so moving between pages never reloads it
/// or makes it flicker. It takes no space until an ad is really shown (see [BannerSlot]),
/// and steps aside while the keyboard is open and on the focus, immersive, review and
/// game surfaces (see [bannerSuppressedForLocation] and [BannerSuppressed]), where its
/// arrival would shift the work — and any dialog over it — mid-tap. Where ads never
/// run (not Android, tests) the child is returned untouched.
class GlobalBanner extends StatefulWidget {
  const GlobalBanner({super.key, required this.child, this.forceEnabled, this.ad, this.location});

  /// The app content (the navigator).
  final Widget child;

  /// Null = decided by the platform; tests force it.
  final bool? forceEnabled;

  /// Tests pass a stand-in for the ad; the app uses the production banner.
  final Widget? ad;

  /// The current route path, so focus/review/game surfaces can keep the
  /// banner away. Null (tests, unknown) never suppresses by route.
  final String? location;

  @override
  State<GlobalBanner> createState() => _GlobalBannerState();
}

/// Whether the banner steps aside on [location]: the focus tab and its
/// immersive screen, a deck review or game, and the daily round. These
/// are timed, graded or immersive surfaces; everywhere else the banner
/// behaves as before.
bool bannerSuppressedForLocation(String? location) {
  if (location == null) return false;
  if (location == '/focus' || location == '/focus-immersive' || location == '/flashcards-daily') {
    return true;
  }
  return RegExp(r'^/flashcards/[^/]+/(review|game)$').hasMatch(location);
}

class _GlobalBannerState extends State<GlobalBanner> {
  bool _shown = false;

  bool get _enabled => widget.forceEnabled ?? Platform.isAndroid;

  @override
  void initState() {
    super.initState();
    bannerSuppression.addListener(_onSuppressionChanged);
  }

  @override
  void dispose() {
    bannerSuppression.removeListener(_onSuppressionChanged);
    super.dispose();
  }

  void _onSuppressionChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_enabled) return widget.child;
    final mq = MediaQuery.of(context);
    final hidden =
        mq.viewInsets.bottom > 0 ||
        bannerSuppression.value > 0 ||
        bannerSuppressedForLocation(widget.location);
    // The strip under the pages takes the system bottom inset once an ad is
    // really on screen, so the pages above must not reserve it a second
    // time. While the banner is stepped aside the inset belongs to the
    // page again. The widget tree keeps one shape either way, so the
    // navigator is never rebuilt from scratch.
    final onScreen = _shown && !hidden;
    final content = MediaQuery(
      data: onScreen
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
        // Stepped aside by collapsing to zero height with semantics and
        // touches excluded, not by Offstage: an offstage platform view
        // (the ad) crashes semantics geometry when it loads while hidden
        // (emulator run 52079826532). The ad stays mounted and loaded.
        SizedBox(
          height: hidden ? 0 : null,
          child: ClipRect(
            child: IgnorePointer(
              ignoring: hidden,
              child: ExcludeSemantics(
                excluding: hidden,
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
            ),
          ),
        ),
      ],
    );
  }
}
