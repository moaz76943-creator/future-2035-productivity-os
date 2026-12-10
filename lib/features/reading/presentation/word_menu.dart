import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/components/app_sheet.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/dialogs.dart';
import '../../flashcards/application/flashcards_providers.dart';
import '../../flashcards/data/flashcards_repository.dart';
import '../application/reading_providers.dart';

/// Long press on a word or sentence: listen slowly, copy, or keep it as a card.
Future<void> showWordMenu(
  BuildContext context, {
  required String target,
  required String context_,
  required String language,
}) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _WordMenu(target: target, sentence: context_, language: language),
);

class _WordMenu extends ConsumerStatefulWidget {
  const _WordMenu({required this.target, required this.sentence, required this.language});
  final String target;
  final String sentence;
  final String language;

  @override
  ConsumerState<_WordMenu> createState() => _WordMenuState();
}

class _WordMenuState extends ConsumerState<_WordMenu> {
  late final _front = TextEditingController(text: widget.target);
  late final _back = TextEditingController(text: widget.target == widget.sentence ? '' : widget.sentence);
  String? _deckId;
  bool _busy = false;

  @override
  void dispose() {
    _front.dispose();
    _back.dispose();
    super.dispose();
  }

  Future<void> _listenSlowly() async {
    final prefs = ref.read(readingPrefsProvider);
    await ref.read(readingSpeakerProvider).say(
      widget.target,
      tag: widget.language,
      rate: 0.5,
      volume: prefs.readingVolume,
      voice: prefs.voice.isEmpty ? null : prefs.voice,
    );
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.target));
    if (mounted) showMessage(context, context.l10n.assistantCopied);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final front = _front.text.trim();
    final back = _back.text.trim();
    if (front.isEmpty || back.isEmpty) {
      showMessage(context, l10n.cardFrontHint);
      return;
    }
    setState(() => _busy = true);
    final repo = ref.read(flashcardsRepositoryProvider);
    final decks = ref.read(decksProvider).value ?? const [];
    var deckId = _deckId ?? (decks.isEmpty ? null : decks.first.id);
    if (deckId == null) {
      deckId = await repo.createDeck(l10n.moduleReading, color: Palette.lagoon.toARGB32());
      await repo.setDeckLanguages(deckId, front: widget.language, back: '');
    }
    await repo.addCard(deckId, front, back);
    if (!mounted) return;
    Navigator.of(context).pop();
    showMessage(context, l10n.flashcardsCardAdded);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final decks = ref.watch(decksProvider).value ?? const [];
    final selected = decks.any((d) => d.id == _deckId) ? _deckId : (decks.isEmpty ? null : decks.first.id);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      children: [
        Text(widget.target, maxLines: 3, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => unawaited(_listenSlowly()),
                icon: const Icon(Icons.slow_motion_video_rounded),
                label: Text(l10n.readingSlowListen),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => unawaited(_copy()),
                icon: const Icon(Icons.copy_rounded),
                label: Text(l10n.assistantCopy),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.readingSaveCard, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        TextField(controller: _front, minLines: 1, maxLines: 3, decoration: InputDecoration(labelText: l10n.cardFront)),
        const SizedBox(height: 8),
        TextField(controller: _back, minLines: 1, maxLines: 4, decoration: InputDecoration(labelText: l10n.cardBack, hintText: l10n.cardBackHint)),
        if (decks.isNotEmpty) ...[
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: selected,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.flashMenuDeck),
            items: [for (final d in decks) DropdownMenuItem(value: d.id, child: Text(d.name, overflow: TextOverflow.ellipsis))],
            onChanged: (v) => setState(() => _deckId = v),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy ? null : () => unawaited(_save()),
          icon: const Icon(Icons.style_outlined),
          label: Text(l10n.readingSaveCard),
        ),
      ],
    );
  }
}
