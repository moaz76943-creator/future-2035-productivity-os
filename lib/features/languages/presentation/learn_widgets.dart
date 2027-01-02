import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../app/localization/fallback_localizations.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/speech/tts_service.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/content_manifest.dart';
import '../domain/record_access.dart' show voiceFor;
import '../domain/language_codes.dart';

/// The name of a content section in the app language.
///
/// Keys come from the section-keys batch (arb/section_keys), which is
/// translated for all 81 languages and lands in the same change as this
/// code: the l10n guard refuses a key missing from a full language and a
/// key no code uses, so neither half can go first.
String sectionName(AppLocalizations l10n, ContentSection s) => switch (s) {
  ContentSection.words => l10n.secWords,
  ContentSection.sentences => l10n.secSentences,
  ContentSection.verbs => l10n.secVerbs,
  ContentSection.conversations => l10n.secConversations,
  ContentSection.collocations => l10n.secCollocations,
  ContentSection.grammar => l10n.secGrammar,
  ContentSection.gradedTexts => l10n.secTexts,
  ContentSection.numbersTime => l10n.secNumbersTime,
  ContentSection.wordFamilies => l10n.secWordFamilies,
  ContentSection.synonymsAntonyms => l10n.secSynonymsAntonyms,
  ContentSection.commonErrors => l10n.secCommonErrors,
  ContentSection.idioms => l10n.secIdioms,
  ContentSection.prepositions => l10n.secPrepositions,
  ContentSection.letters => l10n.secLetters,
  ContentSection.exercises => l10n.secExercises,
  ContentSection.listening => l10n.secListening,
  ContentSection.stories => l10n.secStories,
  ContentSection.goalTracks => l10n.learnGoalTracks,
};

IconData sectionIcon(ContentSection s) => switch (s) {
  ContentSection.words => Icons.abc_rounded,
  ContentSection.sentences => Icons.short_text_rounded,
  ContentSection.verbs => Icons.table_chart_rounded,
  ContentSection.conversations => Icons.forum_rounded,
  ContentSection.collocations => Icons.link_rounded,
  ContentSection.grammar => Icons.rule_rounded,
  ContentSection.gradedTexts => Icons.menu_book_rounded,
  ContentSection.numbersTime => Icons.schedule_rounded,
  ContentSection.wordFamilies => Icons.account_tree_rounded,
  ContentSection.synonymsAntonyms => Icons.swap_horiz_rounded,
  ContentSection.commonErrors => Icons.spellcheck_rounded,
  ContentSection.idioms => Icons.chat_bubble_rounded,
  ContentSection.prepositions => Icons.signpost_rounded,
  ContentSection.letters => Icons.text_fields_rounded,
  ContentSection.exercises => Icons.fitness_center_rounded,
  ContentSection.listening => Icons.headphones_rounded,
  ContentSection.stories => Icons.auto_stories_rounded,
  ContentSection.goalTracks => Icons.route_rounded,
};

/// Sections with a screen. All of them, now: a section a language does not
/// have still lists with its reason, and one it has always opens.
const sectionsWithScreens = {...ContentSection.values};

/// `90 KB` / `1.4 MB`, in the app language's digits and separators.
String contentSize(AppFormat fmt, int bytes) => bytes < 1024 * 1024
    ? '${fmt.number((bytes / 1024).round())} KB'
    : '${fmt.number(bytes / (1024 * 1024), decimals: 1)} MB';

/// The page's side padding around a section screen's content.
///
/// ModuleScaffold draws the header and leaves the slivers to the screen,
/// and the section screens never claimed their sides: search field,
/// level chips and cards ran edge to edge, which the first seeded
/// screenshots made plain. Directional rather than left and right, so
/// the rule reads the same in Arabic as in German even while both sides
/// happen to match today.
Widget sectionPageSliver(Widget sliver) => SliverPadding(
  padding: const EdgeInsetsDirectional.fromSTEB(Space.page, 0, Space.page, 0),
  sliver: sliver,
);

/// The language a content code belongs to, for names and direction.
SupportedLanguage? languageOfContent(String contentCode) {
  for (final l in AppLocales.all) {
    if (codesForTag(l.tag).content == contentCode) return l;
  }
  return null;
}

