part of '../decks_screen.dart';

/// Glass header: the flashcards picture, the title with its short line, then
/// the round search and menu buttons. A back button appears when the screen
/// was pushed (not as a tab).
class _DecksHeader extends StatelessWidget {
  const _DecksHeader({required this.onSearch, required this.onMenu});

  final VoidCallback onSearch;
  final ValueChanged<String> onMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GlassHeaderCard(
      title: l10n.flashTitle,
      subtitle: l10n.flashSubtitle,
      leading: Navigator.of(context).canPop()
          ? GlassCircleButton(
              icon: const BackButtonIcon(),
              semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      actions: [
        const BackupShieldButton(),
        GlassCircleButton(
          key: const Key('cardSearchButton'),
          icon: const Icon(Icons.search_rounded),
          semanticLabel: l10n.flashcardsSearchAll,
          onPressed: onSearch,
        ),
        // Less frequent actions live in one menu, not as extra icons.
        PopupMenuButton<String>(
          key: const Key('decksMenu'),
          tooltip: l10n.actionMore,
          padding: EdgeInsets.zero,
          onSelected: onMenu,
          itemBuilder: (_) => [
            _menuItem(
              const Key('learnMenuItem'),
              'learn',
              Icons.translate_rounded,
              l10n.wordPacksTitle,
            ),
            _menuItem(
              const Key('starterDecksButton'),
              'starter',
              Icons.library_add_outlined,
              l10n.starterTitle,
            ),
            _menuItem(
              const Key('arrangeDecksItem'),
              'arrange',
              Icons.swap_vert_rounded,
              l10n.flashArrangeDecks,
            ),
            _menuItem(null, 'settings', Icons.settings_outlined, l10n.settingsTitle),
          ],
          child: const GlassCircleFace(icon: Icon(Icons.menu_rounded)),
        ),
      ],
    );
  }

  PopupMenuItem<String> _menuItem(Key? key, String value, IconData icon, String label) {
    return PopupMenuItem(
      key: key,
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: Space.sm),
          Flexible(child: Text(label)),
        ],
      ),
    );
  }
}

/// The glowing "new deck" button over the lotus.
class _NewDeckButton extends StatelessWidget {
  const _NewDeckButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GlassPillButton(
      key: const Key('newDeckFab'),
      height: 48,
      label: context.l10n.deckNew,
      onPressed: onPressed,
      leading: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
    );
  }
}
