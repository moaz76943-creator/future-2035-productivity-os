import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/app_format.dart';
import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/tokens.dart';

/// The two languages of a study pair side by side: the one you learn and the one
/// you already know (its words are the meanings on the cards). Tap a side to
/// change it; the middle button swaps them when [onSwap] is given.
class LanguagePairBar extends StatelessWidget {
  const LanguagePairBar({
    super.key,
    required this.learn,
    required this.mine,
    required this.onLearn,
    required this.onMine,
    this.onSwap,
    this.learnActive = false,
    this.mineActive = false,
  });

  /// Names to show; null = not chosen yet.
  final String? learn;
  final String? mine;
  final VoidCallback onLearn;
  final VoidCallback onMine;
  final VoidCallback? onSwap;

  /// The side whose language list is open right now.
  final bool learnActive;
  final bool mineActive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _PairTile(
            key: const Key('pairLearn'),
            icon: Icons.school_rounded,
            label: l10n.pairLearn,
            value: learn,
            active: learnActive,
            onTap: onLearn,
          ),
        ),
        IconButton(
          key: const Key('pairSwap'),
          tooltip: l10n.pairSwap,
          onPressed: onSwap,
          icon: const Icon(Icons.swap_horiz_rounded),
        ),
        Expanded(
          child: _PairTile(
            key: const Key('pairMine'),
            icon: Icons.person_rounded,
            label: l10n.pairMine,
            value: mine,
            active: mineActive,
            onTap: onMine,
          ),
        ),
      ],
    );
  }
}

class _PairTile extends StatelessWidget {
  const _PairTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    final radius = BorderRadius.circular(Radii.md);
    return Semantics(
      button: true,
      label: '$label: ${value ?? '-'}',
      excludeSemantics: true,
      child: Material(
        color: active ? lux.recessed : lux.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: active ? lux.ink2 : lux.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.sm),
            child: Row(
              children: [
                Icon(icon, size: 20, color: lux.ink2),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelSmall?.copyWith(color: lux.ink2),
                      ),
                      Text(
                        value ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
