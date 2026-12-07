import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../app/localization/app_locales.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/components/app_sheet.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../../shared/widgets/dialogs.dart';
import '../../application/flashcards_providers.dart';
import '../../data/flashcards_repository.dart';
import '../../data/word_packs.dart';
import '../../domain/card_import.dart';
import '../../domain/world_languages.dart';
import 'word_pack_level_bar.dart';
import 'word_pack_topics.dart';

part 'word_packs_sheet/packs_body.dart';
part 'word_packs_sheet/packs_add.dart';

final wordPackSourceProvider = Provider<WordPackSource>((_) => GithubWordPacks());

/// Topic tree of downloadable words for one language to learn. Each branch becomes
/// an ordinary deck (rename, reorder, edit or delete it like any other).
Future<void> showWordPacks(BuildContext context) => showAppSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => const WordPacksSheet(),
);

/// The three packs a language needs: the one to learn, the app language's
/// (for meanings and titles) and English (fallback).
typedef LoadedPacks = (WordPack learn, WordPack mine, WordPack en);

class WordPacksSheet extends ConsumerStatefulWidget {
  const WordPacksSheet({super.key});

  @override
  ConsumerState<WordPacksSheet> createState() => _WordPacksSheetState();
}

class _WordPacksSheetState extends ConsumerState<WordPacksSheet> {
  String? _learn;

  /// The language the meanings are shown in (the back of the cards); null = the app language.
  String? _back;
  bool _pickingBack = false;
  String? _level;
  LoadedPacks? _data;
  bool _failed = false;
  int _loadId = 0;
  final _added = <String>{};
  String? _busy;

  /// Decks added so far / to add in the running "add all" (progress line).
  int _doneCount = 0;
  int _totalCount = 0;
  final _search = TextEditingController();
  String _query = '';

  String _addedKey(String key, String? level) => '${level ?? 'all'}|$key';

  /// `setState` for the extensions in the part files.
  void _update(VoidCallback fn) => setState(fn);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _backTag => _back ?? context.language.tag;

  /// Languages to offer: to learn, never the meaning language itself; while the meaning
  /// language is being chosen, every language except the one being learned (the current
  /// meaning language stays in the list, ticked).
  List<SupportedLanguage> get _choices {
    final seen = <String>{
      if (!_pickingBack) packCode(_backTag),
      if (_pickingBack && _learn != null) packCode(_learn!),
    };
    return [
      for (final l in AppLocales.all)
        if (seen.add(packCode(l.tag))) l,
    ];
  }

  /// Instant search by the name in the app language, the language's own name or English.
  bool _matches(SupportedLanguage l) =>
      _query.isEmpty ||
      '${languageSearchText(l.tag)} ${l.nativeName} ${l.englishName}'.toLowerCase().contains(
        _query,
      );

  Widget _languageTile(SupportedLanguage l) {
    final local = languageDisplayName(l.tag);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: Material(
        color: context.lux.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: context.lux.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: Key('wordLang_${l.tag}'),
          title: Text(l.nativeName),
          subtitle: local == l.nativeName ? null : Text(local),
          trailing: Icon(
            _pickingBack && packCode(l.tag) == packCode(_backTag)
                ? Icons.check_circle_rounded
                : Icons.chevron_right_rounded,
          ),
          onTap: () => _pickingBack ? _setBack(l.tag) : _pick(l.tag),
        ),
      ),
    );
  }

  /// Chooses the meaning language (the back of the cards) and reloads the lists.
  void _setBack(String tag) {
    setState(() {
      _back = tag;
      _pickingBack = false;
      _query = '';
      _search.clear();
    });
    if (_learn != null) _pick(_learn!);
  }

  /// Shows and changes the meaning language: any language, not only the app's.
  Widget _backTile(AppLocalizations l10n) {
    final code = packCode(_backTag);
    final name = AppLocales.all.where((l) => packCode(l.tag) == code).firstOrNull?.nativeName;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: ListTile(
        key: const Key('wordPacksBack'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: context.lux.hairline),
        ),
        leading: const Icon(Icons.translate_rounded),
        title: Text(l10n.speechBackLanguage),
        subtitle: Text(name ?? _backTag),
        trailing: Icon(_pickingBack ? Icons.close_rounded : Icons.edit_rounded),
        onTap: () => setState(() {
          _pickingBack = !_pickingBack;
          _query = '';
          _search.clear();
        }),
      ),
    );
  }

  /// Chooses a language and downloads its packs; a failure shows a message with
  /// a retry button (never a silent empty screen).
  Future<void> _pick(String tag) async {
    final id = ++_loadId;
    final source = ref.read(wordPackSourceProvider);
    final mineCode = packCode(_backTag);
    setState(() {
      _learn = tag;
      _level = null;
      _data = null;
      _failed = false;
    });
    try {
      var data = await (
        source.load(packCode(tag)),
        source.load(mineCode),
        source.load('en'),
      ).wait;
      if (source is GithubWordPacks) {
        final shared = await source.loadLevels();
        data = (data.$1.withSharedLevels(shared), data.$2, data.$3);
      }
      if (source is GithubWordPacks) {
        unawaited(source.prune({packCode(tag), mineCode, 'en'}));
      }
      if (mounted && id == _loadId) setState(() => _data = data);
    } catch (_) {
      if (mounted && id == _loadId) setState(() => _failed = true);
    }
  }

  void _backToLanguages() => setState(() {
    _loadId++;
    _pickingBack = false;
    _learn = null;
    _level = null;
    _data = null;
    _failed = false;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = context.text.bodyMedium?.copyWith(color: context.lux.ink2);
    // A tall sheet; the sheet itself keeps clear of the keyboard and system bar.
    final height = MediaQuery.sizeOf(context).height * 0.85;
    final picked = _learn;
    final choices = [
      for (final l in _choices)
        if (_matches(l)) l,
    ];
    final plan = picked == null ? null : _plan();
    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.wordPacksTitle, style: context.text.titleLarge),
                const SizedBox(height: Space.xxs),
                Text(l10n.wordPacksHint, style: muted),
                const SizedBox(height: Space.sm),
                TextField(
                  key: const Key('wordPacksLanguage'),
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) {
                    _query = v.trim().toLowerCase();
                    // Typing again returns to the language list.
                    if (_learn != null && !_pickingBack) {
                      _backToLanguages();
                    } else {
                      setState(() {});
                    }
                  },
                  decoration: InputDecoration(
                    hintText: l10n.speechSearchLanguage,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.lg),
              children: [
                if (picked == null || _pickingBack) ...[
                  _backTile(l10n),
                  for (final l in choices) _languageTile(l),
                ] else
                  ..._packsSection(l10n, muted, plan),
              ],
            ),
          ),
          // The main button stays pinned under the list, always in reach.
          if (plan != null && plan.branches.isNotEmpty) _addBar(l10n, plan),
        ],
      ),
    );
  }
}
