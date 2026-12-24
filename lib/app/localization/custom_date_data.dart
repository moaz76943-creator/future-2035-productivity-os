/// Date and number data for the languages `intl` cannot format.
///
/// `intl` 0.20.3 has no date data for nn, ceb or tg at all, and the `pa`
/// data it does have is Gurmukhi, which a Shahmukhi reader cannot read.
/// Falling back to English was the old answer, and it put an English date
/// picker inside an otherwise translated app. Four languages need a table
/// of their own, and this is it (INTEGRATION_PLAN step 2).
///
/// What the table holds, and what it deliberately does not:
///
/// * Month and weekday names are the wide forms from this project's own
///   numbers_time content, so the interface and the lesson never disagree
///   about what a month is called. Weekday initials come from each
///   language's reviewed ARB (`weekdaysShort`).
/// * There are no short month forms and no AM/PM markers, because no
///   source in the project gives them and cutting a wide name down is not
///   a translation. Dates therefore spell the month out, and the time is
///   24-hour, which needs no marker and is never ambiguous.
/// * Number separators are the country convention (glibc nn_NO, tg_TJ,
///   ur_PK, en_PH), not a guess from a neighbouring language. The glibc
///   tg_TJ names themselves are Russian and were not used for anything.
/// * Weeks start on Monday, as they already do everywhere in this app
///   (`AppFormat.weekdayInitials`). That is an app convention, not a claim
///   about CLDR.
///
/// Nothing here has had a native reviewer. Short forms, AM/PM markers and
/// date patterns still want a CLDR pass with a reviewer; until then the
/// wide, unambiguous forms are the honest ones to show.
library;

/// One language's names and conventions.
class CustomDateData {
  const CustomDateData({
    required this.intlLocale,
    required this.monthsWide,
    required this.weekdaysWide,
    required this.weekdayInitials,
    required this.decimalPoint,
    required this.groupingSeparator,
    this.monthFirst = false,
  });

  /// The `intlLocale` of languages.json this table answers for.
  final String intlLocale;

  /// Twelve months, January first.
  final List<String> monthsWide;

  /// Seven weekdays, Monday first (the app's order everywhere).
  final List<String> weekdaysWide;

  /// Seven initials, Monday first, from the language's ARB.
  final List<String> weekdayInitials;

  final String decimalPoint;
  final String groupingSeparator;

  /// `Enero 16, 2026` instead of `16. januar 2026`.
  final bool monthFirst;

  String month(DateTime t) => monthsWide[t.month - 1];

  /// DateTime.weekday is Monday = 1, which is already this table's order.
  String weekday(DateTime t) => weekdaysWide[t.weekday - 1];

  /// Initials as the framework wants them: Sunday first.
  List<String> get narrowWeekdays => [weekdayInitials.last, ...weekdayInitials.take(6)];

  /// Monday, in the framework's numbering (0 = Sunday).
  int get firstDayOfWeekIndex => 1;

  String _dayMonth(DateTime t) =>
      monthFirst ? '${month(t)} ${t.day}' : '${t.day}. ${month(t)}';

  /// `16. november` / `Nobyembre 16`
  String dayMonth(DateTime t) => _dayMonth(t);

  /// `måndag 16. november`
  String dayShort(DateTime t) => '${weekday(t)} ${_dayMonth(t)}';

  /// `måndag 16. november 2026`
  String dayLong(DateTime t) => '${dayShort(t)}${monthFirst ? ',' : ''} ${t.year}';

  /// `16. november 2026` / `Nobyembre 16, 2026`
  String date(DateTime t) => '${_dayMonth(t)}${monthFirst ? ',' : ''} ${t.year}';

  String monthYear(DateTime t) => '${month(t)} ${t.year}';

