import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/glass_kit/glass_glyph_tile.dart';
import '../../domain/card_levels.dart';

/// The proficiency level a deck stands for ('A1', 'N5', 'HSK2' ...), or null.
/// It comes from the deck's category when that is a level, otherwise from the
/// "Language · LEVEL" name that word packs give their decks. Nothing else in a
/// name is looked at.
String? deckLevelOf({required String category, required String name}) {
  final fromCategory = CardLevels.of(category);
  if (fromCategory != null) return fromCategory;
  final parts = name.split('·');
  return parts.length < 2 ? null : CardLevels.of(parts.last);
}

/// 0 (first step of the scale) to 5 for a level label: A1 / N5 / HSK1 / TOPIK1
/// are 0, C2 / HSK6 / TOPIK6 are 5. Every language has its own scale, so each
/// level of each language gets its own step, label and colour.
int levelStep(String level) {
  final cefr = RegExp(r'^([ABC])([12])$').firstMatch(level);
  if (cefr != null) return 'ABC'.indexOf(cefr[1]!) * 2 + int.parse(cefr[2]!) - 1;
  final n = int.tryParse(level.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
  return level.startsWith('N') ? (5 - n).clamp(0, 4) : (n - 1).clamp(0, 5);
}

/// The icon of a level: a glass tile with the label (A1, N5, HSK2 ...) in a
/// soft colour that grows warmer with the step (mint, aqua, blue, lavender,
/// rose, gold), the same for every language and scale.
class DeckLevelIcon extends StatelessWidget {
  const DeckLevelIcon({super.key, required this.level, this.size = 52});

  final String level;
  final double size;

  /// The step colours, calm enough to sit on white glass.
  static const tones = [
    Color(0xFF34C6A0),
    Color(0xFF2BB4D3),
    Color(0xFF5B8DEF),
    Color(0xFF8A70EE),
    Color(0xFFE56FA8),
    Color(0xFFE9A93B),
  ];

  /// The colour of [level]'s step.
  static Color toneOf(String level) => tones[levelStep(level) % tones.length];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: level,
      excludeSemantics: true,
      child: GlassGlyphTile(tone: toneOf(level), size: size, glyph: Text(level)),
    );
  }
}

/// The icon of a deck that is not a level: the language code (EN, FR, ZH) on a
/// tile whose colour comes from the code, or a cards symbol when the deck has
/// no language. Same glass tile as [DeckLevelIcon].
class DeckKindIcon extends StatelessWidget {
  const DeckKindIcon({super.key, required this.languageTag, this.size = 52});

  /// BCP-47 tag of the deck's front language; empty for a deck without one.
  final String languageTag;
  final double size;

  /// Upper-case primary subtag ('zh-Hans' -> 'ZH'), or '' without a language.
  static String codeOf(String tag) {
    final primary = tag.split(RegExp(r'[-_]')).first.trim();
    return primary.length > 3 ? primary.substring(0, 3).toUpperCase() : primary.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final code = codeOf(languageTag);
    if (code.isEmpty) {
      return GlassGlyphTile(
        tone: DeckLevelIcon.tones[3],
        size: size,
        glyph: const Icon(Icons.style_rounded),
      );
    }
    final tone = DeckLevelIcon.tones[code.codeUnits.fold<int>(0, (h, c) => h * 31 + c) % 4];
    return Semantics(
      label: code,
      excludeSemantics: true,
      child: GlassGlyphTile(tone: tone, size: size, glyph: Text(code)),
    );
  }
}
