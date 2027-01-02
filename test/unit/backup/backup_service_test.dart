import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:math' show Random;
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/flashcards/data/flashcards_repository.dart';
import 'package:future_os/core/backup/backup_service.dart';
import 'package:future_os/core/database/database_connection.dart';
import 'package:future_os/features/notes/data/notes_repository.dart';
import 'package:future_os/features/tasks/data/tasks_repository.dart';

import '../../helpers.dart';

// Low-cost KDF parameters keep the test fast; production uses the defaults.
final _fastKdf = Argon2id(memory: 256, iterations: 1, parallelism: 1, hashLength: 32);

Future<Uint8List> _backupWithPayload(Map<String, Object?> payload) async {
  final aes = AesGcm.with256bits();
  final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));
  final nonce = aes.newNonce();
  final header = {
    'format': 'future-os-backup',
    'version': BackupService.formatVersion,
    'createdAt': DateTime.utc(2026).toIso8601String(),
    'schemaVersion': 1,
    'kdf': {
      'alg': 'argon2id',
      'memoryKiB': _fastKdf.memory,
      'iterations': _fastKdf.iterations,
      'parallelism': _fastKdf.parallelism,
      'salt': base64Encode(salt),
    },
    'cipher': {'alg': 'aes-256-gcm', 'nonce': base64Encode(nonce)},
  };
  final headerBytes = utf8.encode(jsonEncode(header));
  final key = await _fastKdf.deriveKeyFromPassword(password: 'password-123', nonce: salt);
  final plain = gzip.encode(utf8.encode(jsonEncode(payload)));
  final box = await aes.encrypt(plain, secretKey: key, nonce: nonce, aad: headerBytes);
  return Uint8List.fromList([
    ...BackupService.magic,
    (headerBytes.length >> 24) & 0xff,
    (headerBytes.length >> 16) & 0xff,
    (headerBytes.length >> 8) & 0xff,
    headerBytes.length & 0xff,
    ...headerBytes,
    ...box.cipherText,
    ...box.mac.bytes,
  ]);
}

