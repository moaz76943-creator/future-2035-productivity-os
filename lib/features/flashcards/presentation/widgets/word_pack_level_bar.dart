import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/app_theme.dart';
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
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      key: key,
      color: active ? scheme.primary : context.lux.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: BorderSide(color: active ? scheme.primary : context.lux.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
          child: Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: active ? scheme.onPrimary : context.lux.ink2,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// Pinch-to-zoom preview dialog for shared concept WebP illustrations.
Future<void> showConceptMediaPreview(
  BuildContext context, {
  required String title,
  required String imageUrl,
}) => showDialog<void>(
  context: context,
  builder: (ctx) => Dialog(
    backgroundColor: ctx.lux.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
    child: Padding(
      padding: const EdgeInsets.all(Space.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: ctx.text.titleLarge, overflow: TextOverflow.ellipsis),
              ),
              IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: Space.sm),
          SizedBox(
            height: 280,
            width: double.infinity,
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    const Center(child: Icon(Icons.broken_image_outlined, size: 48)),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);
