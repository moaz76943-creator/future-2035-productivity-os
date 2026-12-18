import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../core/design_system/components/states.dart';
import '../../../core/speech/tts_service.dart';
import '../../../shared/widgets/dialogs.dart';
import '../application/reader_state.dart';
import '../application/reading_player.dart';
import '../application/reading_providers.dart';
import '../domain/text_chunker.dart';
import '../domain/text_script.dart';
import 'ambient_sheet.dart';
import 'marks_sheet.dart';
import 'practice_sheet.dart';
import 'reader_controls.dart';
import 'reader_text_view.dart';
import 'reading_text_style.dart';
import 'style_sheet.dart';
import 'word_menu.dart';

part 'reader_screen_actions.dart';

/// The reading page: the text fills the screen in the person's own light
/// colours; the controls are one calm, collapsible bar.
class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key, required this.textId});
  final String textId;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  final _scroll = ScrollController();
  final _activeKey = GlobalKey();
  List<int> _blocks = const [];
  Object? _blocksOf;
  bool _controlsOpen = true;
  DateTime _userScrolledAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(readingPlayerProvider.notifier).open(widget.textId));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(readingPlayerProvider);
    final style = ref.watch(readingStyleProvider);
    final prefs = ref.watch(readingPrefsProvider);
    final player = ref.read(readingPlayerProvider.notifier);
    ref.listen(readingPlayerProvider.select((s) => (s.index, s.chunks)), (_, _) => _follow());

    if (!identical(_blocksOf, state.prepared)) {
      _blocksOf = state.prepared;
      _blocks = state.prepared == null ? const [] : textBlocks(state.text);
    }
    final code = ReadingPlayer.languageCodeOf(state.language);
    // The whole tag, not the bare code: pa and pa-Arab-PK run opposite ways.
    final rtl = TextScripts.isRtlText(state.text, AppLocales.rtlDirectionKeys, state.language);
    final ink = style.inkColor;
    final unspaced = TextScripts.unspaced.contains(code);

    return Scaffold(
      backgroundColor: style.backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: state.loading
                  ? const Center(child: CircularProgressIndicator())
                  : !state.ready
                  ? ErrorState(
                      title: context.l10n.errorGenericTitle,
                      message: context.l10n.wordsNone,
                      retryLabel: context.l10n.actionClose,
                      onRetry: () => Navigator.of(context).maybePop(),
                    )
                  : NotificationListener<ScrollStartNotification>(
                      onNotification: (n) {
                        if (n.dragDetails != null) _userScrolledAt = DateTime.now();
                        return false;
                      },
                      child: ReaderTextView(
                        state: state,
                        blocks: _blocks,
                        style: style,
                        textStyle: readingTextStyle(style, state.language),
                        rtl: rtl,
                        controller: _scroll,
                        activeKey: _activeKey,
                        bottomInset: _controlsOpen ? 300 : 120,
                        onTap: (o) => unawaited(player.seekOffset(o)),
                        onLongPress: (o) => unawaited(_wordMenu(o)),
                      ),
                    ),
            ),
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: _topBar(state, ink),
            ),
            if (state.problem != null)
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: _controlsOpen ? 290 : 110,
                child: _problem(state.problem!),
              ),
            if (state.ready)
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  alignment: Alignment.bottomCenter,
                  child: ReaderControls(
                    state: state,
                    prefs: prefs,
                    style: style,
                    open: _controlsOpen,
                    unspaced: unspaced,
                    onToggleOpen: () => setState(() => _controlsOpen = !_controlsOpen),
                    onPlay: () => unawaited(player.toggle()),
                    onSeek: (i) => unawaited(player.seek(i)),
                    onPrev: () => unawaited(player.previous()),
                    onNext: () => unawaited(player.next()),
                    onReplay: () => unawaited(player.replay()),
                    onMode: (m) => unawaited(player.setMode(m)),
                    onWords: (n) => unawaited(player.setMode(ReadMode.phrase, wordsPerChunk: n)),
                    onRate: (v) => ref.read(readingPrefsProvider.notifier).set(prefs.copyWith(rate: v)),
                    onLoopA: () => unawaited(player.markLoopStart()),
                    onLoopB: () => unawaited(player.markLoopEnd()),
                    onLoopOff: () => unawaited(player.clearLoop()),
                    onBookmark: () => unawaited(player.toggleBookmark()),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(ReaderState state, Color ink) {
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(color: ref.read(readingStyleProvider).backgroundColor.withValues(alpha: 0.94)),
      child: Row(
        children: [
          IconButton(
            color: ink,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const BackButtonIcon(),
          ),
          Expanded(
            child: Text(
              state.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: ink.withValues(alpha: 0.65), fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(color: ink, tooltip: l10n.readingBookmarks, onPressed: _marks, icon: const Icon(Icons.bookmarks_outlined)),
          IconButton(color: ink, tooltip: l10n.soundsChannel, onPressed: _ambient, icon: const Icon(Icons.water_drop_outlined)),
          IconButton(color: ink, tooltip: l10n.readingStyleTitle, onPressed: _styleSheet, icon: const Icon(Icons.text_fields_rounded)),
          IconButton(color: ink, tooltip: l10n.readingPracticeTitle, onPressed: _practice, icon: const Icon(Icons.tune_rounded)),
        ],
      ),
    );
  }

  Widget _problem(TtsResult p) {
    final l10n = context.l10n;
    final ink = ref.read(readingStyleProvider).inkColor;
    return Material(
      color: ref.read(readingStyleProvider).highlightColor,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.record_voice_over_outlined, color: ink),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.speechVoiceMissing, style: TextStyle(color: ink))),
            TextButton(
              onPressed: () async {
                final ok = await ref.read(ttsServiceProvider).openSettings();
                if (!ok && mounted) showMessage(context, l10n.speechSettingsFailed);
              },
              child: Text(l10n.speechGetVoices),
            ),
          ],
        ),
      ),
    );
  }
}
