import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../application/reader_state.dart';
import '../domain/reading_estimate.dart';
import '../domain/reading_prefs.dart';
import '../domain/reading_style.dart';
import '../domain/text_chunker.dart';

/// Quiet bottom controls, drawn in the page's own colours. Collapsed it is one
/// slim row (play, progress); open it adds the unit switcher, navigation and speed.
class ReaderControls extends StatelessWidget {
  const ReaderControls({
    super.key,
    required this.state,
    required this.prefs,
    required this.style,
    required this.open,
    required this.unspaced,
    required this.onToggleOpen,
    required this.onPlay,
    required this.onSeek,
    required this.onPrev,
    required this.onNext,
    required this.onReplay,
    required this.onMode,
    required this.onWords,
    required this.onRate,
    required this.onLoopA,
    required this.onLoopB,
    required this.onLoopOff,
    required this.onBookmark,
  });

  final ReaderState state;
  final ReadingPrefs prefs;
  final ReadingStyle style;
  final bool open;
  final bool unspaced;
  final VoidCallback onToggleOpen;
  final VoidCallback onPlay;
  final ValueChanged<int> onSeek;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final ValueChanged<ReadMode> onMode;
  final ValueChanged<int> onWords;
  final ValueChanged<double> onRate;
  final VoidCallback onLoopA;
  final VoidCallback onLoopB;
  final VoidCallback onLoopOff;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final ink = style.inkColor;
    final soft = ink.withValues(alpha: 0.6);
    final l10n = context.l10n;
    final fmt = context.fmt;
    final n = state.count;
    final left = estimateRemaining(
      chunks: state.chunks!,
      textLength: state.text.length,
      from: state.index,
      rate: prefs.rate,
      repeat: prefs.repeat,
      pauseMs: prefs.pauseMs,
      unspaced: unspaced,
    );
    final progress = Row(
      children: [
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              activeTrackColor: ink,
              inactiveTrackColor: ink.withValues(alpha: 0.15),
              thumbColor: ink,
              overlayShape: SliderComponentShape.noOverlay,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            ),
            child: Slider(
              value: state.index.clamp(0, n - 1).toDouble(),
              max: (n - 1).clamp(1, 1 << 30).toDouble(),
              onChanged: (v) => onSeek(v.round()),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            '${fmt.number(state.index + 1)} / ${fmt.number(n)} · ${l10n.readingTimeLeft(fmt.duration(left))}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: soft, fontSize: 12),
          ),
        ),
      ],
    );
    final playButton = IconButton.filled(
      iconSize: open ? 34 : 26,
      style: IconButton.styleFrom(backgroundColor: ink, foregroundColor: style.backgroundColor),
      tooltip: state.playing ? l10n.actionPause : l10n.soundsPlay,
      onPressed: onPlay,
      icon: Icon(state.playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
    );
    return Material(
      color: style.backgroundColor.withValues(alpha: 0.96),
      elevation: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: ink.withValues(alpha: 0.08)))),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: (MediaQuery.sizeOf(context).height * 0.6).clamp(0.0, 288.0).toDouble(),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: onToggleOpen,
                  behavior: HitTestBehavior.opaque,
                  child: Icon(open ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_up_rounded, color: soft, size: 22),
                ),
                if (!open)
                  Row(children: [playButton, const SizedBox(width: 8), Expanded(child: progress)])
                else ...[
                  progress,
                  _ModeSwitch(style: style, mode: prefs.mode, words: prefs.wordsPerChunk, onMode: onMode, onWords: onWords),
                  const SizedBox(height: 4),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _Letter('A', on: state.loopA != null, style: style, onTap: onLoopA, onLong: onLoopOff),
                      _Letter('B', on: state.loopB != null, style: style, onTap: onLoopB, onLong: onLoopOff),
                      IconButton(color: ink, tooltip: l10n.readingPreviousPart, onPressed: onPrev, icon: const Icon(Icons.skip_previous_rounded)),
                      IconButton(color: ink, tooltip: l10n.readingReplayPart, onPressed: onReplay, icon: const Icon(Icons.replay_rounded)),
                      playButton,
                      IconButton(color: ink, tooltip: l10n.readingNextPart, onPressed: onNext, icon: const Icon(Icons.skip_next_rounded)),
                      IconButton(
                        color: ink,
                        tooltip: l10n.readingBookmarks,
                        onPressed: onBookmark,
                        icon: Icon(
                          state.bookmarks.contains(state.start) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        color: ink,
                        tooltip: l10n.readingSpeedSlower,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => onRate(prefs.rate - 0.05),
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3,
                            activeTrackColor: ink,
                            inactiveTrackColor: ink.withValues(alpha: 0.15),
                            thumbColor: ink,
                            overlayShape: SliderComponentShape.noOverlay,
                          ),
                          child: Slider(
                            value: prefs.rate.clamp(ReadingPrefs.minRate, ReadingPrefs.maxRate),
                            min: ReadingPrefs.minRate,
                            max: ReadingPrefs.maxRate,
                            divisions: 32,
                            semanticFormatterCallback: (v) => '${fmt.number(v, decimals: 2)}x',
                            onChanged: onRate,
                          ),
                        ),
                      ),
                      IconButton(
                        color: ink,
                        tooltip: l10n.readingSpeedFaster,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => onRate(prefs.rate + 0.05),
                        icon: const Icon(Icons.add_rounded),
                      ),
                      SizedBox(
                        width: 52,
                        child: Text(
                          '${fmt.number(prefs.rate, decimals: 2)}x',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One-tap switch between the four reading units; the phrase unit also shows
/// a small word-count stepper.
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({
    required this.style,
    required this.mode,
    required this.words,
    required this.onMode,
    required this.onWords,
  });

  final ReadingStyle style;
  final ReadMode mode;
  final int words;
  final ValueChanged<ReadMode> onMode;
  final ValueChanged<int> onWords;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final ink = style.inkColor;
    final labels = {
      ReadMode.word: l10n.readingModeWord,
      ReadMode.phrase: l10n.readingModePhrase,
      ReadMode.sentence: l10n.readingModeSentence,
      ReadMode.paragraph: l10n.readingModeParagraph,
    };
    return Column(
      children: [
        Row(
          children: [
            for (final e in labels.entries)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => onMode(e.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      decoration: BoxDecoration(
                        color: mode == e.key ? style.highlightColor : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: ink.withValues(alpha: mode == e.key ? 0 : 0.18)),
                      ),
                      child: Text(
                        e.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: ink, fontSize: 13, fontWeight: mode == e.key ? FontWeight.w700 : FontWeight.w500),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (mode == ReadMode.phrase)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                color: ink,
                tooltip: l10n.readingFewerWords,
                visualDensity: VisualDensity.compact,
                onPressed: words > 2 ? () => onWords(words - 1) : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              Flexible(child: Text(fmt.number(words), style: TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 16))),
              IconButton(
                color: ink,
                tooltip: l10n.readingMoreWords,
                visualDensity: VisualDensity.compact,
                onPressed: words < 12 ? () => onWords(words + 1) : null,
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
      ],
    );
  }
}

/// A / B loop marker: tap to set the point here, long press to stop the loop.
class _Letter extends StatelessWidget {
  const _Letter(this.letter, {required this.on, required this.style, required this.onTap, required this.onLong});
  final String letter;
  final bool on;
  final ReadingStyle style;
  final VoidCallback onTap;
  final VoidCallback onLong;

  @override
  Widget build(BuildContext context) => InkResponse(
    onTap: onTap,
    onLongPress: onLong,
    radius: 22,
    child: Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? style.highlightColor : Colors.transparent,
        border: Border.all(color: style.inkColor.withValues(alpha: on ? 0 : 0.25)),
      ),
      child: Text(letter, style: TextStyle(color: style.inkColor, fontWeight: FontWeight.w700)),
    ),
  );
}
