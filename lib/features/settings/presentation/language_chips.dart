import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../core/design_system/tokens.dart';
import '../application/settings_providers.dart';
import '../../../core/design_system/components/luminous_glass_card.dart';

/// The most likely languages as chips, each written in its own language: the
/// phone's languages first, then the most used ones. Used on the very first
/// screen so nobody has to hunt; the full searchable list follows in the
/// onboarding and in Settings.
class LanguageChips extends ConsumerWidget {
  const LanguageChips({super.key});

  /// Chips shown at most (a calm first screen, whatever the language count).
  static const max = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = AppLocales.byTag(ref.watch(settingsProvider).localeTag)?.tag;
    final ctrl = ref.read(settingsProvider.notifier);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        LuminousChoiceChip(
          accentColor: ModuleHue.focus.a,
          key: const ValueKey('chip-lang-system'),
          label: Text(context.l10n.settingsLanguageSystem),
          selected: current == null,
          onSelected: (_) => ctrl.update((c) => c.copyWith(clearLocale: true)),
        ),
        for (final lang in suggested(current))
          LuminousChoiceChip(
            accentColor: ModuleHue.focus.a,
            key: ValueKey('chip-lang-${lang.tag}'),
            label: Text(
              lang.nativeName,
              textDirection: lang.isRtl ? TextDirection.rtl : TextDirection.ltr,
            ),
            selected: lang.tag == current,
            onSelected: (_) => ctrl.update((c) => c.copyWith(localeTag: lang.tag)),
          ),
      ],
    );
  }
}

/// At most [LanguageChips.max] languages: the chosen one, the phone's, then the
/// list order (most used first).
List<SupportedLanguage> suggested(String? current, [List<Locale>? device]) {
  final phone = device ?? WidgetsBinding.instance.platformDispatcher.locales;
  final out = <SupportedLanguage>[];
  void add(SupportedLanguage? l) {
    // One chip per language, not per variety: with 81 varieties registered,
    // an English phone used to fill all eight chips with English and push
    // Arabic off the first screen entirely. The chosen or phone variety
    // comes first, so it is the one that stays.
    if (l == null || out.length >= LanguageChips.max) return;
    if (out.any((x) => x.locale.languageCode == l.locale.languageCode)) return;
    out.add(l);
  }

  add(AppLocales.byTag(current));
  for (final d in phone) {
    final same = AppLocales.all.where((l) => l.locale.languageCode == d.languageCode);
    // The phone's own variety when we have it (en-GB on a British phone),
    // otherwise the first of that language.
    add(same.where((l) => l.locale.countryCode == d.countryCode).firstOrNull ?? same.firstOrNull);
  }
  AppLocales.all.forEach(add);
  return out;
}
