import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/card_game.dart';

/// A result card drawn in code: a calm gradient, a medal (colour only), the
/// game name and the score. It never holds a name, a card or any other user
/// content, and no picture of a living thing.
abstract final class GameShareCard {
  static const side = 1080.0;

  static TextPainter _text(String s, double size, Color color, FontWeight w, {double max = 900}) {
    final rtl = GameRules.isRtl(s);
    return TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(color: color, fontSize: size, fontWeight: w),
      ),
      textAlign: TextAlign.center,
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      maxLines: 2,
    )..layout(maxWidth: max);
  }

  /// PNG bytes. [medal] is null below bronze (no medal is drawn then).
  static Future<List<int>> render({
    required String title,
    required String score,
    required String detail,
    required Color accent,
    Color? medal,
    String? medalName,
  }) async {
    final rec = ui.PictureRecorder();
    final c = Canvas(rec, const Rect.fromLTWH(0, 0, side, side));
    const full = Rect.fromLTWH(0, 0, side, side);
    c.drawRect(
      full,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(side, side), [
          accent,
          Color.lerp(accent, const Color(0xFF126A72), 0.55)!,
        ]),
    );
    void centered(TextPainter p, double y) {
      p.paint(c, Offset((side - p.width) / 2, y));
      p.dispose();
    }

    centered(_text(title, 64, const Color(0xFFFFFFFF), FontWeight.w600), 110);
    if (medal != null) {
      const center = Offset(side / 2, 400);
      c.drawCircle(center, 150, Paint()..color = medal);
      c.drawCircle(
        center,
        150,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..color = const Color(0x55FFFFFF),
      );
      c.drawCircle(center, 96, Paint()..color = const Color(0x33FFFFFF));
    }
    final big = _text(score, 190, const Color(0xFFFFFFFF), FontWeight.w700);
    var y = (medal == null ? 330 : 590) + big.height + 10;
    centered(big, medal == null ? 330 : 590);
    centered(_text(detail, 60, const Color(0xCCFFFFFF), FontWeight.w400), y);
    y += 90;
    if (medalName != null) {
      centered(_text(medalName, 54, const Color(0xFFFFFFFF), FontWeight.w600), y);
    }
    centered(_text('Deep Focus', 48, const Color(0x99FFFFFF), FontWeight.w500), side - 120);

    final picture = rec.endRecording();
    try {
      final img = await picture.toImage(side.toInt(), side.toInt());
      try {
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) throw StateError('PNG encoding failed');
        return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } finally {
        img.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  /// Shares the picture with [text]. Returns false when the picture could
  /// not be made or shared (the caller then shares the text alone).
  static Future<bool> share({
    required String text,
    required String title,
    required String score,
    required String detail,
    required Color accent,
    Color? medal,
    String? medalName,
  }) async {
    try {
      final bytes = await render(
        title: title,
        score: score,
        detail: detail,
        accent: accent,
        medal: medal,
        medalName: medalName,
      );
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/deep_focus_result.png');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          text: text,
        ),
      );
      return true;
    } on Object {
      return false;
    }
  }
}
