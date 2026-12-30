import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../../../core/files/zip_writer.dart';
import '../domain/learned_export.dart';

/// Field names of the note type, in the app language, in field order:
/// front, back, example, explanation, notes.
typedef AnkiFieldNames = List<String>;

/// Writes learned cards as an Anki package (.apkg): a ZIP holding
/// `collection.anki2` (SQLite, schema 11, the format every Anki client
/// opens and the one this app's own Anki import reads) and a `media`
/// map, empty because no picture or sound is exported.
///
/// The schedule travels with the cards: state, interval, ease,
/// repetitions, lapses, suspension and the FSRS memory state, so the
/// deck arrives in Anki where the learner left it, not as new cards.
/// Note identity is derived from the card id, so exporting again and
/// importing again updates the same notes instead of duplicating them.
Future<Uint8List> buildAnkiPackage({
  required String deckName,
  required List<LearnedCard> cards,
  required AnkiFieldNames fieldNames,
  required Directory temp,
  DateTime? now,
}) async {
  final at = now ?? DateTime.now();
  final nowMs = at.millisecondsSinceEpoch;
  final nowSec = nowMs ~/ 1000;
  final modelId = await _stableId('model:${fieldNames.join('\u001f')}');
  final deckId = await _stableId('deck:$deckName');
  final file = File(p.join(temp.path, 'anki_export_$nowMs.db'));
  try {
    final db = sqlite3.open(file.path);
    try {
      db.execute('BEGIN');
      for (final sql in _schema) {
        db.execute(sql);
      }
      db.execute('INSERT INTO col VALUES (1, ?, ?, ?, 11, 0, 0, 0, ?, ?, ?, ?, ?)', [
        nowSec,
        nowMs,
        nowMs,
        jsonEncode(_conf(deckId, modelId, cards.length)),
        jsonEncode({modelId.toString(): _model(modelId, deckId, fieldNames, nowSec)}),
        jsonEncode({
          '1': _deck(1, 'Default', nowSec),
          deckId.toString(): _deck(deckId, deckName, nowSec),
        }),
        jsonEncode({'1': _dconf}),
        '{}',
      ]);
      final note = db.prepare('INSERT INTO notes VALUES (?, ?, ?, ?, -1, ?, ?, ?, ?, 0, ?)');
      final card = db.prepare(
        'INSERT INTO cards VALUES (?, ?, ?, 0, ?, -1, ?, ?, ?, ?, ?, ?, ?, 0, 0, 0, 0, ?)',
      );
      try {
        for (var i = 0; i < cards.length; i++) {
          final c = cards[i];
          final noteId = nowMs + i * 2;
          final fields = [c.front, c.back, c.example ?? '', c.explanation ?? '', c.notes ?? ''];
          note.execute([
            noteId,
            await _guid(c.id),
            modelId,
            nowSec,
            c.tags.isEmpty ? '' : ' ${c.tags.join(' ')} ',
            fields.map(_html).join('\u001f'),
            c.front,
            await _csum(c.front),
            '',
          ]);
          final type = _type(c);
          card.execute([
            noteId + 1,
            noteId,
            deckId,
            nowSec,
            type,
            c.suspended ? -1 : type,
            _due(c, type, i, at),
            c.intervalDays,
            c.ease.clamp(1300, 9999),
            c.repetitions,
            c.lapses,
            c.stability > 0
                ? jsonEncode({'s': c.stability, 'd': c.difficulty})
                : '',
          ]);
        }
      } finally {
        note.close();
        card.close();
      }
      db.execute('COMMIT');
    } finally {
      db.close();
    }
    final zip = ZipWriter()
      ..add('collection.anki2', await file.readAsBytes())
      ..addText('media', '{}');
    return zip.finish();
  } finally {
    try {
      await file.delete();
    } on Object {
      // Temporary file: the system clears it eventually.
    }
  }
}

int _type(LearnedCard c) => switch (c.state) {
  'learning' => 1,
  'relearning' => 3,
  'review' => 2,
  // Learned but still spelled new (answered, schedule not yet moved):
  // an interval means review, anything else is still being learned.
  _ => c.intervalDays > 0 ? 2 : 1,
};

/// Anki reads `due` three ways: position for new cards, epoch seconds
/// while (re)learning, days since the collection was created in review.
int _due(LearnedCard c, int type, int index, DateTime at) {
  final due = c.dueAt;
  if (due == null) return type == 2 ? 0 : at.millisecondsSinceEpoch ~/ 1000;
  final days = due.difference(DateTime(at.year, at.month, at.day)).inDays;
  return switch (type) {
    2 => days < 0 ? 0 : (days > 36500 ? 36500 : days),
    1 || 3 => due.millisecondsSinceEpoch ~/ 1000,
    _ => index + 1,
  };
}

