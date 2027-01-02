import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/charts.dart';
import '../../../core/design_system/components/indicators.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/design_system/components/surfaces.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/time/clock.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../application/analytics_providers.dart';
import '../../reports/presentation/monthly_report_sheet.dart';
import '../data/analytics_service.dart';
import '../domain/weekly_recap.dart';
import 'weekly_recap_card.dart';
import '../../engagement/presentation/engagement_share.dart';
import '../../languages/domain/content_manifest.dart';
import '../../languages/presentation/learn_widgets.dart'
    show languageOfContent, sectionName;
import '../../../core/design_system/components/luminous_glass_card.dart';

part 'analytics_screen/analytics_screen_state.dart';
part 'analytics_screen/horizontal_bar.dart';
part 'analytics_screen/analytics_cards.dart';
part 'analytics_screen/learning_counters.dart';

/// Insights: measured and estimated productivity numbers derived from
/// stored data only.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}
