import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/tokens.dart';
import '../../flashcards/data/curated_word_media.dart';

/// The picture of one word, by its concept's own key, when the approved
/// picture box has one for that concept.
///
/// The key comes from the concept (`Concept.pictureKey`), never from the
/// word's spelling or translation, so the same concept shows the same
/// picture in every language and a different meaning never borrows it.
/// Honest absence is the whole design: no key, no entry for the key, a
/// locale hold, or bytes that fail to load all render as nothing — never
/// a placeholder pretending a picture exists. The row shows the 256 WebP;
/// tapping it opens the 512 WebP.
class WordImage extends ConsumerWidget {
  const WordImage({
    super.key,
    required this.conceptKey,
    required this.label,
    required this.frontTag,
    required this.backTag,
  });

  /// The concept's picture key, or null when it has none to derive.
  final String? conceptKey;

  /// The word itself, as the picture's spoken label.
  final String label;

  /// The two languages on the row, so a locale hold can keep a picture
  /// out of a language it was held from.
  final String frontTag;
  final String backTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = conceptKey;
    if (key == null) return const SizedBox.shrink();
    final bytes = ref
        .watch(curatedWordPictureProvider((key: key, front: frontTag, back: backTag)))
        .value;
    if (bytes == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      // One TalkBack node: the word as label, image+button flags, and
      // the InkWell tap action merged into it. Semantics(onTap:) over
      // an excluded InkWell swallowed the pointer tap (CI shard 1:
      // the zoom dialog never opened), and two separate nodes left
      // an unlabelled tappable beside a labelled non-action.
      child: MergeSemantics(
        child: Semantics(
          image: true,
          label: label,
          button: true,
          // Fixed 56dp box: while bytes decode (or if they prove
          // corrupt) the image alone collapses to zero, taking the
          // tap target and the row layout with it (shard-1 failure:
          // thumbnail width 0 after settle, tap missed).
          child: SizedBox(
            width: 56,
            height: 56,
            child: InkWell(
              key: Key('wordImage_$key'),
              borderRadius: BorderRadius.circular(Radii.md),
              onTap: () => _zoom(context, ref, key, bytes),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.md),
                child: Image.memory(
                  bytes,
                  width: 56,
                  height: 56,
                  // Decode at display size: the 256px file shown at 56dp
                  // otherwise costs a full bitmap per recycled row.
                  cacheWidth: (56 * MediaQuery.devicePixelRatioOf(context)).round(),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _zoom(BuildContext context, WidgetRef ref, String key, Uint8List thumb) {
    final media = ref.read(curatedWordMediaProvider);
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: Stack(
          children: [
            Semantics(
              image: true,
              label: label,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.lg),
                child: FutureBuilder<Uint8List?>(
                  future: media.imageFor(
                    key,
                    frontLocale: frontTag,
                    backLocale: backTag,
                    large: true,
                  ),
                  builder: (_, snapshot) => Image.memory(
                    snapshot.data ?? thumb,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Image.memory(thumb, fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: Space.xs,
              end: Space.xs,
              child: IconButton.filledTonal(
                key: const Key('wordImageClose'),
                tooltip: context.l10n.actionClose,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
