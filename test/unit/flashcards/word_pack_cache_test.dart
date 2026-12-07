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

  test('shared concept levels replace position levels for CEFR packs', () {
    final pack = WordPack.parse('{"items":{"a.b.x":"one","a.b.y":"two"}}');
    final shared = pack.withSharedLevels({'a.b.y': 'B2'});
    expect(shared.levels['a.b.y'], 'B2');
    expect(shared.levels['a.b.x'], pack.levels['a.b.x']);
    expect(pack.withSharedLevels(const {}), same(pack));
  });
}