/// Card text as Anki field HTML: escaped, line breaks kept.
String _html(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('\n', '<br>');

Future<List<int>> _sha1(String text) async =>
    (await Sha1().hash(utf8.encode(text))).bytes;

/// First 8 hex digits of the SHA-1 of the first field, as Anki checks
/// duplicates by it.
Future<int> _csum(String front) async {
  final digest = await _sha1(front);
  var value = 0;
  for (var i = 0; i < 4; i++) {
    value = (value << 8) | digest[i];
  }
  return value;
}

const _guidAlphabet =
    'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!#\$%&()*+,-./:;<=>?@[]^_`{|}~';

/// A stable 10-character note identity from the card id.
Future<String> _guid(String cardId) async {
  final digest = await _sha1('deep-focus:$cardId');
  var n = BigInt.zero;
  for (var i = 0; i < 8; i++) {
    n = (n << 8) | BigInt.from(digest[i]);
  }
  final base = BigInt.from(_guidAlphabet.length);
  final out = StringBuffer();
  while (n > BigInt.zero && out.length < 10) {
    out.write(_guidAlphabet[(n % base).toInt()]);
    n ~/= base;
  }
  return out.toString().padRight(10, 'a');
}

/// A stable positive id (epoch-millisecond shaped) for the model/deck,
/// so re-exports land on the same note type and deck in Anki.
Future<int> _stableId(String seed) async {
  final digest = await _sha1('deep-focus:$seed');
  var value = 0;
  for (var i = 0; i < 6; i++) {
    value = (value << 8) | digest[i];
  }
  return 1400000000000 + value % 900000000000;
}

Map<String, Object?> _conf(int deckId, int modelId, int count) => {
  'activeDecks': [deckId],
  'addToCur': true,
  'collapseTime': 1200,
  'curDeck': deckId,
  'curModel': modelId.toString(),
  'dueCounts': true,
  'estTimes': true,
  'newBury': true,
  'newSpread': 0,
  'nextPos': count + 1,
  'sortBackwards': false,
  'sortType': 'noteFld',
  'timeLim': 0,
};

Map<String, Object?> _deck(int id, String name, int nowSec) => {
  'collapsed': false,
  'conf': 1,
  'desc': '',
  'dyn': 0,
  'extendNew': 10,
  'extendRev': 50,
  'id': id,
  'lrnToday': [0, 0],
  'mod': nowSec,
  'name': name,
  'newToday': [0, 0],
  'revToday': [0, 0],
  'timeToday': [0, 0],
  'usn': -1,
};

Map<String, Object?> _model(int id, int deckId, AnkiFieldNames names, int nowSec) {
  String ref(int i) => '{{${names[i]}}}';
  String shown(int i) => '{{#${names[i]}}}<br>${ref(i)}{{/${names[i]}}}';
  return {
    'css': '.card { font-family: sans-serif; font-size: 20px; text-align: center; }',
    'did': deckId,
    'flds': [
      for (var i = 0; i < names.length; i++)
        {
          'font': 'sans-serif',
          'media': <Object?>[],
          'name': names[i],
          'ord': i,
          'rtl': false,
          'size': 20,
          'sticky': false,
        },
    ],
    'id': id,
    'latexPost': r'\end{document}',
    'latexPre': r'\documentclass[12pt]{article}' '\n' r'\begin{document}',
    'mod': nowSec,
    'name': 'Deep Focus',
    'req': [
      [0, 'all', [0]],
    ],
    'sortf': 0,
    'tags': <Object?>[],
    'tmpls': [
      {
        'afmt': '{{FrontSide}}<hr id="answer">${ref(1)}${shown(2)}${shown(3)}${shown(4)}',
        'bafmt': '',
        'bqfmt': '',
        'did': null,
        'name': 'Card 1',
        'ord': 0,
        'qfmt': ref(0),
      },
    ],
    'type': 0,
    'usn': -1,
    'vers': <Object?>[],
  };
}

/// The default deck-options group, as a fresh Anki collection holds it.
const _dconf = <String, Object?>{
  'autoplay': true,
  'id': 1,
  'lapse': {
    'delays': [10],
    'leechAction': 0,
    'leechFails': 8,
    'minInt': 1,
    'mult': 0,
  },
  'maxTaken': 60,
  'mod': 0,
  'name': 'Default',
  'new': {
    'bury': true,
    'delays': [1, 10],
    'initialFactor': 2500,
    'ints': [1, 4, 7],
    'order': 1,
    'perDay': 20,
    'separate': true,
  },
  'replayq': true,
  'rev': {
    'bury': true,
    'ease4': 1.3,
    'fuzz': 0.05,
    'ivlFct': 1,
    'maxIvl': 36500,
    'minSpace': 1,
    'perDay': 100,
  },
  'timer': 0,
  'usn': 0,
};

/// Schema 11, the compatibility baseline every Anki client opens.
const _schema = [
  'CREATE TABLE col (id integer primary key, crt integer not null, '
      'mod integer not null, scm integer not null, ver integer not null, '
      'dty integer not null, usn integer not null, ls integer not null, '
      'conf text not null, models text not null, decks text not null, '
      'dconf text not null, tags text not null)',
  'CREATE TABLE notes (id integer primary key, guid text not null, '
      'mid integer not null, mod integer not null, usn integer not null, '
      'tags text not null, flds text not null, sfld integer not null, '
      'csum integer not null, flags integer not null, data text not null)',
  'CREATE TABLE cards (id integer primary key, nid integer not null, '
      'did integer not null, ord integer not null, mod integer not null, '
      'usn integer not null, type integer not null, queue integer not null, '
      'due integer not null, ivl integer not null, factor integer not null, '
      'reps integer not null, lapses integer not null, left integer not null, '
      'odue integer not null, odid integer not null, flags integer not null, '
      'data text not null)',
  'CREATE TABLE revlog (id integer primary key, cid integer not null, '
      'usn integer not null, ease integer not null, ivl integer not null, '
      'lastIvl integer not null, factor integer not null, '
      'time integer not null, type integer not null)',
  'CREATE TABLE graves (usn integer not null, oid integer not null, '
      'type integer not null)',
  'CREATE INDEX ix_notes_usn on notes (usn)',
  'CREATE INDEX ix_cards_usn on cards (usn)',
  'CREATE INDEX ix_revlog_usn on revlog (usn)',
  'CREATE INDEX ix_cards_nid on cards (nid)',
  'CREATE INDEX ix_cards_sched on cards (did, queue, due)',
  'CREATE INDEX ix_revlog_cid on revlog (cid)',
  'CREATE INDEX ix_notes_csum on notes (csum)',
];