/// The locale of material in [tag], which is not the interface's locale.
///
/// A registered tag keeps its own locale, script and region included.
/// Gloss codes ('ar', 'en') and content spellings ('zh_Hant', 'tg-TJ') are
/// not always registered full tags, so those are parsed instead of dropped:
/// failing open used to lay Arabic out backwards, and a Text with no locale
/// gets the interface's font fallback and line breaking, which is how
/// Japanese content ends up in a Chinese face.
Locale localeOfTag(String tag) {
  final known = AppLocales.byTag(tag);
  if (known != null) return known.locale;
  final parts = tag.replaceAll('_', '-').split('-');
  final script = parts.skip(1).where((p) => p.length == 4).firstOrNull;
  final region = parts.skip(1).where((p) => p.length != 4).firstOrNull;
  return Locale.fromSubtags(
    languageCode: parts.first.toLowerCase(),
    scriptCode: script == null
        ? null
        : '${script[0].toUpperCase()}${script.substring(1).toLowerCase()}',
    countryCode: region?.toUpperCase(),
  );
}

/// Direction of material in [tag], which is not the interface's direction.
/// A German interface showing Shahmukhi sentences lays the sentences out
/// right to left and keeps its own buttons where they were.
TextDirection directionOfTag(String tag) =>
    isRtlLocale(localeOfTag(tag), AppLocales.rtlDirectionKeys)
    ? TextDirection.rtl
    : TextDirection.ltr;

/// Text in its own direction, whatever the interface is doing.
class Directed extends StatelessWidget {
  const Directed(this.text, {super.key, required this.tag, this.style});

  final String text;
  final String tag;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: directionOfTag(tag),
    // Direction was only half the tag's job. Without the locale, Flutter
    // picks fonts and breaks lines for the interface language, so Japanese
    // material in a Chinese interface could take Chinese glyph shapes.
    child: Text(text, style: style ?? context.text.bodyLarge, locale: localeOfTag(tag)),
  );
}

/// Speaks [text] in [tag]'s own voice, or not at all.
///
/// The listing rule has to hold wherever material speaks, graded or not.
/// voiceFor hid listening for a language whose only voice has the wrong
/// script or accent, and then the speak button on every sentence handed
/// the engine the tag anyway — where the Android bridge fell back from
/// pa-Arab-PK to plain `pa` and a Gurmukhi voice read Shahmukhi aloud.
/// The graded bodies were the same hole one screen later: the lesson
/// player reaches dictation and dialogue without the listening page's
/// gate, so en-GB material on a phone with only an en-US voice was
/// spoken in the wrong accent, returned ok, and graded. A voice is
/// proven against the engine's own list first; unproven gets
/// [TtsResult.languageUnavailable], never a substitute.
///
/// The engine is asked fresh on every play, not through the cached
/// provider: a voice installed in the settings a minute ago is exactly
/// the recovery the no-voice message promises, and a cached list would
/// keep refusing it until the app restarted.
Future<TtsResult> speakFairly(
  WidgetRef ref,
  String text, {
  required String tag,
  double rate = 1.0,
  bool awaitDone = false,
}) async {
  final speechTag = codesForTag(tag).speech;
  final available = await ref
      .read(ttsServiceProvider)
      .languages()
      .catchError((Object _) => const <String>[]);
  if (!voiceFor(speechTag, available)) {
    return TtsResult.languageUnavailable;
  }
  return ref
      .read(ttsServiceProvider)
      .speak(text, languageTag: speechTag, rate: rate, awaitDone: awaitDone);
}

/// Says one piece of material out loud in its own language, or says plainly
/// that the phone has no voice for it. Substituting another language's
/// voice would teach a pronunciation nobody uses.
class SpeakButton extends ConsumerWidget {
  const SpeakButton({super.key, required this.text, required this.tag, this.slow = false});

  final String text;

  /// Full tag, always: the script guesser reads Shahmukhi as Arabic.
  final String tag;
  final bool slow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return IconButton(
      tooltip: slow ? l10n.learnSlowPlayback : l10n.learnPlayAudio,
      icon: Icon(slow ? Icons.slow_motion_video_rounded : Icons.volume_up_rounded),
      onPressed: () => unawaited(_speak(context, ref)),
    );
  }

  Future<void> _speak(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final result = await speakFairly(ref, text, tag: tag, rate: slow ? 0.7 : 1.0);
    if (!context.mounted ||
        result == TtsResult.ok ||
        result == TtsResult.stopped ||
        result == TtsResult.empty) {
      return;
    }
    final name = AppLocales.byTag(tag)?.nativeName ?? tag;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.learnNoVoice(name))));
  }
}

