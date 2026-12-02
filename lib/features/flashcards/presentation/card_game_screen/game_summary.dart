part of '../card_game_screen.dart';

extension _GameSummary on _CardGameScreenState {
  Widget _summary(BuildContext context, _GameResult result) {
    final l10n = context.l10n;
    final fmt = context.fmt;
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
                l10n.reviewFinishedMessage(result.total),
                style: context.text.bodyLarge?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.lg),
        Row(
          children: [
            Expanded(
              child: StatTile(
                key: const Key('gameRight'),
                value: fmt.number(result.right),
                label: l10n.studyKnewIt,
                hue: _hue,
              ),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: StatTile(
                key: const Key('gameWrong'),
                value: fmt.number(result.missed.length),
                label: l10n.studyDidntKnow,
                hue: _hue,
              ),
            ),
          ],
        ),
        if (_best > 0) ...[
          const SizedBox(height: Space.sm),
          Text(
            l10n.gameBest(_best),
            key: const Key('gameBest'),
            style: context.text.bodyMedium?.copyWith(color: context.lux.ink2),
          ),
        ],
        if (result.missed.isNotEmpty) ...[
          SectionHeader(
            title: l10n.studyMistakes(result.missed.length),
            padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.sm),
          ),
          for (final c in result.missed)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: Container(
                padding: const EdgeInsets.all(Space.sm),
                decoration: BoxDecoration(
                  color: context.lux.surface,
                  borderRadius: BorderRadius.circular(Radii.md),
                  border: Border.all(color: context.lux.hairline),
                ),
                child: Row(
                  children: [
                    Expanded(child: _directional(context, c.front, context.text.titleSmall)),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: _directional(
                        context,
                        c.back,
                        context.text.bodyMedium?.copyWith(color: context.lux.ink2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: Space.md),
        FilledButton.tonalIcon(
          key: const Key('gamePlayAgain'),
          onPressed: _again,
          icon: const Icon(Icons.replay_rounded),
          label: Text(l10n.gamePlayAgain),
        ),
        const SizedBox(height: Space.sm),
        FilledButton(
          key: const Key('gameDoneButton'),
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(l10n.actionDone),
        ),
      ],
    );
  }

  /// Text aligned to the start of its own script, whatever the app direction.
  Widget _directional(BuildContext context, String text, TextStyle? style) {
    final rtl = GameRules.isRtl(text);
    return Text(
      text,
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      textAlign: TextAlign.start,
      style: style,
    );
  }
}
