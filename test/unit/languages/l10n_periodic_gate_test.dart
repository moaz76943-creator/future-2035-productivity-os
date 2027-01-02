import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// CI gate for the periodic localization review (81/81 locales).
///
/// The review itself is `tool/l10n_periodic/review.py` (ARB +
/// packs/hand form; the shipped content packs are reviewed by the
/// same tool with `--content-dir` in the periodic cycle, because
/// they live on the content-packs branch). Running it here puts the
/// gate inside the unit-test shards CI already runs on every PR,
/// without touching any workflow or schedule. A BLOCKER in any of
/// the 81 locales fails this test with the report attached.
void main() {
  test('periodic localization review has zero blockers in 81/81', () {
    final result = Process.runSync(
      'python3',
      ['tool/l10n_periodic/review.py'],
    );
    if (result.exitCode == 127) {
      markTestSkipped('python3 not available on this machine');
      return;
    }
    expect(
      result.exitCode,
      0,
      reason: 'l10n periodic review blocked:\n${result.stdout}\n'
          '${result.stderr}',
    );
    expect(result.stdout, contains('L10N_PERIODIC_OK'));
    expect(result.stdout, contains('Locales: 81'));
  });
}
