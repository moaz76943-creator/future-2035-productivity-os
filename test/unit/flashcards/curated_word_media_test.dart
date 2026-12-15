import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/curated_word_media.dart';
import 'package:future_os/features/flashcards/data/word_packs.dart';
import 'package:future_os/features/flashcards/domain/card_extras.dart';
import 'package:future_os/features/flashcards/presentation/widgets/legacy_pack_pictures.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('catalog identity survives storage without a visible extra field', () {
    final value = CardExtras(const {}, 'world.wild_animals.bat');
    expect(value.isEmpty, isTrue);
    expect(
      CardExtras.decode(value.encode()).conceptKey,
      'world.wild_animals.bat',
    );
    expect(
      CardExtras.decode('{"pack_concept":"../anything"}').conceptKey,
      isNull,
    );
    expect(
      value.copyWith(CardField.notes, 'test').conceptKey,
      value.conceptKey,
    );
  });

  test('legacy pairs reject same-spelled terms with a competing ID or wrong translation', () {
    const learned = WordPack(
      names: {},
      items: {
        'world.wild_animals.bat': 'bat',
        'world.sports_fitness.bat': 'bat',
        'home.furniture.chair': 'chair',
      },
    );
    const glosses = WordPack(
      names: {},
      items: {
        'world.wild_animals.bat': 'خفاش',
        'world.sports_fitness.bat': 'مضرب',
        'home.furniture.chair': 'كرسي',
      },
    );
    const identical = WordPack(
      names: {},
      items: {
        'world.wild_animals.bat': 'bat',
        'world.sports_fitness.bat': 'bat',
      },
    );
    final verified = LegacyPackPictures(learned, glosses, learned);
    expect(verified.exactConcept('bat', 'خفاش'), 'world.wild_animals.bat');
    expect(verified.exactConcept('bat', 'مضرب'), 'world.sports_fitness.bat');
    expect(verified.exactConcept('bat', 'كرسي'), isNull);
    expect(
      LegacyPackPictures(
        learned,
        identical,
        learned,
      ).exactConcept('bat', 'bat'),
      isNull,
    );
  });

  test('same shared image bytes, no download for an unlinked key', () async {
    final bytes = Uint8List.fromList([
      ...List.filled(30, 0),
      ...ascii.encode('RIFF0000WEBP'),
    ]);
    final requests = <String>[];
    final client = MockClient((r) async {
      requests.add(r.url.path);
      if (r.url.path.endsWith('app_media_index.json')) {
        return http.Response(
          jsonEncode({
            'format': 1,
            'items': {
              'home.furniture.chair': 'orig-012',
              'home.living.chair': 'orig-012',
            },
            'files': {
              'orig-012': {
                'archive': 'p1',
                'offset': 30,
                'length': 12,
                'size': 12,
                'method': 0,
              },
            },
            'archives': {
              'p1': {
                'ref': 'claude-dev',
                'name': 'deep-focus-vocabulary-webp-001-100.zip',
                'bytes': bytes.length,
              },
            },
          }),
          200,
        );
      }
      return http.Response.bytes(bytes, 200);
    });
    final media = CuratedWordMedia(client);
    expect(await media.imageFor('unknown.foo.bar'), isNull);
    expect(requests.length, 1);
    expect(
      await media.imageFor('home.furniture.chair'),
      ascii.encode('RIFF0000WEBP'),
    );
    expect(
      await media.imageFor('home.living.chair'),
      ascii.encode('RIFF0000WEBP'),
    );
    expect(requests.length, 2);
  });

  test('held words never load a picture on either side of a locale pair', () async {
    const tr = [
      'home.garden_clean.cobweb',
      'study.verbs_daily.sigh',
      'study.verbs_daily.breathe',
      'study.verbs_daily.rebuild',
    ];
    const id = ['world.wild_animals.badger'];
    const screenBytes = 'RIFF0000WEBP';
    final zip = Uint8List.fromList([...List.filled(30, 0), ...ascii.encode(screenBytes)]);
    var archiveRequests = 0;
    final client = MockClient((r) async {
      if (r.url.path.endsWith('app_media_index.json')) {
        return http.Response(
          jsonEncode({
            'format': 1,
            'locale_holds': {'tr': tr, 'id': id},
            'items': {
              for (final key in [...tr, ...id]) key: 'fixture',
            },
            'files': {
              'fixture': {'archive': 'p1', 'offset': 30, 'length': 12, 'size': 12, 'method': 0},
            },
            'archives': {
              'p1': {
                'ref': 'claude-dev',
                'name': 'deep-focus-vocabulary-webp-fixture.zip',
                'bytes': zip.length,
              },
            },
          }),
          200,
        );
      }
      archiveRequests++;
      return http.Response.bytes(zip, 200);
    });
    final media = CuratedWordMedia(client);
    for (final (locale, keys) in [('TR_tr', tr), ('id', id)]) {
      for (final key in keys) {
        expect(await media.imageFor(key, frontLocale: locale, backLocale: 'en'), isNull);
        expect(await media.imageFor(key, frontLocale: 'en', backLocale: locale), isNull);
        expect(await media.imageFor(key, frontLocale: 'en'), isNull);
      }
    }
    expect(archiveRequests, 0);
    for (final key in [...tr, ...id]) {
      expect(
        await media.imageFor(key, frontLocale: 'ar', backLocale: 'en'),
        ascii.encode(screenBytes),
      );
    }
    expect(archiveRequests, 1);
    expect(await media.imageFor(tr.first, frontLocale: 'en', backLocale: 'tr'), isNull);
    expect(archiveRequests, 1);
  });
}
