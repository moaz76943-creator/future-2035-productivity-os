import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../core/design_system/tokens.dart';
import '../application/learn_providers.dart';
import '../domain/content_manifest.dart';
import '../domain/content_records.dart';
import '../domain/language_codes.dart';
import 'learn_widgets.dart';

/// One item into the learner's study, from any section screen.
///
/// Every screen goes through here so the deck, the speech languages and the
/// content key cannot drift apart between sections. The deck is found by
/// identity and named only the first time; the card is a snapshot, so a
/// later content version never rewrites what somebody is halfway through
/// memorising.
Future<void> addContentToStudy(
  BuildContext context,
  WidgetRef ref, {
  required String contentCode,
  required ContentSection section,
  required String itemId,
  required String front,
  required String back,
  required String backTag,
  String tags = '',
  String? conceptKey,
}) async {
  if (front.trim().isEmpty || back.trim().isEmpty) return;
  final l10n = context.l10n;
  final repo = ref.read(learningRepositoryProvider);
  final language = languageOfContent(contentCode);
  final tag = language?.tag ?? contentCode;
  final backCode = codesForTag(backTag).content;
  final version = ref.read(contentManifestProvider).value?.version ?? 0;
  final deckId = await repo.deckFor(
    contentCode: contentCode,
    section: section,
    backCode: backCode,
    name: '${language?.nativeName ?? contentCode} · ${sectionName(l10n, section)}',
    frontTag: tag,
    backTag: backTag,
    color: Palette
        .swatches[(contentCode.hashCode & 0x7fffffff) % Palette.swatches.length]
        .toARGB32(),
  );
  final result = await repo.addToStudy(
    deckId: deckId,
    key: contentKey(
      contentCode: contentCode,
      sectionId: section.id,
      itemId: itemId,
      backCode: backCode,
    ),
    front: front,
    back: back,
    contentVersion: version,
    tags: tags,
    conceptKey: conceptKey,
  );
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(result.created ? l10n.learnAddToStudy : l10n.learnInStudy)),
  );
}
