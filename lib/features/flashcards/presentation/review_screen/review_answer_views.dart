part of '../review_screen.dart';

extension _ReviewAnswerViews on _ReviewScreenState {
  Widget _afterAnswer(CardRow card) {
    final l10n = context.l10n;
    if (_practice) {
      final knewDefault = _match == null ? null : _match != AnswerMatch.wrong;
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              key: const Key('practiceWrong'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: context.lux.danger,
              ),
              onPressed: () => _practiceResult(card, false),
              icon: const Icon(Icons.close_rounded),
              label: Text(l10n.studyDidntKnow),
            ),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: FilledButton.icon(
              key: const Key('practiceRight'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: knewDefault == false && _mode == StudyMode.choice && _hasChoices
                  ? null
                  : () => _practiceResult(card, true),
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.studyKnewIt),
            ),
          ),
        ],
      );
    }
    final suggested = switch (_match) {
      AnswerMatch.exact => ReviewRating.good,
      AnswerMatch.close => ReviewRating.hard,
      AnswerMatch.wrong => ReviewRating.again,
      null => null,
    };
    return _RatingBar(
      card: card,
      enabled: !_busy,
      suggested: suggested,
      onRate: (r) => _rate(card, r),
    );
  }

  /// Text aligned to the start of its own script, whatever the app direction.
  Widget _directionalText(String text, TextStyle? style) => Text(
    text,
    textAlign: TextAlign.start,
    textDirection: Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr,
    style: style,
  );

  Widget _summary(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final mistakes = List<CardRow>.of(_mistakes);
    return ListView(
      padding: const EdgeInsets.all(Space.page),
      children: [
        AuroraCard(
          hue: _hue,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.reviewFinishedTitle,
                  style: context.text.headlineSmall?.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(height: Space.xs),
              Text(
                l10n.reviewFinishedMessage(_done),
                style: context.text.bodyLarge?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
        const EngagementCard(),
        if (_practice) ...[
          const SizedBox(height: Space.lg),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  key: const Key('summary_right'),
                  value: fmt.number(_right),
                  label: l10n.studyKnewIt,
                  hue: _hue,
                ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: StatTile(
                  key: const Key('summary_wrong'),
                  value: fmt.number(mistakes.length),
                  label: l10n.studyDidntKnow,
                  hue: _hue,
                ),
              ),
            ],
          ),
        ] else ...[
          SectionHeader(
            title: l10n.flashcardsByRating,
            padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.sm),
          ),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: Space.sm,
            crossAxisSpacing: Space.sm,
            childAspectRatio: 1.7,
            children: [
              for (final r in ReviewRating.values)
                StatTile(
                  key: Key('summary_${r.name}'),
                  value: fmt.number(_counts[r]!),
                  label: _ratingLabel(l10n, r),
                  hue: _hue,
                ),
            ],
          ),
        ],
        if (mistakes.isNotEmpty) ...[
          SectionHeader(
            title: l10n.studyMistakes(mistakes.length),
            padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.sm),
          ),
          for (final c in mistakes)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: LuminousGlassCard(
                accentColor: ModuleHue.flashcards.a,
                elevated: false,
                padding: const EdgeInsets.all(Space.sm),
                child: Row(
                  children: [
                    Expanded(child: _directionalText(c.front, context.text.titleSmall)),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: _directionalText(
                        c.back,
                        context.text.bodyMedium?.copyWith(color: context.lux.ink2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: Space.md),
          FilledButton.tonalIcon(
            key: const Key('repeatMistakesButton'),
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => ReviewScreen(
                  deckId: widget.deckId,
                  mode: _mode,
                  scope: StudyScope.practiceMistakes,
                  cards: mistakes..shuffle(_random),
                ),
              ),
            ),
            icon: const Icon(Icons.replay_rounded),
            label: Text(l10n.studyRepeatMistakes),
          ),
        ],
        const SizedBox(height: Space.sm),
        TextButton.icon(
          key: const Key('shareSummaryButton'),
          onPressed: () => shareNotes(context, [for (final c in mistakes) '${c.front} — ${c.back}'].join('\n')),
          icon: const Icon(Icons.share_outlined),
          label: Text(l10n.actionShare),
        ),
        const SizedBox(height: Space.xs),
        FilledButton(
          key: const Key('reviewDoneButton'),
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(l10n.actionDone),
        ),
      ],
    );
  }
}
