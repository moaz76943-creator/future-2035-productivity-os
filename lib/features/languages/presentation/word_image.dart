import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/tokens.dart';
import '../data/word_images.dart';

/// The picture of one word, by its own key, when the image box has one.
///
/// Honest absence is the whole design: no manifest, no entry for this
/// key, or a file that fails to load all render as nothing — never a
/// placeholder pretending a picture exists. The card shows the 256 WebP;
/// tapping it opens the 512 WebP.
class WordImage extends ConsumerWidget {
  const WordImage({super.key, required this.appKey, required this.label});

  /// The word record's id, the same key the image box is built on.
  final String appKey;

  /// The word itself, as the picture's spoken label.
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final images = ref.watch(wordImagesProvider).value;
    final card = images?.cardUrl(appKey);
    if (images == null || card == null) return const SizedBox.shrink();
    final zoom = images.zoomUrl(appKey) ?? card;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      child: Semantics(
        image: true,
        label: label,
        button: true,
        child: InkWell(
          key: Key('wordImage_$appKey'),
          borderRadius: BorderRadius.circular(Radii.md),
          onTap: () => _zoom(context, zoom),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.md),
            child: Image.network(
              card,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              // While it loads the space is held, so the row does not
              // jump; if it never arrives, the space goes away.
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : const SizedBox(width: 56, height: 56),
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }

  void _zoom(BuildContext context, String zoom) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: Semantics(
          image: true,
          label: label,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.lg),
            child: Image.network(
              zoom,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
