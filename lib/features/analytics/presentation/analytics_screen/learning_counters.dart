part of '../analytics_screen.dart';

/// The six local learning counters, shown where they were counted:
/// on this device, from rows already stored, with nothing sent
/// anywhere and no identifier attached. A rate with no denominator
/// reads as "not enough data yet", never as a false 0%.
class _LearningCounters extends StatelessWidget {
  const _LearningCounters({required this.snapshot});
  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final s = snapshot;
    final l10n = context.l10n;
    final fmt = context.fmt;
    final nothingCounted =
        s.sessionCompletionRate == null &&
        s.reviewCount == 0 &&
        s.stuckSections.isEmpty &&
        s.openedUnfinished == 0 &&
        s.treatmentFinished == 0 &&
        s.treatmentUnfinished == 0;
    String rate(double? r) => r == null ? l10n.analyticsNoData : fmt.percent(r);
    final tiles = <Widget>[
      StatTile(
        key: const Key('counterSessionCompletion'),
        icon: Icons.check_circle_outline_rounded,
        hue: ModuleHue.focus,
        value: rate(s.sessionCompletionRate),
        label: l10n.statSessionCompletion,
        caption: l10n.statSessionsDetail(s.completedSessions, s.interruptedSessions),
      ),
      StatTile(
        key: const Key('counterAgainReviews'),
        icon: Icons.replay_rounded,
        hue: ModuleHue.flashcards,
        value: rate(s.againRate),
        label: l10n.statAgainReviews,
        caption: l10n.analyticsAgainDetail(s.reviewCount, s.againReviews),
      ),
      StatTile(
        key: const Key('counterOpenedUnfinished'),
        icon: Icons.bookmark_border_rounded,
        hue: ModuleHue.flashcards,
        value: fmt.number(s.openedUnfinished),
        label: l10n.statOpenedUnfinished,
      ),
      StatTile(
        key: const Key('counterTreatment'),
        icon: Icons.healing_outlined,
        hue: ModuleHue.flashcards,
        value: rate(s.treatmentFailureRate),
        label: l10n.analyticsTreatmentLabel,
        caption: l10n.analyticsTreatmentDetail(
          s.treatmentFinished,
          s.treatmentFailed,
          s.treatmentUnfinished,
        ),
      ),
    ];
    return Column(
      key: const Key('learningCounters'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.analyticsLearningTitle),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(Space.page, 0, Space.page, Space.sm),
          child: Text(
            nothingCounted ? l10n.analyticsLearningEmpty : l10n.analyticsLearningNote,
            style: context.text.bodySmall,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: _TwoColumn(children: tiles),
        ),
        const SizedBox(height: Space.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          child: _StuckSectionsCard(sections: s.stuckSections),
        ),
      ],
    );
  }
}

/// Language sections by how often graded answers there were "again",
/// worst first, capped so a long history cannot bury the screen; the
/// rest are counted, not silently dropped.
class _StuckSectionsCard extends StatelessWidget {
  const _StuckSectionsCard({required this.sections});
  final List<StuckSection> sections;

  static const _shown = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final shown = sections.take(_shown).toList();
    final rest = sections.length - shown.length;
    return LuminousGlassCard(
      accentColor: ModuleHue.flashcards.a,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.analyticsStuckTitle, style: context.text.titleMedium),
          const SizedBox(height: Space.xs),
          if (sections.isEmpty)
            Text(l10n.analyticsStuckEmpty, style: context.text.bodyMedium)
          else ...[
            for (final s in shown)
              Padding(
                key: Key('stuckSection-${s.language}-${s.section}'),
                padding: const EdgeInsets.symmetric(vertical: Space.xs),
                child: Semantics(
                  label:
                      '${_stuckName(context, s)}: ${fmt.percent(s.againRate)}, '
                      '${l10n.analyticsStuckDetail(s.attempts, s.again)}',
                  child: ExcludeSemantics(
                    child: _HorizontalBar(
                      label: _stuckName(context, s),
                      value: fmt.percent(s.againRate),
                      ratio: s.againRate,
                      color: ModuleHue.flashcards.a,
                    ),
                  ),
                ),
              ),
            if (rest > 0)
              Padding(
                padding: const EdgeInsets.only(top: Space.xs),
                child: Text(l10n.analyticsStuckMore(rest), style: context.text.bodySmall),
              ),
          ],
        ],
      ),
    );
  }

  /// "Deutsch · Verbs": the language's own name, then the section's
  /// name in the app language. An unknown section id is shown as
  /// stored rather than renamed into a section it is not.
  String _stuckName(BuildContext context, StuckSection s) {
    final language = languageOfContent(s.language)?.nativeName ?? s.language;
    final section = ContentSection.byId(s.section);
    final name = section == null ? s.section : sectionName(context.l10n, section);
    return '$language · $name';
  }
}
