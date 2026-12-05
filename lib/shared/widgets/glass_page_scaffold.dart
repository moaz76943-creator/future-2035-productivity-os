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
/// slivers. An optional floating button gets the lotus behind it and always
/// clears the bottom bar. The dark theme keeps the plain aurora wash.
class GlassPageScaffold extends StatelessWidget {
  const GlassPageScaffold({
    super.key,
    required this.header,
    required this.hue,
    required this.slivers,
    this.floatingActionButton,
  });

  final Widget header;
  final ModuleHue hue;
  final List<Widget> slivers;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final scroll = CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: GlassSceneTop(child: header)),
        ...slivers,
        SliverToBoxAdapter(child: SizedBox(height: _endSpace(context))),
      ],
    );
    return DeepFocusTealScope(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: floatingActionButton == null
            ? null
            : NavClearFab(child: GlassSceneBottom(child: floatingActionButton!)),
        body: lux.isDark
            ? AuroraBackground(hue: hue, intensity: 0.6, child: scroll)
            : GlassSceneBackdrop(child: scroll),
      ),
    );
  }
}

/// Space after the content: the last row scrolls clear of the lotus button,
/// the bottom bar and the system bar.
double _endSpace(BuildContext context) {
  final system = MediaQuery.viewPaddingOf(context).bottom;
  final shell = ShellScope.of(context) ? ShellScope.navHeight + Space.md : 0.0;
  return math.max(200.0, shell + 150) + system;
}
