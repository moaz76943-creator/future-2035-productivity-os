import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';

import 'custom_date_data.dart';
import 'fallback_localizations.dart';

/// Framework texts for the four languages the framework does not know.
///
/// nn, ceb and tg have no Material texts at all, so their date picker,
/// back tooltip and copy menu came out in English. Shahmukhi Punjabi is
/// worse: the framework does support `pa`, in Gurmukhi, so a right-to-left
/// Shahmukhi app opened a date picker its reader cannot read. This
/// delegate therefore answers before the framework is asked, and only for
/// these four (INTEGRATION_PLAN step 2).
///
/// It overrides what a person actually sees — the date and time pickers,
/// tooltips, the text-selection menu, and the common announcements — and
/// inherits the English implementation for the long tail nobody reaches
/// in this app (licence pages, data tables). Dates come from
/// custom_date_data.dart, so the picker and the rest of the app spell a
/// month the same way.
///
/// The words themselves reuse each language's reviewed ARB where it
/// already says the thing (cancel, close, back, search, copy, next month),
/// and otherwise follow that ARB's register and vocabulary. No language
/// was derived from a neighbour: Nynorsk is not Bokmål with the endings
/// changed, Cebuano is not Filipino, Tajik is not Persian in Cyrillic, and
/// Shahmukhi is not Urdu. Nothing here has had a native reviewer.
///
/// The member list below was checked against the locked material_ui
/// 1.11.1 source itself: `DefaultMaterialLocalizations` is a public class
/// with a const constructor, `timeOfDayFormat` is a method rather than a
/// getter, `parseCompactDate` takes a nullable string, and there is no
/// `formatDayOfMonth` or `invalidDateLabel` to override.
class AppMaterialLocalizationsDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const AppMaterialLocalizationsDelegate(this.inner);

  final LocalizationsDelegate<MaterialLocalizations> inner;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    final custom = frameworkTextsFor(locale);
    if (custom != null) return SynchronousFuture(custom);
    return inner.load(inner.isSupported(locale) ? locale : const Locale('en'));
  }

  @override
  bool shouldReload(covariant AppMaterialLocalizationsDelegate old) => false;
}

/// The custom texts for [locale], or null when the framework has its own.
///
/// Shahmukhi is matched by script, never by bare `pa`, so Gurmukhi keeps
/// the framework's real Punjabi texts.
MaterialLocalizations? frameworkTextsFor(Locale locale) {
  final key = directionKeyOf(locale);
  final texts = _texts[key] ?? (locale.scriptCode == null ? _texts[locale.languageCode] : null);
  return texts == null ? null : _CustomMaterialLocalizations(texts);
}

class _Texts {
  const _Texts({
    required this.dates,
    required this.ok,
    required this.cancel,
    required this.close,
    required this.back,
    required this.delete,
    required this.search,
    required this.copy,
    required this.cut,
    required this.paste,
    required this.selectAll,
    required this.save,
    required this.more,
    required this.menu,
    required this.drawer,
    required this.dialog,
    required this.dismiss,
    required this.selectDate,
    required this.enterDate,
    required this.dateLabel,
    required this.invalidDate,
    required this.dateOutOfRange,
    required this.currentDate,
    required this.nextMonth,
    required this.previousMonth,
    required this.selectTime,
    required this.enterTime,
    required this.hour,
    required this.minute,
    required this.continueLabel,
  });

  final CustomDateData dates;
  final String ok, cancel, close, back, delete, search, copy, cut, paste, selectAll;
  final String save, more, menu, drawer, dialog, dismiss;
  final String selectDate, enterDate, dateLabel, invalidDate, dateOutOfRange, currentDate;
  final String nextMonth, previousMonth, selectTime, enterTime, hour, minute, continueLabel;
}

