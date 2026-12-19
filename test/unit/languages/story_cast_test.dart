import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/languages/presentation/story_cast.dart';

/// The cast lives on the series and both readers open the episode alone,
/// so the copy at that seam is the whole fix: without it the episode page
/// and the daily lesson alike have nothing to show, however well the card
/// itself is written (full_review/CAST_VISIBILITY_AND_B.md).
void main() {
  final series = <String, dynamic>{
    'series_id': 'ST-RO-B2-02',
    'cast': [
      {'name': 'Corina', 'role': 'vatmaniță de douăzeci de ani'},
      {'name': 'Dan', 'role': 'mecanic de depou'},
    ],
    'episodes': [
      {'episode': 2, 'body': '...'},
    ],
  };

  test('the episode carries the cast and keeps its own fields', () {
    final episode = <String, dynamic>{'episode': 2, 'body': '...'};
    final out = episodeWithCast(series, episode);
    expect(out['cast'], series['cast']);
    expect(out['episode'], 2);
    expect(out['body'], '...');
    // A copy, not a mutation: the catalogue and the series page both hold
    // records other code still reads.
    expect(episode.containsKey('cast'), isFalse);
  });

  test('a series without a cast leaves the episode as it was', () {
    final episode = <String, dynamic>{'episode': 1};
    expect(episodeWithCast({'series_id': 'X'}, episode), same(episode));
    expect(
      episodeWithCast({'cast': 'not a list'}, episode),
      same(episode),
    );
  });
}
