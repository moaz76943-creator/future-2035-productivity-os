part of '../deck_screen.dart';

class _DeckScreenState extends ConsumerState<DeckScreen> {
  /// setState for the extension parts (keeps setState protected).
  void _update(VoidCallback fn) => setState(fn);

  final _search = TextEditingController();
  String _query = '';
  _CardFilter _filter = _CardFilter.all;
  String? _tag;

  /// Where the section screen is: uids from the top, and the sections along that path.
  final List<String> _path = [];
  List<SectionView> _trail = const [];

  /// Main section cards whose sub-sections are slid open.
  final Set<String> _expanded = {};

  /// The section data of the last build (the side menu's reorder sheet starts from it).
  _SectionData? _sectionsNow;

  /// Inside a section: the cards it lists (null = every card).
  Set<String>? _sectionCardIds;

  /// The full statistics card shown for this visit although the setting keeps it off.
  bool _statsOpen = false;

  /// Multi-select (long-press a card). Empty = normal mode.
  final Set<String> _selected = {};

  /// The cards as currently listed (filters, search, order), for listen mode.
  List<CardRow> _shown = const [];

  FlashcardsRepository get _repo => ref.read(flashcardsRepositoryProvider);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final deckValue = ref.watch(deckProvider(widget.deckId));
    final listening = ref.watch(listenControllerProvider.select((s) => s.active));
    return AsyncValueView<DeckRow?>(
      value: deckValue,
      onRetry: () => ref.invalidate(deckProvider(widget.deckId)),
      loading: const Scaffold(body: SizedBox.shrink()),
      data: (deck) {
        if (deck == null || deck.deletedAt != null) {
          return ModuleScaffold(
            title: l10n.flashTitle,
            hue: _hue,
            slivers: [
              SliverToBoxAdapter(
                child: ErrorState(
                  title: l10n.errorGenericTitle,
                  message: l10n.flashcardsDeckNotFound,
                  // Never a dead end: one tap back to the list of decks.
                  retryLabel: l10n.dashOpenDecks,
                  onRetry: () => context.go(Routes.flashcards),
                ),
              ),
            ],
          );
        }
        final sectionPrefs = ref.watch(sectionPrefsProvider).value ?? const SectionPrefs();
        final sections = _sectionData(deck);
        _sectionsNow = sections;
        if (sections == null) {
          _sectionCardIds = null;
          _trail = const [];
        }
        return PopScope(
          canPop: _path.isEmpty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _goBack();
          },
          child: ModuleScaffold(
          title: deck.name,
          subtitle: deck.description.isEmpty ? null : deck.description,
          hue: _hue,
          actions: [
            IconButton(
              key: const Key('listenButton'),
              tooltip: l10n.flashListen,
              isSelected: listening,
              icon: const Icon(Icons.headphones_outlined),
              selectedIcon: const Icon(Icons.headphones_rounded),
              onPressed: () => unawaited(_toggleListen(deck)),
            ),
            // Speed, repeats and the voice for each language: one tap away, not buried in the menu.
            IconButton(
              key: const Key('deckSpeech'),
              tooltip: l10n.speechTitle,
              icon: const Icon(Icons.record_voice_over_outlined),
              onPressed: () => showSpeechSheet(context, deck),
            ),
            IconButton(
              key: const Key('deckMenu'),
              tooltip: l10n.actionMore,
              icon: const Icon(Icons.more_vert_rounded),
              onPressed: () => _openMenu(deck),
            ),
          ],
          floatingActionButtonLocation: listening || sections != null
              ? FloatingActionButtonLocation.centerFloat
              : null,
          floatingActionButton: listening
              ? const ListenBar()
              : sections != null
              ? _studyBar(deck, sections)
              : FloatingActionButton.extended(
                  heroTag: null, // deck pages stack over the cards tab: no FAB flight between them
                  key: const Key('addCardFab'),
                  onPressed: () => showCardForm(context, deckId: deck.id),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.cardNew),
                ),
          slivers: [
            SliverToBoxAdapter(
              child: sectionPrefs.showStats || _statsOpen
                  ? _DeckHeader(deck: deck)
                  : _DeckGlance(deck: deck, onDetails: () => _update(() => _statsOpen = true)),
            ),
            if (sections != null)
              ..._sectionSlivers(deck, sections)
            else ...[
              if (sectionPrefs.allWords)
                SliverToBoxAdapter(child: _allWordsBar()),
              ..._cardSlivers(deck),
            ],
          ],
          ),
        );
      },
    );
  }
}
