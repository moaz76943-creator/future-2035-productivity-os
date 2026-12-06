import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../design_system/app_theme.dart';
import '../../design_system/tokens.dart';
import 'glass_art.dart';

const _titleInk = Color(0xFF0B5B66);
const _gold = Color(0xFFE9C36D);
const _goldDeep = Color(0xFFC99A3C);
const _goldLight = Color(0xFFFFEBB0);

/// Golden curved line under a page title: thin at both ends, fuller in the
/// middle. The high end follows the reading start (mirrored in LTR).
class GoldSwooshPainter extends CustomPainter {
  const GoldSwooshPainter({required this.rtl});

  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (!rtl) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    const t = 3.4;
    final path = Path()
      ..moveTo(0, h * 0.78)
      ..cubicTo(w * 0.28, h * 1.1, w * 0.62, h * 0.95, w, h * 0.08)
      ..cubicTo(w * 0.64, h * 0.95 + t, w * 0.3, h * 1.1 + t, 0, h * 0.78)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00E9C36D), _gold, _goldDeep, _goldLight],
          stops: [0, 0.25, 0.7, 1],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(GoldSwooshPainter old) => old.rtl != rtl;
}

/// Top of a glass page: the white jasmine branch in the end corner, the page
/// title with its golden swoosh at the reading start and round glass buttons
/// ([actions]) at the end. A long title scales down instead of overflowing.
class GlassTitleHeader extends StatelessWidget {
  const GlassTitleHeader({super.key, required this.title, this.actions = const []});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final width = math.min(MediaQuery.sizeOf(context).width * 0.56, 380.0);
    return Stack(
      children: [
        if (!context.lux.isDark)
          PositionedDirectional(
            top: 0,
            end: 0,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Transform.flip(
                  flipX: !rtl,
                  child: GlassArtImage(GlassArt.tasksJasmine, width: width),
                ),
              ),
            ),
          ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(Space.page, top + 8, Space.sm, Space.xs),
          child: Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: IntrinsicWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            maxLines: 1,
                            style: context.text.displayMedium?.copyWith(
                              color: _titleInk,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 16,
                          child: CustomPaint(painter: GoldSwooshPainter(rtl: rtl)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: Space.sm),
              ...actions,
            ],
          ),
        ),
      ],
    );
  }
}
