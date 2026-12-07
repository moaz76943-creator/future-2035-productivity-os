import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/app_theme.dart';
import '../../../../core/design_system/components/app_sheet.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/theme/deep_focus_visuals.dart';
import '../../domain/conjugation/conjugation.dart';

/// True when the language has rules and they can conjugate [lemma] (so the menu entry only shows
/// where it works).
bool canConjugate(String lang, String lemma) {
  final rules = conjugationRulesFor(lang);
  return rules != null && rules.tenses.any((t) => conjugate(lang, lemma, t) != null);
}

/// The forms of one verb, made by the language's rules; all texts are in the verb's own language.
Future<void> showConjugation(BuildContext context, {required String lang, required String lemma}) {
  final rules = conjugationRulesFor(lang)!;
  final rtl = lang.split('-').first.toLowerCase() == 'ar';
  return showAppSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SingleChildScrollView(
      key: const Key('conjugationSheet'),
      padding: const EdgeInsetsDirectional.fromSTEB(Space.page, 0, Space.page, Space.xl),
      child: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(lemma, style: ctx.text.headlineSmall),
            Text(
              rules.title,
              style: ctx.text.labelLarge?.copyWith(color: DeepFocusVisuals.textMuted),
            ),
            for (final tense in rules.tenses)
              if (conjugate(lang, lemma, tense) case final forms?) ...[
                Padding(
                  padding: const EdgeInsets.only(top: Space.md, bottom: Space.xs),
                  child: Text(
                    rules.tenseLabels[tense] ?? tense,
                    style: ctx.text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                for (final (i, form) in forms.indexed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 96,
                          child: Text(
                            rules.pronouns[i],
                            style: ctx.text.bodyMedium?.copyWith(color: DeepFocusVisuals.textMuted),
                          ),
                        ),
                        Expanded(child: Text(form, style: ctx.text.bodyLarge)),
                      ],
                    ),
                  ),
              ],
          ],
        ),
      ),
    ),
  );
}
