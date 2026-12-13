import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/database/app_database.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/components/indicators.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/design_system/components/surfaces.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/speech/tts_service.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/share_text.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/data/settings_repository.dart';
import '../application/flashcards_providers.dart';
import '../data/flashcards_repository.dart';
import '../domain/card_game.dart';
import '../domain/card_levels.dart';
import '../domain/sentence_rules.dart';
import '../domain/speech_language.dart';
import '../domain/study.dart';
import '../domain/world_languages.dart';
import 'game_meta.dart';
import 'game_share_card.dart';

part 'card_game_screen/drill_board.dart';
part 'card_game_screen/game_speaker.dart';
part 'card_game_screen/game_summary.dart';
part 'card_game_screen/game_tile.dart';
part 'card_game_screen/match_board.dart';
part 'card_game_screen/sentence_board.dart';
part 'card_game_screen/type_board.dart';

const _hue = ModuleHue.flashcards;

/// A training game over one deck, or (deckId null) the daily round over the
/// hardest cards of every deck. Games only practise. They never store a rating, so the FSRS
/// schedule of the normal review is untouched; they draw on it though, by
/// starting with the cards that are hardest or due.
class CardGameScreen extends ConsumerStatefulWidget {
  const CardGameScreen({super.key, this.deckId, required this.kind, this.level});

  /// Null: the daily round across all decks.
  final String? deckId;
  final GameKind kind;

  /// Only cards of this level (CEFR/JLPT/HSK/TOPIK tag); null = every card.
  final String? level;

  @override
  ConsumerState<CardGameScreen> createState() => _CardGameScreenState();
}

enum _Blocked { none, needCards, notTypable, noVoice, needSentences }

/// The shuffle of every game; tests override it with a seeded one (steady screenshots).
final gameRandomProvider = Provider<math.Random>((_) => math.Random());

class _GameResult {
  const _GameResult(this.played, this.missed);
  final List<CardRow> played;
  final List<CardRow> missed;
  int get total => played.length;
  int get right => total - missed.length;
}

class _CardGameScreenState extends ConsumerState<CardGameScreen> {
  void _update(VoidCallback fn) => setState(fn);

  List<CardRow>? _cards;
  bool _failed = false;
  _GameSpeaker? _speaker;
  _GameResult? _result;

  /// Best score (percent) for this deck and game, once a round is over.
  int _best = 0;

  /// Why the game cannot start (too few cards, or none that suit this game).
  _Blocked _blocked = _Blocked.none;

  /// Bumped to start a fresh board (play again).
  int _play = 0;
  late final math.Random _random = ref.read(gameRandomProvider);

