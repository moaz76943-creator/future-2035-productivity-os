import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/section_edits_provider.dart';
import '../../../languages/domain/language_codes.dart';
import '../../sections/section_assign.dart';
import 'word_packs_sheet.dart' show wordPackSourceProvider;

/// Lower-cased word -> section id for one language (a deck's front language), so cards made
/// from a word pack before the section system still sit in their section. Empty when the pack
/// cannot be read: those cards then show under "my words" and nothing breaks.
final sectionWordMapProvider = FutureProvider.family<Map<String, String>, String>((ref, lang) async {
  if (lang.trim().isEmpty) return const {};
  try {
    final tax = await ref.watch(taxonomyProvider.future);
    final pack = await ref.read(wordPackSourceProvider).load(legacyPackCode(lang));
    return sectionByWord(pack, tax);
  } on Object {
    return const {};
  }
});
