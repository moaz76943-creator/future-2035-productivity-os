import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/glass_kit/glass_art.dart';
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

/// The 3D picture of a CEFR level (A1 to C2), or null for the other scales.
GlassArt? levelArt(String level) => switch (level) {
  'A1' => GlassArt.levelA1,
  'A2' => GlassArt.levelA2,
  'B1' => GlassArt.levelB1,
  'B2' => GlassArt.levelB2,
  'C1' => GlassArt.levelC1,
  'C2' => GlassArt.levelC2,
  _ => null,
};

/// The icon of a level: its own 3D picture for A1 to C2; the other scales
/// (JLPT, HSK, TOPIK) get a glass tile with the label in white on a soft
/// colour that grows warmer with the step, drawn in code so they need no
/// picture.
class DeckLevelIcon extends StatelessWidget {
  const DeckLevelIcon({super.key, required this.level, this.size = 50});

  final String level;
  final double size;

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
    final art = levelArt(level);
    if (art != null) {
      return Semantics(
        label: level,
        excludeSemantics: true,
        child: GlassArtImage(art, width: size * 1.1, height: size),
      );
    }
    final tone = toneOf(level);
    final light = Color.lerp(tone, Colors.white, 0.45)!;
    return Semantics(
      label: level,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [light, tone],
            ),
            borderRadius: BorderRadius.circular(size * 0.32),
            border: Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.4),
            boxShadow: [
              BoxShadow(
                color: tone.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Glass sheen over the upper half.
              Positioned(
                left: size * 0.1,
                right: size * 0.1,
                top: size * 0.06,
                height: size * 0.36,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.55),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(size * 0.24),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(size * 0.12),
                child: Center(
                  child: FittedBox(
                    child: Text(
                      level,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(
                            color: tone.withValues(alpha: 0.7),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
