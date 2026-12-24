import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_format.dart';
import '../../../app/localization/app_locales.dart';
import '../../../app/routing/routes.dart';
import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../../../shared/widgets/module_scaffold.dart';
import '../../flashcards/domain/world_languages.dart';
import '../../flashcards/presentation/widgets/language_pair_bar.dart';
import '../domain/language_codes.dart';

/// Choosing what to learn, and what the meanings are in.
///
/// Every variety is its own row. That sounds obvious and was not true: the
/// old sheet deduplicated by base language, so British English, Canadian
/// French and European Portuguese existed in the app and could not be
/// chosen anywhere. The meaning language starts as the interface language
/// and can be any of the 81, because the content pairs by id rather than by
/// somebody's gloss for one pair.
class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  String? _back;
  bool _pickingBack = false;
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _backTag => _back ?? context.language.tag;

  bool _matches(SupportedLanguage l) =>
      _query.isEmpty ||
      '${languageSearchText(l.tag)} ${l.nativeName} ${l.englishName} ${l.tag}'
          .toLowerCase()
          .contains(_query);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final back = _backTag;
    final choices = [
      for (final l in AppLocales.all)
        if ((_pickingBack || !sameLearningLanguage(l.tag, back)) && _matches(l)) l,
    ];
    return ModuleScaffold(
      title: l10n.wordPacksTitle,
      hue: ModuleHue.flashcards,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: LanguagePairBar(
              learn: null,
              mine: AppLocales.byTag(back)?.nativeName ?? back,
              learnActive: !_pickingBack,
              mineActive: _pickingBack,
              onLearn: () => setState(() => _pickingBack = false),
              onMine: () => setState(() => _pickingBack = !_pickingBack),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: TextField(
              key: const Key('learnLanguageSearch'),
              controller: _search,
              decoration: InputDecoration(
                hintText: l10n.settingsLanguageSearch,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
        ),
        if (choices.isEmpty)
          SliverToBoxAdapter(child: Text(l10n.learnNoResults))
        else
          SliverList.builder(
            itemCount: choices.length,
            itemBuilder: (_, i) => _tile(choices[i], back),
          ),
      ],
    );
  }

  Widget _tile(SupportedLanguage l, String back) {
    // languageDisplayName folds to the base code, so Shahmukhi got a
    // Gurmukhi subtitle and Traditional Chinese a Simplified-style name.
    // A tag that names more than its base uses its registered names.
    final local = l.tag.contains('-')
        ? '${l.nativeName} (${l.englishName})'
        : languageDisplayName(l.tag);
    final chosen = _pickingBack && sameLearningLanguage(l.tag, back);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: Material(
        color: context.lux.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: context.lux.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: Key('learnLang_${l.tag}'),
          // The language's own name, in its own direction. Never a flag:
          // a flag is a country, and most of these languages belong to
          // several or to none.
          title: Directionality(
            textDirection: l.isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: Text(l.nativeName),
          ),
          subtitle: local == l.nativeName ? null : Text(local),
          trailing: Icon(
            chosen ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
          ),
          onTap: () {
            if (_pickingBack) {
              setState(() {
                _back = l.tag;
                _pickingBack = false;
                _query = '';
                _search.clear();
              });
            } else {
              context.push(Routes.learnLanguage(codesForTag(l.tag).content, back: back));
            }
          },
        ),
      ),
    );
  }
}
