import 'dart:convert';

/// Written pronunciation never enters this app, whichever loader fetched it.
///
/// No screen reads a `pron` field, but that alone was not enough: the old
/// word-pack loader saved the raw download, so a deck set to a language
/// outside the 81 could keep IPA on the phone that nobody showed. The pack
/// loader therefore strips on download and on its saved copy. Content-v2
/// files cannot be rewritten the same way, because the manifest's checksum
/// and size are how the store knows a section is complete, so its reader
/// strips every record as it unpacks instead. Both paths share this one key
/// set on purpose: a new name added to only one loader would let the guards
/// disagree in silence.
///
/// The set names fields, not words. `pronoun` and `reading` are real
/// teaching fields and stay, as does any value that merely mentions IPA.
const _writtenPronunciationKeys = {
  'pron',
  'pronunciation',
  'ipa',
  'phonetic',
  'phonetics',
  'transliteration',
  'translit',
  'romanization',
  'romanisation',
};

/// The names particular scripts give the same thing.
///
/// The builder and the independent .gz audit already refused these, but
/// this guard did not know them, so an old pack or one from another source
/// carrying `pinyin` in a verb cell would have reached the screen through
/// whichever loader fetched it. They stay a second constant, exactly as
/// `SCRIPT_PRONUNCIATION_KEYS` does in the builder's `pron_guard.py`,
/// because the parity test (`test_pron_guard.py` beside the builder) reads
/// this file and holds each constant to literal equality with its twin;
/// folding them into the nine would turn that check into loose containment.
/// `on` and `kun` are not here: kanji readings are the letters checker's
/// own business, in its own place, and `reading` stays a teaching field.
const _scriptPronunciationKeys = {
  'pinyin',
  'zhuyin',
  'romaji',
  'furigana',
  'sound_like',
};

const _allPronunciationKeys = {
  ..._writtenPronunciationKeys,
  ..._scriptPronunciationKeys,
};

Object? _clean(Object? v, List<bool> changed) {
  if (v is Map) {
    final out = <String, dynamic>{};
    for (final e in v.entries) {
      if (_allPronunciationKeys.contains('${e.key}'.toLowerCase())) {
        changed[0] = true;
      } else {
        out['${e.key}'] = _clean(e.value, changed);
      }
    }
    return out;
  }
  if (v is List) return [for (final x in v) _clean(x, changed)];
  return v;
}

/// One decoded record with every written-pronunciation field removed, at
/// any depth. Everything else keeps its value and its order.
Map<String, dynamic> recordWithoutPronunciation(Map<String, dynamic> record) =>
    _clean(record, [false])! as Map<String, dynamic>;

/// A JSON body with every written-pronunciation field removed. A clean body
/// passes through byte for byte, because re-encoding would rewrite spacing,
/// key order and numbers like 1.50 on phones that had nothing to strip.
/// Undecodable bodies also pass through, for the parser to reject as before.
String bodyWithoutPronunciation(String body) {
  try {
    final changed = [false];
    final cleaned = _clean(jsonDecode(body), changed);
    return changed[0] ? jsonEncode(cleaned) : body;
  } on Object {
    return body;
  }
}
