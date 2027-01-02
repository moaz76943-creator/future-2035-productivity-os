import 'dart:convert';

/// Header of a deck file shared by another copy of the app.
class DeckFileInfo {
  const DeckFileInfo({
    required this.name,
    required this.description,
    this.frontLang = '',
    this.backLang = '',
  });
  final String name;
  final String description;

  /// Language tags of the two sides ('' = not set).
  final String frontLang;
  final String backLang;
}

/// Reads the deck header from [text]; null when it is not this app's deck
/// format (`future-os-deck` with a card list). The name is trimmed and
/// capped at 80 characters, so a bad file can never make a huge title.
/// An empty name takes [fallbackName], which the caller localizes, because
/// the result is stored as the deck's name.
DeckFileInfo? parseDeckFile(String text, {required String fallbackName}) {
  try {
    final j = jsonDecode(text);
    if (j is! Map || j['format'] != 'future-os-deck' || j['cards'] is! List) return null;
    final name = '${j['name'] ?? ''}'.trim();
    return DeckFileInfo(
      name: name.isEmpty ? fallbackName : (name.length > 80 ? name.substring(0, 80) : name),
      // Capped like the name: a sent file must not store megabytes of text.
      description: _capped('${j['description'] ?? ''}'.trim(), 500),
      frontLang: _tag(j['frontLang']),
      backLang: _tag(j['backLang']),
    );
  } on Object {
    return null;
  }
}

String _capped(String s, int max) => s.length > max ? s.substring(0, max) : s;

/// A language tag from a file: letters, digits, `-` and `_` only, at most 16 characters.
String _tag(Object? v) {
  final s = '${v ?? ''}'.trim();
  return RegExp(r'^[A-Za-z0-9_-]{1,16}$').hasMatch(s) ? s : '';
}
