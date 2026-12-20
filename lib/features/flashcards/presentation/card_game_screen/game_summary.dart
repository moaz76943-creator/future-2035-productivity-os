part of '../card_game_screen.dart';

extension _GameSummary on _CardGameScreenState {
  Widget _summary(BuildContext context, _GameResult result) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    // The last button stays clear of the system navigation bar.
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return ListView(
      padding: EdgeInsets.fromLTRB(Space.page, Space.page, Space.page, Space.page + bottom),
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
                Flexible(
                  child: Text(
                    _levelName(l10n, level),
                    key: const Key('gameLevel'),
                    style: context.text.titleSmall,
                  ),
                ),
                const SizedBox(width: Space.sm),
              ],
              Flexible(
                child: Text(
                  l10n.gameBest(_best),
                  key: const Key('gameBest'),
                  style: context.text.bodyMedium?.copyWith(color: context.lux.ink2),
                ),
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
          onPressed: () => unawaited(_shareResult(context, result)),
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

  /// Shares a picture (medal, game, score; no name, no cards) with the
  /// challenge text and link; the text alone when no picture can be shared.
  Future<void> _shareResult(BuildContext context, _GameResult result) async {
    final l10n = context.l10n;
    final game = widget.deckId == null ? l10n.gameDailyTitle : gameTitle(l10n, widget.kind);
    final text = '${l10n.gameShareChallenge(result.right, result.total, game)}\n$appDownloadLink';
    final percent = result.total == 0 ? 0 : (result.right * 100 / result.total).round();
    final level = GameLevel.of(percent);
    final ok = await GameShareCard.share(
      text: text,
      title: game,
      score: l10n.percentValue(percent),
      detail: '${result.right}/${result.total}',
      accent: _hue.a,
      medal: level == null ? null : gameLevelColor(level),
      medalName: level == null ? null : gameLevelName(l10n, level),
    );
    if (!ok && context.mounted) await shareText(context, text);
  }

  Color _levelColor(GameLevel l) => gameLevelColor(l);

  String _levelName(AppLocalizations l10n, GameLevel l) => gameLevelName(l10n, l);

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
