import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/components/luminous_glass_card.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../app/localization/app_format.dart';
import '../../../settings/application/settings_providers.dart';

/// Daily card goal choices (0 = off), shared by the week sheet and Settings.
class DailyGoalChips extends ConsumerWidget {
  const DailyGoalChips({super.key});

  static const goals = [0, 10, 20, 30, 50, 100];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(settingsProvider.select((s) => s.dailyCardGoal));
    return Wrap(
      spacing: Space.xs,
      children: [
        for (final g in goals)
          LuminousChoiceChip(
            accentColor: ModuleHue.flashcards.a,
            key: Key('goal_$g'),
            label: Text(g == 0 ? context.l10n.studyGoalOff : '$g'),
            selected: goal == g,
            onSelected: (_) =>
                ref.read(settingsProvider.notifier).update((s) => s.copyWith(dailyCardGoal: g)),
          ),
      ],
    );
  }
}