void main() {
  test('card images survive backup and restore byte for byte', () async {
    final env = TestEnv();
    final repo = FlashcardsRepository(env.db, env.clock);
    final d = await repo.createDeck('D', color: 1);
    final c = await repo.addCard(d, 'a', 'b');
    await repo.addMedia(c, side: 'front', kind: 'image', bytes: [0, 255, 7, 128]);
    final bytes = await BackupService(env.db, kdf: _fastKdf).export(password: 'correct horse');
    final target = openInMemoryDatabase();
    await BackupService(target, kdf: _fastKdf).restore(bytes, 'correct horse');
    expect((await target.select(target.cardMedia).getSingle()).bytes, [0, 255, 7, 128]);
    await target.close();
    await env.dispose();
  });

  test('key derivation on a background isolate produces the same backup format', () async {
    final env = TestEnv();
    await TasksRepository(env.db, env.clock).create(const TaskDraft(title: 'isolate'));
    final bytes = await BackupService(
      env.db,
      kdf: _fastKdf,
      offloadKdf: true,
    ).export(password: 'correct horse');
    // Readable both inline and offloaded: same KDF, same key.
    final target = openInMemoryDatabase();
    expect(
      await BackupService(target, kdf: _fastKdf).restore(bytes, 'correct horse'),
      greaterThan(0),
    );
    expect(
      await BackupService(target, kdf: _fastKdf, offloadKdf: true).inspect(bytes, 'correct horse'),
      isNotEmpty,
    );
    await target.close();
    await env.dispose();
  });

  test('export → restore into empty database reproduces data', () async {
    final env = TestEnv();
    final tasks = TasksRepository(env.db, env.clock);
    final p = await tasks.create(const TaskDraft(title: 'parent ✓ مهمة'));
    await tasks.create(TaskDraft(title: 'child', parentId: p, priority: 3));
    await tasks.addChecklistItem(p, 'step');
    await NotesRepository(env.db, env.clock).create(title: 'n', body: '#tag body');

    final bytes = await BackupService(env.db, kdf: _fastKdf).export(password: 'correct horse');
    expect(String.fromCharCodes(bytes).contains('مهمة'), isFalse);

    final target = openInMemoryDatabase();
    final restored = await BackupService(target, kdf: _fastKdf).restore(bytes, 'correct horse');
    expect(restored, greaterThanOrEqualTo(5));
    final rows = await target.select(target.tasks).get();
    expect(rows.map((r) => r.title).toSet(), {'parent ✓ مهمة', 'child'});
    expect(rows.firstWhere((r) => r.title == 'child').priority, 3);
    expect(await target.select(target.noteTags).get(), hasLength(1));
    await target.close();
    await env.dispose();
  });

  test('malformed table rows are rejected before existing data is replaced', () async {
    final env = TestEnv();
    addTearDown(env.dispose);
    await TasksRepository(env.db, env.clock).create(const TaskDraft(title: 'keep existing data'));

    final tables = {
      for (final table in env.db.allTables)
        table.actualTableName: table.actualTableName == 'tasks' ? 'not-a-row-list' : <Object?>[],
    };
    final bytes = await _backupWithPayload({
      'app': 'future-os',
      'schemaVersion': 1,
      'tables': tables,
    });
    await expectLater(
      BackupService(env.db, kdf: _fastKdf).restore(bytes, 'password-123'),
      throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.corrupted)),
    );
    expect((await env.db.select(env.db.tasks).get()).single.title, 'keep existing data');
  });

  test('malformed authenticated-container header is rejected as a backup error', () async {
    final env = TestEnv();
    addTearDown(env.dispose);
    final svc = BackupService(env.db, kdf: _fastKdf);
    final header = Uint8List.fromList(
      '{"format":"future-os-backup","version":1,"kdf":"invalid","cipher":{}}'.codeUnits,
    );
    final bytes = Uint8List.fromList([
      ...BackupService.magic,
      (header.length >> 24) & 0xff,
      (header.length >> 16) & 0xff,
      (header.length >> 8) & 0xff,
      header.length & 0xff,
      ...header,
      ...List<int>.filled(16, 0),
    ]);
    await expectLater(
      svc.inspect(bytes, 'password-123'),
      throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.corrupted)),
    );
  });

  test('wrong password, tampering and garbage are rejected without changes', () async {
    final env = TestEnv();
    await TasksRepository(env.db, env.clock).create(const TaskDraft(title: 'keep me'));
    final svc = BackupService(env.db, kdf: _fastKdf);
    final bytes = await svc.export(password: 'password-1');

    Future<BackupError> errorOf(Future<Object?> f) async {
      try {
        await f;
      } on BackupException catch (e) {
        return e.error;
      }
      fail('expected BackupException');
    }

    expect(await errorOf(svc.restore(bytes, 'password-2')), BackupError.wrongPasswordOrTampered);
    final tampered = Uint8List.fromList(bytes)..[bytes.length - 20] ^= 0x01;
    expect(await errorOf(svc.restore(tampered, 'password-1')), BackupError.wrongPasswordOrTampered);
    expect(await errorOf(svc.restore(Uint8List.fromList([1, 2, 3]), 'x')), BackupError.notABackup);
    expect(await errorOf(svc.export(password: 'short')), BackupError.weakPassword);
    expect((await env.db.select(env.db.tasks).get()).single.title, 'keep me');
    await env.dispose();
  });

  test(
    'a schema v1 backup (no milestones table, no flashcards.extra) restores after the upgrade',
    () async {
      final env = TestEnv();
      addTearDown(env.dispose);
      final now = DateTime.utc(2026, 11).toIso8601String();
      final tables = <String, Object?>{
        for (final t in env.db.allTables)
          if (t.actualTableName != 'milestones') t.actualTableName: <Object?>[],
      };
      tables['decks'] = [
        {
          'id': 'd1',
          'name': 'Old deck',
          'description': '',
          'category': '',
          'color': 1,
          'daily_new_limit': 20,
          'daily_review_target': 100,
          'created_at': now,
          'updated_at': now,
        },
      ];
      tables['flashcards'] = [
        {
          'id': 'c1',
          'deck_id': 'd1',
          'front': 'hola',
          'back': 'hello',
          'tags': '',
          'state': 'new',
          'ease': 2500,
          'interval_days': 0,
          'repetitions': 0,
          'lapses': 0,
          'learning_step': 0,
          'created_at': now,
          'updated_at': now,
        },
      ];
      final bytes = await _backupWithPayload({
        'app': 'future-os',
        'schemaVersion': 1,
        'tables': tables,
      });
      await BackupService(env.db, kdf: _fastKdf).restore(bytes, 'password-123');
      final card = await env.db.select(env.db.flashcards).getSingle();
      expect(card.front, 'hola');
      expect(card.extra, '');
      expect(await env.db.select(env.db.milestones).get(), isEmpty);
    },
  );

  test('a backup from before the task and goal colours restores them as plain white', () async {
    final env = TestEnv();
    addTearDown(env.dispose);
    final now = DateTime.utc(2026, 11).toIso8601String();
    final tables = <String, Object?>{
      for (final t in env.db.allTables) t.actualTableName: <Object?>[],
    };
    // Rows exactly as schema v9 wrote them: no "color" key.
    tables['tasks'] = [
      {'id': 't1', 'title': 'Old task', 'created_at': now, 'updated_at': now},
    ];
    tables['goals'] = [
      {'id': 'g1', 'title': 'Old goal', 'period': 'weekly', 'created_at': now, 'updated_at': now},
    ];
    final bytes = await _backupWithPayload({
      'app': 'future-os',
      'schemaVersion': 9,
      'tables': tables,
    });
    await BackupService(env.db, kdf: _fastKdf).restore(bytes, 'password-123');
    expect((await env.db.select(env.db.tasks).getSingle()).color, isNull);
    expect((await env.db.select(env.db.goals).getSingle()).color, isNull);
  });

  test('task and goal colours survive a backup and restore', () async {
    final a = TestEnv();
    addTearDown(a.dispose);
    await TasksRepository(a.db, a.clock).create(const TaskDraft(title: 'Blue', color: 0xFF3E94D8));
    await a.db.customStatement(
      "INSERT INTO goals (id, title, period, color, created_at, updated_at) "
      "VALUES ('g1', 'Rose', 'weekly', ${0xFFD9689A}, '2026-11-01T00:00:00.000Z', '2026-11-01T00:00:00.000Z')",
    );
    final bytes = await BackupService(
      a.db,
      kdf: _fastKdf,
    ).export(password: 'password-123', now: a.clock.now());
    final b = TestEnv();
    addTearDown(b.dispose);
    await BackupService(b.db, kdf: _fastKdf).restore(bytes, 'password-123');
    expect((await b.db.select(b.db.tasks).getSingle()).color, 0xFF3E94D8);
    expect((await b.db.select(b.db.goals).getSingle()).color, 0xFFD9689A);
  });

  test('a v12 backup restores with the learning tables empty, not refused', () async {
    // The v1 and v9 tests above build their table list from allTables, so
    // every table added since rides along empty and mayBeAbsent is only
    // ever exercised for milestones. A real v12 export has 26 tables and
    // no content identity anywhere, and that is the backup a phone that
    // skipped v13 will actually hand this code.
    final env = TestEnv();
    addTearDown(env.dispose);
    final now = DateTime.utc(2026, 11).toIso8601String();
    const later = {
      'learning_progress',
      'content_review_states',
      'content_review_logs',
      'content_treatment_logs',
    };
    final tables = <String, Object?>{
      for (final t in env.db.allTables)
        if (!later.contains(t.actualTableName)) t.actualTableName: <Object?>[],
    };
    expect(tables, hasLength(26));
    tables['decks'] = [
      {'id': 'd1', 'name': 'My own deck', 'color': 1, 'created_at': now, 'updated_at': now},
    ];
    tables['flashcards'] = [
      {
        'id': 'c1',
        'deck_id': 'd1',
        'front': 'die Tasse',
        'back': 'كوب',
        'state': 'review',
        'stability': 12.5,
        'created_at': now,
        'updated_at': now,
      },
    ];
    final bytes = await _backupWithPayload({
      'app': 'future-os',
      'schemaVersion': 12,
      'tables': tables,
    });
    await BackupService(env.db, kdf: _fastKdf).restore(bytes, 'password-123');
    final card = await env.db.select(env.db.flashcards).getSingle();
    expect(card.stability, 12.5);
    expect(card.contentKey, '', reason: 'SQL default, because the row predates the column');
    expect(card.contentVersion, 0);
    expect((await env.db.select(env.db.decks).getSingle()).contentKey, '');
    expect(await env.db.select(env.db.learningProgress).get(), isEmpty);
    expect(await env.db.select(env.db.contentReviewStates).get(), isEmpty);
    expect(await env.db.select(env.db.contentReviewLogs).get(), isEmpty);
    expect(await env.db.select(env.db.contentTreatmentLogs).get(), isEmpty);
  });

  test('a backup from a newer schema is refused as newer, not as corrupted', () async {
    final env = TestEnv();
    addTearDown(env.dispose);
    final bytes = await _backupWithPayload({
      'app': 'future-os',
      'schemaVersion': env.db.schemaVersion + 1,
      'tables': {for (final t in env.db.allTables) t.actualTableName: <Object?>[]},
    });
    await expectLater(
      BackupService(env.db, kdf: _fastKdf).restore(bytes, 'password-123'),
      throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.newerVersion)),
    );
  });
}
