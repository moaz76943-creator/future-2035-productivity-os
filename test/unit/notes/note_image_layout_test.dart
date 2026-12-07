import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/notes/data/note_images.dart';
import 'package:future_os/features/notes/presentation/note_editing_controller.dart';

/// The text a reader sees: every span that is not one of the invisible markers.
String _visible(InlineSpan span) {
  final b = StringBuffer();
  span.visitChildren((s) {
    if (s is TextSpan && s.text != null && (s.style?.fontSize ?? 1) > 0.5) b.write(s.text);
    return true;
  });
  return b.toString();
}

void main() {
  group('picture layout', () {
    test('a plain reference is full width and centred', () {
      expect(NoteImageRefs.markdown('abc'), '![](img:abc)');
      final l = NoteImageRefs.layoutOf('![](img:abc)');
      expect((l.widthPct, l.align), (100, 'c'));
    });

    test('width and side are kept in the alt text and read back', () {
      final line = NoteImageRefs.withLayout(
        '![](img:abc)',
        const NoteImageLayout(widthPct: 60, align: 'e'),
      );
      expect(line, '![60e](img:abc)');
      final l = NoteImageRefs.layoutOf(line);
      expect((l.widthPct, l.align), (60, 'e'));
      // Older readers still find the picture.
      expect(NoteImageRefs.line.firstMatch(line)!.group(1), 'abc');
    });

    test('nonsense is clamped or ignored', () {
      expect(NoteImageLayout.parse('5s').widthPct, NoteImageLayout.minPct);
      expect(NoteImageLayout.parse('999').widthPct, 100);
      expect(NoteImageLayout.parse('big').widthPct, 100);
    });
  });

  group('the note field shows formatting, never symbols', () {
    Future<String> shown(WidgetTester t, String text) async {
      late String out;
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              final c = NoteEditingController(text: text);
              out = _visible(c.buildTextSpan(context: context, withComposing: false));
              return const SizedBox();
            },
          ),
        ),
      );
      return out;
    }

    testWidgets('bold around a link: no marker is visible', (t) async {
      expect(await shown(t, '**[[hello]]** world'), 'hello world');
    });

    testWidgets('a lone opening marker is hidden too', (t) async {
      expect(await shown(t, '**[[hello'), 'hello');
      expect(await shown(t, 'a ]]** b'), 'a  b');
    });

    testWidgets('italic inside bold', (t) async {
      expect(await shown(t, '**one _two_ three**'), 'one two three');
    });
  });
}
