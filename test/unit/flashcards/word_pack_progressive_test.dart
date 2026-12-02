import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:future_os/features/flashcards/data/word_pack_store.dart';
import 'package:future_os/features/flashcards/data/word_packs.dart';

class _MemoryStore implements WordPackStore {
  final files = <String, String>{};
  @override
  Future<StoredPack?> read(String code) async =>
      files[code] == null ? null : (body: files[code]!, savedAt: DateTime.now());
  @override
  Future<void> write(String code, String body) async => files[code] = body;
}

final _body = jsonEncode({
  'lang': 'es',
  'items': {'home.kitchen.fridge': 'nevera', 'home.kitchen.oven': 'horno'},
  'levels': {'home.kitchen.fridge': 'A1', 'home.kitchen.oven': 'B1'},
});

void main() {
  test('first level comes first, then the full pack; later opens use the saved copy', () async {
    var calls = 0;
    final store = _MemoryStore();
    final client = MockClient((_) async {
      calls++;
      return http.Response.bytes(utf8.encode(_body), 200);
    });
    final source = GithubWordPacks(client: client, store: store);

    final packs = await source.loadProgressive('es').toList();
    expect(packs.length, 2);
    expect(packs.first.isPartial, isTrue);
    expect(packs.first.items.keys, ['home.kitchen.fridge']);
    expect(packs.last.isPartial, isFalse);
    expect(packs.last.items.length, 2);
    await Future<void>.delayed(Duration.zero);
    expect(store.files['es'], isNotNull);

    final again = GithubWordPacks(client: client, store: store);
    final full = await again.load('es');
    expect(full.items.length, 2);
    expect(calls, 1);
  });

  test('a single-level pack is delivered once', () async {
    final one = jsonEncode({
      'items': {'a.b.c': 'x'},
      'levels': {'a.b.c': 'A1'},
    });
    final source = GithubWordPacks(
      client: MockClient((_) async => http.Response(one, 200)),
      store: _MemoryStore(),
    );
    expect((await source.loadProgressive('es').toList()).length, 1);
  });
}
