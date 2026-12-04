import 'dart:convert';

/// Header of a deck file shared by another copy of the app.
class DeckFileInfo {
  const DeckFileInfo({required this.name, required this.description});
  final String name;
  final String description;
}

/// Reads the deck header from [text]; null when it is not this app's deck
/// format (`future-os-deck` with a card list). The name is trimmed and
/// capped at 80 characters, so a bad file can never make a huge title.
DeckFileInfo? parseDeckFile(String text) {
  try {
    final j = jsonDecode(text);
    if (j is! Map || j['format'] != 'future-os-deck' || j['cards'] is! List) return null;
    final name = '${j['name'] ?? ''}'.trim();
    return DeckFileInfo(
      name: name.isEmpty ? 'Deck' : (name.length > 80 ? name.substring(0, 80) : name),
      description: '${j['description'] ?? ''}',
    );
  } on Object {
    return null;
  }
}
