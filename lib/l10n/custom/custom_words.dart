import 'package:flutter/widgets.dart';

import '../gen/app_localizations.dart';

part 'custom_l10n.g.dart';

/// The user's own wording: language code → message key → text. Applied on top of
/// the translations for every screen, notification and widget text.
typedef CustomWords = Map<String, Map<String, String>>;

/// The wording in use, for code that builds texts outside the widget tree
/// (notifications, the phone's guard and widgets). Set by the settings provider.
CustomWords currentCustomWords = const {};

/// The user's wording for [localeName], which is keyed by the whole locale
/// (`en_GB`, `pa_Arab`) and not by bare language.
///
/// Bare keys meant seven Englishes shared one set of renames, which is only
/// untidy, and two Punjabis shared one set across two scripts, which puts
/// Gurmukhi words into a Shahmukhi interface. Words saved before this change
/// still apply to a regional variety, because that is where their owner
/// wrote them; they never cross a script.
Map<String, String>? customWordsFor(String localeName, CustomWords words) {
  final exact = words[localeName];
  if (exact != null && exact.isNotEmpty) return exact;
  final parts = localeName.split(RegExp('[_-]'));
  if (parts.length > 1 && parts[1].length == 4) return exact; // a script: no fallback
  return words[parts.first] ?? exact;
}

/// [base] with the user's wording for its language, if any.
AppLocalizations withCustomWords(AppLocalizations base, [CustomWords? words]) {
  final o = customWordsFor(base.localeName, words ?? currentCustomWords);
  return o == null || o.isEmpty ? base : _CustomL10n(base, o);
}

/// Replaces AppLocalizations.delegate: the same translations plus the user's wording.
class CustomWordsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const CustomWordsDelegate(this.words);
  final CustomWords words;

  @override
  bool isSupported(Locale locale) => AppLocalizations.delegate.isSupported(locale);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      withCustomWords(await AppLocalizations.delegate.load(locale), words);

  @override
  bool shouldReload(CustomWordsDelegate old) => !identical(old.words, words);
}
