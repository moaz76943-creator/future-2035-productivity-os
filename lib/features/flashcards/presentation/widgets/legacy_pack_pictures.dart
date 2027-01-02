import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/word_packs.dart';
import '../../domain/card_extras.dart';
import 'word_packs_sheet.dart' show wordPackSourceProvider;

/// Older downloaded cards lack explicit provenance. Only an exact, unique pair
/// of labels from a shared catalog key can opt in to an illustration.
class LegacyPackPictures {
  LegacyPackPictures(WordPack front, WordPack back, WordPack english) {
    final ambiguous = <(String, String)>{};
    for (final entry in front.items.entries) {
      final raw = CardExtras.checkedConceptKey(
        front.sourceConceptOf(entry.key),
      );
      final translation = back.items[entry.key];
      if (raw == null ||
          raw != back.sourceConceptOf(entry.key) ||
          translation == null) {
        continue;
      }
      final emoji = english.emoji[entry.key];
      for (final label in [
        translation,
        if (emoji != null) '$emoji $translation',
      ]) {
        final pair = (entry.value.trim(), label.trim());
        final previous = _ids[pair];
        if (previous != null && previous != raw) {
          ambiguous.add(pair);
        } else {
          _ids[pair] = raw;
        }
      }
    }
    for (final pair in ambiguous) {
      _ids.remove(pair);
    }
  }

  final _ids = <(String, String), String>{};

  String? exactConcept(String front, String back) =>
      _ids[(front.trim(), back.trim())];
}

final legacyPackPicturesProvider = FutureProvider.autoDispose
    .family<LegacyPackPictures, (String, String)>((ref, pair) async {
      final source = ref.watch(wordPackSourceProvider);
      final (front, back) = pair;
      final packs = await Future.wait([
        source.load(packCode(front)),
        source.load(packCode(back)),
        source.load('en'),
      ]);
      return LegacyPackPictures(packs[0], packs[1], packs[2]);
    });