/// One row of material: the target language first and large, the meaning
/// under it, each in its own direction.
class MaterialTile extends StatelessWidget {
  const MaterialTile({
    super.key,
    required this.text,
    required this.tag,
    this.meaning,
    this.meaningTag,
    this.caption,
    this.explanation,
    this.leading,
    this.trailing = const [],
    this.onTap,
    this.footer,
  });

  final String text;
  final String tag;
  final String? meaning;
  final String? meaningTag;
  final String? caption;

  /// A record's own explanation, in the language the data has it in.
  /// It is not a caption: a caption is short code names joined in the
  /// interface's direction, and a long Arabic note about the Bulgarian
  /// lev, with Cyrillic and dates inside it, used to ride at the end of
  /// that joined string with its tag thrown away. Here it keeps its
  /// direction and a readable size, whatever the interface is doing.
  final ({String text, String tag})? explanation;

  /// Before the text: a word's own picture, when it has one. Null — and
  /// therefore invisible — for every record without one.
  final Widget? leading;
  final List<Widget> trailing;
  final VoidCallback? onTap;

  /// A row under the text, inside the card: the verb a sentence proves,
  /// for instance. Inside rather than floating below, because a chip
  /// between two cards belongs to neither at a glance.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final lux = context.lux;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: Material(
        color: lux.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: lux.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(Space.md, Space.sm, Space.xs, Space.sm),
            child: Row(
              children: [
                ?leading,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Directionality(
                        textDirection: directionOfTag(tag),
                        child: Text(text, style: context.text.titleMedium),
                      ),
                      if (meaning != null) ...[
                        const SizedBox(height: Space.xxs),
                        Directionality(
                          textDirection: directionOfTag(meaningTag ?? tag),
                          child: Text(
                            meaning!,
                            style: context.text.bodyMedium?.copyWith(color: lux.ink2),
                          ),
                        ),
                      ],
                      if (caption != null) ...[
                        const SizedBox(height: Space.xxs),
                        Text(caption!, style: context.text.labelMedium?.copyWith(color: lux.ink3)),
                      ],
                      if (explanation case final e?) ...[
                        const SizedBox(height: Space.xs),
                        Directed(
                          e.text,
                          tag: e.tag,
                          style: context.text.bodyMedium?.copyWith(color: lux.ink2),
                        ),
                      ],
                      if (footer case final f?) ...[const SizedBox(height: Space.xs), f],
                    ],
                  ),
                ),
                ...trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Add to study", or the tick that says it is already there.
class AddToStudyButton extends StatelessWidget {
  const AddToStudyButton({super.key, required this.inStudy, required this.onAdd});

  final bool inStudy;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IconButton(
      tooltip: inStudy ? l10n.learnInStudy : l10n.learnAddToStudy,
      onPressed: inStudy ? null : onAdd,
      icon: Icon(inStudy ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded),
    );
  }
}

/// Whether the app says out loud that no native speaker has reviewed the
/// content yet.
///
/// The manifest has carried `native_reviewed: false` all along, and the
/// notice below is finished and translated for all 81 languages. Showing
/// it is DECISIONS 16, which is Omran's call and still open, so this stays
/// off until he makes it: build with
/// `--dart-define=DF_NATIVE_REVIEW_NOTICE=true` and the notice appears on
/// every language whose content the manifest does not call reviewed, with
/// no other change needed. It is a build flag rather than a setting because
/// a disclosure the learner can switch off is not a disclosure.
const showNativeReviewNotice = bool.fromEnvironment('DF_NATIVE_REVIEW_NOTICE');

/// The ready-made notice itself, quiet on purpose: it is a fact about the
/// content, not a warning that something is wrong with the phone.
class NativeReviewNotice extends StatelessWidget {
  const NativeReviewNotice({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 18, color: context.lux.ink3),
        const SizedBox(width: Space.xs),
        Expanded(
          child: Text(
            context.l10n.packNotNativeReviewed,
            style: context.text.bodyMedium?.copyWith(color: context.lux.ink3),
          ),
        ),
      ],
    ),
  );
}
