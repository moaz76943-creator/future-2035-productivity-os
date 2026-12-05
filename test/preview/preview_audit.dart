import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

/// One visible leaf of the render tree (text, picture or small painted widget).
class AuditItem {
  AuditItem(this.kind, this.label, this.rect, this.object);

  final String kind;
  final String label;
  final Rect rect;
  final RenderObject object;
}

/// Collects layout errors while a screen is drawn and audits the render tree:
/// overflows, clipped text, text outside its parent or the screen, overlapping
/// leaves, and the (x, y, w, h) of everything, so a text-only agent can see
/// what an image would show. Numbers are logical pixels.
class PreviewAudit {
  PreviewAudit(this.screen);

  final Rect screen;
  final overflows = <String>[];
  final otherErrors = <String>[];
  FlutterExceptionHandler? _previous;

  void install() {
    _previous = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.exceptionAsString();
      (text.contains('overflowed') ? overflows : otherErrors).add(text.split('\n').first);
    };
  }

  void uninstall() => FlutterError.onError = _previous;

  List<AuditItem> collect(RenderObject root) {
    final items = <AuditItem>[];
    void visit(RenderObject o) {
      if (o is RenderBox && o.hasSize && !o.size.isEmpty) {
        final rect = MatrixUtils.transformRect(o.getTransformTo(null), Offset.zero & o.size);
        if (rect.overlaps(screen)) {
          if (o is RenderParagraph) {
            items.add(AuditItem('text', o.text.toPlainText().replaceAll('\n', ' '), rect, o));
          } else if (o is RenderImage) {
            items.add(AuditItem('image', '', _clipped(o, rect), o));
          } else if (o is RenderCustomPaint && o.painter != null && rect.width <= 80) {
            items.add(AuditItem('paint', '${o.painter.runtimeType}', rect, o));
          }
        }
      }
      o.visitChildren(visit);
    }

    visit(root);
    return items;
  }

  /// A picture cropped by a ClipRect shows only the part inside the clip.
  Rect _clipped(RenderBox o, Rect rect) {
    var r = rect;
    for (RenderObject? p = o.parent; p != null; p = p.parent) {
      if (p is RenderClipRect && p.hasSize) {
        r = r.intersect(MatrixUtils.transformRect(p.getTransformTo(null), Offset.zero & p.size));
      }
    }
    return r.isEmpty ? Rect.zero : r;
  }

  List<String> findings(List<AuditItem> items) {
    final out = <String>[];
    for (final i in items.where((i) => i.kind == 'text')) {
      final p = i.object as RenderParagraph;
      if (p.didExceedMaxLines) out.add('TEXT CUT (maxLines): "${_cut(i.label)}" ${_box(i.rect)}');
      if (i.rect.left < -0.5 || i.rect.right > screen.right + 0.5) {
        out.add('TEXT OUTSIDE SCREEN: "${_cut(i.label)}" ${_box(i.rect)}');
      }
      final parent = _parentBox(p);
      if (parent != null && !_underFittedBox(p)) {
        final w = parent.size.width, h = parent.size.height;
        if (p.size.width > w + 0.5 || p.size.height > h + 0.5) {
          out.add('TEXT LARGER THAN PARENT: "${_cut(i.label)}" ${p.size} > ${parent.size}');
        }
      }
    }
    for (var a = 0; a < items.length; a++) {
      for (var b = a + 1; b < items.length; b++) {
        final x = items[a].rect.intersect(items[b].rect);
        if (x.width <= 2 || x.height <= 2) continue;
        final small = [
          items[a],
          items[b],
        ].map((e) => e.rect.width * e.rect.height).reduce((m, v) => v < m ? v : m);
        if (x.width * x.height < 0.05 * small || _layered(items[a].object, items[b].object)) {
          continue;
        }
        out.add(
          'OVERLAP: ${_name(items[a])} x ${_name(items[b])} by ${x.width.round()}x${x.height.round()}',
        );
      }
    }
    return out;
  }

  /// A Stack (or one leaf inside the other's parent chain) layers on purpose.
  bool _layered(RenderObject a, RenderObject b) {
    final up = <RenderObject>{};
    for (RenderObject? o = a; o != null; o = o.parent) {
      up.add(o);
    }
    for (RenderObject? o = b; o != null; o = o.parent) {
      if (up.contains(o)) return o is RenderStack || o == a || o == b;
    }
    return true;
  }

  RenderBox? _parentBox(RenderObject o) {
    for (RenderObject? p = o.parent; p != null; p = p.parent) {
      if (p is RenderBox) return p;
    }
    return null;
  }

  bool _underFittedBox(RenderObject o) {
    var hops = 0;
    for (RenderObject? p = o.parent; p != null && hops < 6; p = p.parent, hops++) {
      if (p is RenderFittedBox) return true;
    }
    return false;
  }

  String _name(AuditItem i) => i.kind == 'text'
      ? '"${_cut(i.label)}"'
      : '${i.kind}${i.label.isEmpty ? '' : ' ${i.label}'} ${_box(i.rect)}';

  String _cut(String s) => s.length > 28 ? '${s.substring(0, 28)}...' : s;

  String _box(Rect r) =>
      '(${r.left.round()}, ${r.top.round()}, ${r.width.round()}, ${r.height.round()})';

  /// The printable report: counts, findings, then the coordinates.
  String report(String title, List<AuditItem> items, {int maxRows = 45}) {
    final f = findings(items);
    final b = StringBuffer('\n===== Geometry & Layout Audit: $title =====\n')
      ..writeln('RenderFlex overflows: ${overflows.length}')
      ..writeln('Other layout errors : ${otherErrors.length}');
    for (final e in [...overflows, ...otherErrors]) {
      b.writeln('  ! $e');
    }
    b.writeln('Findings: ${f.length}${f.isEmpty ? '  (none: layout looks clean)' : ''}');
    for (final e in f) {
      b.writeln('  ! $e');
    }
    final sorted = [...items]
      ..sort(
        (a, c) => a.rect.top != c.rect.top
            ? a.rect.top.compareTo(c.rect.top)
            : a.rect.left.compareTo(c.rect.left),
      );
    b.writeln(
      'Elements (x, y, w, h)${sorted.length > maxRows ? ' - first $maxRows of ${sorted.length}' : ''}:',
    );
    for (final i in sorted.take(maxRows)) {
      b.writeln(
        '  ${i.kind.padRight(5)} ${_box(i.rect).padRight(22)} ${i.kind == 'text' ? _cut(i.label) : i.label}',
      );
    }
    return b.toString();
  }
}
