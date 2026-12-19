import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/core/text/text_normalizer.dart';
import 'package:future_os/features/notes/data/notes_repository.dart';
import 'package:future_os/features/search/data/search_service.dart';
import 'package:future_os/features/tasks/data/tasks_repository.dart';

import '../../helpers.dart';

void main() {
  test('normalizer handles Arabic, Latin accents, Cyrillic, digits', () {
    expect(TextNormalizer.normalize('الْمَدْرَسَةُ'), 'المدرسه');
    expect(TextNormalizer.normalize('أحمد'), TextNormalizer.normalize('احمد'));
    expect(TextNormalizer.normalize('Café  CRÈME'), 'cafe creme');
    expect(TextNormalizer.normalize('Ёлка'), 'елка');
    expect(TextNormalizer.normalize('٢٠٢٦'), '2026');
    expect(TextNormalizer.westernDigits('٣ و ५'), '3 و 5');
  });

  test('searches across modules with Unicode-aware matching', () async {
    final env = TestEnv();
    final tasks = TasksRepository(env.db, env.clock);
    final notes = NotesRepository(env.db, env.clock);
    await tasks.create(const TaskDraft(title: 'مراجعة الدَّرس'));
    await tasks.create(const TaskDraft(title: 'Préparer la réunion'));
    await notes.create(title: '会议记录', body: '明天的项目会议');
    await notes.create(title: 'Заметка', body: 'Ёжик в тумане');
    final s = SearchService(env.db, env.clock);

    expect((await s.search('الدرس')).single.title, 'مراجعة الدَّرس');
    expect((await s.search('reunion')).single.category, SearchCategory.task);
    expect((await s.search('项目')).single.category, SearchCategory.note);
    expect((await s.search('ежик')).single.title, 'Заметка');
    expect(await s.search('100%'), isEmpty, reason: 'LIKE wildcards are escaped');
    expect(await s.search('   '), isEmpty);
    expect((await s.search('réunion', categories: {SearchCategory.note})), isEmpty);

    await s.remember('one');
    await s.remember('two');
    await s.remember('one');
    expect(await s.watchRecent().first, ['one', 'two']);
    await env.dispose();
  });

  test('a note snippet contains the match, however much normalization moved it', () async {
    final env = TestEnv();
    final notes = NotesRepository(env.db, env.clock);
    // Harakat vanish under normalization and ß grows into ss, so an index
    // into the normalized body drifted away from the body itself in both
    // directions. Past a few dozen such words the snippet window held
    // text the learner had not searched for, and none of what they had.
    await notes.create(
      title: 'مشكولة',
      body: '${List.filled(40, 'كِتَابٌ جَدِيدٌ').join(' ')} الْمَدْرَسَةُ الْكَبِيرَةُ '
          '${List.filled(40, 'قَلَمٌ صَغِيرٌ').join(' ')}',
    );
    await notes.create(
      title: 'Straßen',
      body: '${List.filled(80, 'Straße').join(' ')} Zielwort '
          '${List.filled(80, 'Weg').join(' ')}',
    );
    // The SQL side and the query run the same function, which is what
    // findDuplicates did not do: an apostrophe typed on one keyboard
    // finds the front another keyboard wrote.
    await notes.create(title: 'п’ять', body: 'здоровʼя');
    final s = SearchService(env.db, env.clock);

    expect((await s.search('المدرسه الكبيره')).single.subtitle, contains('الْمَدْرَسَةُ الْكَبِيرَةُ'));
    expect((await s.search('zielwort')).single.subtitle, contains('Zielwort'));
    expect((await s.search("п'ять")).single.title, 'п’ять');
    expect((await s.search("здоров'я")).single.title, 'п’ять');
    expect(await s.search('пять'), isEmpty, reason: 'the mark itself still counts');
    await env.dispose();
  });
}
