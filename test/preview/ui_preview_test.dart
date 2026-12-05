@Tags(['preview'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';
import '../widget/widget_helpers.dart';
import 'preview_audit.dart';
import 'preview_fonts.dart';
import 'preview_targets.dart';

/// Visual self-check: `PREVIEW_TARGET=<name> bash tool/ui_snap.sh`.
/// Draws the screen at 390x844, devicePixelRatio 1.0 with the real app fonts,
/// once RTL (ar) and once LTR (en), into /tmp/preview_rtl.png and
/// /tmp/preview_ltr.png (override the folder with PREVIEW_OUT), and prints a
/// Geometry & Layout Audit. PREVIEW_SCROLL=<dp> scrolls the first list down
/// before the shot (to see the lower part of a long screen). Skipped when
/// PREVIEW_TARGET is not set.
void main() {
  final name = Platform.environment['PREVIEW_TARGET'] ?? '';
  final out = Platform.environment['PREVIEW_OUT'] ?? '/tmp';
  final target = previewTargets[name];
  const size = Size(390, 844);
  final scroll = double.tryParse(Platform.environment['PREVIEW_SCROLL'] ?? '') ?? 0;

  if (target == null) {
    test('preview target', () {
      if (name.isNotEmpty) {
        fail('Unknown PREVIEW_TARGET "$name". Known: ${previewTargets.keys.join(', ')}');
      }
    }, skip: name.isEmpty ? 'PREVIEW_TARGET is not set' : null);
    return;
  }

  for (final (tag, file) in [('ar', 'rtl'), ('en', 'ltr')]) {
    testWidgets('preview $name ($tag)', (tester) async {
      await tester.runAsync(loadPreviewFonts);
      final audit = PreviewAudit(Offset.zero & size)..install();
      addTearDown(audit.uninstall);
      final env = TestEnv();
      await tester.runAsync(() async {
        await env.db.writeValue('whatsNew.seen', '999');
        await target.seed?.call(env);
      });
      final key = GlobalKey();
      await pumpScreen(
        tester,
        RepaintBoundary(key: key, child: target.build()),
        localeTag: tag,
        env: env,
        size: size,
      );
      // Exactly 390x844 logical pixels at devicePixelRatio 1.0.
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = size;
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await tester.pump(const Duration(milliseconds: 200));
      }
      if (scroll > 0) {
        final view = find.byType(Scrollable).first;
        tester.state<ScrollableState>(view).position.jumpTo(scroll);
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$out/preview_$file.png').writeAsBytesSync(data!.buffer.asUint8List());
      });
      final items = audit.collect(tester.binding.renderViews.first);
      // ignore: avoid_print
      print(
        audit.report('$name / $tag ($file) ${size.width.round()}x${size.height.round()}', items),
      );
      await closeEnv(tester, env);
    });
  }
}
