import '../../flashcards/domain/world_languages.dart';

/// Guesses the language of [text] for the voice and the font: first by writing
/// system, then (Latin script) by common words and letters. The person can
/// always choose another language by hand; [fallbackTag] is used when the
/// text gives no clue.
String detectReadingLanguage(String text, {String fallbackTag = 'en'}) {
  final sample = text.length > 4000 ? text.substring(0, 4000) : text;
  final counts = <String, int>{};
  for (final r in sample.runes) {
    final k = _block(r);
    if (k != null) counts[k] = (counts[k] ?? 0) + 1;
  }
  if (counts.isEmpty) return _fallback(fallbackTag);
  final top = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  return switch (top) {
    'arabic' => _arabic(sample),
    'cyrillic' => _cyrillic(sample),
    'han' => (counts['kana'] ?? 0) > 0 ? 'ja' : 'zh',
    'kana' => 'ja',
    'latin' => _latin(sample, fallbackTag),
    _ => top,
  };
}

String _fallback(String tag) => tag.isEmpty ? 'en' : tag;

String? _block(int r) {
  if (r >= 0x41 && r <= 0x5A || r >= 0x61 && r <= 0x7A || r >= 0xC0 && r <= 0x24F || r >= 0x1E00 && r <= 0x1EFF) {
    return 'latin';
  }
  if (r >= 0x0600 && r <= 0x06FF || r >= 0x0750 && r <= 0x077F || r >= 0xFB50 && r <= 0xFDFF || r >= 0xFE70 && r <= 0xFEFF) {
    return 'arabic';
  }
  if (r >= 0x0400 && r <= 0x052F) return 'cyrillic';
  if (r >= 0x0370 && r <= 0x03FF) return 'el';
  if (r >= 0x0590 && r <= 0x05FF) return 'he';
  if (r >= 0x0900 && r <= 0x097F) return 'hi';
  if (r >= 0x0980 && r <= 0x09FF) return 'bn';
  if (r >= 0x0A00 && r <= 0x0A7F) return 'pa';
  if (r >= 0x0A80 && r <= 0x0AFF) return 'gu';
  if (r >= 0x0B80 && r <= 0x0BFF) return 'ta';
  if (r >= 0x0C00 && r <= 0x0C7F) return 'te';
  if (r >= 0x0C80 && r <= 0x0CFF) return 'kn';
  if (r >= 0x0D00 && r <= 0x0D7F) return 'ml';
  if (r >= 0x0D80 && r <= 0x0DFF) return 'si';
  if (r >= 0x0E00 && r <= 0x0E7F) return 'th';
  if (r >= 0x0E80 && r <= 0x0EFF) return 'lo';
  if (r >= 0x0F00 && r <= 0x0FFF) return 'bo';
  if (r >= 0x1000 && r <= 0x109F) return 'my';
  if (r >= 0x10A0 && r <= 0x10FF) return 'ka';
  if (r >= 0x1200 && r <= 0x139F) return 'am';
  if (r >= 0x1780 && r <= 0x17FF) return 'km';
  if (r >= 0x3040 && r <= 0x30FF) return 'kana';
  if (r >= 0xAC00 && r <= 0xD7AF || r >= 0x1100 && r <= 0x11FF) return 'ko';
  if (r >= 0x3400 && r <= 0x9FFF || r >= 0xF900 && r <= 0xFAFF) return 'han';
  if (r >= 0x0530 && r <= 0x058F) return 'hy';
  return null;
}

bool _has(String s, String letters) => letters.runes.any((c) => s.contains(String.fromCharCode(c)));

String _arabic(String s) {
  if (_has(s, 'پچژگ')) return 'fa';
  if (_has(s, 'ٹڈڑںےھ')) return 'ur';
  return 'ar';
}

String _cyrillic(String s) {
  if (_has(s, 'іїєґ')) return 'uk';
  if (_has(s, 'ў')) return 'be';
  if (_has(s, 'әғқңөұүһ')) return 'kk';
  if (_has(s, 'ђћљњџ')) return 'sr';
  if (_has(s, 'ѓќѕ')) return 'mk';
  if (_has(s, 'ъ') && !_has(s, 'ыэё')) return 'bg';
  return 'ru';
}

/// Common short words per Latin-script language (only codes the phone may speak).
const _stop = <String, String>{
  'en': ' the and of to is in that it was for with as are this ',
  'es': ' el la de que y en los se del las por un para con una es ',
  'fr': ' le la les des est et en un une du que qui dans pour pas au ',
  'de': ' der die das und ist nicht ein eine zu den mit von sie auf ',
  'it': ' il di che e la per un una non sono del con le gli ',
  'pt': ' o a de que e do da em um para com não uma os no se ',
  'nl': ' de het een en van is dat niet op te zijn met voor ',
  'sv': ' och att det som en är av för på med den inte ',
  'da': ' og at det som en er af for på med den ikke ',
  'nb': ' og at det som en er av for på med den ikke ',
  'pl': ' i w nie na to się z do że jest jak ',
  'tr': ' ve bir bu için ile de da çok ne ama ',
  'id': ' yang dan di ke dari ini itu untuk dengan tidak ',
  'ro': ' și de la în un o că nu pe cu este ',
  'cs': ' a je se na že to v s do ale ',
  'hu': ' a az és hogy nem is egy meg van ',
  'fi': ' ja on ei että se oli mutta kun ',
  'vi': ' và của là có không một những được trong ',
};

String _latin(String s, String fallback) {
  final words = ' ${s.toLowerCase().replaceAll(RegExp(r'[^\p{L}]+', unicode: true), ' ')} ';
  var best = '';
  var bestScore = 0;
  for (final e in _stop.entries) {
    var score = 0;
    for (final w in e.value.trim().split(' ')) {
      score += ' $w '.allMatches(words).length;
    }
    if (score > bestScore) {
      bestScore = score;
      best = e.key;
    }
  }
  if (bestScore >= 2) return best;
  final app = languageCode(fallback);
  return worldLanguages.containsKey(app) && _isLatinLanguage(app) ? fallback : 'en';
}

bool _isLatinLanguage(String code) => !{
  'ar', 'fa', 'ur', 'ru', 'uk', 'be', 'bg', 'mk', 'sr', 'kk', 'ky', 'mn', 'el', 'he', 'hi', 'bn',
  'pa', 'gu', 'ta', 'te', 'kn', 'ml', 'si', 'th', 'lo', 'my', 'ka', 'am', 'km', 'bo', 'hy', 'ko',
  'ja', 'zh', 'ne', 'mr',
}.contains(code);
