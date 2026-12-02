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
          Row(
            children: [
              if (GameLevel.of(_best) case final level?) ...[
                Icon(Icons.military_tech_rounded, color: _levelColor(level), size: 22),
                const SizedBox(width: Space.xxs),
                Text(
                  _levelName(l10n, level),
                  key: const Key('gameLevel'),
                  style: context.text.titleSmall,
                ),
                const SizedBox(width: Space.sm),
              ],
              Text(
                l10n.gameBest(_best),
                key: const Key('gameBest'),
                style: context.text.bodyMedium?.copyWith(color: context.lux.ink2),
              ),
            ],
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
        OutlinedButton.icon(
          key: const Key('gameShare'),
          onPressed: () => shareText(
            context,
            '${l10n.gameShareChallenge(result.right, result.total, widget.deckId == null ? l10n.gameDailyTitle : gameTitle(l10n, widget.kind))}\n$appDownloadLink',
          ),
          icon: const Icon(Icons.share_outlined),
          label: Text(l10n.actionShare),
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

  Color _levelColor(GameLevel l) => switch (l) {
    GameLevel.bronze => const Color(0xFFB0743B),
    GameLevel.silver => const Color(0xFF8E98A4),
    GameLevel.gold => Palette.champagne,
  };

  String _levelName(AppLocalizations l10n, GameLevel l) => switch (l) {
    GameLevel.bronze => l10n.gameLevelBronze,
    GameLevel.silver => l10n.gameLevelSilver,
    GameLevel.gold => l10n.gameLevelGold,
  };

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
