import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/domain/deck_file.dart';

String deck(Map<String, Object?> m) =>
    jsonEncode({'format': 'future-os-deck', 'cards': <Object?>[], ...m});

void main() {
  test('reads name and description of this app\'s deck file', () {
    final i = parseDeckFile(deck({'name': '  Biology  ', 'description': 'Cells'}))!;
    expect(i.name, 'Biology');
    expect(i.description, 'Cells');
  });

  test('empty name gets a default and a long one is capped at 80', () {
    expect(parseDeckFile(deck({'name': ''}))!.name, 'Deck');
    expect(parseDeckFile(deck({'name': 'x' * 200}))!.name, hasLength(80));
  });

  test('anything else is rejected', () {
    expect(parseDeckFile('not json'), isNull);
    expect(parseDeckFile('[1,2]'), isNull);
    expect(parseDeckFile(jsonEncode({'format': 'other', 'cards': <Object?>[]})), isNull);
    expect(parseDeckFile(jsonEncode({'format': 'future-os-deck', 'cards': 'x'})), isNull);
  });

  test('the language pair is read; a bad tag is ignored', () {
    final i = parseDeckFile(deck({'frontLang': 'zh', 'backLang': 'uk'}))!;
    expect((i.frontLang, i.backLang), ('zh', 'uk'));
    final bad = parseDeckFile(deck({'frontLang': 'x y!', 'backLang': 'b@d'}))!;
    expect((bad.frontLang, bad.backLang), ('', ''));
  });
}
