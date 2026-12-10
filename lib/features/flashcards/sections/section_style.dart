import 'package:flutter/painting.dart';

/// Drawn-in-code colours of the section system (nothing external): every main group has one
/// fixed hue, its sections and sub-sections use lighter tints of the same hue. Light only.
const _hues = <String, double>{
  'basics': 205,
  'time': 262,
  'home': 28,
  'food': 12,
  'body': 340,
  'people': 292,
  'daily': 172,
  'world': 140,
  'travel': 190,
  'work': 226,
  'science': 248,
  'language': 44,
  'colors': 320,
  'verbs': 100,
  // Phrase groups.
  'ph_greet': 24,
  'ph_polite': 330,
  'ph_shop': 280,
  'ph_eat': 8,
  'ph_travel': 195,
  'ph_work': 222,
  'ph_health': 160,
  'ph_phone': 250,
  'ph_feelings': 345,
  'ph_daily': 100,
};

double _hueOf(String groupId) => _hues[groupId] ?? 210;

/// Soft card background (deeper [depth] = lighter).
Color sectionTint(String groupId, {int depth = 0}) =>
    HSLColor.fromAHSL(1, _hueOf(groupId), 0.62, depth == 0 ? 0.93 : 0.96).toColor();

/// Gentle edge colour of a card.
Color sectionEdge(String groupId) => HSLColor.fromAHSL(1, _hueOf(groupId), 0.45, 0.86).toColor();

/// Ring and icon colour (dark enough to read on the tint, never black).
Color sectionAccent(String groupId) => HSLColor.fromAHSL(1, _hueOf(groupId), 0.5, 0.42).toColor();

/// The two colours of an icon badge: a soft light top and a clearer bottom of the group's hue, so
/// the emoji sits on a small glowing tile instead of bare on the card.
(Color, Color) sectionBadge(String groupId) {
  final h = _hueOf(groupId);
  return (
    HSLColor.fromAHSL(1, h, 0.85, 0.82).toColor(),
    HSLColor.fromAHSL(1, (h + 16) % 360, 0.72, 0.68).toColor(),
  );
}