final _texts = <String, _Texts>{
  'nn': _Texts(
    dates: customDateData['nn']!,
    ok: 'OK', cancel: 'Avbryt', close: 'Lukk', back: 'Tilbake', delete: 'Slett',
    search: 'Søk', copy: 'Kopier', cut: 'Klipp ut', paste: 'Lim inn', selectAll: 'Merk alt',
    save: 'Lagre', more: 'Fleire val', menu: 'Vis menyen', drawer: 'Navigasjonsmeny',
    dialog: 'Dialogboks', dismiss: 'Lukk',
    selectDate: 'Vel ein dato', enterDate: 'Skriv inn dato', dateLabel: 'Dato',
    invalidDate: 'Skriv datoen som 2026-11-16.', dateOutOfRange: 'Datoen er utanfor området.',
    currentDate: 'I dag', nextMonth: 'Neste månad', previousMonth: 'Førre månad',
    selectTime: 'Vel klokkeslett', enterTime: 'Skriv inn klokkeslett',
    hour: 'Time', minute: 'Minutt', continueLabel: 'Hald fram',
  ),
  'ceb': _Texts(
    dates: customDateData['ceb']!,
    ok: 'OK', cancel: 'Kanselaha', close: 'Sirad-i', back: 'Balik', delete: 'Papasa',
    search: 'Pangitaa', copy: 'Kopyaha', cut: 'Putla', paste: 'Idikit',
    selectAll: 'Pilia ang tanan',
    save: 'Tipigi', more: 'Dugang nga mga kapilian', menu: 'Ipakita ang menu',
    drawer: 'Menu sa nabigasyon', dialog: 'Dialog', dismiss: 'Sirad-i',
    selectDate: 'Pagpili og petsa', enterDate: 'Isulod ang petsa', dateLabel: 'Petsa',
    invalidDate: 'Isulat ang petsa sama sa 2026-11-16.',
    dateOutOfRange: 'Ang petsa gawas sa gitugot nga sakop.',
    currentDate: 'Karon', nextMonth: 'Sunod nga bulan', previousMonth: 'Nauna nga bulan',
    selectTime: 'Pagpili og oras', enterTime: 'Isulod ang oras',
    hour: 'Oras', minute: 'Minuto', continueLabel: 'Padayon',
  ),
  'tg': _Texts(
    dates: customDateData['tg']!,
    ok: 'Хуб', cancel: 'Бекор кардан', close: 'Пӯшидан', back: 'Бозгашт',
    delete: 'Нест кардан', search: 'Ҷустуҷӯ', copy: 'Нусха гирифтан', cut: 'Буридан',
    paste: 'Часпондан', selectAll: 'Ҳамаро интихоб кардан',
    save: 'Сабт кардан', more: 'Интихобҳои дигар', menu: 'Нишон додани меню',
    drawer: 'Менюи роҳнамоӣ', dialog: 'Равзана', dismiss: 'Пӯшидан',
    selectDate: 'Интихоби сана', enterDate: 'Санаро ворид кунед', dateLabel: 'Сана',
    invalidDate: 'Санаро чунин нависед: 2026-11-16.',
    dateOutOfRange: 'Сана берун аз фосилаи иҷозатдодашуда аст.',
    currentDate: 'Имрӯз', nextMonth: 'Моҳи навбатӣ', previousMonth: 'Моҳи пешина',
    selectTime: 'Интихоби вақт', enterTime: 'Вақтро ворид кунед',
    hour: 'Соат', minute: 'Дақиқа', continueLabel: 'Давом додан',
  ),
  'pa-Arab': _Texts(
    dates: customDateData['pa_Arab_PK']!,
    ok: 'ٹھیک اے', cancel: 'منسوخ کرو', close: 'بند کرو', back: 'واپس', delete: 'مٹاؤ',
    search: 'لبھو', copy: 'نقل کرو', cut: 'کٹو', paste: 'چپکاؤ', selectAll: 'سارا چنو',
    save: 'محفوظ کرو', more: 'ہور چناؤ', menu: 'مینیو وکھاؤ', drawer: 'رہنمائی مینیو',
    dialog: 'ونڈو', dismiss: 'بند کرو',
    selectDate: 'تاریخ چنو', enterDate: 'تاریخ لکھو', dateLabel: 'تاریخ',
    invalidDate: 'تاریخ اینج لکھو: 2026-11-16۔',
    dateOutOfRange: 'تاریخ دتی حد توں باہر اے۔',
    currentDate: 'اج', nextMonth: 'اگلا مہینہ', previousMonth: 'پچھلا مہینہ',
    selectTime: 'ویلا چنو', enterTime: 'ویلا لکھو',
    hour: 'گھنٹہ', minute: 'منٹ', continueLabel: 'جاری رکھو',
  ),
};

class _CustomMaterialLocalizations extends DefaultMaterialLocalizations {
  const _CustomMaterialLocalizations(this.t);

  final _Texts t;

  CustomDateData get _d => t.dates;

