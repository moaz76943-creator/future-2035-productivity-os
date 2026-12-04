part of '../analytics_screen.dart';

/// Two equal columns whose rows grow with their content (no fixed
/// heights, so long translations and large fonts wrap safely).
class _TwoColumn extends StatelessWidget {
  const _TwoColumn({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: Space.sm),
              Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
            ],
          ),
        ),
      );
      if (i + 2 < children.length) rows.add(const SizedBox(height: Space.sm));
    }
    return Column(children: rows);
  }
}

class _EstimatedCard extends StatelessWidget {
  const _EstimatedCard({required this.minutes});
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = context.fmt.minutes(minutes);
    return LuminousGlassCard(
      accentColor: ModuleHue.focus.a,
      accent: ModuleHue.goals.b,
      semanticLabel: '${l10n.statEstimated}: $value, ${l10n.statEstimatedNote}',
      child: ExcludeSemantics(
        child: Row(
          children: [
            const IconOrb(icon: Icons.hourglass_bottom_rounded, hue: ModuleHue.goals, size: 40),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.statEstimated, style: context.text.labelMedium),
                  const SizedBox(height: 2),
                  Text(value, style: context.text.headlineSmall),
                  const SizedBox(height: 2),
                  Text(l10n.statEstimatedNote, style: context.text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayChartCard extends StatelessWidget {
  const _DayChartCard({
    required this.title,
    required this.days,
    required this.hue,
    required this.range,
    required this.now,
    required this.formatValue,
    required this.emptyMessage,
  });
  final String title;
  final List<DayValue> days;
  final ModuleHue hue;
  final AnalyticsRange range;
  final DateTime now;
  final String Function(double) formatValue;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final total = days.fold<double>(0, (a, d) => a + d.value);
    final best = days.isEmpty ? null : days.reduce((a, b) => b.value > a.value ? b : a);
    final semantics = l10n.chartSemanticsTotal(
      title,
      formatValue(total),
      best == null || best.value <= 0
          ? l10n.analyticsNoData
          : '${fmt.dayShort(best.day)} (${formatValue(best.value)})',
    );
    final labelEvery = switch (range) {
      AnalyticsRange.week => 1,
      AnalyticsRange.month => 5,
      AnalyticsRange.quarter => 15,
    };
    final points = [
      for (final d in days)
        ChartPoint(
          range == AnalyticsRange.week ? fmt.weekdayShort(d.day) : fmt.dayOfMonth(d.day),
          d.value,
          highlight: Days.sameDay(d.day, now),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: LuminousGlassCard(
            accentColor: ModuleHue.focus.a,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatValue(total), style: context.text.titleLarge),
                const SizedBox(height: Space.sm),
                GlowBarChart(
                  points: points,
                  hue: hue,
                  semanticsLabel: semantics,
                  labelEvery: labelEvery,
                ),
                if (total <= 0) ...[
                  const SizedBox(height: Space.xs),
                  Text(emptyMessage, style: context.text.bodySmall),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProjectTimeCard extends StatelessWidget {
  const _ProjectTimeCard({required this.slices});
  final List<ProjectSlice> slices;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    if (slices.isEmpty) {
      return LuminousGlassCard(
        accentColor: ModuleHue.focus.a,
        child: Text(l10n.analyticsNoFocus, style: context.text.bodyMedium),
      );
    }
    final maxS = slices.map((s) => s.seconds).fold<int>(0, math.max);
    final total = slices.fold<int>(0, (a, s) => a + s.seconds);
    String name(ProjectSlice s) =>
        s.projectId == null || s.name.trim().isEmpty ? l10n.analyticsUnassigned : s.name;
    return LuminousGlassCard(
      accentColor: ModuleHue.focus.a,
      semanticLabel: l10n.chartSemanticsTotal(
        l10n.chartTimeByProject,
        fmt.duration(Duration(seconds: total)),
        name(slices.first),
      ),
      child: Column(
        children: [
          for (final s in slices)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.xs),
              child: Semantics(
                label: l10n.analyticsBarValue(name(s), fmt.duration(Duration(seconds: s.seconds))),
                child: ExcludeSemantics(
                  child: _HorizontalBar(
                    label: name(s),
                    value: fmt.duration(Duration(seconds: s.seconds)),
                    ratio: maxS == 0 ? 0 : s.seconds / maxS,
                    color: s.color == null ? context.lux.ink3 : Color(s.color!),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
