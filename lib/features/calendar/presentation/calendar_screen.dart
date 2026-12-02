import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/routing/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/time/hijri.dart';
import '../../../core/widgets/deep_focus_glass.dart';
import '../../settings/application/settings_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/dialogs.dart';
import '../application/calendar_layout.dart';
import '../application/calendar_providers.dart';
import '../application/hijri_month.dart';
import '../data/events_repository.dart';
import 'day_agenda.dart';
import 'event_style.dart';
import 'month_view.dart';
import 'time_grid.dart';
import 'widgets/calendar_glass.dart';
import 'widgets/calendar_header.dart';
import 'widgets/calendar_nav_row.dart';
import 'widgets/selected_day_card.dart';
import '../../../core/design_system/components/luminous_glass_card.dart';

part 'calendar_screen/calendar_body.dart';
part 'calendar_screen/calendar_screen_state.dart';

/// Month / week / day / agenda calendar backed by the local events table and
/// the due dates of tasks. Nothing here syncs with external calendars.
///
/// Always bright and luminous (never dark): the page is built on the light
/// theme whatever the app theme is.
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) => Theme(
    data: AppTheme.build(brightness: Brightness.light, locale: Localizations.localeOf(context)),
    child: const _CalendarPage(),
  );
}

class _CalendarPage extends ConsumerStatefulWidget {
  const _CalendarPage();

  @override
  ConsumerState<_CalendarPage> createState() => _CalendarPageState();
}
