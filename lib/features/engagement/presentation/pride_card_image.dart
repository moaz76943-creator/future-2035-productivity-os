import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// A clean, bright picture of one achievement (a number with its unit, or a
/// badge name) and the app name. Drawn in code: no user content besides the
/// value, no sound or voice text, no dark background. [direction] follows the
/// app language so right-to-left texts read correctly.
abstract final class PrideCardImage {
  static const side = 1080.0;
  static const _ink = Color(0xFF284B58);

  static TextPainter _text(String s, double size, Color color, FontWeight w, TextDirection d) =>
      TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(color: color, fontSize: size, fontWeight: w, height: 1.15),
        ),
        textAlign: TextAlign.center,
        textDirection: d,
        maxLines: 3,
        ellipsis: '…',
      )..layout(maxWidth: 840);

  /// PNG bytes of the card.
  static Future<Uint8List> render({
    required String value,
    required Color accent,
    required TextDirection direction,
    String appName = 'Deep Focus',
  }) async {
    final rec = ui.PictureRecorder();
    final c = Canvas(rec, const Rect.fromLTWH(0, 0, side, side));
    c.drawRect(
      const Rect.fromLTWH(0, 0, side, side),
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(side, side), [
          const Color(0xFFFFFFFF),
          Color.lerp(const Color(0xFFFFFFFF), accent, 0.22)!,
        ]),
    );
    const mid = Offset(side / 2, side / 2 - 40);
    c.drawCircle(mid, 400, Paint()..color = accent.withValues(alpha: 0.10));
    c.drawCircle(mid, 300, Paint()..color = accent.withValues(alpha: 0.12));
    final big = _text(value, value.length > 10 ? 120 : 170, _ink, FontWeight.w700, direction);
    big.paint(c, Offset((side - big.width) / 2, mid.dy - big.height / 2));
    big.dispose();
    final name = _text(appName, 52, accent, FontWeight.w600, TextDirection.ltr);
    name.paint(c, Offset((side - name.width) / 2, side - 140));
    name.dispose();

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

  /// Shares the card with [text] (which holds the store link). The temporary
  /// file is always removed afterwards. False when the picture could not be
  /// made or shared: the caller then shares the text alone.
  static Future<bool> share({
    required String text,
    required String value,
    required Color accent,
    required TextDirection direction,
  }) async {
    File? file;
    try {
      final bytes = await render(value: value, accent: accent, direction: direction);
      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/deep_focus_pride.png');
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
    } finally {
      try {
        if (file != null && file.existsSync()) await file.delete();
      } on Object {
        // A leftover cache file is harmless: the system clears the cache.
      }
    }
  }
}
