/// Route paths. Use these helpers instead of string literals in widgets.
abstract final class Routes {
  static const home = '/';
  static const tasks = '/tasks';
  static const focus = '/focus';
  static const focusImmersive = '/focus-immersive';
  static const customWords = '/settings/words';
  static const calendar = '/calendar';
  static const spaces = '/spaces';

  static const taskNew = '/task/new';
  static String task(String id) => '/task/$id';
  static const eventNew = '/event/new';
  static String event(String id) => '/event/$id';
  static const projects = '/projects';
  static String project(String id) => '/projects/$id';
  static const notes = '/notes';
  static const noteNew = '/note/new';
  static String note(String id) => '/notes/$id';
  static const flashcards = '/flashcards';
  static String deck(String id) => '/flashcards/$id';
  static const cardSearch = '/flashcards-search';
  static String deckStats(String deckId) => '/flashcards/$deckId/stats';
  static String review(String deckId, {String? mode, String? scope}) => Uri(
    path: '/flashcards/$deckId/review',
    queryParameters: {'mode': ?mode, 'scope': ?scope},
  ).toString().replaceFirst(RegExp(r'\?$'), '');
  static String cardGame(String deckId, String kind, {String? level}) =>
      '/flashcards/$deckId/game?kind=$kind${level == null ? '' : '&level=$level'}';
  static const dailyRound = '/flashcards-daily';

  /// Downloaded language content. The language travels as its content code
  /// (`en_GB`, `pa-Arab-PK`) and the meaning language as a tag, because a
  /// deep link should open the same pair on a phone whose interface is in
  /// another language entirely.
  static const learn = '/learn';
  static String learnLanguage(String contentCode, {required String back}) =>
      Uri(path: '/learn/$contentCode', queryParameters: {'back': back}).toString();
  static String learnSection(String contentCode, String section, {required String back}) =>
      Uri(path: '/learn/$contentCode/$section', queryParameters: {'back': back}).toString();
  static const goals = '/goals';
  static String goal(String id) => '/goals/$id';
  static const habits = '/habits';
  static String habit(String id) => '/habits/$id';
  static const insights = '/insights';
  static const search = '/search';
  static const assistant = '/assistant';
  static const sounds = '/sounds';
  static const reading = '/reading';
  static String reader(String id) => '/reading/$id';
  static const settings = '/settings';
  static const help = '/help';
  static const trash = '/trash';
  static const onboarding = '/onboarding';
}
