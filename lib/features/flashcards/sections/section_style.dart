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
};

double _hueOf(String groupId) => _hues[groupId] ?? 210;

/// Soft card background (deeper [depth] = lighter).
Color sectionTint(String groupId, {int depth = 0}) =>
    HSLColor.fromAHSL(1, _hueOf(groupId), 0.62, depth == 0 ? 0.93 : 0.96).toColor();

/// Gentle edge colour of a card.
Color sectionEdge(String groupId) => HSLColor.fromAHSL(1, _hueOf(groupId), 0.45, 0.86).toColor();

/// Ring and icon colour (dark enough to read on the tint, never black).
Color sectionAccent(String groupId) => HSLColor.fromAHSL(1, _hueOf(groupId), 0.5, 0.42).toColor();
