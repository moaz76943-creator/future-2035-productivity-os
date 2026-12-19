import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens.dart';
import '../domain/record_access.dart';
import 'learn_widgets.dart';
import 'section_common.dart';

/// An episode with its series' cast carried along.
///
/// The cast lives on the series record, but neither reader opens a series:
/// the series page hands the episode alone to the text page, and the daily
/// catalogue keeps each episode as a record of its own, so a lesson never
/// even passes the series page. Copying the one field at those two seams is
/// what lets the episode itself show who is in it, in both paths, instead of
/// only where the learner happened to arrive from the list.
Rec episodeWithCast(Rec series, Rec episode) =>
    series['cast'] is List ? {...episode, 'cast': series['cast']} : episode;

/// Who is in the story, before the body and therefore before its questions.
///
/// The stories were written on the assumption that the cast and the setting
/// are known in advance — that is why episodes can be short — and the packs
/// ship every cast, yet no screen ever read the field. A question could then
/// rest on a detail only the cast states, which is not a hard question but an
/// unanswerable one. Names and roles need no heading to be read as people,
/// and a heading would mean a new key in 81 languages for a card that
/// explains itself.
class StoryCast extends StatelessWidget {
  const StoryCast({super.key, required this.cast, required this.tag});

  final List<Rec> cast;

  /// The content's tag: the names and roles are target-language material,
  /// so they keep their own direction and locale inside any interface.
  final String tag;

  @override
  Widget build(BuildContext context) {
    final people = [
      for (final p in cast)
        if (p.s('name') case final name?) (name: name, role: p.s('role')),
    ];
    if (people.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: DetailCard(
        child: Directionality(
          textDirection: directionOfTag(tag),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, p) in people.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : Space.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        size: 18,
                        color: context.lux.ink3,
                      ),
                      const SizedBox(width: Space.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Directed(
                              p.name,
                              tag: tag,
                              style: context.text.titleSmall,
                            ),
                            if (p.role case final role?)
                              Directed(
                                role,
                                tag: tag,
                                style: context.text.bodyMedium?.copyWith(
                                  color: context.lux.ink2,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
