import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/shell/app_shell.dart';
import '../../core/design_system/app_theme.dart';
import '../../core/design_system/components/surfaces.dart';
import '../../core/design_system/tokens.dart';
import '../../core/widgets/deep_focus_glass.dart';
import '../../core/widgets/glass_kit/glass_kit.dart';

/// Page frame for glass screens: the light landscape behind, the lake banner
/// with the header card on top (it scrolls away with the page), then the
/// slivers, then an optional [footer] (a button over the lotus) as the very
/// last thing in the scroll, so nothing floats over the cards. A soft pearl
/// fade under the status bar keeps scrolled cards from running into the clock
/// and battery. The dark theme keeps the plain aurora wash.
///
/// Layout: [gutter] (16dp) at both sides; from [wideBreakpoint] (600dp) up the
/// content is centred in at most [maxContentWidth], so [slivers] never need
/// their own horizontal padding. [isWide] tells them to lay out two columns.
class GlassPageScaffold extends StatefulWidget {
  const GlassPageScaffold({
    super.key,
    required this.header,
    required this.hue,
    required this.slivers,
    this.footer,
    this.silk = false,
    this.showcase = false,
  });

  static const double gutter = 16;
  static const double maxContentWidth = 720;
  static const double wideBreakpoint = 600;

  /// Space between the last card and the footer's lotus.
  static const double footerGap = 30;

  /// Tablet, landscape phone or desktop window: room for two columns.
  static bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= wideBreakpoint;

  final Widget header;
  final ModuleHue hue;
  final List<Widget> slivers;
  final Widget? footer;

  /// Blue silk backdrop (Cards) instead of the light landscape.
  final bool silk;

  /// A taller lake picture without the blossom corner, and the header card set lower
  /// (the Cards screen): the header is the page's main box.
  final bool showcase;

  @override
  State<GlassPageScaffold> createState() => _GlassPageScaffoldState();
}

class _GlassPageScaffoldState extends State<GlassPageScaffold> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final scroll = CustomScrollView(
      controller: _controller,
      slivers: [
        SliverToBoxAdapter(
          child: GlassSceneTop(
            gutter: GlassPageScaffold.gutter,
            maxContentWidth: GlassPageScaffold.maxContentWidth,
            sky: widget.showcase ? 140 : 40,
            bannerScale: widget.showcase ? 1.7 : 0.95,
            blossom: !widget.showcase,
            child: widget.header,
          ),
        ),
        SliverLayoutBuilder(
          builder: (context, constraints) {
            final side = math.max(
              0.0,
              (constraints.crossAxisExtent - GlassPageScaffold.maxContentWidth) / 2,
            );
            return SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: side + GlassPageScaffold.gutter),
              sliver: SliverMainAxisGroup(slivers: widget.slivers),
            );
          },
        ),
        if (widget.footer != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: GlassPageScaffold.footerGap),
              child: GlassSceneBottom(child: widget.footer!),
            ),
          ),
        SliverToBoxAdapter(child: SizedBox(height: _endSpace(context))),
      ],
    );
    final body = Stack(
      children: [
        Positioned.fill(child: scroll),
        _StatusBarFade(controller: _controller),
      ],
    );
    return DeepFocusTealScope(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: lux.isDark
            ? AuroraBackground(hue: widget.hue, intensity: 0.6, child: body)
            : widget.silk
            ? SilkBackdrop(hue: widget.hue, child: body)
            : GlassSceneBackdrop(child: body),
      ),
    );
  }
}

/// Space under the last element: the bottom bar and the system bar.
double _endSpace(BuildContext context) {
  final shell = ShellScope.of(context) ? ShellScope.navHeight : 0.0;
  return MediaQuery.viewPaddingOf(context).bottom + shell + Space.md;
}

/// Pearl gradient under the status bar that fades in once the page has
/// scrolled, so cards slide away softly instead of under the clock.
class _StatusBarFade extends StatelessWidget {
  const _StatusBarFade({required this.controller});

  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return PositionedDirectional(
      top: 0,
      start: 0,
      end: 0,
      height: top + 14,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final offset = controller.hasClients ? controller.offset : 0.0;
              return Opacity(opacity: (offset / 48).clamp(0.0, 1.0), child: child);
            },
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xF2F4FAFF), Color(0xCCF4FAFF), Color(0x00F4FAFF)],
                  stops: [0, 0.6, 1],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
