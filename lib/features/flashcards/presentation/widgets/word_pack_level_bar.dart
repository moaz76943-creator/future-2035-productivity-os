import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/components/luminous_choice_chip.dart';
import '../../../../core/design_system/tokens.dart';

/// Clean horizontal proficiency level filter (CEFR / JLPT / HSK / TOPIK).
class WordPackLevelBar extends StatelessWidget {
  const WordPackLevelBar({
    super.key,
    required this.scale,
    required this.totalWords,
    required this.levelCounts,
    required this.selected,
    required this.onSelected,
  });

  final String scale;
  final int totalWords;
  final Map<String, int> levelCounts;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (levelCounts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Wrap(
        spacing: Space.xs,
        runSpacing: Space.xs,
        children: [
          _pill(
            context,
            key: const Key('wordLevel_all'),
            label: '$scale · $totalWords',
            active: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final e in levelCounts.entries)
            _pill(
              context,
              key: Key('wordLevel_${e.key}'),
              label: '${e.key} · ${e.value}',
              active: selected == e.key,
              onTap: () => onSelected(selected == e.key ? null : e.key),
            ),
        ],
      ),
    );
  }

  Widget _pill(
    BuildContext context, {
    required Key key,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) => LuminousChoiceChip(
    key: key,
    label: Text(label),
    selected: active,
    onSelected: (_) => onTap(),
  );
}

