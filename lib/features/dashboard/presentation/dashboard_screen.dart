
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/navigation.dart';
import '../../../app/routing/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/landscape.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/theme/deep_focus_visuals.dart';
import '../../../core/widgets/glass_kit/glass_kit.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/hijri.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../flashcards/application/flashcards_providers.dart';
import '../../focus/application/focus_controller.dart';
import '../../goals/application/goals_providers.dart';
import '../../notes/application/notes_providers.dart';
import '../../prayer/presentation/next_prayer_chip.dart';
import '../../goals/data/goals_repository.dart';
import '../../goals/presentation/widgets/goal_editor_sheet.dart';
import '../../habits/application/habits_providers.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/data/settings_repository.dart';
import '../../tasks/application/tasks_providers.dart';
import '../../tasks/data/tasks_repository.dart';
import '../../tasks/presentation/widgets/task_tile.dart';
import '../application/dashboard_providers.dart';
import '../../backup/application/backup_status.dart';
import '../../backup/presentation/backup_center.dart';
import '../../backup/presentation/backup_shield.dart';
import '../../engagement/presentation/engagement_share.dart';
import '../../care/presentation/whats_new_sheet.dart';
import '../../help/presentation/tour_sheet.dart';
import 'start_my_day.dart';
import '../../languages/presentation/today_section.dart';
import '../../../core/design_system/components/luminous_glass_card.dart';
import '../../../core/design_system/components/app_sheet.dart';

part 'dashboard_screen/header.dart';
part 'dashboard_screen/goal_line.dart';
part 'dashboard_screen/stats.dart';
part 'dashboard_screen/quick_actions.dart';
part 'dashboard_screen/quick_focus_banner.dart';
part 'dashboard_screen/home_banners.dart';
part 'dashboard_screen/home_header.dart';
part 'dashboard_screen/home_suggestions.dart';

/// Section ids persisted in settings.dashboardSections (order = display order).
String dashSectionName(AppLocalizations l10n, String id) => switch (id) {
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

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(settingsProvider.select((s) => s.dashboardSections));
    return Scaffold(
      // No floating +: the four quick actions below the header already add everything.
      body: SilkBackdrop(
        // The header picture reaches up under the status bar, so only the sides are inset here.
        child: SafeArea(
          top: false,
          bottom: false,
          child: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: _HeroBackdrop(child: _Header())),
              // Today first, above the shortcuts: the daily path used to be
              // four taps away, which the design review named the defect.
              const SliverToBoxAdapter(child: TodaySection()),
              const SliverToBoxAdapter(child: _QuickActions()),
              const SliverToBoxAdapter(child: _QuickFocusBanner()),
              const SliverToBoxAdapter(child: _HomeBanners()),
              // Flashcards are a pillar: always right under the quick actions.
              if (sections.contains('review')) const SliverToBoxAdapter(child: _ReviewSection()),
              const SliverToBoxAdapter(child: StartMyDayCard()),
              const SliverToBoxAdapter(child: TourLauncher()),
              const SliverToBoxAdapter(child: WhatsNewLauncher()),
              for (final id in sections.where((id) => id != 'review'))
                SliverToBoxAdapter(
                  child: switch (id) {
                    'focus' => const _FocusSection(),
                    'today' => const _TodaySection(),
                    'agenda' => const _AgendaSection(),
                    'habits' => const _HabitsSection(),
                    'goals' => const _GoalsSection(),
                    'review' => const _ReviewSection(),
                    'notes' => const _NotesSection(),
                    'insight' => const _InsightSection(),
                    _ => const SizedBox.shrink(),
                  },
                ),
              const SliverToBoxAdapter(child: _HomeSuggestions()),
              SliverToBoxAdapter(
                child: SizedBox(height: 176 + MediaQuery.viewPaddingOf(context).bottom),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
