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
import '../../settings/application/settings_providers.dart';
import '../../settings/data/settings_repository.dart';
import '../application/flashcards_providers.dart';
import '../data/flashcards_repository.dart';
import '../domain/card_game.dart';
import '../domain/speech_language.dart';
import '../domain/study.dart';
import '../domain/world_languages.dart';
import 'game_meta.dart';

part 'card_game_screen/drill_board.dart';
part 'card_game_screen/game_speaker.dart';
part 'card_game_screen/game_summary.dart';
part 'card_game_screen/game_tile.dart';
part 'card_game_screen/match_board.dart';
part 'card_game_screen/type_board.dart';

const _hue = ModuleHue.flashcards;

/// A training game over one deck: matching pairs or a quick multiple-choice
/// drill. Games only practise. They never store a rating, so the FSRS
/// schedule of the normal review is untouched; they draw on it though, by
/// starting with the cards that are hardest or due.
class CardGameScreen extends ConsumerStatefulWidget {
  const CardGameScreen({super.key, required this.deckId, required this.kind});
  final String deckId;
  final GameKind kind;

  @override
  ConsumerState<CardGameScreen> createState() => _CardGameScreenState();
}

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

  /// Enough cards for the game, but none that suit it (typing a kanji answer).
  bool _unsuitable = false;

  /// Bumped to start a fresh board (play again).
  int _play = 0;
  final _random = math.Random();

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

  Future<void> _load() async {
    try {
      final all = await _repo.practiceCards(widget.deckId);
      final engine = await _tts.languages().catchError((Object _) => <String>[]);
      final deck = await ref.read(deckProvider(widget.deckId).future);
      if (!mounted) return;
      final usable = GameRules.forGame(widget.kind, all);
      final picked = GameRules.pick(
        usable,
        limit: widget.kind == GameKind.match ? 15 : 20,
        nowUtc: ref.read(clockProvider).nowUtc(),
        random: _random,
      );
      _update(() {
        _speaker = _GameSpeaker(
          tts: _tts,
          engine: engine,
          frontTag: deck?.frontLang ?? '',
          backTag: deck?.backLang ?? '',
          appTag: Localizations.localeOf(context).toLanguageTag(),
          settings: () => ref.read(settingsProvider),
        );
        _cards = picked;
        _unsuitable =
            picked.length < GameRules.minCards &&
            GameRules.pick(
                  all,
                  limit: 99,
                  nowUtc: ref.read(clockProvider).nowUtc(),
                  random: _random,
                ).length >=
                GameRules.minCards;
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
    final deck = ref.watch(deckProvider(widget.deckId)).value;
    final title = gameTitle(l10n, widget.kind);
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
          message: _unsuitable ? l10n.gameTypeUnsupported : l10n.gameNeedCards,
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
            widget.deckId,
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
    GameKind.drill => _DrillBoard(
      key: ValueKey('drill-$_play'),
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
