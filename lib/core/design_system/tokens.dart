import 'package:flutter/widgets.dart';

/// FUTURE 2035 — WHITE LUXURY design tokens.
///
/// White is the foundation. Colour is used as light: accents glow on
/// near-white surfaces and each module owns a two-stop "aurora" identity.
abstract final class Palette {
  // Foundation (light)
  static const white = Color(0xFFFFFFFF);
  static const porcelain = Color(0xFFEEF4FA); // app background (cool morning mist)
  static const mist = Color(0xFFEAF0F5); // recessed surfaces
  static const pearl = Color(0xFFDDE5EC); // hairlines
  static const silver = Color(0xFFC9CEDC);

  // Ink
  static const navy = Color(0xFF0E1330); // primary text
  static const ink2 = Color(0xFF454B66); // secondary text
  static const ink3 = Color(0xFF6E7491); // tertiary (meets 4.5:1 on white)

  // Foundation (dark) — true AMOLED black with near-black, faintly cool
  // surfaces (pixels off on OLED; cards still separate from the page).
  static const abyss = Color(0xFF000000);
  static const midnight = Color(0xFF0B0B11);
  static const dusk = Color(0xFF15151E);
  static const twilight = Color(0xFF262633);
  static const moon = Color(0xFFEDEFFA);
  static const moon2 = Color(0xFFB4B9D6);
  static const moon3 = Color(0xFF8A90B2);

  // Accents
  static const lagoon = Color(0xFF34B88A); // Brand green (default accent), the Review-section green

  /// A deeper shade of the brand green for small text and thin icons on white
  /// (the bright fill is too pale to read at body size).
  static const lagoonInk = Color(0xFF1B8563);
  static const seafoam = Color(0xFF2FA4A9);
  static const violet = Color(0xFF0D7A7E); // Legacy key retained as Deep Focus teal
  static const aurora = Color(0xFF2F7BFF); // Aurora Blue
  static const turquoise = Color(0xFF00B8C4);
  static const emerald = Color(0xFF14B87A); // Soft Emerald
  static const coral = Color(0xFFFF6B5E);
  static const champagne = Color(0xFFD9A441); // Champagne Gold
  static const lavender = Color(0xFF14B8A6); // Legacy key retained as aqua teal
  static const rose = Color(0xFFF0569B);
  static const amber = Color(0xFFF59E0B);

  /// Selectable colours for projects, notebooks, decks, habits, goals: the bright
  /// Review-section tones, all light enough for white text on a tinted card.
  static const swatches = <Color>[
    Color(0xFFE9776A), // coral
    Color(0xFFEE8A4B), // orange
    Color(0xFFE8A13A), // amber
    Color(0xFF34B88A), // green
    Color(0xFF179C9C), // teal
    Color(0xFF2FB4D8), // sky
    Color(0xFF3E94D8), // blue
    Color(0xFF6C7BE0), // indigo
    Color(0xFF7D70E0), // violet
    Color(0xFFD9689A), // rose
    Color(0xFFE67FB0), // pink
    Color(0xFF7C93A8), // slate
  ];

  /// Index of the swatch matching [argb]; colours saved by older versions
  /// (no longer in [swatches]) map to the nearest swatch so one orb is
  /// always highlighted. The stored value itself is never rewritten.
  static int swatchIndexFor(int argb) {
    final exact = swatches.indexWhere((c) => c.toARGB32() == argb);
    if (exact >= 0) return exact;
    final c = Color(argb);
    var best = 0;
    var bestD = double.infinity;
    for (var i = 0; i < swatches.length; i++) {
      final s = swatches[i];
      final dr = (s.r - c.r) * 0.30, dg = (s.g - c.g) * 0.59, db = (s.b - c.b) * 0.11;
      final d = dr * dr + dg * dg + db * db;
      if (d < bestD) {
        bestD = d;
        best = i;
      }
    }
    return best;
  }
}

/// The colour identity of each functional area.
enum ModuleHue {
  focus(Palette.lagoon, Palette.seafoam),
  tasks(Palette.lagoon, Palette.turquoise),
  calendar(Palette.seafoam, Palette.turquoise),
  notes(Palette.champagne, Palette.seafoam),
  flashcards(Palette.lagoon, Palette.emerald),
  goals(Palette.emerald, Palette.seafoam),
  habits(Palette.turquoise, Palette.emerald),
  analytics(Palette.seafoam, Palette.lagoon),
  projects(Palette.lagoon, Palette.turquoise),
  assistant(Palette.seafoam, Palette.turquoise),
  sounds(Palette.turquoise, Palette.seafoam),
  neutral(Palette.ink3, Palette.silver);

  const ModuleHue(this.a, this.b);
  final Color a;
  final Color b;

  LinearGradient get gradient => LinearGradient(
    colors: [a, b],
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
  );
}

abstract final class Space {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;

  /// Horizontal page gutter.
  static const page = 20.0;
}

abstract final class Radii {
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 28.0;
  static const pill = 999.0;
}

abstract final class Motion {
  static const fast = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 480);
  static const emphasized = Cubic(0.2, 0.0, 0.0, 1.0);
  static const decelerate = Cubic(0.05, 0.7, 0.1, 1.0);
}

/// Minimum touch target (Material / WCAG 2.5.8).
const double kMinTouchTarget = 48;

/// Accent colours the user can choose (Settings → Appearance). Deep enough
/// for white text on buttons (at least 4.5:1).
abstract final class AppAccents {
  /// The Review-section tones: the whole app (buttons, selected chips, the
  /// bar) follows the one chosen here, so colour never has to be set tap by tap.
  /// The first is the default.
  static const all = <String, Color>{
    'green': Palette.lagoon,
    'blue': Color(0xFF3E94D8),
    'aqua': Color(0xFF1FA6A0),
    'violet': Color(0xFF7D70E0),
    'rose': Color(0xFFD9689A),
    'amber': Color(0xFFE8A13A),
  };

  /// Null for the default (keeps the original tuned containers).
  static Color? of(String name) => name == 'green' ? null : all[name];

  /// Settings saved before the bright palette: the old default teal (and the
  /// old deep green) become the new green; other names keep their meaning
  /// except "teal", now called "aqua".
  static String migrate(String saved) => switch (saved) {
    'teal' => 'green',
    _ when all.containsKey(saved) => saved,
    _ => 'green',
  };
}
