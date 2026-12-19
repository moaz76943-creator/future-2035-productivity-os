import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The tab pages run under the floating navigation bar, so a bottom sheet
/// opened on a tab's own navigator has its bottom buttons hidden behind the
/// bar. Every sheet must open on the root navigator, above the bar.
void main() {
  test('every bottom sheet opens above the navigation bar', () {
    final missing = <String>[];
    var sheets = 0;
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      for (final m in RegExp(r'showModalBottomSheet(<[^(]*>)?\(').allMatches(src)) {
        sheets++;
        final head = src.substring(m.end, (m.end + 200).clamp(0, src.length));
        if (!head.contains('useRootNavigator: true')) {
          final line = '\n'.allMatches(src.substring(0, m.start)).length + 1;
          missing.add('${f.path}:$line');
        }
      }
    }
    // An empty scan passes the line below for the wrong reason: if the sheet
    // call is ever renamed or lib/ moves, this test must say so, not go green.
    expect(sheets, greaterThan(0), reason: 'the scan found no bottom sheet at all');
    expect(missing, isEmpty, reason: 'add useRootNavigator: true');
  });

  test('every bottom sheet goes through showAppSheet (clear of the system bar)', () {
    final direct = <String>[];
    var scanned = 0;
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart') || f.path.endsWith('app_sheet.dart')) continue;
      scanned++;
      if (f.readAsStringSync().contains('showModalBottomSheet')) direct.add(f.path);
    }
    expect(scanned, greaterThan(0), reason: 'the scan read no Dart file at all');
    expect(direct, isEmpty, reason: 'use showAppSheet from components/app_sheet.dart');
  });
}
