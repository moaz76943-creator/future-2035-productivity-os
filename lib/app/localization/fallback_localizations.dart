import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';

/// Direction key of a locale: `languageCode[-scriptCode]` (`ar`, `pa-Arab`).
///
/// Direction belongs to the writing system, not to the language. Punjabi
/// proves it in this app: `pa` is Gurmukhi and runs left to right, while
/// `pa-Arab-PK` is Shahmukhi and runs right to left, so a set of bare
/// language codes cannot say both things. The fonts already use this key
/// (language_fonts.g.dart); this generalises that precedent.
String directionKeyOf(Locale locale) =>
    locale.scriptCode == null ? locale.languageCode : '${locale.languageCode}-${locale.scriptCode}';

/// Writing systems (ISO 15924) that run right to left; mirrors RTL_SCRIPTS
/// in tool/l10n_common.py.
const rtlScripts = {'Arab', 'Hebr', 'Thaa', 'Syrc', 'Nkoo', 'Adlm', 'Rohg'};

/// True when [locale] runs right to left, given the generated [rtlKeys]
/// (direction keys, not bare language codes).
///
/// A locale that names its script is judged by the script, so `pa-Guru`
/// stays left to right and a phone reporting `ar-Arab` still gets right to
/// left. Only a bare language consults the generated set.
bool isRtlLocale(Locale locale, Set<String> rtlKeys) {
  final script = locale.scriptCode;
  if (script != null) return rtlScripts.contains(script) || rtlKeys.contains(directionKeyOf(locale));
  return rtlKeys.contains(locale.languageCode);
}

/// Wraps a framework delegate (Material, Cupertino) so every app language is
/// accepted: languages the framework has translations for get them, any other
/// gets the English framework texts instead of the app failing to start.
class FallbackLocalizationsDelegate<T> extends LocalizationsDelegate<T> {
  const FallbackLocalizationsDelegate(this.inner);

  final LocalizationsDelegate<T> inner;

  static const _english = Locale('en');

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) {
    // GlobalCupertinoLocalizations decides support by languageCode alone,
    // and the `pa` it knows is Gurmukhi. No Cupertino widget ships today,
    // but the first one added must not hand a Shahmukhi reader the wrong
    // script; English framework texts are the same honest fallback every
    // unsupported language already gets here.
    if (directionKeyOf(locale) == 'pa-Arab') return inner.load(_english);
    return inner.load(inner.isSupported(locale) ? locale : _english);
  }

  @override
  bool shouldReload(covariant FallbackLocalizationsDelegate<T> old) => false;

  @override
  Type get type => T;
}

/// Like [FallbackLocalizationsDelegate] for the widgets layer, which also sets
/// the text direction: a right-to-left language the framework does not know
/// still lays out right to left.
class FallbackWidgetsLocalizationsDelegate extends LocalizationsDelegate<WidgetsLocalizations> {
  const FallbackWidgetsLocalizationsDelegate(this.inner, this.rtlKeys);

  final LocalizationsDelegate<WidgetsLocalizations> inner;

  /// Generated direction keys (see [directionKeyOf]).
  final Set<String> rtlKeys;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) {
    // A locale that names its script is decided here, never by the
    // framework: the framework supports `pa` and would lay Shahmukhi out
    // left to right, because the Punjabi it knows is Gurmukhi.
    if (locale.scriptCode == null && inner.isSupported(locale)) return inner.load(locale);
    return SynchronousFuture(
      isRtlLocale(locale, rtlKeys)
          ? const _RtlWidgetsLocalizations()
          : const DefaultWidgetsLocalizations(),
    );
  }

  @override
  bool shouldReload(covariant FallbackWidgetsLocalizationsDelegate old) => false;
}

class _RtlWidgetsLocalizations extends DefaultWidgetsLocalizations {
  const _RtlWidgetsLocalizations();

  @override
  TextDirection get textDirection => TextDirection.rtl;
}