  @override
  String get okButtonLabel => t.ok;
  @override
  String get cancelButtonLabel => t.cancel;
  @override
  String get closeButtonLabel => t.close;
  @override
  String get closeButtonTooltip => t.close;
  @override
  String get backButtonTooltip => t.back;
  @override
  String get deleteButtonTooltip => t.delete;
  @override
  String get searchFieldLabel => t.search;
  @override
  String get copyButtonLabel => t.copy;
  @override
  String get cutButtonLabel => t.cut;
  @override
  String get pasteButtonLabel => t.paste;
  @override
  String get selectAllButtonLabel => t.selectAll;
  @override
  String get saveButtonLabel => t.save;
  @override
  String get continueButtonLabel => t.continueLabel;
  @override
  String get moreButtonTooltip => t.more;
  @override
  String get showMenuTooltip => t.menu;
  @override
  String get openAppDrawerTooltip => t.drawer;
  @override
  String get drawerLabel => t.drawer;
  @override
  String get dialogLabel => t.dialog;
  @override
  String get modalBarrierDismissLabel => t.dismiss;
  @override
  String get datePickerHelpText => t.selectDate;
  @override
  String get dateInputLabel => t.dateLabel;
  @override
  String get dateOutOfRangeLabel => t.dateOutOfRange;
  @override
  String get invalidDateFormatLabel => t.invalidDate;
  @override
  String get invalidDateRangeLabel => t.dateOutOfRange;
  @override
  String get dateHelpText => '2026-11-16';
  // The picker switches between its calendar and its text field with these
  // labels. They reuse the select/enter wording above rather than leaving
  // the inherited English buttons in an otherwise translated picker.
  @override
  String get calendarModeButtonLabel => t.selectDate;
  @override
  String get inputDateModeButtonLabel => t.enterDate;
  @override
  String get dateRangePickerHelpText => t.selectDate;
  @override
  String get selectYearSemanticsLabel => t.selectDate;
  @override
  String get selectedDateLabel => t.dateLabel;
  @override
  String get unspecifiedDate => t.dateLabel;
  @override
  String get unspecifiedDateRange => t.dateLabel;
  @override
  String get dateRangeStartLabel => t.dateLabel;
  @override
  String get dateRangeEndLabel => t.dateLabel;
  @override
  String get dialModeButtonLabel => t.selectTime;
  @override
  String get inputTimeModeButtonLabel => t.enterTime;
  @override
  String get invalidTimeLabel => '${t.enterTime}: 14:05';
  @override
  String get timePickerHourModeAnnouncement => t.hour;
  @override
  String get timePickerMinuteModeAnnouncement => t.minute;
  @override
  String get currentDateLabel => t.currentDate;
  @override
  String get nextMonthTooltip => t.nextMonth;
  @override
  String get previousMonthTooltip => t.previousMonth;
  @override
  String get timePickerDialHelpText => t.selectTime;
  @override
  String get timePickerInputHelpText => t.enterTime;
  @override
  String get timePickerHourLabel => t.hour;
  @override
  String get timePickerMinuteLabel => t.minute;

  /// No source gives these languages AM/PM markers, and the picker is
  /// 24-hour here, so the abbreviations stay empty rather than invented.
  @override
  String get anteMeridiemAbbreviation => '';
  @override
  String get postMeridiemAbbreviation => '';
  @override
  TimeOfDayFormat timeOfDayFormat({bool alwaysUse24HourFormat = false}) =>
      TimeOfDayFormat.HH_colon_mm;

  @override
  int get firstDayOfWeekIndex => _d.firstDayOfWeekIndex;
  @override
  List<String> get narrowWeekdays => _d.narrowWeekdays;

  @override
  String formatYear(DateTime date) => '${date.year}';
  @override
  String formatDecimal(int number) => _d.number(number);
  @override
  String formatMediumDate(DateTime date) => _d.dayShort(date);
  @override
  String formatFullDate(DateTime date) => _d.dayLong(date);
  @override
  String formatMonthYear(DateTime date) => _d.monthYear(date);
  // formatCompactDate is the one the picker puts in its text field, so it
  // must be the format parseCompactDate reads back. Overriding only
  // formatShortDate left the inherited US mm/dd/yyyy in the field, which
  // the custom parser then refused.
  @override
  String formatCompactDate(DateTime date) => _d.compact(date);
  @override
  String get dateSeparator => '-';
  @override
  String formatShortDate(DateTime date) => _d.compact(date);
  @override
  String formatShortMonthDay(DateTime date) => _d.dayMonth(date);

  @override
  String formatTimeOfDay(TimeOfDay timeOfDay, {bool alwaysUse24HourFormat = false}) =>
      '${timeOfDay.hour.toString().padLeft(2, '0')}:'
      '${timeOfDay.minute.toString().padLeft(2, '0')}';

  @override
  DateTime? parseCompactDate(String? inputString) =>
      inputString == null ? null : _d.parseCompact(inputString);
}
