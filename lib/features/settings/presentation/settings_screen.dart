import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/design_system/components/surfaces.dart';
import '../../../core/design_system/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../../engagement/presentation/engagement_share.dart';
import '../../../shared/widgets/pickers.dart';
import '../../backup/presentation/backup_flows.dart';
import '../../backup/presentation/backup_center.dart';
import '../application/settings_providers.dart';
import '../data/settings_repository.dart';
import '../../backup/presentation/auto_backup_sheet.dart';
import '../../prayer/domain/prayer_cities.dart';
import '../../prayer/presentation/prayer_sheet.dart';
import '../../care/presentation/battery_sheet.dart';
import '../../care/presentation/storage_sheet.dart';
import '../../care/presentation/whats_new_sheet.dart';
import 'appearance_extras.dart';
import 'dnd_tile.dart';
import 'end_tone_sheet.dart';
import 'error_log_sheet.dart';
import 'language_options.dart';
import 'smart_review_time.dart';
import '../../languages/presentation/return_settings.dart';
import '../../../core/design_system/components/luminous_glass_card.dart';
import '../../../core/design_system/components/app_sheet.dart';

part 'settings_screen/section.dart';
part 'settings_screen/care_section.dart';
part 'settings_screen/focus_section.dart';
part 'settings_screen/data_section.dart';

/// Localized label of a dashboard section id.
String dashboardSectionLabel(AppLocalizations l10n, String id) => switch (id) {
  'focus' => l10n.dashSectionFocus,
  'today' => l10n.dashSectionToday,
  'agenda' => l10n.dashSectionAgenda,
  'habits' => l10n.dashSectionHabits,
  'goals' => l10n.dashSectionGoals,
  'review' => l10n.dashSectionReview,
  'notes' => l10n.dashSectionNotes,
  'insight' => l10n.dashSectionInsight,
  _ => id,
};

/// Shows the language sheet. Returns after the selection was applied.
Future<void> showLanguagePicker(BuildContext context) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _LanguageSheet(),
);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);
    void set(AppSettings Function(AppSettings) f) => ctrl.update(f);
    final chosen = AppLocales.byTag(s.localeTag);

    return ModuleScaffold(
      title: l10n.settingsTitle,
      hue: ModuleHue.analytics,
      slivers: [
        SliverList.list(
          children: [
            // Backups first: the one thing that protects everything else.
            const Padding(
              padding: EdgeInsetsDirectional.only(bottom: Space.md),
              child: BackupStatusCard(),
            ),
            // ---------------- General
            _Section(
              title: l10n.settingsGeneral,
              children: [
                _NavRow(
                  key: const ValueKey('settings-language'),
                  icon: Icons.translate_rounded,
                  title: l10n.settingsLanguage,
                  subtitle: chosen?.nativeName ?? l10n.settingsLanguageSystem,
                  onTap: () => showLanguagePicker(context),
                ),
                _NavRow(
                  key: const ValueKey('settings-words'),
                  icon: Icons.edit_note_rounded,
                  title: l10n.wordsTitle,
                  subtitle: l10n.wordsSubtitle,
                  onTap: () => context.push(Routes.customWords),
                ),
                SwitchListTile(
                  key: const ValueKey('settings-hijri'),
                  secondary: const Icon(Icons.nightlight_outlined),
                  title: Text(l10n.settingsHijri),
                  subtitle: Text(l10n.settingsHijriHint),
                  value: s.showHijri(context.language.tag),
                  onChanged: (v) => set((c) => c.copyWith(hijri: v ? 'on' : 'off')),
                ),
                _NavRow(
                  key: const ValueKey('settings-help'),
                  icon: Icons.help_outline_rounded,
                  title: l10n.helpTitle,
                  subtitle: l10n.helpTour,
                  onTap: () => context.push(Routes.help),
                ),
                _NavRow(
                  key: const ValueKey('settings-prayer'),
                  icon: Icons.mosque_outlined,
                  title: l10n.prayerTitle,
                  subtitle:
                      prayerCityById(s.prayer.city)?.name(context.language.tag) ??
                      l10n.prayerChooseCity,
                  onTap: () => showPrayerSheet(context),
                ),
              ],
            ),
            // ---------------- Appearance
            _Section(
              title: l10n.settingsAppearance,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    Space.md,
                    Space.sm,
                    Space.md,
                    Space.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.settingsTheme, style: context.text.titleSmall),
                      Text(
                        l10n.settingsThemeHint,
                        style: context.text.bodySmall?.copyWith(color: context.lux.ink2),
                      ),
                      const SizedBox(height: Space.sm),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemePreference>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: ThemePreference.light,
                              icon: const Icon(Icons.light_mode_rounded),
                              label: Text(l10n.themeLight),
                            ),
                            ButtonSegment(
                              value: ThemePreference.dark,
                              icon: const Icon(Icons.spa_outlined),
                              label: Text(l10n.themeDark),
                            ),
                            ButtonSegment(
                              value: ThemePreference.system,
                              icon: const Icon(Icons.brightness_auto_rounded),
                              label: Text(l10n.themeSystem),
                            ),
                          ],
                          selected: {s.theme},
                          onSelectionChanged: (v) => set((c) => c.copyWith(theme: v.first)),
                        ),
                      ),
                    ],
                  ),
                ),
                const AppearanceExtras(),
                SwitchListTile(
                  secondary: const Icon(Icons.motion_photos_off_rounded),
                  title: Text(l10n.settingsReduceMotion),
                  subtitle: Text(l10n.settingsReduceMotionDesc),
                  value: s.reduceMotion,
                  onChanged: (v) => set((c) => c.copyWith(reduceMotion: v)),
                ),
              ],
            ),
            // ---------------- Focus timer
            _FocusSection(settings: s, set: set),
            // ---------------- Notifications
            _NotificationsSection(settings: s, set: set),
            // ---------------- Home sections
            _DashboardSection(settings: s, set: set),
            // ---------------- Assistant
            _Section(
              title: l10n.settingsAssistant,
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.auto_awesome_rounded),
                  title: Text(l10n.settingsAssistantEnable),
                  subtitle: Text(l10n.settingsAssistantDesc),
                  value: s.assistantEnabled,
                  onChanged: (v) => set((c) => c.copyWith(assistantEnabled: v)),
                ),
                _NavRow(
                  icon: Icons.tune_rounded,
                  title: l10n.settingsAssistantSetup,
                  onTap: () => context.push(Routes.assistant),
                ),
              ],
            ),
            // ---------------- Privacy & data
            const _DataAboutSection(),
          ],
        ),
      ],
    );
  }
}

/// `1.0.0+1` → `1.0.0 (1)`.
String get _displayVersion {
  final parts = appVersion.split('+');
  return parts.length == 2 ? '${parts[0]} (${parts[1]})' : appVersion;
}
