import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../application/reader_state.dart';
import '../domain/reading_style.dart';
import '../domain/word_scanner.dart';

/// Lines of [text] (blank lines skipped) as flat `[start, end, ...]` offsets.
List<int> textBlocks(String text) {
  final out = <int>[];
  var from = 0;
  for (var i = 0; i <= text.length; i++) {
    if (i == text.length || text.codeUnitAt(i) == 10) {
      var a = from;
      var b = i;
      while (a < b && WordScanner.isSpace(text.codeUnitAt(a))) {
        a++;
      }
      while (b > a && WordScanner.isSpace(text.codeUnitAt(b - 1))) {
        b--;
      }
      if (b > a) out..add(a)..add(b);
      from = i + 1;
    }
  }
  return out;
}

/// The text of the page: lines in a lazily built list, the current unit
/// highlighted, the spoken word marked, the rest softly dimmed.
/// Tap = read from here, long press = word menu.
class ReaderTextView extends StatelessWidget {
  const ReaderTextView({
    super.key,
    required this.state,
    required this.blocks,
    required this.style,
    required this.textStyle,
    required this.rtl,
    required this.controller,
    required this.activeKey,
    required this.bottomInset,
    required this.onTap,
    required this.onLongPress,
  });

  final ReaderState state;
  final List<int> blocks;
  final ReadingStyle style;
  final TextStyle textStyle;
  final bool rtl;
  final ScrollController controller;
  final GlobalKey activeKey;
  final double bottomInset;
  final ValueChanged<int> onTap;
  final ValueChanged<int> onLongPress;

  TextAlign get _align => switch (style.align) {
    ReadingAlign.center => TextAlign.center,
    ReadingAlign.justify => TextAlign.justify,
    ReadingAlign.auto => TextAlign.start,
  };

  @override
  Widget build(BuildContext context) {
    final us = state.start;
    final ue = state.end;
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: ListView.builder(
        controller: controller,
        padding: EdgeInsetsDirectional.fromSTEB(
          style.hPadding,
          64,
          style.hPadding,
          bottomInset,
        ),
        itemCount: blocks.length ~/ 2,
        itemBuilder: (context, i) {
          final bs = blocks[2 * i];
          final be = blocks[2 * i + 1];
          final active = ue > bs && us < be;
          return Padding(
            padding: EdgeInsetsDirectional.only(bottom: textStyle.fontSize! * 0.7),
            child: ReaderBlock(
              key: ValueKey(bs),
              richKey: active ? activeKey : null,
              text: state.text,
              start: bs,
              end: be,
              unitStart: us,
              unitEnd: ue,
              word: state.word,
              style: style,
              base: textStyle,
              align: _align,
              dim: style.focusDim && state.ready,
              onTap: onTap,
              onLongPress: onLongPress,
            ),
          );
        },
      ),
    );
  }
}

class ReaderBlock extends StatefulWidget {
  const ReaderBlock({
    super.key,
    required this.richKey,
    required this.text,
    required this.start,
    required this.end,
    required this.unitStart,
    required this.unitEnd,
    required this.word,
    required this.style,
    required this.base,
    required this.align,
    required this.dim,
    required this.onTap,
    required this.onLongPress,
  });

  final GlobalKey? richKey;
  final String text;
  final int start;
  final int end;
  final int unitStart;
  final int unitEnd;
  final ({int start, int end})? word;
  final ReadingStyle style;
  final TextStyle base;
  final TextAlign align;
  final bool dim;
  final ValueChanged<int> onTap;
  final ValueChanged<int> onLongPress;

  @override
  State<ReaderBlock> createState() => _ReaderBlockState();
}

class _ReaderBlockState extends State<ReaderBlock> {
  final _own = GlobalKey();

  int _offsetAt(Offset local) {
    final ro = (widget.richKey ?? _own).currentContext?.findRenderObject();
    if (ro is! RenderParagraph) return widget.start;
    final p = ro.getPositionForOffset(local);
    return (widget.start + p.offset).clamp(widget.start, widget.end - 1);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final inkDim = w.dim ? w.style.inkColor.withValues(alpha: 0.5) : w.style.inkColor;
    final dimmed = w.base.copyWith(color: inkDim);
    final hl = w.style.highlightColor;
    final wordPill = Color.alphaBlend(w.style.inkColor.withValues(alpha: 0.16), hl);
    final inUnit = w.unitEnd > w.start && w.unitStart < w.end;
    final spans = <InlineSpan>[];
    String sub(int a, int b) => w.text.substring(a, b);
    if (!inUnit) {
      spans.add(TextSpan(text: sub(w.start, w.end), style: dimmed));
    } else {
      final a = w.unitStart.clamp(w.start, w.end);
      final b = w.unitEnd.clamp(w.start, w.end);
      if (a > w.start) spans.add(TextSpan(text: sub(w.start, a), style: dimmed));
      final unit = w.base.copyWith(backgroundColor: hl);
      final word = w.word;
      if (word != null && word.end > a && word.start < b) {
        final ws = word.start.clamp(a, b);
        final we = word.end.clamp(a, b);
        if (ws > a) spans.add(TextSpan(text: sub(a, ws), style: unit));
        spans.add(TextSpan(text: sub(ws, we), style: unit.copyWith(backgroundColor: wordPill)));
        if (we < b) spans.add(TextSpan(text: sub(we, b), style: unit));
      } else {
        spans.add(TextSpan(text: sub(a, b), style: unit));
      }
      if (b < w.end) spans.add(TextSpan(text: sub(b, w.end), style: dimmed));
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (d) => w.onTap(_offsetAt(d.localPosition)),
      onLongPressStart: (d) => w.onLongPress(_offsetAt(d.localPosition)),
      child: RichText(
        key: w.richKey ?? _own,
        textAlign: w.align,
        text: TextSpan(children: spans, style: dimmed),
      ),
    );
  }
}

/// Scrolls so that the unit [start, end) sits at 40% of the viewport. Returns
/// false when its line is not built yet (the caller jumps closer and retries).
bool revealUnit(GlobalKey activeKey, ScrollController c, int blockStart, int start, int end) {
  final ro = activeKey.currentContext?.findRenderObject();
  if (ro is! RenderParagraph || !c.hasClients) return false;
  final a = (start - blockStart).clamp(0, 1 << 30);
  final b = (end - blockStart).clamp(a + 1, 1 << 30);
  final boxes = ro.getBoxesForSelection(TextSelection(baseOffset: a, extentOffset: b));
  if (boxes.isEmpty) return false;
  final rect = boxes.first.toRect();
  final target = RenderAbstractViewport.of(ro).getOffsetToReveal(ro, 0.4, rect: rect).offset;
  final pos = c.position;
  c.animateTo(
    target.clamp(pos.minScrollExtent, pos.maxScrollExtent),
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
  );
  return true;
}
