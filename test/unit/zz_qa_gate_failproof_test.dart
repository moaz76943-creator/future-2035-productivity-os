// Deliberate failure: proves a red test blocks the QA pre-release.
// Lives only on opus/qa-gate-failproof; never merge.
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('qa gate failproof: this test must fail', () {
    expect(1, 2);
  });
}
