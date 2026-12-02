import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/focus/application/focus_prefs.dart';

void main() {
  test('card deck link is off by default and survives a save and load', () {
    expect(const FocusPrefs().cardDeckId, isEmpty);
    final linked = const FocusPrefs().copyWith(cardDeckId: 'deck1');
    expect(FocusPrefs.fromJson(linked.toJson()).cardDeckId, 'deck1');
    expect(FocusPrefs.fromJson(const {}).cardDeckId, isEmpty);
  });
}
