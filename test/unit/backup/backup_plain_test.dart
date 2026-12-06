import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/backup/backup_service.dart';
import 'package:future_os/core/database/database_connection.dart';
import 'package:future_os/features/notes/data/notes_repository.dart';
import 'package:future_os/features/tasks/data/tasks_repository.dart';

import '../../helpers.dart';

final _fastKdf = Argon2id(memory: 256, iterations: 1, parallelism: 1, hashLength: 32);

void main() {
  for (final password in <String?>[null, '']) {
    test('a backup without a password (${password == null ? 'null' : 'empty'}) round-trips', () async {
      final env = TestEnv();
      await TasksRepository(env.db, env.clock).create(const TaskDraft(title: 'plain ✓ مهمة'));
      await NotesRepository(env.db, env.clock).create(title: 'note', body: 'text');
      final service = BackupService(env.db, kdf: _fastKdf);

      final bytes = await service.export(password: password);
      expect(bytes.sublist(0, 4), BackupService.magic);
      expect(BackupService.needsPassword(bytes), isFalse);

      // Opens with no password at all (any string is ignored).
      final target = openInMemoryDatabase();
      final restored = await BackupService(target, kdf: _fastKdf).restore(bytes, '');
      expect(restored, greaterThanOrEqualTo(2));
      expect((await target.select(target.tasks).get()).single.title, 'plain ✓ مهمة');
      await target.close();
      await env.dispose();
    });
  }

  test('a password protects the file and is reported as needed', () async {
    final env = TestEnv();
    final bytes = await BackupService(env.db, kdf: _fastKdf).export(password: 'correct horse');
    expect(BackupService.needsPassword(bytes), isTrue);
    final target = openInMemoryDatabase();
    await expectLater(
      BackupService(target, kdf: _fastKdf).restore(bytes, ''),
      throwsA(
        isA<BackupException>().having((e) => e.error, 'error', BackupError.wrongPasswordOrTampered),
      ),
    );
    await target.close();
    await env.dispose();
  });

  test('a too short password is still refused; no password is not', () async {
    final env = TestEnv();
    final service = BackupService(env.db, kdf: _fastKdf);
    await expectLater(
      service.export(password: 'short'),
      throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.weakPassword)),
    );
    expect(await service.export(), isNotEmpty);
    await env.dispose();
  });

  test('a damaged plain backup is reported as corrupted, never half restored', () async {
    final env = TestEnv();
    await TasksRepository(env.db, env.clock).create(const TaskDraft(title: 'keep me'));
    final service = BackupService(env.db, kdf: _fastKdf);
    final bytes = await service.export();
    final broken = Uint8List.fromList(bytes.sublist(0, bytes.length - 12));
    await expectLater(
      service.restore(broken, ''),
      throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.corrupted)),
    );
    expect(await env.db.select(env.db.tasks).get(), hasLength(1));
    await env.dispose();
  });

  test('garbage and non-backup files still ask for a password so the real error shows', () {
    expect(BackupService.needsPassword(Uint8List.fromList(List.filled(64, 3))), isTrue);
    expect(BackupService.needsPassword(Uint8List(0)), isTrue);
  });
}
