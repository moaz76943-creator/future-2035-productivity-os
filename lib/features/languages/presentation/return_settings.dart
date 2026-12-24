import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/pickers.dart';
import '../application/return_providers.dart';

/// The return system's own settings: one reminder, a weekly rest day, and
/// a daily goal that can be switched off.
///
/// The reminder starts off and only this switch turns it on. Turning it on
/// picks an early-evening time as a starting point the learner can change
/// in the row below; nothing is scheduled behind anyone's back, and the
/// note says plainly when it will stay silent.
class ReturnSettingsTiles extends ConsumerWidget {
  const ReturnSettingsTiles({super.key, required this.notificationsEnabled});

  final bool notificationsEnabled;

  static const _defaultMinute = 19 * 60;
  static const _goalChoices = [0, 5, 10, 15, 20, 30, 45, 60];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(returnProvider).value;
    if (state == null) return const SizedBox.shrink();
    final controller = ref.read(returnProvider.notifier);
    final reminder = state.reminderMinute;
    String at(int minute) => context.fmt.time(DateTime(2026, 1, 1, minute ~/ 60, minute % 60));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const Key('settings-return-reminder'),
          secondary: const Icon(Icons.wb_twilight_rounded),
          title: Text(l10n.settingsReminder),
          subtitle: Text(l10n.settingsReminderNote),
          value: reminder != null,
          onChanged: notificationsEnabled
              ? (v) => unawaited(
                    v
                        ? controller.configure(reminderMinute: _defaultMinute)
                        : controller.configure(reminderOff: true),
                  )
              : null,
        ),
        if (reminder != null)
          ListTile(
            key: const Key('settings-return-reminder-time'),
            title: Text(l10n.settingsReviewTime),
            trailing: Text(at(reminder), style: context.text.titleSmall),
            enabled: notificationsEnabled,
            onTap: () async {
              final t = await pickTime(
                context,
                initial: TimeOfDay(hour: reminder ~/ 60, minute: reminder % 60),
              );
              if (t != null) {
                await controller.configure(reminderMinute: t.hour * 60 + t.minute);
              }
            },
          ),
        ListTile(
          key: const Key('settings-return-rest-weekday'),
          leading: const Icon(Icons.weekend_rounded),
          title: Text(l10n.settingsRestWeekday),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                // 2024-01-01 was a Monday, so i is the model's 0=Mon..6=Sun.
                for (var i = 0; i < 7; i++)
                  ChoiceChip(
                    key: Key('settings-return-rest-$i'),
                    label: Text(context.fmt.weekdayShort(DateTime(2024, 1, 1 + i))),
                    selected: state.restWeekday == i,
                    onSelected: (v) => unawaited(
                      v
                          ? controller.configure(restWeekday: i)
                          : controller.configure(restWeekdayOff: true),
                    ),
                  ),
              ],
            ),
          ),
        ),
        ListTile(
          key: const Key('settings-return-goal'),
          leading: const Icon(Icons.timer_outlined),
          title: Text(state.goalMinutes == 0 ? l10n.settingsGoalOff : l10n.learnPathMinutesPerDay(state.goalMinutes)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Wrap(
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                for (final m in _goalChoices)
                  ChoiceChip(
                    key: Key('settings-return-goal-$m'),
                    // Zero is a real choice with its own words, not a goal
                    // of nothing the card would report as failure.
                    // Bare numbers: the title above already says minutes a
                    // day, and "30 min" here would echo a stepper elsewhere
                    // on this screen word for word.
                    label: Text(m == 0 ? l10n.settingsGoalOff : '$m'),
                    selected: state.goalMinutes == m,
                    onSelected: (_) => unawaited(controller.configure(goalMinutes: m)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
