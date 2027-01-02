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
import '../../application/section_edits_provider.dart';
import '../../application/section_names.dart';
import '../../data/flashcards_repository.dart';
import '../../data/word_packs.dart';
import '../../domain/card_extras.dart';
import '../../domain/card_import.dart';
import '../../../languages/domain/language_codes.dart';
import '../../domain/world_languages.dart';
import '../../sections/taxonomy.dart';
import 'language_pair_bar.dart';
import 'word_pack_level_bar.dart';
import 'word_pack_topics.dart';

part 'word_packs_sheet/packs_body.dart';
part 'word_packs_sheet/packs_add.dart';

final wordPackSourceProvider = Provider<WordPackSource>((ref) {
  final source = GithubWordPacks(taxonomy: Taxonomy.fromAssets, sectionNames: loadSectionNames);
  ref.onDispose(source.close);
  return source;
});

/// Topic tree of downloadable words for one language to learn. Each branch becomes
/// an ordinary deck (rename, reorder, edit or delete it like any other).
///
/// With [learn] and [back] (language tags) the sheet opens already on that pair, for example from a
/// deck's language pair.
Future<void> showWordPacks(BuildContext context, {String? learn, String? back}) =>
    showAppSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => WordPacksSheet(learn: learn, back: back),
    );

/// The three packs a language needs: the one to learn, the app language's
/// (for meanings and titles) and English (fallback).
typedef LoadedPacks = (WordPack learn, WordPack mine, WordPack en);

class WordPacksSheet extends ConsumerStatefulWidget {
  const WordPacksSheet({super.key, this.learn, this.back});

  /// Optional starting pair (language tags): the language to learn and the one for the meanings.
  final String? learn;
  final String? back;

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
  void initState() {
    super.initState();
    final back = widget.back;
    if (back != null && back.isNotEmpty) _back = _known(back);
    final learn = widget.learn;
    if (learn != null && learn.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_pick(_known(learn)));
      });
    }
  }

  /// The app's own tag for a language ('zh' -> 'zh-CN', 'pt' -> 'pt-BR'), so
  /// the lists tick the right entry. Identity is the content code, so a deck
  /// saved as en-GB finds British English and not whichever English came
  /// first in the list.
  String _known(String tag) =>
      AppLocales.all
          .where((l) => l.tag == tag || sameLearningLanguage(l.tag, tag))
          .firstOrNull
          ?.tag ??
      tag;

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
    // Every variety is offered. This list used to deduplicate by base
    // language, so a dialect could be registered, translated and still
    // never appear anywhere a person could choose it. Only the other side
    // of the pair is left out, because a language is not its own meaning.
    final exclude = _pickingBack ? _learn : _backTag;
    return [
      for (final l in AppLocales.all)
        if (exclude == null || !sameLearningLanguage(l.tag, exclude)) l,
    ];
  }

  /// Instant search by the name in the app language, the language's own name or English.
  bool _matches(SupportedLanguage l) =>
      _query.isEmpty ||
      '${languageSearchText(l.tag)} ${l.nativeName} ${l.englishName}'.toLowerCase().contains(
        _query,
      );

  Widget _languageTile(SupportedLanguage l) {
    // Base-code naming gave Shahmukhi a Gurmukhi subtitle.
    final local = l.tag.contains('-')
        ? '${l.nativeName} (${l.englishName})'
        : languageDisplayName(l.tag);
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
            _pickingBack && sameLearningLanguage(l.tag, _backTag)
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

  String? _nameOf(String? tag) {
    if (tag == null) return null;
    return AppLocales.all
            .where((l) => sameLearningLanguage(l.tag, tag))
            .firstOrNull
            ?.nativeName ??
        tag;
  }

  /// Both languages of the pair on top: tap one to change it, or swap them in one tap.
  Widget _pairBar() => LanguagePairBar(
    learn: _nameOf(_learn),
    mine: _nameOf(_backTag),
    learnActive: _learn == null && !_pickingBack,
    mineActive: _pickingBack,
    onLearn: () {
      _search.clear();
      _query = '';
      _backToLanguages();
    },
    onMine: () => setState(() {
      _pickingBack = !_pickingBack;
      _query = '';
      _search.clear();
    }),
    onSwap: _learn == null ? null : _swap,
  );

  /// The language you learn becomes the meaning language and the other way round.
  void _swap() {
    final learn = _learn, mine = _backTag;
    if (learn == null) return;
    setState(() => _back = learn);
    unawaited(_pick(mine));
  }

  /// Chooses a language and downloads its packs; a failure shows a message with
  /// a retry button (never a silent empty screen).
  Future<void> _pick(String tag) async {
    final id = ++_loadId;
    final source = ref.read(wordPackSourceProvider);
    // The old topic packs have no dialect files, so the files come from the
    // base language and the code says so. The deck still records the whole
    // tag, and content-v2 is where a variety gets its own material.
    final mineCode = legacyPackCode(_backTag);
    setState(() {
      _learn = tag;
      _level = null;
      _data = null;
      _failed = false;
    });
    try {
      var data = await (source.load(legacyPackCode(tag)), source.load(mineCode), source.load('en')).wait;
      if (source is GithubWordPacks) {
        final shared = await source.loadLevels();
        data = (data.$1.withSharedLevels(shared), data.$2, data.$3);
      }
      if (!mounted || id != _loadId) return;
      if (source is GithubWordPacks) {
        unawaited(source.prune({legacyPackCode(tag), mineCode, 'en'}));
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
                _pairBar(),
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
