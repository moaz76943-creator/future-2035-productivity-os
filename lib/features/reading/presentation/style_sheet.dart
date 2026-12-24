import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/components/app_sheet.dart';
import '../application/reading_providers.dart';
import '../application/reading_player.dart';
import '../domain/reading_style.dart';
import 'reading_text_style.dart';
import 'style_colors.dart';

Future<void> showStyleSheet(BuildContext context) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _StyleSheet(),
);

/// Fonts, spacing and calm light colours with a live preview of the text.
class _StyleSheet extends ConsumerStatefulWidget {
  const _StyleSheet();

  @override
  ConsumerState<_StyleSheet> createState() => _StyleSheetState();
}

class _StyleSheetState extends ConsumerState<_StyleSheet> {
  bool _warned = false;

  void _set(ReadingStyle s) => ref.read(readingStyleProvider.notifier).set(s);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(readingStyleProvider);
    final state = ref.watch(readingPlayerProvider);
    final sample = state.text.isEmpty
        ? ''
        : state.text.substring(0, state.text.length.clamp(0, 140)).replaceAll('\n', ' ');
    final ink = s.inkColor;

    Widget slider(String label, double v, double lo, double hi, ValueChanged<double> on, {int? divisions}) => Row(
      children: [
        SizedBox(width: 104, child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis)),
        Expanded(child: Slider(value: v.clamp(lo, hi), min: lo, max: hi, divisions: divisions, onChanged: on)),
        SizedBox(width: 38, child: Text(context.fmt.number(v, decimals: v >= 10 ? 0 : 1), textAlign: TextAlign.end)),
      ],
    );

    final fonts = {
      ReadingFont.auto: l10n.readingAuto,
      ReadingFont.readex: 'Readex Pro',
      ReadingFont.manrope: 'Manrope',
      ReadingFont.serif: l10n.readingFontSerif,
      ReadingFont.sans: l10n.readingFontSans,
    };
    final aligns = {
      ReadingAlign.auto: l10n.readingAuto,
      ReadingAlign.center: l10n.readingAlignCenter,
      ReadingAlign.justify: l10n.readingAlignJustify,
    };

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      children: [
        Text(l10n.readingStyleTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        Container(
          padding: EdgeInsets.symmetric(horizontal: s.hPadding.clamp(8, 28), vertical: 14),
          decoration: BoxDecoration(
            color: s.backgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ink.withValues(alpha: 0.12)),
          ),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: sample, style: TextStyle(backgroundColor: s.highlightColor)),
              ],
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: readingTextStyle(s, state.language),
            textAlign: switch (s.align) {
              ReadingAlign.center => TextAlign.center,
              ReadingAlign.justify => TextAlign.justify,
              ReadingAlign.auto => TextAlign.start,
            },
          ),
        ),
        if (_warned)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l10n.readingContrastWarn, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        const SizedBox(height: 12),
        Text(l10n.readingFont, style: Theme.of(context).textTheme.titleSmall),
        Wrap(
          spacing: 8,
          children: [
            for (final e in fonts.entries)
              ChoiceChip(label: Text(e.value), selected: s.font == e.key, onSelected: (_) => _set(s.copyWith(font: e.key))),
          ],
        ),
        slider(l10n.readingSize, s.fontSize, 14, 44, (v) => _set(s.copyWith(fontSize: v.roundToDouble())), divisions: 30),
        slider(l10n.readingWeight, s.weight / 100, 4, 7, (v) => _set(s.copyWith(weight: v.round() * 100)), divisions: 3),
        slider(l10n.readingLineSpacing, s.lineHeight, 1.2, 2.6, (v) => _set(s.copyWith(lineHeight: (v * 10).round() / 10))),
        slider(l10n.readingLetterSpacing, s.letterSpacing, 0, 4, (v) => _set(s.copyWith(letterSpacing: (v * 10).round() / 10))),
        slider(l10n.readingWordSpacing, s.wordSpacing, 0, 12, (v) => _set(s.copyWith(wordSpacing: v.roundToDouble()))),
        slider(l10n.readingMargins, s.hPadding, 8, 56, (v) => _set(s.copyWith(hPadding: v.roundToDouble()))),
        Text(l10n.readingAlign, style: Theme.of(context).textTheme.titleSmall),
        Wrap(
          spacing: 8,
          children: [
            for (final e in aligns.entries)
              ChoiceChip(label: Text(e.value), selected: s.align == e.key, onSelected: (_) => _set(s.copyWith(align: e.key))),
          ],
        ),
        const SizedBox(height: 12),
        Text(l10n.readingPageColor, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Swatches(
          colors: readingBackgrounds,
          selected: s.background,
          ring: ink,
          onPick: (c) => _set(s.withBackground(Color(c))),
        ),
        HueSlider(
          label: l10n.readingCustomTint,
          lightness: 0.95,
          saturation: 0.45,
          onPicked: (c) => _set(s.withBackground(c)),
        ),
        Text(l10n.readingTextColor, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Swatches(
          colors: readingInks,
          selected: s.ink,
          ring: ink,
          onPick: (c) {
            final (next, ok) = s.withInk(Color(c));
            setState(() => _warned = !ok);
            if (ok) _set(next);
          },
        ),
        HueSlider(
          label: l10n.readingTextColor,
          lightness: 0.24,
          saturation: 0.55,
          onPicked: (c) {
            final (next, ok) = s.withInk(c);
            setState(() => _warned = !ok);
            if (ok) _set(next);
          },
        ),
        Text(l10n.readingHighlight, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Swatches(
          colors: readingHighlights,
          selected: s.highlight,
          ring: ink,
          onPick: (c) => _set(s.copyWith(highlight: c)),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
