import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/word_packs.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _v1 = '{"names":{"a":"A","a.b":"B"},"items":{"a.b.x":"one"}}';
const _v2 = '{"names":{"a":"A","a.b":"B"},"items":{"a.b.x":"two"}}';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('packs'));
  tearDown(() => dir.deleteSync(recursive: true));

  GithubWordPacks packs(http.Client c) => GithubWordPacks(client: c, storage: () async => dir);

  test('rejects paths before reading storage or sending a request', () async {
    final source = GithubWordPacks(
      client: MockClient((_) async => fail('unexpected request')),
      storage: () async => fail('unexpected file access'),
    );
    addTearDown(source.close);
    for (final code in ['../other', 'en/extra', 'en%2Fextra', 'en?x', 'en#x', '']) {
      await expectLater(source.load(code), throwsFormatException);
      await expectLater(source.refresh(code), throwsFormatException);
    }
  });

  test('an empty refresh leaves the previous offline version intact', () async {
    var body = _v1;
    final source = packs(
      MockClient((request) async {
        expect(request.followRedirects, isFalse);
        return http.Response(body, 200);
      }),
    );
    addTearDown(source.close);
    await source.load('zh_Hant');
    body = '{}';
    expect((await source.refresh('zh_Hant')).items['a.b.x'], 'one');
    expect(File('${dir.path}/word_packs/zh_Hant.json').readAsStringSync(), _v1);
  });

  test('rejects oversized declared lengths before caching the response', () async {
    final source = packs(
      MockClient.streaming((request, _) async {
        return http.StreamedResponse(
          Stream.value(_v1.codeUnits),
          200,
          contentLength: 17 * 1024 * 1024,
        );
      }),
    );
    addTearDown(source.close);
    await expectLater(source.load('es'), throwsA(isA<http.ClientException>()));
    expect(File('${dir.path}/word_packs/es.json').existsSync(), isFalse);
  });

  test('the first download is saved and opens later without internet', () async {
    final online = packs(MockClient((_) async => http.Response(_v1, 200)));
    expect((await online.load('de')).items['a.b.x'], 'one');
    expect(File('${dir.path}/word_packs/de.json').existsSync(), isTrue);

    final offline = packs(MockClient((_) async => throw const SocketException('offline')));
    expect((await offline.load('de')).items['a.b.x'], 'one');
  });

  test('a saved pack opens at once and is refreshed quietly', () async {
    await packs(MockClient((_) async => http.Response(_v1, 200))).load('fr');
    final fresh = packs(MockClient((_) async => http.Response(_v2, 200)));
    expect((await fresh.load('fr')).items['a.b.x'], 'one');
    await fresh.refresh('fr');
    expect((await fresh.load('fr')).items['a.b.x'], 'two');
    expect(File('${dir.path}/word_packs/fr.json').readAsStringSync(), _v2);
  });

  test('no saved copy and no internet still reports the error', () async {
    final offline = packs(MockClient((_) async => http.Response('', 500)));
    await expectLater(offline.load('es'), throwsA(isA<http.ClientException>()));
  });

  test('prune keeps only the chosen languages; pairedKeys hides one-sided concepts', () async {
    final p = packs(MockClient((_) async => http.Response(_v1, 200)));
    for (final c in ['de', 'fr', 'es']) {
      await p.load(c);
    }
    await p.prune({'de', 'en'});
    expect(File('${dir.path}/word_packs/de.json').existsSync(), isTrue);
    expect(File('${dir.path}/word_packs/fr.json').existsSync(), isFalse);
    expect(File('${dir.path}/word_packs/es.json').existsSync(), isFalse);

    final a = WordPack.parse('{"items":{"x.y.1":"a","x.y.2":"b"}}');
    final b = WordPack.parse('{"items":{"x.y.2":"B"}}');
    expect(pairedKeys(a, b), {'x.y.2'});
  });

  test('written pronunciation is stripped before the pack is saved', () async {
    const dirty =
        '{"names":{"a":"A"},"items":{"a.b.x":"one"},'
        '"pron":{"a.b.x":"/w/"},"IPA":{"a.b.x":"w"}}';
    final source = packs(MockClient((_) async => http.Response(dirty, 200)));
    addTearDown(source.close);
    expect((await source.load('km')).items['a.b.x'], 'one');
    final saved = File('${dir.path}/word_packs/km.json').readAsStringSync();
    expect(saved.contains('pron'), isFalse);
    expect(saved.contains('IPA'), isFalse);
  });

  test('a saved pack from before the guard is cleaned on first read', () async {
    final f = File('${dir.path}/word_packs/km.json')..parent.createSync(recursive: true);
    f.writeAsStringSync('{"items":[{"id":"x","target":"one","pron":"/w/"}],"pron":{"x":"/w/"}}');
    final source = packs(MockClient((_) async => http.Response('', 500)));
    addTearDown(source.close);
    expect((await source.load('km')).items.values, contains('one'));
    expect(f.readAsStringSync().contains('pron'), isFalse);
  });

  test('a clean pack is saved byte for byte, pronoun and all', () async {
    // Spacing, key order and 1.50 would all change if the guard re-encoded
    // packs it had nothing to strip from.
    const clean = '{  "items" : { "a.b.x" : "pronoun" }, "names":{"a":"A"}, "n":1.50 }  ';
    final source = packs(MockClient((_) async => http.Response(clean, 200)));
    addTearDown(source.close);
    expect((await source.load('de')).items['a.b.x'], 'pronoun');
    expect(File('${dir.path}/word_packs/de.json').readAsStringSync(), clean);
  });

  test('shared concept levels replace position levels for CEFR packs', () {
    final pack = WordPack.parse('{"items":{"a.b.x":"one","a.b.y":"two"}}');
    final shared = pack.withSharedLevels({'a.b.y': 'B2'});
    expect(shared.levels['a.b.y'], 'B2');
    expect(shared.levels['a.b.x'], pack.levels['a.b.x']);
    expect(pack.withSharedLevels(const {}), same(pack));
  });
}