  /// 24-hour, always. No source gives these languages AM/PM markers, and
  /// `14:05` needs none.
  String time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// Grouped Western digits with this language's separators. The app shows
  /// 0123456789 in every language by an earlier decision, so only the
  /// separators change.
  String number(num value, {int decimals = 0}) {
    final fixed = value.abs().toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final whole = parts.first;
    final grouped = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(groupingSeparator);
      grouped.write(whole[i]);
    }
    final body = parts.length > 1 && decimals > 0
        ? '$grouped$decimalPoint${parts[1]}'
        : '$grouped';
    return value < 0 ? '-$body' : body;
  }

  /// A compact date as the date picker accepts it back: `2026-11-16`.
  /// ISO order is the one numeric order nobody has to guess at, and it is
  /// what [parseCompact] reads, so the picker round-trips.
  String compact(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  DateTime? parseCompact(String text) {
    final m = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(text.trim());
    if (m == null) return null;
    final y = int.parse(m.group(1)!), mo = int.parse(m.group(2)!), d = int.parse(m.group(3)!);
    if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
    final t = DateTime(y, mo, d);
    // DateTime rolls 31 February into March; a picker must refuse it.
    return t.month == mo && t.day == d ? t : null;
  }
}

/// Every table, by `intlLocale`. Keep in step with CUSTOM_DATE_LOCALES in
/// tool/l10n_common.py; a unit test fails when the two disagree.
const customDateData = <String, CustomDateData>{
  'nn': CustomDateData(
    intlLocale: 'nn',
    monthsWide: [
      'januar', 'februar', 'mars', 'april', 'mai', 'juni',
      'juli', 'august', 'september', 'oktober', 'november', 'desember',
    ],
    weekdaysWide: ['måndag', 'tysdag', 'onsdag', 'torsdag', 'fredag', 'laurdag', 'søndag'],
    weekdayInitials: ['M', 'T', 'O', 'T', 'F', 'L', 'S'],
    decimalPoint: ',',
    groupingSeparator: ' ',
  ),
  'ceb': CustomDateData(
    intlLocale: 'ceb',
    monthsWide: [
      'Enero', 'Pebrero', 'Marso', 'Abril', 'Mayo', 'Hunyo',
      'Hulyo', 'Agosto', 'Setyembre', 'Oktubre', 'Nobyembre', 'Disyembre',
    ],
    weekdaysWide: ['Lunes', 'Martes', 'Miyerkules', 'Huwebes', 'Biyernes', 'Sabado', 'Domingo'],
    weekdayInitials: ['L', 'M', 'M', 'H', 'B', 'S', 'D'],
    decimalPoint: '.',
    groupingSeparator: ',',
    monthFirst: true,
  ),
  'tg': CustomDateData(
    intlLocale: 'tg',
    monthsWide: [
      'январ', 'феврал', 'март', 'апрел', 'май', 'июн',
      'июл', 'август', 'сентябр', 'октябр', 'ноябр', 'декабр',
    ],
    // The calendar names as the content has them. Whether a weekday name
    // with a religious root may stand is a pending decision of Omran's
    // (DECISIONS #3); this table does not settle it either way.
    weekdaysWide: ['душанбе', 'сешанбе', 'чоршанбе', 'панҷшанбе', 'ҷумъа', 'шанбе', 'якшанбе'],
    weekdayInitials: ['Дш', 'Сш', 'Чш', 'Пш', 'Ҷм', 'Шн', 'Як'],
    decimalPoint: ',',
    groupingSeparator: '.',
  ),
  'pa_Arab_PK': CustomDateData(
    intlLocale: 'pa_Arab_PK',
    monthsWide: [
      'جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون',
      'جولائی', 'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر',
    ],
    weekdaysWide: ['سوموار', 'منگل', 'بدھ', 'جمعرات', 'جمعہ', 'ہفتہ', 'اتوار'],
    weekdayInitials: ['سوم', 'منگ', 'بدھ', 'جمعرات', 'جمعہ', 'ہفتہ', 'اتوار'],
    decimalPoint: '.',
    groupingSeparator: ',',
  ),
};

/// The table for [intlLocale], or null when `intl` formats it itself.
CustomDateData? customDatesFor(String intlLocale) => customDateData[intlLocale];