  // Read once while alive: `ref` must not be used in dispose().
  late final TtsService _tts = ref.read(ttsServiceProvider);
  late final FlashcardsRepository _repo = ref.read(flashcardsRepositoryProvider);
  final _session = Stopwatch()..start();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    unawaited(_tts.stop());
    _session.stop();
    unawaited(_repo.addStudyTime(_session.elapsed).catchError((Object _) {}));
    super.dispose();
  }

  /// Where best scores are kept: the deck, or 'daily'.
  String get _scope => widget.deckId ?? 'daily';

  int get _limit => widget.deckId == null
      ? GameRules.dailySize
      : switch (widget.kind) {
          GameKind.match => 15,
          GameKind.blitz => 40,
          _ => 20,
        };

  Future<void> _load() async {
    try {
      var all = widget.deckId == null
          ? await _repo.activeCardsAllDecks()
          : await _repo.practiceCards(widget.deckId!, random: _random);
      final level = widget.level;
      if (level != null) {
        all = [
          for (final c in all)
            if (CardLevels.of(c.tags) == level) c,
        ];
      }
      final engine = await _tts.languages().catchError((Object _) => <String>[]);
      final decks = await _repo.watchDecks().first;
      if (!mounted) return;
      final speaker = _GameSpeaker(
        tts: _tts,
        engine: engine,
        decks: {for (final d in decks) d.id: (front: d.frontLang, back: d.backLang)},
        appTag: Localizations.localeOf(context).toLanguageTag(),
        settings: () => ref.read(settingsProvider),
      );
      final now = ref.read(clockProvider).nowUtc();
      List<CardRow> pick(Iterable<CardRow> cards, int limit) =>
          GameRules.pick(cards, limit: limit, nowUtc: now, random: _random);
      var usable = GameRules.forGame(widget.kind, all);
      if (widget.kind == GameKind.listen) {
        usable = [
          for (final c in usable)
            if (speaker.canSpeak(c.front, front: true, deck: c.deckId)) c,
        ];
      }
      final picked = pick(usable, _limit);
      var blocked = _Blocked.none;
      if (picked.length < GameRules.minCards) {
        final anyPlayable = pick(all, 99).length >= GameRules.minCards;
        blocked = switch (widget.kind) {
          GameKind.type when anyPlayable => _Blocked.notTypable,
          GameKind.listen when anyPlayable => _Blocked.noVoice,
          GameKind.sentence => _Blocked.needSentences,
          _ => _Blocked.needCards,
        };
      }
      _update(() {
        _speaker = speaker;
        _cards = picked;
        _blocked = blocked;
        _failed = false;
      });
    } catch (_) {
      if (mounted) _update(() => _failed = true);
    }
  }

  void _again() {
    _update(() {
      _result = null;
      _cards = null;
      _play++;
    });
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = widget.deckId;
    final deck = id == null ? null : ref.watch(deckProvider(id)).value;
    final title = widget.deckId == null ? l10n.gameDailyTitle : gameTitle(l10n, widget.kind);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(deck?.name ?? l10n.flashTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(title, style: context.text.labelMedium?.copyWith(color: context.lux.ink2)),
          ],
        ),
      ),
      body: AuroraBackground(
        hue: _hue,
        intensity: 0.5,
        child: SafeArea(child: _body(context)),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    final cards = _cards;
    final speaker = _speaker;
    if (_failed) {
      return ErrorState(
        title: l10n.errorGenericTitle,
        message: l10n.errorLoadFailed,
        retryLabel: l10n.actionRetry,
        onRetry: () {
          _update(() => _failed = false);
          unawaited(_load());
        },
      );
    }
    if (cards == null || speaker == null) return LoadingState(label: l10n.stateLoading, rows: 2);
    if (cards.length < GameRules.minCards) {
      return Padding(
        padding: const EdgeInsets.all(Space.page),
        child: EmptyState(
          icon: Icons.extension_outlined,
          hue: _hue,
          title: l10n.flashcardsNothingToStudy,
          message: switch (_blocked) {
            _Blocked.notTypable => l10n.gameTypeUnsupported,
            _Blocked.noVoice => l10n.flashcardsTtsLanguageUnavailable,
            _Blocked.needSentences => l10n.gameNeedSentences,
            _ => l10n.gameNeedCards,
          },
          actionLabel: l10n.actionBack,
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }
    final result = _result;
    if (result != null) return _summary(context, result);
    return _board(cards, speaker);
  }

  /// A finished round: remembered (streak, missed cards, best score), then shown.
  void _finished(_GameResult r) {
    _update(() => _result = r);
    unawaited(
      _repo
          .recordGame(
            _scope,
            widget.kind.name,
            played: [for (final c in r.played) c.id],
            missed: [for (final c in r.missed) c.id],
          )
          .then((best) {
            if (mounted) _update(() => _best = best);
          })
          .catchError((Object _) {}),
    );
  }

  /// One board per game; the switch has no default so a new game must be added.
  Widget _board(List<CardRow> cards, _GameSpeaker speaker) => switch (widget.kind) {
    GameKind.match => _MatchBoard(
      key: ValueKey('match-$_play'),
      rounds: GameRules.rounds(cards, _random),
      speaker: speaker,
      random: _random,
      onFinished: _finished,
    ),
    GameKind.drill || GameKind.listen || GameKind.blitz => _DrillBoard(
      key: ValueKey('drill-$_play'),
      cards: cards,
      speaker: speaker,
      random: _random,
      onFinished: _finished,
      listenOnly: widget.kind == GameKind.listen,
      timeLimit: widget.kind == GameKind.blitz ? GameRules.blitzTime : null,
    ),
    GameKind.sentence => _SentenceBoard(
      key: ValueKey('sentence-$_play'),
      cards: cards,
      speaker: speaker,
      random: _random,
      onFinished: _finished,
    ),
    GameKind.type => _TypeBoard(
      key: ValueKey('type-$_play'),
      cards: cards,
      speaker: speaker,
      random: _random,
      onFinished: _finished,
    ),
  };
}
