// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Armenian (`hy`).
class AppLocalizationsHy extends AppLocalizations {
  AppLocalizationsHy([String locale = 'hy']) : super(locale);

  @override
  String get appName => 'Deep Focus';

  @override
  String get navHome => 'Գլխավոր';

  @override
  String get navTasks => 'Առաջադրանքներ';

  @override
  String get navFocus => 'Կենտրոնացում';

  @override
  String get navSpaces => 'Բաժիններ';

  @override
  String get moduleProjects => 'Նախագծեր';

  @override
  String get moduleNotes => 'Նշումներ';

  @override
  String get moduleFlashcards => 'Ֆլեշքարտեր';

  @override
  String get moduleGoals => 'Նպատակներ';

  @override
  String get moduleHabits => 'Սովորություններ';

  @override
  String get moduleAnalytics => 'Վերլուծություն';

  @override
  String get moduleSearch => 'Որոնում';

  @override
  String get moduleAssistant => 'Օգնական';

  @override
  String get moduleSettings => 'Կարգավորումներ';

  @override
  String get moduleTrash => 'Աղբարկղ';

  @override
  String get actionSave => 'Պահել';

  @override
  String get actionCancel => 'Չեղարկել';

  @override
  String get actionDelete => 'Ջնջել';

  @override
  String get actionEdit => 'Խմբագրել';

  @override
  String get actionDone => 'Պատրաստ է';

  @override
  String get actionAdd => 'Ավելացնել';

  @override
  String get actionCreate => 'Ստեղծել';

  @override
  String get actionClose => 'Փակել';

  @override
  String get actionBack => 'Հետ';

  @override
  String get actionUndo => 'Հետանել';

  @override
  String get actionRestore => 'Վերականգնել';

  @override
  String get actionRetry => 'Կրկին փորձել';

  @override
  String get actionContinue => 'Շարունակել';

  @override
  String get actionSkip => 'Բաց թողնել';

  @override
  String get actionArchive => 'Արխիվացնել';

  @override
  String get actionUnarchive => 'Հանել արխիվից';

  @override
  String get actionPin => 'Ամրացնել';

  @override
  String get actionUnpin => 'Ապամրացնել';

  @override
  String get actionMore => 'Այլ ընտրանքներ';

  @override
  String get actionClear => 'Մաքրել';

  @override
  String get actionSearch => 'Որոնել';

  @override
  String get actionSort => 'Դասավորել';

  @override
  String get actionShare => 'Կիսվել';

  @override
  String get actionImport => 'Ներմուծել';

  @override
  String get actionExport => 'Արտահանել';

  @override
  String get actionPause => 'Դադարեցնել';

  @override
  String get actionResume => 'Շարունակել';

  @override
  String get actionStart => 'Սկսել';

  @override
  String get actionStop => 'Կանգնեցնել';

  @override
  String get actionComplete => 'Ավարտել';

  @override
  String get actionDeleteForever => 'Ջնջել ընդմիշտ';

  @override
  String get actionEmptyTrash => 'Դատարկել աղբարկղը';

  @override
  String get actionUnlink => 'Անջատել կապը';

  @override
  String get actionCustomize => 'Հարմարեցնել';

  @override
  String get actionPreview => 'Նախադիտում';

  @override
  String get actionLog => 'Գրանցել առաջընթացը';

  @override
  String get stateLoading => 'Բեռնվում է…';

  @override
  String get stateSaving => 'Պահվում է…';

  @override
  String get stateSaved => 'Պահված է';

  @override
  String get stateUnsaved => 'Չպահված փոփոխություններ';

  @override
  String get errorGenericTitle => 'Ինչ-որ բան սխալ գնաց';

  @override
  String get errorGenericMessage => 'Ձեր տվյալներն անվտանգ են։ Խնդրում ենք կրկին փորձել։';

  @override
  String get errorLoadFailed => 'Այս բովանդակությունը չհաջողվեց բեռնել։';

  @override
  String get errorSaveFailed => 'Չհաջողվեց պահել։ Ձեր փոփոխությունները դեռ այստեղ են։';

  @override
  String get validationRequired => 'Այս դաշտը պարտադիր է';

  @override
  String get validationTitleRequired => 'Մուտքագրեք վերնագիր';

  @override
  String get validationNameRequired => 'Մուտքագրեք անուն';

  @override
  String get validationTooLong => 'Սա չափազանց երկար է';

  @override
  String get validationEndBeforeStart => 'Ավարտը պետք է լինի սկզբից հետո';

  @override
  String get validationStartAfterDue => 'Մեկնարկի ամսաթիվը պետք է լինի վերջնաժամկետից առաջ';

  @override
  String get validationPositiveNumber => 'Մուտքագրեք զրոյից մեծ թիվ';

  @override
  String get validationDependencyCycle => 'Սա շրջանաձև կախվածություն կստեղծի';

  @override
  String get validationInvalidRepeat => 'Կրկնության այս կանոնն անվավեր է';

  @override
  String get deletedItem => 'Տեղափոխվեց աղբարկղ';

  @override
  String get untitled => 'Անանուն';

  @override
  String get noProject => 'Առանց նախագծի';

  @override
  String get greetingMorning => 'Բարի լույս';

  @override
  String get greetingAfternoon => 'Բարի օր';

  @override
  String get greetingEvening => 'Բարի երեկո';

  @override
  String get dashFocusToday => 'Այսօրվա կենտրոնացումը';

  @override
  String dashFocusOfTarget(String done, String target) {
    return '$done / $target';
  }

  @override
  String get dashStartFocus => 'Սկսել կենտրոնացումը';

  @override
  String get dashFocusRunning => 'Սեանսն ընթացքում է';

  @override
  String get dashTodayTasks => 'Այսօրվա ժամկետով';

  @override
  String get dashAgenda => 'Օրակարգ';

  @override
  String get dashHabits => 'Այսօրվա սովորությունները';

  @override
  String get dashGoals => 'Նպատակներ';

  @override
  String get dashReview => 'Կրկնություն';

  @override
  String get dashRecentNotes => 'Վերջին նշումները';

  @override
  String get dashInsight => 'Առաջարկ';

  @override
  String get dashSeeAll => 'Տեսնել բոլորը';

  @override
  String dashCardsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count քարտ կրկնելու',
      one: '$count քարտ կրկնելու',
      zero: 'Կրկնելու քարտեր չկան',
    );
    return '$_temp0';
  }

  @override
  String get dashReviewNow => 'Կրկնել հիմա';

  @override
  String get dashCustomizeTitle => 'Վահանակի բաժիններ';

  @override
  String get dashCustomizeHint => 'Ընտրեք, թե ինչ երևա գլխավոր էկրանին։';

  @override
  String get dashSectionFocus => 'Կենտրոնացում';

  @override
  String get dashSectionToday => 'Այսօրվա ժամկետով առաջադրանքներ';

  @override
  String get dashSectionAgenda => 'Օրակարգ';

  @override
  String get dashSectionHabits => 'Սովորություններ';

  @override
  String get dashSectionGoals => 'Նպատակներ';

  @override
  String get dashSectionReview => 'Քարտերի կրկնություն';

  @override
  String get dashSectionNotes => 'Վերջին նշումները';

  @override
  String get dashSectionInsight => 'Առաջարկներ';

  @override
  String get quickAddTask => 'Նոր առաջադրանք';

  @override
  String get quickAddNote => 'Նոր նշում';

  @override
  String get quickAddEvent => 'Նոր իրադարձություն';

  @override
  String get quickStartFocus => 'Կենտրոնացում';

  @override
  String insightOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ունեք $count ժամկետանց առաջադրանք։ Սկսեք ամենակարևորից։',
      one: 'Ունեք 1 ժամկետանց առաջադրանք։ Վերապլանավորեք կամ ավարտեք այն նախ։',
    );
    return '$_temp0';
  }

  @override
  String insightFocusGap(int minutes) {
    return 'Ձեր օրական կենտրոնացման նպատակին մնացել է $minutes րոպե։';
  }

  @override
  String get insightCardsDue => 'Կրկնեք ժամկետը եկած քարտերը հիմա, քանի դեռ թարմ են։';

  @override
  String get insightAllClear =>
      'Ամեն ինչ ընթանում է ըստ պլանի։ Պլանավորեք վաղը կամ գիտակցված ընդմիջում արեք։';

  @override
  String insightHabitStreak(String habit) {
    return 'Պահպանեք հաջորդականությունը. «$habit»-ն այսօր դեռ կատարված չէ։';
  }

  @override
  String get focusTitle => 'Կենտրոնացում';

  @override
  String get focusModePomodoro => 'Պոմոդորո';

  @override
  String get focusModeCountdown => 'Ժամաչափ';

  @override
  String get focusModeCountUp => 'Վայրկյանաչափ';

  @override
  String get focusModeOpen => 'Ազատ';

  @override
  String get focusPhaseWork => 'Կենտրոնացում';

  @override
  String get focusPhaseShortBreak => 'Կարճ ընդմիջում';

  @override
  String get focusPhaseLongBreak => 'Երկար ընդմիջում';

  @override
  String get focusReady => 'Պատրաստ է, երբ դուք պատրաստ լինեք';

  @override
  String get focusPaused => 'Դադարեցված';

  @override
  String get focusRunning => 'Կենտրոնացման մեջ';

  @override
  String get focusDuration => 'Տևողություն';

  @override
  String get focusLinkTask => 'Կապել առաջադրանք';

  @override
  String get focusLinkedTask => 'Աշխատում եմ';

  @override
  String get focusNoTask => 'Առաջադրանք կապված չէ';

  @override
  String focusCycle(int current, int total) {
    return 'Ցիկլ $current / $total';
  }

  @override
  String get focusStartBreak => 'Սկսել ընդմիջումը';

  @override
  String get focusStartNext => 'Սկսել հաջորդ կենտրոնացումը';

  @override
  String get focusSessionComplete => 'Սեանսն ավարտվեց';

  @override
  String get focusSessionStopped => 'Սեանսը պահվեց';

  @override
  String focusSessionSummary(String duration) {
    return 'Դուք կենտրոնացած էիք $duration։';
  }

  @override
  String get focusAddNote => 'Ավելացնել նշում այս սեանսի մասին';

  @override
  String get focusHistory => 'Պատմություն';

  @override
  String get focusNoHistory => 'Ավարտված սեանսներն այստեղ կհայտնվեն';

  @override
  String get focusOutcomeCompleted => 'Ավարտված';

  @override
  String get focusOutcomeInterrupted => 'Վաղաժամ կանգնեցված';

  @override
  String get focusRecovered => 'Ձեր սեանսը շարունակվեց, մինչ հավելվածը փակ էր։';

  @override
  String get focusCompletedWhileAway => 'Սեանսն ավարտվեց, մինչ հավելվածը փակ էր, և պահվել է։';

  @override
  String get focusNotificationsOff =>
      'Ծանուցումներն անջատված են։ Սեանսի ավարտին ծանուցում չեք ստանա։';

  @override
  String get focusBatteryHint =>
      'Որոշ սարքեր ֆոնում դադարեցնում են հավելվածները։ Ժամաչափը ճշգրիտ է մնում, բայց ծանուցումները կարող են ուշանալ։ Հուսալի ծանուցումների համար թույլատրեք մարտկոցի անսահմանափակ օգտագործում։';

  @override
  String get focusOpenSettings => 'Բացել կարգավորումները';

  @override
  String get focusStopConfirmTitle => 'Դադարեցնե՞լ այս սեանսը։';

  @override
  String get focusStopConfirmMessage => 'Մինչ այժմ կենտրոնացած ժամանակը կպահվի։';

  @override
  String get focusDiscard => 'Չեղարկել';

  @override
  String focusMinutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes րոպե',
      one: '$minutes րոպե',
    );
    return '$_temp0';
  }

  @override
  String focusTimerSemantics(String phase, String time) {
    return '$phase, մնաց $time';
  }

  @override
  String focusTimerSemanticsElapsed(String phase, String time) {
    return '$phase, անցավ $time';
  }

  @override
  String get focusDeleteSession => 'Ջնջել սեանսը';

  @override
  String get tasksTitle => 'Առաջադրանքներ';

  @override
  String get tasksViewToday => 'Այսօր';

  @override
  String get tasksViewUpcoming => 'Առաջիկա';

  @override
  String get tasksViewAll => 'Բոլորը';

  @override
  String get tasksViewOverdue => 'Ժամկետանց';

  @override
  String get tasksViewCompleted => 'Ավարտված';

  @override
  String get tasksQuickAddHint => 'Ավելացնել առաջադրանք…';

  @override
  String get tasksEmptyTitle => 'Ամեն ինչ արված է';

  @override
  String get tasksEmptyMessage => 'Ավելացրեք առաջադրանք՝ ձեր օրը կազմակերպելու համար։';

  @override
  String get tasksEmptyCompleted => 'Ավարտված առաջադրանքներն այստեղ կհայտնվեն։';

  @override
  String get taskNew => 'Նոր առաջադրանք';

  @override
  String get taskEdit => 'Խմբագրել առաջադրանքը';

  @override
  String get taskTitleLabel => 'Վերնագիր';

  @override
  String get taskTitleHint => 'Ի՞նչ է պետք անել';

  @override
  String get taskDescriptionLabel => 'Նկարագրություն';

  @override
  String get taskNotesLabel => 'Նշումներ';

  @override
  String get taskPriority => 'Առաջնահերթություն';

  @override
  String get priorityNone => 'Չկա';

  @override
  String get priorityLow => 'Ցածր';

  @override
  String get priorityMedium => 'Միջին';

  @override
  String get priorityHigh => 'Բարձր';

  @override
  String get priorityUrgent => 'Շտապ';

  @override
  String get taskDueDate => 'Վերջնաժամկետ';

  @override
  String get taskStartDate => 'Մեկնարկի ամսաթիվ';

  @override
  String get taskReminder => 'Հիշեցում';

  @override
  String get taskRepeat => 'Կրկնել';

  @override
  String get taskProject => 'Նախագիծ';

  @override
  String get taskCategory => 'Կատեգորիա';

  @override
  String get taskCategoryHint => 'օր. Աշխատանք, Տուն, Ուսում';

  @override
  String get taskEstimateMinutes => 'Գնահատում (րոպե)';

  @override
  String get taskTracked => 'Գրանցված կենտրոնացում';

  @override
  String get taskLabels => 'Պիտակներ';

  @override
  String get taskAddLabel => 'Նոր պիտակ';

  @override
  String get taskChecklist => 'Ստուգաթերթ';

  @override
  String get taskAddChecklistItem => 'Ավելացնել կետ';

  @override
  String get taskSubtasks => 'Ենթաառաջադրանքներ';

  @override
  String get taskAddSubtask => 'Ավելացնել ենթաառաջադրանք';

  @override
  String get taskDependencies => 'Արգելափակված է';

  @override
  String get taskAddDependency => 'Ավելացնել արգելափակող առաջադրանք';

  @override
  String get taskLinkedNotes => 'Կապված նշումներ';

  @override
  String get taskSetTime => 'Սահմանել ժամը';

  @override
  String get taskNoDate => 'Առանց ամսաթվի';

  @override
  String get taskCompleted => 'Առաջադրանքն ավարտվեց';

  @override
  String get taskNextOccurrence => 'Ստեղծվեց հաջորդ կրկնությունը';

  @override
  String taskSubtaskProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String taskOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ժամկետանց $days օր',
      one: 'Ժամկետանց $days օր',
    );
    return '$_temp0';
  }

  @override
  String taskCheckboxSemantics(String title) {
    return 'Նշել «$title»-ը որպես արված';
  }

  @override
  String taskCheckboxSemanticsDone(String title) {
    return 'Նշել «$title»-ը որպես չարված';
  }

  @override
  String get sortSmart => 'Խելացի';

  @override
  String get sortDueDate => 'Վերջնաժամկետ';

  @override
  String get sortPriority => 'Առաջնահերթություն';

  @override
  String get sortCreated => 'Նորագույն';

  @override
  String get sortTitle => 'Վերնագիր';

  @override
  String get filterAllProjects => 'Բոլոր նախագծերը';

  @override
  String get filterAnyPriority => 'Ցանկացած առաջնահերթություն';

  @override
  String get filterTitle => 'Զտել և դասավորել';

  @override
  String get dateToday => 'Այսօր';

  @override
  String get dateTomorrow => 'Վաղը';

  @override
  String get dateYesterday => 'Երեկ';

  @override
  String get repeatNever => 'Չի կրկնվում';

  @override
  String get repeatDaily => 'Ամեն օր';

  @override
  String get repeatWeekdays => 'Ամեն աշխատանքային օր';

  @override
  String get repeatWeekly => 'Ամեն շաբաթ';

  @override
  String get repeatMonthly => 'Ամեն ամիս';

  @override
  String get repeatYearly => 'Ամեն տարի';

  @override
  String get repeatCustom => 'Հատուկ';

  @override
  String get repeatEvery => 'Կրկնել ամեն';

  @override
  String get repeatOnDays => 'Օրերին';

  @override
  String repeatUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'օր', one: 'օր');
    return '$_temp0';
  }

  @override
  String repeatUnitWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'շաբաթ', one: 'շաբաթ');
    return '$_temp0';
  }

  @override
  String repeatUnitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'ամիս', one: 'ամիս');
    return '$_temp0';
  }

  @override
  String repeatUnitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'տարի', one: 'տարի');
    return '$_temp0';
  }

  @override
  String repeatEndsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count անգամից',
      one: '$count անգամից',
    );
    return 'Ավարտվում է $_temp0 հետո';
  }

  @override
  String get repeatEndsNever => 'Երբեք չի ավարտվում';

  @override
  String get reminderAtTime => 'Իրադարձության պահին';

  @override
  String reminderMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes րոպե առաջ',
      one: '$minutes րոպե առաջ',
    );
    return '$_temp0';
  }

  @override
  String reminderHoursBefore(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ժամ առաջ',
      one: '$hours ժամ առաջ',
    );
    return '$_temp0';
  }

  @override
  String get reminderDayBefore => '1 օր առաջ';

  @override
  String get projectsTitle => 'Նախագծեր';

  @override
  String get projectsEmptyTitle => 'Դեռ նախագծեր չկան';

  @override
  String get projectsEmptyMessage =>
      'Խմբավորեք կապված առաջադրանքները, նշումները և կենտրոնացման ժամանակը։';

  @override
  String get projectNew => 'Նոր նախագիծ';

  @override
  String get projectEdit => 'Խմբագրել նախագիծը';

  @override
  String get projectName => 'Անուն';

  @override
  String get projectDescription => 'Նկարագրություն';

  @override
  String get projectGoal => 'Նպատակ';

  @override
  String get projectDeadline => 'Վերջնաժամկետ';

  @override
  String get projectColor => 'Գույն';

  @override
  String get projectIcon => 'Պատկերակ';

  @override
  String get projectProgress => 'Առաջընթաց';

  @override
  String projectTasksDone(int done, int total) {
    return '$total առաջադրանքից $done-ն արված է';
  }

  @override
  String get projectFocusTime => 'Կենտրոնացման ժամանակ';

  @override
  String get projectArchived => 'Արխիվացված նախագծեր';

  @override
  String get projectShowArchived => 'Ցույց տալ արխիվացվածները';

  @override
  String projectDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Մնաց $days օր',
      one: 'Մնաց $days օր',
      zero: 'Ժամկետն այսօր է',
    );
    return '$_temp0';
  }

  @override
  String get projectOverdue => 'Ժամկետն անցել է';

  @override
  String get calendarTitle => 'Օրացույց';

  @override
  String get calendarMonth => 'Ամիս';

  @override
  String get calendarWeek => 'Շաբաթ';

  @override
  String get calendarDay => 'Օր';

  @override
  String get calendarToday => 'Այսօր';

  @override
  String get calendarPrevious => 'Նախորդ';

  @override
  String get calendarNext => 'Հաջորդ';

  @override
  String get calendarNoEvents => 'Ոչինչ պլանավորված չէ';

  @override
  String get calendarAllDay => 'Ամբողջ օրը';

  @override
  String get eventNew => 'Նոր իրադարձություն';

  @override
  String get eventEdit => 'Խմբագրել իրադարձությունը';

  @override
  String get eventTitleHint => 'Իրադարձության անվանում';

  @override
  String get eventStarts => 'Սկսվում է';

  @override
  String get eventEnds => 'Ավարտվում է';

  @override
  String get eventKind => 'Տեսակ';

  @override
  String get eventKindEvent => 'Իրադարձություն';

  @override
  String get eventKindTimeBlock => 'Ժամային բլոկ';

  @override
  String get eventKindFocus => 'Կենտրոնացման սեանս';

  @override
  String get eventKindGoal => 'Անձնական նպատակ';

  @override
  String get eventDescription => 'Մանրամասներ';

  @override
  String eventConflict(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Համընկնում է $count իրադարձության հետ',
      one: 'Համընկնում է $count իրադարձության հետ',
    );
    return '$_temp0';
  }

  @override
  String get eventConflictsToday => 'Այս օրվա պլանավորման բախումներ';

  @override
  String get calendarTaskDue => 'Առաջադրանքի ժամկետ';

  @override
  String get calendarDragHint => 'Երկար սեղմեք և քաշեք իրադարձությունը՝ ժամը փոխելու համար';

  @override
  String get calendarRescheduled => 'Իրադարձությունը տեղափոխվեց';

  @override
  String get calendarScheduleTask => 'Պլանավորել որպես ժամային բլոկ';

  @override
  String get notesTitle => 'Նշումներ';

  @override
  String get notesViewAll => 'Բոլորը';

  @override
  String get notesViewPinned => 'Ամրացված';

  @override
  String get notesViewFavorites => 'Ընտրյալներ';

  @override
  String get notesViewArchived => 'Արխիվացված';

  @override
  String get notesTags => 'Պիտակներ';

  @override
  String get notesNewNotebook => 'Նոր տետր';

  @override
  String get notesNoNotebook => 'Առանց տետրի';

  @override
  String get notesEmptyTitle => 'Սկսեք գրել';

  @override
  String get notesEmptyMessage => 'Գրանցեք գաղափարներ, հանդիպումների նշումներ և գիտելիքներ։';

  @override
  String get noteTitleHint => 'Վերնագիր';

  @override
  String get noteBodyHint => 'Սկսեք գրել…';

  @override
  String get noteFavorite => 'Ընտրյալ';

  @override
  String get noteUnfavorite => 'Հեռացնել ընտրյալներից';

  @override
  String get noteMoveTo => 'Տեղափոխել տետր';

  @override
  String get noteBacklinks => 'Հղված է այստեղից';

  @override
  String get noteLinkedTasks => 'Կապված առաջադրանքներ';

  @override
  String get noteLinkTask => 'Կապել առաջադրանք';

  @override
  String get noteLinkProject => 'Նախագիծ';

  @override
  String get noteFormatHeading => 'Վերնագիր';

  @override
  String get noteFormatBold => 'Թավ';

  @override
  String get noteFormatItalic => 'Շեղ';

  @override
  String get noteFormatList => 'Կետավոր ցանկ';

  @override
  String get noteFormatChecklist => 'Ստուգաթերթ';

  @override
  String get noteFormatLink => 'Հղում';

  @override
  String noteEdited(String time) {
    return 'Խմբագրված է $time';
  }

  @override
  String noteWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count բառ',
      one: '$count բառ',
    );
    return '$_temp0';
  }

  @override
  String get flashTitle => 'Քարտեր';

  @override
  String get flashEmptyTitle => 'Ստեղծեք ձեր առաջին կապուկը';

  @override
  String get flashEmptyMessage =>
      'Ընդմիջումներով կրկնությունը ցույց է տալիս յուրաքանչյուր քարտ հենց մոռանալուց առաջ։';

  @override
  String get deckNew => 'Նոր կապուկ';

  @override
  String get deckEdit => 'Խմբագրել կապուկը';

  @override
  String get deckName => 'Կապուկի անուն';

  @override
  String get deckDescription => 'Նկարագրություն';

  @override
  String get deckDailyNew => 'Նոր քարտեր օրական';

  @override
  String get deckDailyReview => 'Օրական կրկնության նպատակ';

  @override
  String deckCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count քարտ',
      one: '$count քարտ',
      zero: 'Քարտեր չկան',
    );
    return '$_temp0';
  }

  @override
  String get deckDue => 'Կրկնելի';

  @override
  String get deckNewCards => 'Նոր';

  @override
  String get deckMature => 'Հասուն';

  @override
  String get deckStudy => 'Սովորել';

  @override
  String get deckNothingDue => 'Այժմ կրկնելու բան չկա։ Վերադարձեք ավելի ուշ։';

  @override
  String get deckEmptyCards => 'Ավելացրեք քարտեր՝ սովորելը սկսելու համար։';

  @override
  String get cardNew => 'Նոր քարտ';

  @override
  String get cardEdit => 'Խմբագրել քարտը';

  @override
  String get cardFront => 'Առջևի կողմ';

  @override
  String get cardBack => 'Հետևի կողմ';

  @override
  String get cardFrontHint => 'Հարց կամ տերմին';

  @override
  String get cardBackHint => 'Պատասխան կամ սահմանում';

  @override
  String get cardTags => 'Պիտակներ';

  @override
  String get cardAddAnother => 'Պահել և ավելացնել ևս մեկը';

  @override
  String get reviewShowAnswer => 'Ցույց տալ պատասխանը';

  @override
  String get reviewAgain => 'Կրկին';

  @override
  String get reviewHard => 'Դժվար';

  @override
  String get reviewGood => 'Լավ';

  @override
  String get reviewEasy => 'Հեշտ';

  @override
  String reviewProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get reviewFinishedTitle => 'Սեանսն ավարտվեց';

  @override
  String reviewFinishedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Դուք կրկնեցիք $count քարտ։',
      one: 'Դուք կրկնեցիք $count քարտ։',
    );
    return '$_temp0';
  }

  @override
  String get reviewTapToFlip => 'Հպեք՝ պատասխանը տեսնելու համար';

  @override
  String get importCardsTitle => 'Ներմուծել քարտեր';

  @override
  String get importCardsHint =>
      'Տեղադրեք մեկ քարտ յուրաքանչյուր տողում (առջևն ու հետևը բաժանված ներդիրով կամ կետ-ստորակետով), կամ ընտրեք ֆայլ՝ Excel (.xlsx), CSV, Anki կապուկ (.apkg) կամ արտահանված կապուկ։';

  @override
  String importCardsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ներմուծվեց $count քարտ',
      one: 'Ներմուծվեց $count քարտ',
      zero: 'Քարտեր չներմուծվեցին',
    );
    return '$_temp0';
  }

  @override
  String get importFailed => 'Այս բովանդակությունը չհաջողվեց ներմուծել։';

  @override
  String get exportCopied => 'Կապուկն արտահանվեց';

  @override
  String intervalMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ր',
      one: '$count ր',
    );
    return '$_temp0';
  }

  @override
  String intervalDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count օր',
      one: '$count օր',
    );
    return '$_temp0';
  }

  @override
  String get goalsTitle => 'Նպատակներ';

  @override
  String get goalsEmptyTitle => 'Ձգտեք ինչ-որ բանի';

  @override
  String get goalsEmptyMessage =>
      'Սահմանեք օրական, շաբաթական, ամսական կամ երկարաժամկետ նպատակներ և հետևեք իրական առաջընթացին։';

  @override
  String get goalNew => 'Նոր նպատակ';

  @override
  String get goalEdit => 'Խմբագրել նպատակը';

  @override
  String get goalTitleHint => 'Ինչի՞ եք ցանկանում հասնել։';

  @override
  String get goalPeriod => 'Ժամանակաշրջան';

  @override
  String get goalPeriodDaily => 'Օրական';

  @override
  String get goalPeriodWeekly => 'Շաբաթական';

  @override
  String get goalPeriodMonthly => 'Ամսական';

  @override
  String get goalPeriodLongTerm => 'Երկարաժամկետ';

  @override
  String get goalTarget => 'Թիրախ';

  @override
  String get goalUnit => 'Միավոր';

  @override
  String get goalUnitHint => 'օր. էջ, կմ, ժամ';

  @override
  String get goalStatusActive => 'Ակտիվ';

  @override
  String get goalStatusPaused => 'Դադարեցված';

  @override
  String get goalStatusAchieved => 'Իրականացված';

  @override
  String get goalPause => 'Դադարեցնել նպատակը';

  @override
  String get goalResume => 'Վերսկսել նպատակը';

  @override
  String get goalMarkAchieved => 'Նշել որպես իրականացված';

  @override
  String goalProgressOf(String current, String target) {
    return '$current / $target';
  }

  @override
  String get goalLogAmount => 'Քանակ';

  @override
  String get goalLogNote => 'Նշում (ըստ ցանկության)';

  @override
  String get goalHistory => 'Պատմություն';

  @override
  String get goalNoHistory => 'Գրանցված առաջընթացն այստեղ կերևա';

  @override
  String get goalLinkedTasks => 'Կապված առաջադրանքներ';

  @override
  String get goalLinkedTasksHint =>
      'Յուրաքանչյուր ավարտված կապված առաջադրանք այս նպատակի համար հաշվվում է որպես 1։';

  @override
  String get goalThisPeriod => 'Այս ժամանակաշրջանը';

  @override
  String get habitsTitle => 'Սովորություններ';

  @override
  String get habitsEmptyTitle => 'Փոքր քայլեր ամեն օր';

  @override
  String get habitsEmptyMessage => 'Ստեղծեք սովորություն և նշեք այն, երբ կատարեք։';

  @override
  String get habitNew => 'Նոր սովորություն';

  @override
  String get habitEdit => 'Խմբագրել սովորությունը';

  @override
  String get habitNameHint => 'օր. Կարդալ 20 էջ';

  @override
  String get habitDays => 'Ժամանակացույց';

  @override
  String get habitEveryDay => 'Ամեն օր';

  @override
  String get habitTargetPerDay => 'Օրական քանի անգամ';

  @override
  String get habitReminder => 'Ամենօրյա հիշեցում';

  @override
  String habitStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-օրյա շարք',
      one: '$count-օրյա շարք',
      zero: 'Շարք չկա',
    );
    return '$_temp0';
  }

  @override
  String get habitBestStreak => 'Լավագույն շարք';

  @override
  String get habitCurrentStreak => 'Ընթացիկ շարք';

  @override
  String get habitConsistency => 'Կայունություն';

  @override
  String get habitLast90 => 'Վերջին 90 օրը';

  @override
  String get habitPaused => 'Դադարեցված';

  @override
  String get habitPause => 'Դադարեցնել սովորությունը';

  @override
  String get habitResume => 'Վերսկսել սովորությունը';

  @override
  String get habitDoneToday => 'Այսօր արված է';

  @override
  String habitCountToday(int count, int target) {
    return 'Այսօր $count / $target';
  }

  @override
  String habitToggleSemantics(String name) {
    return 'Նշել «$name»';
  }

  @override
  String get habitNotScheduledToday => 'Այսօր պլանավորված չէ';

  @override
  String get analyticsTitle => 'Վերլուծություն';

  @override
  String get rangeWeek => '7 օր';

  @override
  String get rangeMonth => '30 օր';

  @override
  String get rangeQuarter => '90 օր';

  @override
  String get statFocusTime => 'Կենտրոնացման ժամանակ';

  @override
  String get statSessions => 'Սեանսներ';

  @override
  String statSessionsDetail(int completed, int interrupted) {
    return '$completed ավարտված · $interrupted վաղաժամ կանգնեցված';
  }

  @override
  String get statTasksDone => 'Ավարտված առաջադրանքներ';

  @override
  String get statCompletionRate => 'Ժամանակին ավարտ';

  @override
  String get statHabitConsistency => 'Սովորությունների կայունություն';

  @override
  String get statRetention => 'Քարտերի յուրացում';

  @override
  String get statReviews => 'Կրկնություններ';

  @override
  String get statActiveGoals => 'Ակտիվ նպատակներ';

  @override
  String get statEstimated => 'Գնահատված կատարված աշխատանք';

  @override
  String get statEstimatedNote => 'Ըստ ձեր գնահատումների, ոչ թե չափված ժամանակի';

  @override
  String get statMeasuredNote => 'Չափված կենտրոնացման սեանսներից';

  @override
  String get chartFocusByDay => 'Կենտրոնացման րոպեներ օրական';

  @override
  String get chartTasksByDay => 'Ավարտված առաջադրանքներ օրական';

  @override
  String get chartTimeByProject => 'Ժամանակ ըստ նախագծի';

  @override
  String get chartProjectProgress => 'Նախագծերի առաջընթաց';

  @override
  String chartSemanticsTotal(String title, String total, String best) {
    return '$title՝ ընդհանուր $total, լավագույն օր $best';
  }

  @override
  String get analyticsNoData => 'Դեռ բավարար տվյալներ չկան';

  @override
  String get analyticsUnassigned => 'Չնշանակված';

  @override
  String get searchHint => 'Որոնել ամենուր…';

  @override
  String get searchRecent => 'Վերջին որոնումները';

  @override
  String get searchClearRecent => 'Մաքրել վերջին որոնումները';

  @override
  String searchNoResults(String query) {
    return '«$query»-ի համար արդյունքներ չկան';
  }

  @override
  String get searchStartTyping =>
      'Որոնեք առաջադրանքներում, նշումներում, քարտերում, նպատակներում, իրադարձություններում և այլն։ Որոնումը մնում է այս սարքում։';

  @override
  String get searchCatTask => 'Առաջադրանքներ';

  @override
  String get searchCatProject => 'Նախագծեր';

  @override
  String get searchCatNote => 'Նշումներ';

  @override
  String get searchCatFlashcard => 'Քարտեր';

  @override
  String get searchCatDeck => 'Կապուկներ';

  @override
  String get searchCatGoal => 'Նպատակներ';

  @override
  String get searchCatHabit => 'Սովորություններ';

  @override
  String get searchCatEvent => 'Իրադարձություններ';

  @override
  String get searchCatSession => 'Սեանսներ';

  @override
  String get searchAll => 'Բոլորը';

  @override
  String get assistantTitle => 'Օգնական';

  @override
  String get assistantIntro =>
      'Պլանավորման օգնություն, որն աշխատում է ձեր սարքում։ Ցանկության դեպքում միացրեք ձեր ընտրած ԱԲ մատակարարին՝ ամփոփումների և ստեղծման համար։';

  @override
  String get assistantOnDevice => 'Սարքում';

  @override
  String get assistantCloud => 'ԱԲ մատակարար';

  @override
  String get assistantPlanDay => 'Պլանավորել իմ օրը';

  @override
  String get assistantPlanDayDesc =>
      'Դասավորում է բաց առաջադրանքներն ըստ հրատապության, առաջնահերթության և գնահատման ու տեղավորում ձեր իրադարձությունների միջև։';

  @override
  String get assistantExtractTasks => 'Առանձնացնել առաջադրանքներ նշումից';

  @override
  String get assistantExtractTasksDesc =>
      'Գտնում է նշման ստուգաթերթի կետերն ու գործողության տողերը և դարձնում առաջադրանքներ։';

  @override
  String get assistantMakeCards => 'Ստեղծել քարտեր նշումից';

  @override
  String get assistantMakeCardsDesc =>
      '«Տերմին՝ սահմանում» և հարց/պատասխան տողերը դարձնում է քարտեր։';

  @override
  String get assistantSummarize => 'Ամփոփել նշումը';

  @override
  String get assistantSummarizeDesc =>
      'Պահանջվում է ԱԲ մատակարար։ Նշումն ուղարկվում է միայն ձեր հաստատումից հետո։';

  @override
  String get assistantWorkload => 'Ծանրաբեռնվածության ակնարկ';

  @override
  String get assistantWorkloadDesc =>
      'Համեմատում է գնահատված աշխատանքը այս շաբաթվա ձեր ազատ ժամանակի հետ։';

  @override
  String get assistantPlanEmpty => 'Պլանավորելու բաց առաջադրանքներ չկան։ Վայելեք ազատ ժամանակը։';

  @override
  String assistantPlanCapacity(String time) {
    return 'Այսօրվա ազատ կենտրոնացման ժամանակը՝ $time';
  }

  @override
  String get assistantPlanOverflow => 'Սրանք այսօր կարող են չտեղավորվել՝';

  @override
  String get assistantChooseNote => 'Ընտրել նշում';

  @override
  String assistantFoundTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Գտնվեց $count առաջադրանք',
      one: 'Գտնվեց $count առաջադրանք',
      zero: 'Այս նշման մեջ առաջադրանքներ չգտնվեցին',
    );
    return '$_temp0';
  }

  @override
  String assistantFoundCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Գտնվեց $count քարտ',
      one: 'Գտնվեց $count քարտ',
      zero: 'Այս նշման մեջ քարտեր չգտնվեցին',
    );
    return '$_temp0';
  }

  @override
  String get assistantChooseDeck => 'Ընտրել կապուկ';

  @override
  String assistantWorkloadResult(String estimated, String free) {
    return 'Գնահատված աշխատանք՝ $estimated։ Ազատ ժամանակ՝ $free։';
  }

  @override
  String get assistantWorkloadOver =>
      'Դուք պլանավորել եք ավելին, քան հասանելի ժամանակն է։ Մտածեք ցածր առաջնահերթության առաջադրանքները տեղափոխելու մասին։';

  @override
  String get assistantWorkloadOk => 'Ձեր պլանը տեղավորվում է հասանելի ժամանակում։';

  @override
  String assistantWorkloadUnestimated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count բաց առաջադրանք գնահատում չունի։',
      one: '$count բաց առաջադրանք գնահատում չունի։',
    );
    return '$_temp0';
  }

  @override
  String get assistantProviderTitle => 'ԱԲ մատակարար';

  @override
  String get assistantProviderOff => 'Մատակարար միացված չէ։ Սարքի գործիքներն աշխատում են։';

  @override
  String assistantProviderOn(String host) {
    return 'Միացված է $host-ին';
  }

  @override
  String get assistantEndpoint => 'API վերջնակետ (HTTPS)';

  @override
  String get assistantModel => 'Մոդել';

  @override
  String get assistantApiKey => 'API բանալի';

  @override
  String get assistantApiKeyStored => 'Անվտանգ պահվում է այս սարքում';

  @override
  String get assistantHttpsOnly => 'Թույլատրվում են միայն HTTPS վերջնակետեր';

  @override
  String get assistantConsentTitle => 'Ուղարկե՞լ այս բովանդակությունը ձեր ԱԲ մատակարարին։';

  @override
  String assistantConsentBody(String host) {
    return 'Ընտրված նշման տեքստը կլքի այս սարքը և կմշակվի $host-ի կողմից։ Ուրիշ ոչինչ չի ուղարկվում։';
  }

  @override
  String get assistantConsentAlways => 'Այլևս չհարցնել այս մատակարարի համար';

  @override
  String get assistantSend => 'Ուղարկել';

  @override
  String get assistantUnavailable => 'Չհաջողվեց կապվել ԱԲ մատակարարի հետ։ Փորձեք ավելի ուշ։';

  @override
  String get assistantDisabledTitle => 'Օգնականն անջատված է';

  @override
  String get assistantDisabledMessage =>
      'Միացրեք այն՝ պլանավորման գործիքներն օգտագործելու համար։ Ոչ մի տվյալ չի լքում սարքը, եթե չմիացնեք մատակարար և չհաստատեք յուրաքանչյուր հարցում։';

  @override
  String get assistantSummaryTitle => 'Ամփոփում';

  @override
  String get assistantRemoveProvider => 'Հեռացնել մատակարարին';

  @override
  String get settingsTitle => 'Կարգավորումներ';

  @override
  String get settingsGeneral => 'Ընդհանուր';

  @override
  String get settingsLanguage => 'Լեզու';

  @override
  String get settingsLanguageSystem => 'Սարքի լեզու';

  @override
  String get settingsAppearance => 'Արտաքին տեսք';

  @override
  String get settingsTheme => 'Թեմա';

  @override
  String get themeLight => 'Բաց';

  @override
  String get themeDark => 'Մուգ';

  @override
  String get themeSystem => 'Համակարգային';

  @override
  String get settingsReduceMotion => 'Նվազեցնել շարժումը';

  @override
  String get settingsReduceMotionDesc => 'Նվազագույնի հասցնել անիմացիաներն ու շարժվող ֆոները';

  @override
  String get settingsFocus => 'Կենտրոնացման ժամաչափ';

  @override
  String get settingsWorkLength => 'Կենտրոնացման տևողություն';

  @override
  String get settingsShortBreak => 'Կարճ ընդմիջում';

  @override
  String get settingsLongBreak => 'Երկար ընդմիջում';

  @override
  String get settingsLongBreakEvery => 'Երկար ընդմիջում այսքանից հետո';

  @override
  String settingsCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count սեանս',
      one: '$count սեանս',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoBreaks => 'Ինքնաշխատ սկսել ընդմիջումները';

  @override
  String get settingsSound => 'Ավարտի ձայն';

  @override
  String get settingsDailyFocusTarget => 'Օրական կենտրոնացման թիրախ';

  @override
  String get settingsWeeklyFocusTarget => 'Շաբաթական կենտրոնացման թիրախ';

  @override
  String get settingsNotifications => 'Ծանուցումներ';

  @override
  String get settingsNotificationsEnable => 'Թույլատրել հիշեցումները';

  @override
  String get settingsQuietHours => 'Լուռ ժամեր';

  @override
  String settingsQuietHoursDesc(String start, String end) {
    return 'Սովորությունների, նպատակների և կրկնության հիշեցումներն անձայն են $start–$end';
  }

  @override
  String get settingsReviewReminder => 'Քարտերի կրկնության հիշեցում';

  @override
  String get settingsPermissionDenied =>
      'Ծանուցումներն արգելափակված են համակարգի կարգավորումներում։';

  @override
  String get settingsPrivacy => 'Գաղտնիություն և տվյալներ';

  @override
  String get settingsPrivacyStatement =>
      'Ձեր տվյալները պահվում են միայն այս սարքում և գաղտնագրված են։ Հաշիվ, վերլուծություն կամ հետևում չկա։';

  @override
  String get settingsRestore => 'Վերականգնել պահուստային պատճենից';

  @override
  String get settingsRestoreDesc => 'Փոխարինում է այս սարքի բոլոր տվյալները';

  @override
  String get settingsErase => 'Ջնջել բոլոր տվյալները';

  @override
  String get settingsEraseDesc => 'Ընդմիշտ ջնջել այս սարքի ամեն ինչ';

  @override
  String get settingsEraseConfirmTitle => 'Ջնջե՞լ բոլոր տվյալները';

  @override
  String settingsEraseConfirmBody(String word) {
    return 'Բոլոր առաջադրանքները, նշումները, քարտերը, նպատակները, սովորությունները, իրադարձությունները և սեանսները ընդմիշտ կջնջվեն։ Հաստատելու համար մուտքագրեք $word։';
  }

  @override
  String get settingsEraseWord => 'ՋՆՋԵԼ';

  @override
  String get settingsErased => 'Բոլոր տվյալները ջնջվեցին';

  @override
  String get backupPassword => 'Պահուստային պատճենի գաղտնաբառ';

  @override
  String get backupPasswordConfirm => 'Հաստատեք գաղտնաբառը';

  @override
  String get backupPasswordMismatch => 'Գաղտնաբառերը չեն համընկնում';

  @override
  String get backupPasswordShort => 'Գաղտնաբառը չափազանց կարճ է';

  @override
  String get backupCreating => 'Պահուստային պատճենը գաղտնագրվում է…';

  @override
  String get backupCreated => 'Պահուստային պատճենը պատրաստ է պահելու';

  @override
  String get backupRestoring => 'Ստուգվում և վերականգնվում է…';

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Վերականգնվեց $count տարր',
      one: 'Վերականգնվեց $count տարր',
    );
    return '$_temp0';
  }

  @override
  String get backupWrongPassword => 'Սխալ գաղտնաբառ, կամ ֆայլը փոփոխվել է։';

  @override
  String get backupNotABackup => 'Այս ֆայլը Deep Focus-ի պահուստային պատճեն չէ։';

  @override
  String get backupCorrupted => 'Պահուստային ֆայլը վնասված է։';

  @override
  String get backupNewer =>
      'Այս պահուստային պատճենը ստեղծվել է հավելվածի ավելի նոր տարբերակով։ Նախ թարմացրեք։';

  @override
  String get backupRestoreConfirmTitle => 'Փոխարինե՞լ բոլոր տվյալները';

  @override
  String get backupRestoreConfirmBody =>
      'Այս սարքում այժմ եղած ամեն ինչ կփոխարինվի պահուստային պատճենով։ Եթե վերականգնումը ձախողվի, ոչինչ չի փոխվի։';

  @override
  String get settingsAbout => 'Մասին';

  @override
  String settingsVersion(String version) {
    return 'Տարբերակ $version';
  }

  @override
  String get settingsLicenses => 'Բաց կոդի լիցենզիաներ';

  @override
  String get settingsAssistant => 'Օգնական';

  @override
  String get settingsAssistantEnable => 'Միացնել օգնականը';

  @override
  String get settingsDashboard => 'Գլխավոր էջի բաժիններ';

  @override
  String get settingsTrash => 'Աղբարկղ';

  @override
  String settingsMinutesValue(int minutes) {
    return '$minutes ր';
  }

  @override
  String get trashEmpty => 'Աղբարկղը դատարկ է';

  @override
  String get trashHint => 'Ջնջված տարրերն այստեղ են մնում, մինչև չհեռացնեք դրանք։';

  @override
  String get trashTasks => 'Առաջադրանքներ';

  @override
  String get trashNotes => 'Նշումներ';

  @override
  String get onboardWelcomeTitle => 'Բարի գալուստ ապագայի ձեր աշխատանքային տարածք';

  @override
  String get onboardWelcomeBody =>
      'Առաջադրանքներ, կենտրոնացում, օրացույց, նշումներ, քարտեր, նպատակներ և սովորություններ՝ միասին, գեղեցիկ և պարզ։';

  @override
  String get onboardPrivateTitle => 'Գաղտնի ըստ էության';

  @override
  String get onboardPrivateBody =>
      'Ամեն ինչ մնում է այս սարքում՝ գաղտնագրված։ Առանց հաշվի։ Առանց հետևման։ Կառավարումը ձեր ձեռքում է։';

  @override
  String get onboardLanguageTitle => 'Ընտրեք ձեր լեզուն';

  @override
  String get onboardNotifTitle => 'Նուրբ հիշեցումներ';

  @override
  String get onboardNotifBody =>
      'Թույլատրեք ծանուցումներ առաջադրանքների հիշեցումների և կենտրոնացման ազդանշանների համար։ Սա կարող եք փոխել ցանկացած պահի։';

  @override
  String get onboardGetStarted => 'Սկսել';

  @override
  String onboardStep(int current, int total) {
    return 'Քայլ $current / $total';
  }

  @override
  String get notifChannelReminders => 'Հիշեցումներ';

  @override
  String get notifChannelRemindersDesc =>
      'Առաջադրանքների, իրադարձությունների, սովորությունների և նպատակների հիշեցումներ';

  @override
  String get notifChannelFocus => 'Կենտրոնացման ժամաչափ';

  @override
  String get notifChannelFocusDesc => 'Ազդանշաններ կենտրոնացման սեանսի կամ ընդմիջման ավարտին';

  @override
  String get notifTaskTitle => 'Առաջադրանքի հիշեցում';

  @override
  String get notifEventTitle => 'Առաջիկա իրադարձություն';

  @override
  String notifEventBody(String title, String time) {
    return '$title՝ $time';
  }

  @override
  String get notifFocusDoneTitle => 'Կենտրոնացման սեանսն ավարտվեց';

  @override
  String get notifFocusDoneBody => 'Հիանալի աշխատանք։ Ընդմիջման ժամանակն է։';

  @override
  String get notifBreakDoneTitle => 'Ընդմիջումն ավարտվեց';

  @override
  String get notifBreakDoneBody => 'Պատրա՞ստ եք հաջորդ կենտրոնացման սեանսին';

  @override
  String get notifHabitTitle => 'Սովորության հիշեցում';

  @override
  String get notifReviewTitle => 'Քարտերը պատրաստ են';

  @override
  String get notifReviewBody => 'Կարճ կրկնությունն ամրացնում է հիշողությունը։';

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours ժ $minutes ր';
  }

  @override
  String durationHours(int hours) {
    return '$hours ժ';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes ր';
  }

  @override
  String percentValue(int value) {
    return '$value%';
  }

  @override
  String get weekdaysShort => 'Երկ,Երք,Չրք,Հնգ,Ուր,Շբթ,Կիր';

  @override
  String a11yProgress(int value) {
    return 'Առաջընթաց $value տոկոս';
  }

  @override
  String a11yPriority(String level) {
    return 'Առաջնահերթություն՝ $level';
  }

  @override
  String a11yColor(int index) {
    return 'Գույն $index';
  }

  @override
  String get analyticsRangeLabel => 'Ժամանակային միջակայք';

  @override
  String get analyticsRefresh => 'Թարմացնել';

  @override
  String analyticsOnTimeDetail(int done, int total) {
    return 'Ժամկետով $total առաջադրանքից $done-ն արված է ժամանակին';
  }

  @override
  String analyticsProjectTasks(int done, int total) {
    return '$total առաջադրանքից $done-ն արված է';
  }

  @override
  String get analyticsNoProjects => 'Ակտիվ նախագծեր չկան';

  @override
  String get analyticsNoFocus => 'Այս միջակայքում կենտրոնացման սեանսներ չկան';

  @override
  String get analyticsHabitsNone => 'Ակտիվ սովորություններ չկան';

  @override
  String get analyticsRetentionNote => 'Հիշված հասուն քարտերի բաժինը';

  @override
  String analyticsBarValue(String name, String value) {
    return '$name՝ $value';
  }

  @override
  String assistantWorkloadRule(String start, String end, String days) {
    return 'Ազատ ժամանակը հաշվվում է աշխատանքային օրերին ($days) $start–$end, առանց ժամով իրադարձությունների։ Գնահատված աշխատանքը առաջիկա 7 օրում ժամկետ ունեցող բաց առաջադրանքների գնահատումների գումարն է։';
  }

  @override
  String get assistantWorkdaysMonFri => 'Երկուշաբթի–ուրբաթ';

  @override
  String get assistantWorkdaysSunThu => 'Կիրակի–հինգշաբթի';

  @override
  String get assistantWorkloadDayOff => 'Հանգստյան օր';

  @override
  String assistantWorkloadDay(String estimated, String free) {
    return '$estimated պլանավորված · $free ազատ';
  }

  @override
  String assistantPlanRule(String end) {
    return 'Պլանավորված է հիմիկվանից մինչև $end՝ այսօրվա իրադարձությունների շուրջ։ Նախ ժամկետանց առաջադրանքները, ապա առաջնահերթությունը, ժամկետը և գնահատումը։';
  }

  @override
  String assistantTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get assistantScheduleBlocks => 'Պլանավորել որպես ժամային բլոկներ';

  @override
  String get assistantScheduleConfirmTitle => 'Ավելացնե՞լ ժամային բլոկներ օրացույցում';

  @override
  String assistantScheduleConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Այսօրվա օրացույցում կավելացվի $count ժամային բլոկ։',
      one: 'Այսօրվա օրացույցում կավելացվի $count ժամային բլոկ։',
    );
    return '$_temp0';
  }

  @override
  String assistantScheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ավելացվեց $count ժամային բլոկ',
      one: 'Ավելացվեց $count ժամային բլոկ',
    );
    return '$_temp0';
  }

  @override
  String get assistantAlreadyScheduled => 'Արդեն ձեր օրացույցում է';

  @override
  String get assistantPlanTimeline => 'Տեղավորվում է այսօր';

  @override
  String get assistantNoEstimate => 'Ավելացրեք գնահատում՝ սրանք պլանավորելու համար';

  @override
  String get assistantNoNotes => 'Դեռ նշումներ չկան։ Նախ գրեք նշում։';

  @override
  String get assistantNoteEmpty => 'Այս նշումը դատարկ է։';

  @override
  String assistantTasksCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ստեղծվեց $count առաջադրանք',
      one: 'Ստեղծվեց $count առաջադրանք',
    );
    return '$_temp0';
  }

  @override
  String assistantCardsCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ստեղծվեց $count քարտ',
      one: 'Ստեղծվեց $count քարտ',
    );
    return '$_temp0';
  }

  @override
  String assistantCreateSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ստեղծել $count',
      one: 'Ստեղծել $count',
      zero: 'Ոչինչ ընտրված չէ',
    );
    return '$_temp0';
  }

  @override
  String get assistantExtractHint =>
      'Ճանաչվում են՝ չնշված «- [ ]» վանդակներ և TODO:-ով կամ To do:-ով սկսվող տողեր';

  @override
  String get assistantCardsHint =>
      'Ճանաչվում են՝ «տերմին: սահմանում», «տերմին — սահմանում» և Q:/A: տողերի զույգեր';

  @override
  String get assistantProviderHint =>
      'Օգտագործեք OpenAI-ի հետ համատեղելի ցանկացած ծառայություն։ Բանալին մնում է այս սարքի անվտանգ պահոցում և երբեք չի ներառվում պահուստային պատճեններում։';

  @override
  String get assistantEndpointHelp => 'Օրինակ՝ https://api.example.com/v1';

  @override
  String get assistantApiKeyKeep => 'Թողեք դատարկ՝ պահված բանալին պահպանելու համար';

  @override
  String get assistantApiKeyRequired => 'Մուտքագրեք API բանալի';

  @override
  String get assistantProviderSaved => 'Մատակարարը պահվեց';

  @override
  String get assistantProviderRemoved => 'Մատակարարը հեռացվեց, բանալին ջնջվեց';

  @override
  String get assistantRemoveProviderConfirm =>
      'Հեռացնե՞լ մատակարարին և ջնջել պահված API բանալին այս սարքից';

  @override
  String get assistantAskEveryTime => 'Հարցնել յուրաքանչյուր հարցումից առաջ';

  @override
  String get assistantSummarizing => 'Ամփոփվում է…';

  @override
  String assistantSummaryNote(String host) {
    return 'Ստեղծվել է $host-ի կողմից։ Ստուգեք՝ նախքան վստահելը։';
  }

  @override
  String get assistantCopy => 'Պատճենել';

  @override
  String get assistantCopied => 'Պատճենվեց';

  @override
  String get assistantConfigure => 'Կարգավորել մատակարարին';

  @override
  String calendarTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String calendarWeekRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get calendarSeriesMoved => 'Այս շարքի բոլոր իրադարձությունները տեղափոխվեցին';

  @override
  String get calendarEventReminder => 'Հիշեցում';

  @override
  String get calendarEventRepeat => 'Կրկնել';

  @override
  String get calendarEventColor => 'Գույն';

  @override
  String get calendarDefaultColor => 'Օգտագործել տեսակի գույնը';

  @override
  String get calendarEventLinkedTask => 'Կապված առաջադրանք';

  @override
  String get calendarEventNoTask => 'Կապված առաջադրանք չկա';

  @override
  String calendarEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count իրադարձություն',
      one: '$count իրադարձություն',
      zero: 'Իրադարձություններ չկան',
    );
    return '$_temp0';
  }

  @override
  String calendarTasksDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count առաջադրանք ժամկետով',
      one: '$count առաջադրանք ժամկետով',
      zero: 'ժամկետով առաջադրանքներ չկան',
    );
    return '$_temp0';
  }

  @override
  String calendarDaySemantics(String date, String events, String tasks) {
    return '$date. $events, $tasks';
  }

  @override
  String get calendarNoEventsHint =>
      'Ավելացրեք իրադարձություն կամ ժամային բլոկ՝ այս օրը պլանավորելու համար։';

  @override
  String get calendarNow => 'Ընթացիկ ժամը';

  @override
  String get calendarRecurring => 'Կրկնվում է';

  @override
  String get calendarEventNotFound => 'Այս իրադարձությունն այլևս գոյություն չունի';

  @override
  String get calendarEventLocalTime => 'Ժամերը ցուցադրվում են ձեր սարքի ժամային գոտով';

  @override
  String get calendarEventDeleted => 'Իրադարձությունը տեղափոխվեց աղբարկղ';

  @override
  String get calendarConflictMarker => 'Համընկնում է մեկ այլ իրադարձության հետ';

  @override
  String calendarEventSemantics(String title, String time) {
    return '$title, $time';
  }

  @override
  String get calendarSeriesEditNote =>
      'Փոփոխությունները կիրառվում են այս շարքի յուրաքանչյուր իրադարձության վրա';

  @override
  String get calendarDragHintSeries => 'Կրկնվող իրադարձությունը քաշելիս ամբողջ շարքը տեղափոխվում է';

  @override
  String calendarTaskDueSemantics(String title) {
    return '$title, առաջադրանքի ժամկետ';
  }

  @override
  String get startupErrorTitle => 'Ձեր տվյալները չհաջողվեց բացել';

  @override
  String get startupErrorLocked =>
      'Այս սարքի տվյալների գաղտնագրման բանալին հասանելի չէ։ Ոչինչ չի ջնջվել։ Սարքի վերագործարկումը հաճախ օգնում է։ Եթե վերջերս վերականգնել եք սարքը, վերականգնեք տվյալները գաղտնագրված պահուստային պատճենից։';

  @override
  String get startupErrorCipher =>
      'Այս սարքը չի աջակցում հավելվածին անհրաժեշտ գաղտնագրված պահոցը։ Ոչինչ չի պահվել առանց գաղտնագրման։';

  @override
  String get startupErrorRetry => 'Կրկին փորձել';

  @override
  String flashcardsDueBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count քարտ կրկնելու ժամանակն է',
      one: '$count քարտ կրկնելու ժամանակն է',
    );
    return '$_temp0';
  }

  @override
  String flashcardsDueCount(int count) {
    return '$count ժամկետով';
  }

  @override
  String flashcardsMatureRing(String percent) {
    return 'Հասուն քարտեր՝ $percent';
  }

  @override
  String get flashcardsValidationNonNegative => 'Մուտքագրեք 0 կամ ավելի';

  @override
  String get flashcardsSearchCards => 'Որոնել քարտեր';

  @override
  String get flashcardsSearchEmpty => 'Որոնմանը համապատասխան քարտեր չկան';

  @override
  String get flashcardsCardAdded => 'Քարտն ավելացվեց';

  @override
  String flashcardsCardDueOn(String date) {
    return 'Ժամկետ՝ $date';
  }

  @override
  String get flashcardsCopyToClipboard => 'Պատճենել սեղմատախտակին';

  @override
  String get flashcardsExportTitle => 'Արտահանել կապուկը';

  @override
  String get flashcardsDeleteDeck => 'Ջնջել կապուկը';

  @override
  String flashcardsRatingA11y(String rating, String interval) {
    return '$rating, հաջորդ կրկնությունը՝ $interval-ից';
  }

  @override
  String flashcardsQuestionA11y(String text) {
    return 'Հարց՝ $text';
  }

  @override
  String flashcardsAnswerA11y(String text) {
    return 'Պատասխան՝ $text';
  }

  @override
  String get flashcardsShowQuestion => 'Ցույց տալ հարցը';

  @override
  String get flashcardsImportField => 'Ներմուծվող քարտեր';

  @override
  String get flashcardsNothingToStudy => 'Սովորելու բան չկա';

  @override
  String flashcardsReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count քարտ պատրաստ է սովորելու',
      one: '$count քարտ պատրաստ է սովորելու',
      zero: 'Պատրաստ քարտեր չկան',
    );
    return '$_temp0';
  }

  @override
  String get flashcardsByRating => 'Ըստ գնահատականի';

  @override
  String get flashcardsDeckNotFound => 'Այս կապուկն այլևս հասանելի չէ։';

  @override
  String get focusSessionDeleted => 'Սեանսը ջնջվեց';

  @override
  String get focusDeleteConfirm =>
      'Ջնջե՞լ այս սեանսը պատմությունից։ Դրա ժամանակն այլևս չի հաշվվի ձեր նպատակներում։';

  @override
  String get focusUnlinkTask => 'Հեռացնել կապված առաջադրանքը';

  @override
  String get focusNoteHint => 'Ինչի՞ վրա էիք աշխատում';

  @override
  String get focusModeLabel => 'Ժամաչափի ռեժիմ';

  @override
  String focusUpNext(String phase) {
    return 'Հաջորդը՝ $phase';
  }

  @override
  String get focusStopwatchHint => 'Հաշվում է դեպի վեր, մինչև կանգնեցնեք։';

  @override
  String get focusOpenHint => 'Առանց ժամկետի։ Կանգնեցրեք, երբ ավարտեք։';

  @override
  String get focusNotificationsDisabledInApp =>
      'Հիշեցումներն անջատված են կարգավորումներում։ Սեանսի ավարտին ծանուցում չեք ստանա։';

  @override
  String focusHistoryItem(String mode, String duration, String when) {
    return '$mode, $duration, $when';
  }

  @override
  String get goalsFilterAll => 'Բոլորը';

  @override
  String get goalsFilterPeriod => 'Ժամանակաշրջանի զտիչ';

  @override
  String get goalsFilterStatus => 'Կարգավիճակի զտիչ';

  @override
  String get goalsEmptyFiltered => 'Այս զտիչին համապատասխան նպատակներ չկան';

  @override
  String goalsDueOn(String date) {
    return 'Ժամկետ՝ $date';
  }

  @override
  String get goalsDeadline => 'Վերջնաժամկետ (ըստ ցանկության)';

  @override
  String get goalsNoDeadline => 'Առանց վերջնաժամկետի';

  @override
  String get goalsSetDeadline => 'Սահմանել վերջնաժամկետ';

  @override
  String get goalsRemoveDeadline => 'Հեռացնել վերջնաժամկետը';

  @override
  String get goalsDescription => 'Նկարագրություն (ըստ ցանկության)';

  @override
  String get goalsTitleLabel => 'Վերնագիր';

  @override
  String goalsAmountWithUnit(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String goalsCardSemantics(String title, String progress, String status) {
    return '$title, $progress, $status';
  }

  @override
  String get goalsReached => 'Թիրախը կատարված է';

  @override
  String get goalsLogged => 'Առաջընթացը գրանցվեց';

  @override
  String get goalsEntryDeleted => 'Գրառումը հեռացվեց';

  @override
  String get goalsDeleteEntry => 'Հեռացնել գրառումը';

  @override
  String get goalsDeleted => 'Նպատակը ջնջվեց';

  @override
  String get goalsMarkActive => 'Նշել որպես ակտիվ';

  @override
  String get goalsNotFound => 'Այս նպատակն այլևս հասանելի չէ';

  @override
  String get goalsLinkTask => 'Կապել առաջադրանք';

  @override
  String get goalsNoLinkedTasks => 'Դեռ կապված առաջադրանքներ չկան';

  @override
  String get goalsUnlinkTask => 'Անջատել առաջադրանքը';

  @override
  String get goalsTaskOpen => 'Դեռ ավարտված չէ';

  @override
  String get goalsTaskLinked => 'Առաջադրանքը կապվեց';

  @override
  String get goalsTaskUnlinked => 'Առաջադրանքն անջատվեց';

  @override
  String goalsFromTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ավարտված կապված առաջադրանք',
      one: '$count ավարտված կապված առաջադրանք',
    );
    return 'Ներառում է $_temp0 այս ժամանակաշրջանում';
  }

  @override
  String get goalsHistoryAllTime =>
      'Նախորդ ժամանակաշրջանների գրառումները պահվում են այստեղ, բայց հաշվվում են միայն իրենց ժամանակաշրջանում։';

  @override
  String habitsTodaySummary(int done, int total) {
    return 'Այսօր $total-ից $done-ն արված է';
  }

  @override
  String get habitsNothingToday => 'Այսօրվա համար սովորություններ պլանավորված չեն';

  @override
  String get habitsDecrease => 'Հեռացնել մեկ նշում';

  @override
  String get habitsResetToday => 'Զրոյացնել այսօրը';

  @override
  String get habitsCheckInHint => 'Երկար սեղմեք՝ կարգավորելու համար';

  @override
  String get habitsName => 'Անուն';

  @override
  String get habitsColor => 'Գույն';

  @override
  String get habitsValidationDays => 'Ընտրեք առնվազն մեկ օր';

  @override
  String habitsReminderAt(String time) {
    return 'Ամեն օր $time-ին';
  }

  @override
  String get habitsSetReminder => 'Սահմանել հիշեցման ժամը';

  @override
  String get habitsRemoveReminder => 'Հեռացնել հիշեցումը';

  @override
  String get habitsReminderNote =>
      'Հիշեցումները հայտնվում են պլանավորված օրերին, երբ ծանուցումները թույլատրված են։';

  @override
  String get habitsArchived => 'Սովորությունն արխիվացվեց';

  @override
  String get habitsNotFound => 'Այս սովորությունն այլևս հասանելի չէ';

  @override
  String get habitsLast30 => 'Վերջին 30 օրը';

  @override
  String get habitsConsistencyNone => 'Դեռ բավարար տվյալներ չկան';

  @override
  String get habitsCalendar => 'Նշումների պատմություն';

  @override
  String get habitsCalendarHint => 'Հպեք օրվան՝ ուղղելու համար։';

  @override
  String habitsDaySemantics(String date, int count, int target) {
    return '$date՝ $count / $target';
  }

  @override
  String habitsHeatmapSemantics(String percent) {
    return 'Նշումները վերջին 90 օրում։ Կայունություն $percent։';
  }

  @override
  String get habitsHeatmapSemanticsEmpty => 'Նշումները վերջին 90 օրում։ Դեռ բավարար տվյալներ չկան։';

  @override
  String habitsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count օր',
      one: '$count օր',
    );
    return '$_temp0';
  }

  @override
  String get habitsPausedNote => 'Դադարեցված օրերը չեն ազդում ձեր շարքի վրա։';

  @override
  String get habitsListSeparator => ', ';

  @override
  String get habitsArchive => 'Արխիվացնել սովորությունը';

  @override
  String habitsTimesPerDayValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Օրական $count անգամ',
      one: 'Օրական $count անգամ',
    );
    return '$_temp0';
  }

  @override
  String get notesSectionOthers => 'Այլ նշումներ';

  @override
  String get notesAllNotebooks => 'Բոլոր տետրերը';

  @override
  String get notesNotebookName => 'Տետրի անուն';

  @override
  String get notesNotebookColor => 'Գույն';

  @override
  String get notesDeleteNotebook => 'Ջնջել տետրը';

  @override
  String get notesDeleteNotebookMessage =>
      'Տետրը կհեռացվի։ Դրա նշումները կպահպանվեն և կերևան «Բոլոր տետրերը» բաժնում։';

  @override
  String notesTagFilter(String tag) {
    return '#$tag';
  }

  @override
  String get notesEmptyPinned => 'Ամրացրեք կարևոր նշումները՝ դրանք վերևում պահելու համար։';

  @override
  String get notesEmptyFavorites => 'Ընտրյալ նշած նշումներն այստեղ կերևան։';

  @override
  String get notesEmptyArchived => 'Արխիվացված նշումներն այստեղ կերևան։';

  @override
  String get notesEmptyFiltered => 'Այս զտիչներին համապատասխան նշումներ չկան։';

  @override
  String get notesArchivedSnack => 'Նշումն արխիվացվեց';

  @override
  String get notesUnarchivedSnack => 'Նշումը վերադարձվեց ձեր նշումներին';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$total-ից $done-ն արված է';
  }

  @override
  String notesUpdatedAt(String day, String time) {
    return '$day · $time';
  }

  @override
  String get notesFormatting => 'Ձևաչափում';

  @override
  String get notesWrite => 'Գրել';

  @override
  String get notesPreviewEmpty => 'Նախադիտելու բան դեռ չկա։';

  @override
  String notesBacklinksEmpty(String title) {
    return 'Այլ նշումներ դեռ չեն հղում այստեղ։ Հղեք այս նշմանը [[$title]]-ով։';
  }

  @override
  String get notesBacklinksNeedTitle =>
      'Տվեք այս նշմանը վերնագիր, որպեսզի այլ նշումներ կարողանան հղել դրան։';

  @override
  String get notesLinkedTasksEmpty => 'Այս նշմանը կապված առաջադրանքներ չկան։';

  @override
  String notesLinkMissing(String title) {
    return '«$title» վերնագրով նշում դեռ չկա։';
  }

  @override
  String get notesNotFound => 'Այս նշումն այլևս գոյություն չունի։';

  @override
  String notesCheckboxSemantics(String label) {
    return 'Ստուգաթերթի կետ՝ $label';
  }

  @override
  String notesOpenLinkedNote(String title) {
    return 'Բացել $title նշումը';
  }

  @override
  String get notesTaskDone => 'Ավարտված';

  @override
  String get notifTimerDoneBody => 'Ձեր սահմանած ժամանակն անցել է։';

  @override
  String get onboardingPrivatePointDevice => 'Պահվում է միայն այս սարքում՝ գաղտնագրված';

  @override
  String get onboardingPrivatePointAccount => 'Հաշիվ պետք չէ';

  @override
  String get onboardingPrivatePointTracking => 'Առանց վերլուծության և հետևման';

  @override
  String get onboardingLanguageBody => 'Սա կարող եք փոխել ցանկացած պահի Կարգավորումներում։';

  @override
  String get onboardingNext => 'Հաջորդը';

  @override
  String get projectsActive => 'Ակտիվ';

  @override
  String get projectNameHint => 'օր. Արտադրանքի թողարկում';

  @override
  String get projectGoalHint => 'Ինչպե՞ս է երևում ավարտված արդյունքը';

  @override
  String get projectNoDeadline => 'Առանց վերջնաժամկետի';

  @override
  String get projectTasksOpen => 'Բաց առաջադրանքներ';

  @override
  String get projectTasksCompleted => 'Ավարտված առաջադրանքներ';

  @override
  String get projectAddTask => 'Ավելացնել առաջադրանք նախագծին';

  @override
  String get projectAddNote => 'Նախագծի նոր նշում';

  @override
  String get projectLinkedNotes => 'Նշումներ';

  @override
  String get projectNoTasks => 'Այս նախագծում դեռ առաջադրանքներ չկան';

  @override
  String get projectArchivedBadge => 'Արխիվացված';

  @override
  String get projectDeleted => 'Նախագիծը տեղափոխվեց աղբարկղ';

  @override
  String get projectDeleteMessage => 'Առաջադրանքները մնում են ձեր ցանկում առանց նախագծի։';

  @override
  String projectSemantics(String name, int percent) {
    return '$name, $percent տոկոս ավարտված';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count արդյունք',
      one: '$count արդյունք',
    );
    return '$_temp0';
  }

  @override
  String get searchCategoryFilter => 'Զտել ըստ տեսակի';

  @override
  String searchRecentTap(String query) {
    return 'Կրկին որոնել $query';
  }

  @override
  String get settingsLanguageHint =>
      'Ընտրեք ամբողջ հավելվածի լեզուն։ Անունները ցուցադրվում են իրենց լեզվով։';

  @override
  String get settingsThemeHint => 'Բաց, մուգ կամ ըստ համակարգի';

  @override
  String settingsDecrease(String setting) {
    return 'Նվազեցնել $setting';
  }

  @override
  String settingsIncrease(String setting) {
    return 'Ավելացնել $setting';
  }

  @override
  String get settingsQuietStart => 'Սկսվում է';

  @override
  String get settingsQuietEnd => 'Ավարտվում է';

  @override
  String get settingsNotificationsHint =>
      'Սա պահում է ձեր նախընտրությունը հավելվածում։ Համակարգը նույնպես կարող է թույլտվություն խնդրել։';

  @override
  String get settingsDashboardHint =>
      'Քաշեք՝ դասավորությունը փոխելու համար։ Անջատեք ձեզ անհրաժեշտ չեղող բաժինները։';

  @override
  String settingsDashboardReorder(String section) {
    return 'Փոխել $section-ի դիրքը';
  }

  @override
  String get settingsDashboardReset => 'Վերականգնել լռելյայն դասավորությունը';

  @override
  String get settingsAssistantDesc =>
      'Ընտրովի պլանավորման օգնություն։ Ոչինչ չի լքում սարքը, եթե մատակարար չմիացնեք։';

  @override
  String get settingsAssistantSetup => 'Օգնականի և մատակարարի կարգավորում';

  @override
  String get settingsTrashDesc => 'Վերականգնել կամ ընդմիշտ ջնջել հեռացված տարրերը';

  @override
  String get settingsEraseFirstBody =>
      'Սա հնարավոր չէ հետարկել։ Մտածեք նախ գաղտնագրված պահուստային պատճեն ստեղծելու մասին։';

  @override
  String settingsEraseTypeLabel(String word) {
    return 'Մուտքագրեք $word';
  }

  @override
  String get settingsEraseFailed => 'Տվյալները չհաջողվեց ջնջել։ Ոչինչ չի փոխվել։';

  @override
  String get settingsAboutTagline => 'Մասնավոր, տեղային արտադրողականության աշխատանքային տարածք։';

  @override
  String get backupShowPassword => 'Ցույց տալ գաղտնաբառը';

  @override
  String get backupHidePassword => 'Թաքցնել գաղտնաբառը';

  @override
  String get backupSaved => 'Պահուստային պատճենը պահվեց';

  @override
  String get backupFailed => 'Պահուստային պատճենը չհաջողվեց ստեղծել։ Ձեր տվյալներն անփոփոխ են։';

  @override
  String get backupReadFailed => 'Ընտրված ֆայլը չհաջողվեց կարդալ։';

  @override
  String get backupRestoreFailed => 'Վերականգնումը ձախողվեց։ Ոչինչ չի փոխվել։';

  @override
  String get backupShareSubject => 'Deep Focus-ի գաղտնագրված պահուստային պատճեն';

  @override
  String repeatSummaryEveryN(String unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ամեն $count օրը մեկ',
      one: 'Ամեն օր',
      zero: 'Ամեն $count օրը մեկ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ամեն $count շաբաթը մեկ',
      one: 'Ամեն շաբաթ',
      zero: 'Ամեն $count շաբաթը մեկ',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ամեն $count ամիսը մեկ',
      one: 'Ամեն ամիս',
      zero: 'Ամեն $count ամիսը մեկ',
    );
    String _temp3 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ամեն $count տարին մեկ',
      one: 'Ամեն տարի',
      zero: 'Ամեն $count տարին մեկ',
    );
    String _temp4 = intl.Intl.selectLogic(unit, {
      'day': '$_temp0',
      'week': '$_temp1',
      'month': '$_temp2',
      'other': '$_temp3',
    });
    return '$_temp4';
  }

  @override
  String repeatOnWeekdays(String days) {
    return 'օրերին՝ $days';
  }

  @override
  String get repeatEndsLabel => 'Ավարտվում է';

  @override
  String get repeatEndsAfter => 'Որոշակի քանակից հետո';

  @override
  String get repeatCountLabel => 'Կրկնությունների քանակ';

  @override
  String get reminderNone => 'Առանց հիշեցման';

  @override
  String get reminderCustomTime => 'Որոշակի ժամին';

  @override
  String get a11yDecrease => 'Նվազեցնել';

  @override
  String get a11yIncrease => 'Ավելացնել';

  @override
  String get pickTaskTitle => 'Ընտրեք առաջադրանք';

  @override
  String get pickTaskEmpty => 'Բաց առաջադրանքներ չկան';

  @override
  String get tasksSearchTooltip => 'Որոնել առաջադրանքներ';

  @override
  String get tasksSectionOverdue => 'Ժամկետանց';

  @override
  String get tasksSectionToday => 'Այսօր';

  @override
  String get tasksRecurringSemantics => 'Կրկնվում է';

  @override
  String get tasksFilterPriorityAtLeast => 'Նվազագույն առաջնահերթություն';

  @override
  String get tasksFilterCategory => 'Կատեգորիա';

  @override
  String get tasksFilterAnyCategory => 'Ցանկացած կատեգորիա';

  @override
  String get tasksFilterLabel => 'Պիտակ';

  @override
  String get tasksFilterAnyLabel => 'Ցանկացած պիտակ';

  @override
  String get tasksFilterReset => 'Զրոյացնել զտիչները';

  @override
  String get tasksViewByProject => 'Ըստ նախագծի';

  @override
  String get tasksViewByPriority => 'Ըստ առաջնահերթության';

  @override
  String get tasksViewByCategory => 'Ըստ կատեգորիայի';

  @override
  String get tasksGroupNoCategory => 'Առանց կատեգորիայի';

  @override
  String taskBlockedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count առաջադրանքով',
      one: '$count առաջադրանքով',
    );
    return 'Արգելափակված է $_temp0';
  }

  @override
  String get taskBlockedWarning =>
      'Այս առաջադրանքը արգելափակված է չավարտված առաջադրանքներով։ Այնուամենայնիվ ավարտե՞լ';

  @override
  String get taskStartFocus => 'Կենտրոնանալ այս առաջադրանքի վրա';

  @override
  String get taskRemoveDate => 'Հեռացնել ամսաթիվը';

  @override
  String get taskAllDay => 'Առանց որոշակի ժամի';

  @override
  String get taskSaved => 'Առաջադրանքը պահվեց';

  @override
  String get taskCreated => 'Առաջադրանքը ստեղծվեց';

  @override
  String get taskReminderNeedsDue =>
      'Սահմանեք վերջնաժամկետ՝ հարաբերական հիշեցումներ օգտագործելու համար';

  @override
  String get taskLabelName => 'Պիտակի անուն';

  @override
  String get taskPlanning => 'Պլանավորում';

  @override
  String get taskOrganize => 'Կազմակերպում';

  @override
  String get taskBreakdown => 'Բաժանում';

  @override
  String get trashDeleteTaskTitle => 'Ջնջե՞լ այս առաջադրանքն ընդմիշտ';

  @override
  String get trashDeleteNoteTitle => 'Ջնջե՞լ այս նշումն ընդմիշտ';

  @override
  String get trashDeleteBody => 'Սա հնարավոր չէ հետարկել։';

  @override
  String get trashEmptyTitle => 'Դատարկե՞լ աղբարկղը';

  @override
  String trashEmptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count տարր կջնջվի ընդմիշտ։',
      one: '$count տարր կջնջվի ընդմիշտ։',
    );
    return '$_temp0';
  }

  @override
  String get trashRestored => 'Վերականգնվեց';

  @override
  String get trashPurged => 'Ջնջվեց ընդմիշտ';

  @override
  String trashDeletedOn(String date) {
    return 'Ջնջվել է $date';
  }

  @override
  String trashCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count տարր',
      one: '$count տարր',
    );
    return '$_temp0';
  }

  @override
  String get flashcardsReadAloud => 'Կարդալ բարձրաձայն';

  @override
  String get flashcardsTtsUnavailable => 'Տեքստից խոսք այս սարքում հասանելի չէ։';

  @override
  String get flashcardsTtsLanguageUnavailable =>
      'Այս լեզվի համար ձայն տեղադրված չէ։ Ավելացրեք այն Android-ի տեքստից խոսք կարգավորումներում։';

  @override
  String get calendarAgenda => 'Օրակարգ';

  @override
  String projectIconName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'spark': 'Կայծ',
      'rocket': 'Հրթիռ',
      'book': 'Գիրք',
      'work': 'Աշխատանք',
      'home': 'Տուն',
      'heart': 'Սիրտ',
      'code': 'Կոդ',
      'palette': 'Ներկապնակ',
      'fitness': 'Ֆիթնես',
      'school': 'Դպրոց',
      'travel': 'Ճանապարհորդություն',
      'money': 'Խնայողություններ',
      'other': 'Պատկերակ',
    });
    return '$_temp0';
  }

  @override
  String get cardMoreFields => 'Լրացուցիչ դաշտեր';

  @override
  String get cardFieldExample => 'Օրինակ';

  @override
  String get cardFieldExplanation => 'Բացատրություն';

  @override
  String get cardFieldNotes => 'Լրացուցիչ նշումներ';

  @override
  String get projectMilestones => 'Փուլեր';

  @override
  String get milestoneAdd => 'Ավելացնել փուլ';

  @override
  String get milestoneEdit => 'Խմբագրել փուլը';

  @override
  String get milestoneTitleLabel => 'Փուլ';

  @override
  String get milestoneNoDate => 'Առանց ամսաթվի';

  @override
  String get milestonesEmpty =>
      'Դեռ փուլեր չկան։ Ավելացրեք ամսաթվով ստուգակետեր՝ նախագծին օրացույցում հետևելու համար։';

  @override
  String get milestoneDeleted => 'Փուլը ջնջվեց';

  @override
  String milestoneDoneA11y(String title) {
    return 'Նշել «$title» փուլը որպես արված';
  }

  @override
  String calendarMilestone(String project) {
    return 'Փուլ · $project';
  }

  @override
  String get tasksViewInbox => 'Մուտքեր';

  @override
  String get tasksViewArchived => 'Արխիվացված';

  @override
  String get tasksEmptyInbox =>
      'Առանց նախագծի կամ ամսաթվի առաջադրանքներն այստեղ են հայտնվում։ Դասավորեք դրանք, երբ մի րոպե ունենաք։';

  @override
  String get tasksEmptyArchived =>
      'Արխիվացված առաջադրանքները պահվում են այստեղ՝ ձեր ցանկերից և հիշեցումներից դուրս։';

  @override
  String get taskArchivedBadge => 'Արխիվացված';

  @override
  String get taskStatusInProgress => 'Ընթացքում';

  @override
  String get taskArchived => 'Առաջադրանքն արխիվացվեց';

  @override
  String get taskUnarchived => 'Առաջադրանքը վերականգնվեց արխիվից';

  @override
  String get focusPlanTitle => 'Սեանսի պլան';

  @override
  String focusPlanTotal(String duration) {
    return 'Ընդամենը $duration';
  }

  @override
  String get focusPlanRounds => 'Կենտրոնացման սեանսներ';

  @override
  String get focusPlanUnlimited => '∞';

  @override
  String get focusPlanLongEvery => 'Երկար ընդմիջում այսքանից հետո';

  @override
  String get focusPlanSkipLastBreak => 'Բաց թողնել վերջին ընդմիջումը';

  @override
  String get focusPlanAutoBreaks => 'Ինքնաշխատ սկսել ընդմիջումները';

  @override
  String get focusPlanAutoFocus => 'Ինքնաշխատ սկսել կենտրոնացումը ընդմիջումից հետո';

  @override
  String get focusPlanSave => 'Պահել պլանը';

  @override
  String get focusPlanNameHint => 'օր. Քննության նախապատրաստում';

  @override
  String get focusPlanSaved => 'Պլանը պահվեց';

  @override
  String focusPlanPresetA11y(String name, int work, int rest) {
    return '$name՝ $work ր կենտրոնացում, $rest ր ընդմիջում';
  }

  @override
  String focusPlanDecrease(String label) {
    return 'Նվազեցնել $label';
  }

  @override
  String focusPlanIncrease(String label) {
    return 'Ավելացնել $label';
  }

  @override
  String focusRoundOf(int current, int total) {
    return 'Սեանս $current / $total';
  }

  @override
  String get focusSeriesComplete => 'Շարքն ավարտվեց։ Ապրե՛ք։';

  @override
  String get filterAll => 'Բոլորը';

  @override
  String importCardsResultDetail(int added, int duplicates, int invalid) {
    return '$added ներմուծված · $duplicates կրկնօրինակ բաց թողնված · $invalid թերի տող';
  }

  @override
  String get flashcardsSuspend => 'Կասեցնել քարտը';

  @override
  String get flashcardsResume => 'Վերսկսել քարտը';

  @override
  String get flashcardsSuspended => 'Քարտը կասեցված է. այն չի պլանավորվի';

  @override
  String get flashcardsResumed => 'Քարտը վերսկսվեց';

  @override
  String get flashcardsSuspendedFilter => 'Կասեցված';

  @override
  String flashcardsShownOf(int shown, int total) {
    return '$shown / $total քարտ';
  }

  @override
  String get flashcardsImportFile => 'Ֆայլից';

  @override
  String get speechTitle => 'Խոսք';

  @override
  String get speechAppLanguage => 'Հավելվածի լեզու';

  @override
  String get speechRepeat => 'Կրկնել յուրաքանչյուր ընթերցում';

  @override
  String get speechRate => 'Արագություն';

  @override
  String get speechAutoRead => 'Ինքնաշխատ կարդալ հարցը';

  @override
  String get speechHint =>
      'Օգտագործում է այս սարքում տեղադրված ձայներն առանց ինտերնետի։ Եթե լեզուն ձայն չունի, ձեզ կտեղեկացվի, և դրա փոխարեն ուրիշ ոչինչ չի օգտագործվի։';

  @override
  String get studyHowTitle => 'Ինչպե՞ս եք ցանկանում սովորել։';

  @override
  String studyDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Կրկնել $count քարտ',
      one: 'Կրկնել $count քարտ',
    );
    return '$_temp0';
  }

  @override
  String get studyPracticeAll => 'Վարժվել բոլոր քարտերով (ժամանակացույցը չի փոխվում)';

  @override
  String get studyPracticeMistakes => 'Վարժվել վերջին սխալներով';

  @override
  String get studyPracticeHint =>
      'Վարժանքի փուլերը երբեք չեն փոխում քարտերի ժամկետները։ Կրկնությունը թարմացնում է ժամանակացույցը։';

  @override
  String get studyModeClassic => 'Դասական';

  @override
  String get studyModeReverse => 'Հակադարձ';

  @override
  String get studyModeMixed => 'Երկու ուղղությամբ';

  @override
  String get studyModeTyped => 'Մուտքագրել պատասխանը';

  @override
  String get studyModeChoice => 'Բազմակի ընտրություն';

  @override
  String get studyModeListening => 'Լսում';

  @override
  String get studyPractice => 'վարժանք';

  @override
  String get studyNoMistakes => 'Այս կապուկում վերջին սխալներ չկան։ Հիանալի է։';

  @override
  String get studyTypeAnswer => 'Մուտքագրեք ձեր պատասխանը';

  @override
  String get studyCheck => 'Ստուգել';

  @override
  String get studyKnewIt => 'Գիտեի';

  @override
  String get studyDidntKnow => 'Չգիտեի';

  @override
  String studyMistakes(int count) {
    return 'Բաց թողնված ($count)';
  }

  @override
  String get studyRepeatMistakes => 'Կրկնել բաց թողնված քարտերը';

  @override
  String get studyCorrect => 'Ճիշտ է';

  @override
  String get studyAlmost => 'Գրեթե — ստուգեք ուղղագրությունը';

  @override
  String get studyWrong => 'Ոչ այնքան';

  @override
  String get studyShowText => 'Ցույց տալ տեքստը';

  @override
  String get flashcardsImportFileFailed =>
      'Ֆայլը չհաջողվեց բացել։ Փոխարենը կարող եք տեղադրել դրա բովանդակությունը։';

  @override
  String get studyNoMatchingCards => 'Այս ընտրությանը համապատասխան քարտեր դեռ չկան։';

  @override
  String get studyPracticeNew => 'Միայն նորերը';

  @override
  String get studyPracticeHard => 'Դժվար քարտեր';

  @override
  String get studyPracticeFavorites => 'Ընտրյալներ';

  @override
  String get studySessionSize => 'Քարտեր մեկ սեանսում';

  @override
  String get studySessionAll => 'Բոլորը';

  @override
  String get studyOrder => 'Հերթականություն';

  @override
  String get studyOrderDue => 'Նախ ամենաուշացածները';

  @override
  String get studyOrderRandom => 'Պատահական';

  @override
  String get studyOrderHardest => 'Նախ ամենադժվարները';

  @override
  String get flashcardsHard => 'Դժվար';

  @override
  String get flashcardsFavorites => 'Ընտրյալներ';

  @override
  String get flashcardsFavorite => 'Ավելացնել ընտրյալներին';

  @override
  String get flashcardsUnfavorite => 'Հեռացնել ընտրյալներից';

  @override
  String get flashcardsDuplicate => 'Կրկնօրինակել';

  @override
  String get flashcardsMoveTo => 'Տեղափոխել կապուկ';

  @override
  String get flashcardsNoOtherDeck => 'Նախ ստեղծեք մեկ այլ կապուկ։';

  @override
  String flashcardsMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Տեղափոխվեց $count քարտ',
      one: 'Տեղափոխվեց $count քարտ',
    );
    return '$_temp0';
  }

  @override
  String get flashcardsAddTag => 'Ավելացնել պիտակ';

  @override
  String get flashcardsTagHint => 'օր. բայեր';

  @override
  String flashcardsSelected(int count) {
    return 'Ընտրված է $count';
  }

  @override
  String get flashcardsSelectAll => 'Ընտրել բոլոր ցուցադրվածները';

  @override
  String flashcardsSelectCard(String front) {
    return 'Ընտրել $front';
  }

  @override
  String flashcardsRecall(String value) {
    return 'Հիշողություն $value';
  }

  @override
  String get flashcardsDuplicateTitle => 'Հնարավոր կրկնօրինակ';

  @override
  String flashcardsDuplicateMessage(String front, String back) {
    return 'Այս կապուկն արդեն ունի «$front» → «$back»։ Այնուամենայնիվ պահե՞լ։';
  }

  @override
  String get flashcardsSaveAnyway => 'Այնուամենայնիվ պահել';

  @override
  String get flashcardsStats => 'Վիճակագրություն';

  @override
  String get flashcardsStatTotal => 'Քարտեր';

  @override
  String get flashcardsStatLearning => 'Սովորվում են';

  @override
  String get flashcardsStatMatureCaption => 'Հիշվում են 21+ օր';

  @override
  String get flashcardsStatReviewsToday => 'Այսօրվա կրկնությունները';

  @override
  String get flashcardsStatCorrect => 'Ճիշտ պատասխաններ';

  @override
  String flashcardsStatLastDays(int days) {
    return 'Վերջին $days օրը';
  }

  @override
  String get flashcardsStatForget => 'Մոռացման տոկոս';

  @override
  String get flashcardsStatForgetCaption => '«Կրկին» սովորած քարտերի վրա';

  @override
  String get flashcardsStatRecall => 'Ընթացիկ հիշողություն';

  @override
  String get flashcardsStatRecallCaption => 'FSRS գնահատում, կրկնված քարտեր';

  @override
  String flashcardsStatActivity(int count) {
    return 'Կրկնություններ օրական · ընդամենը $count';
  }

  @override
  String get flashcardsStatHistory => 'Վերջին պատասխանները';

  @override
  String get flashcardsStatNoHistory =>
      'Դեռ կրկնություններ չկան։ Սովորեք կապուկը՝ ձեր առաջընթացն այստեղ տեսնելու համար։';

  @override
  String flashcardsSpeakField(String field) {
    return 'Բարձրաձայն կարդալ «$field» դաշտը';
  }

  @override
  String get speechVoice => 'Ձայն';

  @override
  String get speechVoiceDefault => 'Ավտոմատ';

  @override
  String get speechVoiceOnline => 'պահանջում է ինտերնետ';

  @override
  String get speechTest => 'Փորձարկել ձայնը';

  @override
  String get importNext => 'Նախադիտում';

  @override
  String get importPreviewTitle => 'Համապատասխանեցնել սյունակները դաշտերին';

  @override
  String get importIgnoreColumn => 'Անտեսել';

  @override
  String importColumn(int n) {
    return 'Սյունակ $n';
  }

  @override
  String importPreviewSummary(int ready, int invalid) {
    return '$ready քարտ պատրաստ է · $invalid թերի տող կբաց թողնվի';
  }

  @override
  String get importNeedFrontBack => 'Ընտրեք, թե որ սյունակներն են առջևի և հետևի կողմերը։';

  @override
  String get actionMoveUp => 'Տեղափոխել վեր';

  @override
  String get actionMoveDown => 'Տեղափոխել վար';

  @override
  String get flashcardsLayoutTitle => 'Քարտի դասավորություն';

  @override
  String get flashcardsLayoutHint =>
      'Վերանվանեք, թաքցրեք կամ վերադասավորեք այս կապուկի լրացուցիչ դաշտերը։ Քարտի բովանդակությունը երբեք չի փոխվում։';

  @override
  String flashcardsLayoutShow(String field) {
    return 'Ցույց տալ $field-ը սովորելիս';
  }

  @override
  String get flashcardsLayoutStepReveal => 'Բացել պատասխանը քայլ առ քայլ';

  @override
  String get flashcardsLayoutStepRevealHint =>
      'Նախ երևում է հետևի կողմը. յուրաքանչյուր լրացուցիչ դաշտ բացվում է հպումով։';

  @override
  String flashcardsRevealNext(String field) {
    return 'Ցույց տալ $field-ը';
  }

  @override
  String flashcardsMediaTooLarge(int mb) {
    return 'Այս ֆայլը $mb ՄԲ-ից մեծ է։';
  }

  @override
  String get flashcardsImage => 'Պատկեր';

  @override
  String get flashcardsAudio => 'Աուդիո';

  @override
  String get flashcardsAddImage => 'Ավելացնել պատկեր';

  @override
  String get flashcardsAddAudio => 'Ավելացնել աուդիո';

  @override
  String get flashcardsPlayAudio => 'Նվագարկել ձայնագրությունը';

  @override
  String get flashcardsAudioUnavailable => 'Այս ձայնագրությունը հնարավոր չէ նվագարկել այս սարքում։';

  @override
  String get flashcardsCustomFields => 'Ձեր դաշտերը';

  @override
  String get flashcardsTemplates => 'Կաղապարներ';

  @override
  String flashcardsNewFieldName(int n) {
    return 'Դաշտ $n';
  }

  @override
  String get flashcardsAddField => 'Ավելացնել դաշտ';

  @override
  String get flashcardsFieldName => 'Դաշտի անուն';

  @override
  String get flashcardsFieldLangDefault => 'Կողմի լեզու';

  @override
  String get flashcardsTemplateConfirm =>
      'Կաղապարը սահմանում է, թե ինչպես են դաշտերը ցուցադրվում, և ավելացնում իր դաշտերը։ Ձեր քարտերն ու առկա դաշտերը մնում են անփոփոխ։';

  @override
  String get flashcardsApplyTemplate => 'Կիրառել';

  @override
  String get templateVocabulary => 'Բառապաշար';

  @override
  String get templateTwoTranslations => 'Բառ երկու թարգմանությամբ';

  @override
  String get templateQuestionAnswer => 'Հարց և պատասխան';

  @override
  String get templateDefinition => 'Տերմին և սահմանում';

  @override
  String get templateGrammar => 'Քերականական կանոն';

  @override
  String get templateFieldPlural => 'Հոգնակի';

  @override
  String get templateFieldTranslation2 => 'Երկրորդ թարգմանություն';

  @override
  String get templateFieldSynonyms => 'Հոմանիշներ';

  @override
  String get templateFieldRule => 'Կանոն';

  @override
  String get deckCategory => 'Մակարդակ կամ թեմա';

  @override
  String get deckCategoryHint => 'օր. A1, Բժշկություն';

  @override
  String get flashcardsSearchAll => 'Որոնել բոլոր քարտերում';

  @override
  String get flashcardsSearchAllHint => 'Բառ, թարգմանություն, օրինակ, նշում, պիտակ…';

  @override
  String get flashcardsAllDecks => 'Բոլոր կապուկները';

  @override
  String get flashcardsAllLanguages => 'Բոլոր լեզուները';

  @override
  String get flashcardsLangUnset => 'Լեզուն սահմանված չէ';

  @override
  String get flashcardsLevelUnset => 'Առանց մակարդակի կամ թեմայի';

  @override
  String get flashcardsByLanguage => 'Առաջընթաց ըստ լեզվի';

  @override
  String get flashcardsByLevel => 'Առաջընթաց ըստ մակարդակի կամ թեմայի';

  @override
  String flashcardsGroupLine(int decks, int cards, int mature, int due, String correct) {
    return '$decks կապուկ · $cards քարտ · $mature յուրացված · $due կրկնելու · $correct ճիշտ (30 օր)';
  }

  @override
  String get flashcardsRecord => 'Ձայնագրել';

  @override
  String get flashcardsRecording => 'Ձայնագրվում է…';

  @override
  String get flashcardsRecordStop => 'Կանգնեցնել և պահել';

  @override
  String get flashcardsMicDenied =>
      'Խոսափողի հասանելիությունն անջատված է։ Ձայնագրելու համար թույլատրեք այն համակարգի կարգավորումներում։';

  @override
  String get flashcardsRecordFailed => 'Ձայնագրումն այս սարքում հասանելի չէ։';

  @override
  String get soundsTitle => 'Ձայներ';

  @override
  String get soundsNature => 'Բնություն';

  @override
  String get soundsNoise => 'Կենտրոնացման աղմուկ';

  @override
  String get soundRain => 'Անձրև';

  @override
  String get soundStorm => 'Ամպրոպ';

  @override
  String get soundRiver => 'Գետ';

  @override
  String get soundOcean => 'Ծովի ալիքներ';

  @override
  String get soundFire => 'Խարույկ';

  @override
  String get soundForest => 'Անտառի թռչուններ';

  @override
  String get soundNight => 'Ամառային գիշեր';

  @override
  String get soundWhite => 'Սպիտակ աղմուկ';

  @override
  String get soundPink => 'Վարդագույն աղմուկ';

  @override
  String get soundBrown => 'Շագանակագույն աղմուկ';

  @override
  String get soundsPlay => 'Նվագարկել';

  @override
  String get soundsSleep => 'Քնի ժամաչափ';

  @override
  String get soundsSleepOff => 'Անջատված';

  @override
  String soundsSleepAt(String time) {
    return 'Կանգ կառնի $time-ին';
  }

  @override
  String soundsMixFull(int count) {
    return 'Միաժամանակ կարող է հնչել մինչև $count ձայն։';
  }

  @override
  String get soundsHint =>
      'Հպեք ձայնին՝ սկսելու համար։ Խառնեք մի քանիսը և կարգավորեք յուրաքանչյուրի ձայնի ուժգնությունը։';

  @override
  String get soundsMixer => 'Խառնուրդ';

  @override
  String soundsVolumeOf(String name) {
    return '$name-ի ձայնի ուժգնություն';
  }

  @override
  String get soundsChannel => 'Բնության ձայներ';

  @override
  String get settingsEndTone => 'Ժամաչափի ավարտի ձայն';

  @override
  String get toneGentle => 'Մեղմ ազդանշաններ';

  @override
  String get toneBeeps => 'Ազդանշաններ';

  @override
  String get toneWood => 'Փայտի թակոց';

  @override
  String get toneBird => 'Թռչնի կանչ';

  @override
  String get toneStream => 'Առվակ';

  @override
  String get toneSystem => 'Հեռախոսի ձայնը';

  @override
  String get speechOnPhone => 'Այս հեռախոսում';

  @override
  String get speechAllLanguages => 'Բոլոր լեզուները';

  @override
  String get speechSearchLanguage => 'Որոնել լեզուներ';

  @override
  String get speechGetVoices => 'Ներբեռնել ավելի շատ ձայներ';

  @override
  String get speechGetVoicesHint =>
      'Առանց ձայնի լեզուները կարելի է ներբեռնել հեռախոսի խոսքի կարգավորումներում։';

  @override
  String get speechSettingsFailed => 'Չհաջողվեց բացել այս հեռախոսի խոսքի կարգավորումները։';

  @override
  String get speechVoiceMissing => 'Ձայն տեղադրված չէ';

  @override
  String get speechPause => 'Դադար կրկնությունների միջև';

  @override
  String speechSeconds(String seconds) {
    return '$seconds վ';
  }

  @override
  String get speechExample => 'Կարդալ օրինակը պատասխանի հետ';

  @override
  String get flashListen => 'Լսել';

  @override
  String get flashListenNext => 'Հաջորդ քարտը';

  @override
  String get flashListenEmpty => 'Լսելու քարտեր չկան։';

  @override
  String get flashSwapSides => 'Փոխանակել սյունակները';

  @override
  String get flashPasteCards => 'Տեղադրել քարտեր';

  @override
  String get flashClipboardEmpty => 'Սեղմատախտակում տեքստ չկա։';

  @override
  String get flashMenuAdd => 'Ավելացնել քարտեր';

  @override
  String get flashMenuDeck => 'Կապուկ';

  @override
  String get flashToday => 'Այսօր';

  @override
  String flashTodayAnswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Պատասխանվել է $count քարտերի',
      one: 'Պատասխանվել է $count քարտի',
      zero: 'Պատասխանված քարտեր չկան',
    );
    return '$_temp0';
  }

  @override
  String get soundForestRain => 'Անձրև անտառում';

  @override
  String get autoBackupTitle => 'Ավտոմատ պահուստային պատճեններ';

  @override
  String get autoBackupDesc => 'Ամեն օր այս հեռախոսում. պահվում են վերջին 7-ը';

  @override
  String get autoBackupHint =>
      'Այս պատճենները մնում են այս հեռախոսում և ջնջվում են, եթե հավելվածն ապատեղադրվի։ Նոր հեռախոսի անցնելու համար օգտագործեք «Պահուստավորել»՝ ֆայլ պահելու համար։';

  @override
  String get autoBackupNone => 'Ավտոմատ պահուստային պատճեն դեռ չկա։ Առաջինը կստեղծվի այսօր։';

  @override
  String get autoBackupRestore => 'Վերականգնել';

  @override
  String autoBackupConfirm(String date) {
    return 'Փոխարինե՞լ բոլոր ընթացիկ տվյալները $date-ի պահուստային պատճենով';
  }

  @override
  String get autoBackupRestored => 'Վերականգնվեց։';

  @override
  String get errorLogTitle => 'Սխալների մատյան';

  @override
  String get errorLogHint =>
      'Եթե ինչ-որ բան սխալ գնա, այն կնշվի այստեղ՝ միայն սխալի տեսակը և տեղը կոդում, երբեք ձեր բովանդակությունը։ Կիսվեք դրանով՝ խնդիրը լուծելուն օգնելու համար։';

  @override
  String get errorLogEmpty => 'Սխալներ չեն գրանցվել։';

  @override
  String get errorLogClear => 'Մաքրել';

  @override
  String get soundsWithFocus => 'Նվագարկել կենտրոնացման սեանսների հետ';

  @override
  String get soundsWithFocusHint =>
      'Ձեր խառնուրդը սկսվում է կենտրոնացման սեանսով և դադարում ընդմիջումներին։';

  @override
  String get soundsSavedMixes => 'Պահված խառնուրդներ';

  @override
  String get soundsSaveMix => 'Պահել այս խառնուրդը';

  @override
  String get soundsMixNameHint => 'Անուն, օր. Անձրևոտ գրադարան';

  @override
  String soundsDeleteMix(String name) {
    return 'Ջնջե՞լ «$name» խառնուրդը';
  }

  @override
  String get settingsReviewReminderHint => 'Օրը մեկ անգամ, միայն երբ քարտերի ժամկետն է';

  @override
  String get settingsReviewTime => 'Հիշեցման ժամ';

  @override
  String get shortcutFocus => 'Կենտրոնացում';

  @override
  String get shortcutNewTask => 'Նոր առաջադրանք';

  @override
  String get shortcutReview => 'Կրկնել քարտերը';

  @override
  String get shortcutSounds => 'Բնության ձայներ';

  @override
  String get myDayTitle => 'Սկսել իմ օրը';

  @override
  String get myDayHint => 'Ձեր օրը մեկ հայացքով, ապա մեկ հպումով կենտրոնացում';

  @override
  String myDayTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count առաջադրանք այսօրվա համար',
      one: '$count առաջադրանք այսօրվա համար',
      zero: 'Այսօրվա համար առաջադրանքներ չկան',
    );
    return '$_temp0';
  }

  @override
  String get myDayNoEvents => 'Այսօր այլ իրադարձություններ չկան';

  @override
  String myDayNextEvent(String title, String time) {
    return 'Հաջորդը՝ $title, $time';
  }

  @override
  String myDayHabits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Մնաց $count սովորություն',
      one: 'Մնաց $count սովորություն',
      zero: 'Բոլոր սովորություններն արված են',
    );
    return '$_temp0';
  }

  @override
  String get myDayBeginFocus => 'Սկսել կենտրոնացման սեանսով';

  @override
  String get hijriMonth1 => 'Մուհարրամ';

  @override
  String get hijriMonth2 => 'Սաֆար';

  @override
  String get hijriMonth3 => 'Ռաբի ալ-Ավվալ';

  @override
  String get hijriMonth4 => 'Ռաբի աս-Սանի';

  @override
  String get hijriMonth5 => 'Ջումադա ալ-Ուլա';

  @override
  String get hijriMonth6 => 'Ջումադա ալ-Ախիրա';

  @override
  String get hijriMonth7 => 'Ռաջաբ';

  @override
  String get hijriMonth8 => 'Շաաբան';

  @override
  String get hijriMonth9 => 'Ռամադան';

  @override
  String get hijriMonth10 => 'Շավվալ';

  @override
  String get hijriMonth11 => 'Զուլ-Կաադա';

  @override
  String get hijriMonth12 => 'Զուլ-Հիջա';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year հ.';
  }

  @override
  String get settingsHijri => 'Հիջրայի ամսաթվեր';

  @override
  String get settingsHijriHint => 'Ցուցադրվում են օրացույցում և գլխավոր էկրանին (Ումմ ալ-Կուրա)';

  @override
  String studyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count օր',
      one: '$count օր',
    );
    return '$_temp0';
  }

  @override
  String studyGoalProgress(int done, int goal) {
    return 'Այսօր $done / $goal քարտ';
  }

  @override
  String get studyGoalReached => 'Օրական նպատակը հասված է։ Ապրե՛ք։';

  @override
  String get studyWeekTitle => 'Ձեր շաբաթը';

  @override
  String studyWeekCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '7 օրում պատասխանվել է $count քարտի',
      one: '7 օրում պատասխանվել է $count քարտի',
      zero: '7 օրում պատասխանված քարտեր չկան',
    );
    return '$_temp0';
  }

  @override
  String studyWeekFocus(String duration) {
    return '$duration կենտրոնացում 7 օրում';
  }

  @override
  String studyStreakLine(int current, int best) {
    return 'Շարք՝ $current · Լավագույն՝ $best';
  }

  @override
  String get studyGoalTitle => 'Օրական նպատակ (քարտեր)';

  @override
  String get studyGoalOff => 'Անջատված';

  @override
  String get focusDndTitle => '«Չանհանգստացնել» կենտրոնացման ժամանակ';

  @override
  String get focusDndHint =>
      'Միանում է յուրաքանչյուր կենտրոնացման սեանսի համար և անջատվում ընդմիջմանը';

  @override
  String get focusDndNeedsAccess =>
      'Սա օգտագործելու համար թույլատրեք հասանելիությունը հեռախոսի կարգավորումներում';

  @override
  String get voiceInput => 'Խոսեք՝ գրելու համար';

  @override
  String get voiceInputPrompt => 'Խոսեք հիմա';

  @override
  String get voiceInputUnavailable =>
      'Ձայնային մուտքագրումն այս հեռախոսում հասանելի չէ։ Տեղադրեք կամ միացրեք խոսքի ծառայություն (օրինակ՝ Google-ի Speech Recognition & Synthesis)։';

  @override
  String get prayerFajr => 'Ֆաջր';

  @override
  String get prayerSunrise => 'Արևածագ';

  @override
  String get prayerDhuhr => 'Զուհր';

  @override
  String get prayerAsr => 'Ասր';

  @override
  String get prayerMaghrib => 'Մաղրիբ';

  @override
  String get prayerIsha => 'Իշա';

  @override
  String get prayerMethodMwl => 'Մահմեդական աշխարհի լիգա';

  @override
  String get prayerMethodUmmAlQura => 'Ումմ ալ-Կուրա, Մեքքա';

  @override
  String get prayerMethodEgypt => 'Եգիպտոսի գլխավոր վարչություն';

  @override
  String get prayerMethodJordan => 'Հորդանան, Վակֆերի նախարարություն';

  @override
  String get prayerMethodKarachi => 'Իսլամական գիտությունների համալսարան, Կարաչի';

  @override
  String get prayerMethodIsna => 'Հյուսիսային Ամերիկայի իսլամական ընկերություն';

  @override
  String get prayerMethodGulf => 'Պարսից ծոցի տարածաշրջան';

  @override
  String get prayerMethodKuwait => 'Քուվեյթ';

  @override
  String get prayerMethodQatar => 'Կատար';

  @override
  String get prayerMethodTurkey => 'Թուրքիա, Դիյանեթ';

  @override
  String get prayerMethodSingapore => 'Սինգապուր, Մալայզիա, Ինդոնեզիա';

  @override
  String get prayerMethodFrance => 'Ֆրանսիա (12°)';

  @override
  String get prayerMethodRussia => 'Ռուսաստան, Հոգևոր վարչություն';

  @override
  String prayerNotifTitle(String name) {
    return '$name-ի ժամանակն է';
  }

  @override
  String prayerNotifBody(String time) {
    return 'Աղոթքի ժամ · $time';
  }

  @override
  String get prayerTitle => 'Աղոթքի ժամեր';

  @override
  String get prayerOffHint =>
      'Ընտրեք ձեր քաղաքը՝ աղոթքի ժամերը տեսնելու համար։ Դրանք հաշվարկվում են հեռախոսում. տեղորոշման հասանելիություն պետք չէ։';

  @override
  String get prayerChooseCity => 'Ընտրել քաղաք';

  @override
  String get prayerCity => 'Քաղաք';

  @override
  String get prayerCitySearch => 'Որոնել քաղաք';

  @override
  String get prayerMethod => 'Հաշվարկի մեթոդ';

  @override
  String get prayerHanafiAsr => 'Հանաֆի Ասր (ավելի ուշ ժամ)';

  @override
  String get prayerReminders => 'Ծանուցել յուրաքանչյուր աղոթքի ժամին';

  @override
  String get prayerPauseFocus => 'Դադարեցնել կենտրոնացումն աղոթքի ժամին';

  @override
  String get prayerPauseFocusHint => 'Ընթացող սեանսը դադարում է. շարունակեք աղոթքից հետո';

  @override
  String get prayerTurnOff => 'Անջատել աղոթքի ժամերը';

  @override
  String get prayerAccuracyNote =>
      'Հաշվարկված ժամերը կարող են մի քանի րոպեով տարբերվել տեղական մզկիթի ժամերից։';

  @override
  String prayerNext(String name, String time) {
    return '$name՝ $time';
  }

  @override
  String get importAnkiNewFormat =>
      'Այս Anki ֆայլն օգտագործում է ամենանոր ձևաչափը։ Anki-ում կրկին արտահանեք՝ միացնելով «Support older Anki versions», ապա ներմուծեք այդ ֆայլը։';

  @override
  String get importTemplate => 'Աղյուսակի կաղապար';

  @override
  String get importTemplateFront => 'խնձոր';

  @override
  String get importTemplateBack => 'կլոր միրգ';

  @override
  String get importTemplateExample => 'Ես ամեն օր խնձոր եմ ուտում։';

  @override
  String get importTemplateTag => 'սնունդ';

  @override
  String get starterTitle => 'Մեկնարկային կապուկներ';

  @override
  String get starterHint =>
      'Ավելացրեք մեկը՝ անմիջապես սովորելը փորձելու համար։ Հետո կարող եք այն խմբագրել կամ ջնջել։';

  @override
  String get starterAdd => 'Ավելացնել';

  @override
  String get starterWords => 'Ամենօրյա անգլերեն բառեր (արաբերեն)';

  @override
  String get starterCapitals => 'Աշխարհի մայրաքաղաքներ';

  @override
  String get starterElements => 'Քիմիական տարրեր';

  @override
  String get settingsAccent => 'Շեշտի գույն';

  @override
  String get accentViolet => 'Մանուշակագույն';

  @override
  String get accentBlue => 'Կապույտ';

  @override
  String get accentTeal => 'Փիրուզագույն';

  @override
  String get accentGreen => 'Կանաչ';

  @override
  String get accentRose => 'Վարդագույն';

  @override
  String get accentAmber => 'Սաթագույն';

  @override
  String get settingsFlashTextSize => 'Քարտի տեքստի չափը';

  @override
  String get settingsFlashTextSample => 'Օրինակ';

  @override
  String get widgetStartFocus => 'Հպեք՝ կենտրոնանալու համար';

  @override
  String widgetFocusUntil(String time) {
    return 'Կենտրոնացում մինչև $time';
  }

  @override
  String get widgetNoCardsDue => 'Քարտեր՝ ամեն ինչ արված է';

  @override
  String get faqMyDayQ => 'Ի՞նչ է անում «Սկսել իմ օրը»-ն';

  @override
  String get faqMyDayA =>
      'Գլխավոր էկրանն այն առաջարկում է օրը մեկ անգամ՝ տեսեք այսօրվա առաջադրանքները, հաջորդ իրադարձությունը, մնացած սովորություններն ու ժամկետով քարտերը, ապա մեկ հպումով սկսեք կենտրոնացման սեանս։ Արագ գործողությունների համար երկար սեղմեք հավելվածի պատկերակը կամ ավելացրեք գլխավոր էկրանի վիջեթը՝ կենտրոնացման ժամանակն ու քարտերը տեսնելու համար։';

  @override
  String get faqTasksQ => 'Ինչպե՞ս ավելացնել հիշեցումով առաջադրանք';

  @override
  String get faqTasksA =>
      'Հպեք «Նոր առաջադրանք» գլխավոր էջում կամ + «Առաջադրանքներ» բաժնում։ Գրեք վերնագիրը կամ ասեք այն խոսափողով, ապա սահմանեք վերջնաժամկետ, ժամ և հիշեցում։ Ժամկետանց առաջադրանքները ցուցադրվում են առաջինը։';

  @override
  String get faqFocusQ => 'Ինչպե՞ս է աշխատում կենտրոնացման ժամաչափը';

  @override
  String get faqFocusA =>
      'Ընտրեք Պոմոդորո, հետհաշվարկ կամ ազատ ժամանակ և սեղմեք «Սկսել». ընդմիջումները կարող են հետևել ինքնաշխատ։ Կենտրոնացման էկրանին՝ սեանսների պլանի տակ, ընտրեք ավարտի ձայնը և յուրաքանչյուր սեանսի բնության ձայները։ «Չանհանգստացնել»-ը կենտրոնացման ժամանակ միացրեք Կարգավորումներում։';

  @override
  String get faqSoundsQ => 'Կարո՞ղ եմ խառնել բնության ձայները';

  @override
  String get faqSoundsA =>
      'Միացրեք մինչև վեց իրական ձայնագրություն, կարգավորեք յուրաքանչյուրի ուժգնությունը և պահեք խառնուրդը անունով։ Դրանք շարունակում են հնչել ֆոնում, իսկ քնի ժամաչափը կարող է դրանք կանգնեցնել։ Երաժշտություն չի օգտագործվում։';

  @override
  String get faqCalendarQ => 'Կարո՞ղ է օրացույցը ցույց տալ Հիջրայի ամսաթվերը';

  @override
  String get faqCalendarA =>
      'Այո։ Հիջրայի ամսաթվերը (Ումմ ալ-Կուրա) ինքնաշխատ ցուցադրվում են արաբերենով և կարող են միացվել Կարգավորումներում ցանկացած լեզվի համար։ Իրադարձությունները, ժամկետով առաջադրանքները և նախագծի փուլերը ցուցադրվում են միասին։';

  @override
  String get faqFlashcardsQ => 'Ինչպե՞ս է կրկնությունը որոշում, թե որ քարտերը տեսնեմ';

  @override
  String get faqFlashcardsA =>
      'Լավ իմացած քարտերը վերադառնում են ավելի երկար ընդմիջումներից հետո, իսկ սխալվածները՝ շուտով (ընդմիջումներով կրկնություն)։ Գնահատեք յուրաքանչյուր պատասխանը՝ «Կրկին», «Դժվար», «Լավ» կամ «Հեշտ»։ Սահմանեք օրական նպատակ և պահպանեք շարքը «Այսօր» քարտում։ Սահմանեք քննության ամսաթիվ կապուկում՝ տեսնելու մնացած օրերը և օրական քանի նոր քարտ սովորել։ Դասավորեք «Իմ հերթականությամբ»՝ քարտերը քաշելով տեղավորելու համար, հպեք բարձրախոսին ցանկացած կողմում՝ լսելու համար, և կարգավորեք արագությունն ու կրկնությունները «Խոսք» ընտրացանկում։';

  @override
  String get faqImportQ => 'Կարո՞ղ եմ քարտեր բերել Anki-ից կամ Excel-ից';

  @override
  String get faqImportA =>
      'Այո։ Կապուկում ընտրեք «Ներմուծել», ապա ընտրեք ֆայլ՝ Anki (.apkg), Excel (.xlsx) կամ CSV, և համապատասխանեցրեք սյունակները։ Համակարգչով քարտեր գրելու համար օգտագործեք «Աղյուսակի կաղապար»։ Anki ֆայլերի նկարներն ու ձայները չեն ներմուծվում։';

  @override
  String get faqNotesQ => 'Ի՞նչ կարող են անել նշումները';

  @override
  String get faqNotesA =>
      'Գրեք ազատ՝ ստուգաթերթերով և ձևաչափմամբ, ամրացրեք կամ ընտրյալ դարձրեք կարևոր նշումները, ավելացրեք պիտակներ և կապեք նշումները առաջադրանքների հետ։ Խոսափողի կոճակը թույլ է տալիս թելադրել։ Նոր նշումը կարող է սկսվել կաղապարից (դասախոսություն, գրքի ամփոփում, օրագիր, շաբաթական պլան), իսկ նկարի կոճակն ավելացնում է լուսանկարներ։';

  @override
  String get faqHabitsQ => 'Ինչպե՞ս են հաշվվում սովորությունների շարքերը';

  @override
  String get faqHabitsA =>
      'Օրը հաշվվում է, երբ պլանավորված օրը հասնում եք սովորության թիրախին։ Սովորությունը դադարեցնելը պահպանում է շարքը։ Յուրաքանչյուր սովորություն կարող է ունենալ իր հիշեցման ժամը։';

  @override
  String get faqGoalsQ => 'Ինչպե՞ս են նպատակները հետևում առաջընթացին';

  @override
  String get faqGoalsA =>
      'Տվեք նպատակին թիրախային քանակ և միավոր, ապա գրանցեք առաջընթացը։ Դրա քարտը ցույց է տալիս, թե որքան եք առաջ գնացել և որքան է մնացել մինչև վերջնաժամկետը։';

  @override
  String get faqProjectsQ => 'Ինչի՞ համար են նախագծերը';

  @override
  String get faqProjectsA =>
      'Խմբավորեք առաջադրանքները նախագծի տակ, ավելացրեք ամսաթվով փուլեր և հետևեք ընդհանուր առաջընթացին։ Փուլերը երևում են նաև օրացույցում։';

  @override
  String get faqInsightsQ => 'Ի՞նչ է ցույց տալիս Վերլուծությունը';

  @override
  String get faqInsightsA =>
      'Ձեր կենտրոնացման ժամանակը, ավարտված առաջադրանքներն ու ուսումը ըստ օրերի և շաբաթների՝ նուրբ առաջարկներով։ Ամեն ինչ հաշվարկվում է ձեր հեռախոսում։';

  @override
  String get faqSpacesQ => 'Որտե՞ղ են բոլոր բաժինները';

  @override
  String get faqSpacesA =>
      '«Բաժիններ»-ը թվարկում է հավելվածի յուրաքանչյուր մասը (նշումներ, կապուկներ, սովորություններ, նպատակներ, նախագծեր, ձայներ և այլն), որպեսզի հիմնական վահանակը պարզ մնա։';

  @override
  String get faqBackupQ => 'Ինչպե՞ս են պահուստավորվում իմ տվյալները';

  @override
  String get faqBackupA =>
      'Ամեն օր հավելվածը լուռ պահում է գաղտնագրված պատճեն այս հեռախոսում և պահպանում վերջին 7-ը։ Կարգավորումներում կարող եք նաև արտահանել գաղտնաբառով պաշտպանված պահուստային ֆայլ և վերականգնել այն այլ հեռախոսում։';

  @override
  String get faqPrayerQ => 'Ինչպե՞ս են աշխատում աղոթքի ժամերը';

  @override
  String get faqPrayerA =>
      'Ընտրեք ձեր քաղաքը Կարգավորումներ → Աղոթքի ժամեր բաժնում։ Ժամերը հաշվարկվում են հեռախոսում այնտեղ կիրառվող մեթոդով, և կարող եք փոխել մեթոդը և Ասրի դպրոցը։ Կարող եք ծանուցում ստանալ յուրաքանչյուր աղոթքին, իսկ ընթացող կենտրոնացման սեանսը դադարում է։';

  @override
  String get faqPrivacyQ => 'Որտե՞ղ են պահվում իմ տվյալները';

  @override
  String get faqPrivacyA =>
      'Միայն ձեր հեռախոսում՝ գաղտնագրված տվյալների բազայում։ Հաշիվ և հետևում չկա։ Ինտերնետն օգտագործում են միայն ձեր իսկ միացրած գործառույթները, օրինակ՝ ընտրովի օգնականը։';

  @override
  String get faqAssistantQ => 'Ի՞նչ է օգնականը';

  @override
  String get faqAssistantA =>
      'Ընտրովի օգնական, որը Կարգավորումներում միացնում եք ձեր սեփական ԱԲ ծառայությանը։ Լռելյայն անջատված է և հարցնում է՝ նախքան նշման որևէ տեքստ ուղարկելը։';

  @override
  String get tourPlanTitle => 'Պլանավորեք ձեր օրը';

  @override
  String get tourPlanBody =>
      'Առաջադրանքներ, օրացույց և սովորություններ մեկ հանգիստ վայրում։ Սկսեք յուրաքանչյուր առավոտ «Սկսել իմ օրը»-ով։';

  @override
  String get tourFocusTitle => 'Կենտրոնացեք խորապես';

  @override
  String get tourFocusBody =>
      'Ժամանակավորված սեանսներ՝ բնության իրական ձայներով, «Չանհանգստացնել»-ով և նուրբ ավարտի հնչյուններով։';

  @override
  String get tourLearnTitle => 'Սովորեք ընդմիշտ';

  @override
  String get tourLearnBody =>
      'Քարտեր ընդմիջումներով կրկնությամբ, խոսք բազմաթիվ լեզուներով և ներմուծում Anki-ից կամ Excel-ից։';

  @override
  String get helpTitle => 'Օգնություն և հարցեր';

  @override
  String get helpOpen => 'Բացել';

  @override
  String get helpTour => 'Անցնել ծանոթացումը';

  @override
  String get tourNext => 'Հաջորդը';

  @override
  String get tourDone => 'Սկսենք';

  @override
  String get transferColTitle => 'Վերնագիր';

  @override
  String get transferColNotes => 'Նշումներ';

  @override
  String get transferColBody => 'Տեքստ';

  @override
  String get transferColDue => 'Վերջնաժամկետ';

  @override
  String get transferColPriority => 'Առաջնահերթություն (0-3)';

  @override
  String get transferColDone => 'Արված է';

  @override
  String get transferColProject => 'Նախագիծ';

  @override
  String get transferColCategory => 'Կատեգորիա';

  @override
  String get transferTitle => 'Ներմուծում և արտահանում';

  @override
  String get transferSaveAs => 'Պահել որպես';

  @override
  String get transferImport => 'Ներմուծել ֆայլից';

  @override
  String get transferImportTasksHint =>
      'Excel, CSV կամ աղյուսակ Word-ում։ Սյունակներ՝ վերնագիր, վերջնաժամկետ (2026-12-31), առաջնահերթություն 0-3, արված, նախագիծ, նշումներ։ Հավելվածում արդեն եղած առաջադրանքները բաց են թողնվում։';

  @override
  String get transferImportNotesHint =>
      'Word, Markdown կամ տեքստային ֆայլերը դառնում են նշում։ Excel կամ CSV՝ մեկ նշում յուրաքանչյուր տողի համար (վերնագիր, տեքստ)։';

  @override
  String get transferSaved => 'Ֆայլը պահվեց';

  @override
  String get transferFailed => 'Ֆայլը չհաջողվեց ստեղծել։ Ոչինչ չի փոխվել։';

  @override
  String get transferUnsupported =>
      'Այս ֆայլը հնարավոր չէ կարդալ այստեղ։ Օգտագործեք Excel, CSV, Word, Markdown կամ տեքստ։';

  @override
  String transferImported(int added) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'Ավելացվեց $added',
      one: 'Ավելացվեց $added',
      zero: 'Ավելացնելու նոր բան չկա',
    );
    return '$_temp0';
  }

  @override
  String get transferFormatText => 'Տեքստ';

  @override
  String get transferAllNotes => 'Բոլոր նշումները';

  @override
  String get transferThisNote => 'Այս նշումը';

  @override
  String get transferDeckFormats => 'Պահել որպես Excel, Word կամ PDF';

  @override
  String get faqFilesQ => 'Կարո՞ղ եմ օգտագործել Excel, Word կամ PDF ֆայլեր';

  @override
  String get faqFilesA =>
      'Այո։ «Առաջադրանքներ» և «Նշումներ» բաժինների վերևում կա ներմուծման և արտահանման կոճակ (երկու սլաք), իսկ յուրաքանչյուր կապուկում այն ընտրացանկում է։ Պահեք որպես Excel, CSV, Word կամ PDF, կամ բերեք Excel, CSV, Word, Markdown կամ տեքստային ֆայլեր։ Սյունակների անունները կարող են լինել հավելվածի ցանկացած լեզվով, իսկ պահված ֆայլերը միշտ կարելի է կրկին ներմուծել։';

  @override
  String get tplLecture => 'Դասախոսություն';

  @override
  String get tplBook => 'Գրքի ամփոփում';

  @override
  String get tplJournal => 'Օրագիր';

  @override
  String get tplWeek => 'Շաբաթական պլան';

  @override
  String get tplLectureBody => '## Հիմնական կետեր\n- \n\n## Հարցեր\n- [ ] \n\n## Ամփոփում\n';

  @override
  String get tplBookBody =>
      '## Հիմնական գաղափար\n\n## Ինչ սովորեցի\n- \n\n## Մեջբերումներ\n> \n\n## Կիրառելու համար\n- [ ] \n';

  @override
  String get tplJournalBody =>
      '## Շնորհակալ եմ\n- \n\n## Այսօրվա կենտրոնացումը\n- [ ] \n\n## Նշումներ\n';

  @override
  String get tplWeekBody =>
      '## Այս շաբաթվա նպատակները\n- [ ] \n\n### Շաբաթ\n- [ ] \n\n### Կիրակի\n- [ ] \n\n### Երկուշաբթի\n- [ ] \n\n### Երեքշաբթի\n- [ ] \n\n### Չորեքշաբթի\n- [ ] \n\n### Հինգշաբթի\n- [ ] \n\n### Ուրբաթ\n- [ ] \n';

  @override
  String get tplHint => 'Սկսել կաղապարից';

  @override
  String get noteImage => 'Նկար';

  @override
  String get noteAddImage => 'Ավելացնել նկար';

  @override
  String get noteImageUnreadable => 'Այս ֆայլը հավելվածի կողմից ընթեռնելի նկար չէ։';

  @override
  String get noteImageTooLarge => 'Այս նկարը չափազանց մեծ է։';

  @override
  String get examSet => 'Սահմանել քննության ամսաթիվը';

  @override
  String get examDate => 'Քննության ամսաթիվ';

  @override
  String get examToday => 'Քննությունն այսօր է։ Հաջողություն։';

  @override
  String examInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Քննությանը մնաց $count օր',
      one: 'Քննությունը վաղն է',
      zero: 'Քննությանը մնաց $count օր',
    );
    return '$_temp0';
  }

  @override
  String examNewPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'սովորել $count նոր քարտ օրական',
      one: 'սովորել $count նոր քարտ օրական',
    );
    return '$_temp0';
  }

  @override
  String get examAllLearnt => 'բոլոր քարտերը սովորված են, շարունակեք կրկնել';

  @override
  String examRaiseLimit(int count) {
    return 'Ցույց տալ $count նոր քարտ օրական';
  }

  @override
  String get backupDriveHint =>
      'Առցանց պատճեն պահելու համար հաջորդ բացվող պահման էկրանին ընտրեք Google Drive (կամ այլ ամպային հավելված)։';

  @override
  String get flashShareDeck => 'Կիսվել կապուկով ընկերոջ հետ';

  @override
  String get flashReorderHint => 'Բռնեք բռնակը և քաշեք քարտը՝ տեղափոխելու համար։';

  @override
  String get flashDragHandle => 'Քաշեք՝ տեղափոխելու համար';

  @override
  String get reportTitle => 'Ամսական հաշվետվություն';

  @override
  String get reportFocus => 'Կենտրոնացման ժամանակ';

  @override
  String reportSessions(int count) {
    return '$count սեանս';
  }

  @override
  String reportBestDay(String day, String time) {
    return 'Լավագույն օր՝ $day ($time)';
  }

  @override
  String reportActiveDays(int count) {
    return '$count ակտիվ օր';
  }

  @override
  String get reportCards => 'Կրկնված քարտեր';

  @override
  String reportCardsKnown(String percent) {
    return '$percent հիշված';
  }

  @override
  String get reportTasks => 'Ավարտված առաջադրանքներ';

  @override
  String get reportHabits => 'Սովորությունների նշումներ';

  @override
  String get reportEmpty => 'Այս ամիս դեռ ոչինչ չի գրանցվել։';

  @override
  String get reportSave => 'Պահել որպես PDF կամ Word';

  @override
  String get reportPrevMonth => 'Նախորդ ամիս';

  @override
  String get reportNextMonth => 'Հաջորդ ամիս';

  @override
  String get careTitle => 'Հեռախոսի և տվյալների խնամք';

  @override
  String get storageTitle => 'Հիշողություն';

  @override
  String get storageSubtitle => 'Ինչն է տեղ զբաղեցնում և չօգտագործվող նկարների մաքրում';

  @override
  String get storagePictures => 'Նկարներ նշումներում';

  @override
  String get storageCardMedia => 'Պատկերներ և աուդիո քարտերում';

  @override
  String get storageText => 'Նշումների տեքստ';

  @override
  String get storageFree => 'Ազատ տեղ հեռախոսում';

  @override
  String get storageLow =>
      'Ձեր հեռախոսը գրեթե լիքն է։ Ազատեք տեղ, որպեսզի պահուստավորումն ու հիշեցումները շարունակեն աշխատել։';

  @override
  String storageUnused(int count, String size) {
    return '$count չօգտագործվող նկար ($size)';
  }

  @override
  String get storageNoUnused => 'Չօգտագործվող նկարներ չկան։ Ամեն ինչ կարգին է։';

  @override
  String get storageClean => 'Հեռացնել չօգտագործվող նկարները';

  @override
  String storageCleaned(int count) {
    return 'Հեռացվեց $count նկար';
  }

  @override
  String get storageHint =>
      'Նկարները համարվում են չօգտագործվող միայն այն դեպքում, երբ ոչ մի նշում դրանք չի ցուցադրում, ներառյալ աղբարկղի նշումները։';

  @override
  String get batteryTitle => 'Պահպանել հիշեցումների աշխատանքը';

  @override
  String get batterySubtitle => 'Որոշ հեռախոսներ կանգնեցնում են հավելվածները ֆոնում։ Ստուգեք ձերը։';

  @override
  String get batteryStatusOk =>
      'Մարտկոցի խնայողությունը չի սահմանափակում այս հավելվածը։ Հիշեցումներն ու ձայները պետք է ժամանակին գան։';

  @override
  String get batteryStatusLimited =>
      'Մարտկոցի խնայողությունը կարող է կանգնեցնել այս հավելվածը ֆոնում, ուստի հիշեցումներն ու ձայները կարող են ուշանալ կամ բացակայել։';

  @override
  String get batteryOpen => 'Բացել մարտկոցի կարգավորումները';

  @override
  String get batteryOpenApp => 'Բացել հավելվածի կարգավորումները';

  @override
  String get batteryGeneric =>
      'Մարտկոցի կարգավորումներում ընտրեք այս հավելվածը և սահմանեք «Անսահմանափակ» (կամ «Չօպտիմալացնել»)։';

  @override
  String get batteryXiaomi =>
      'Xiaomi / Redmi / POCO՝ բացեք նաև Անվտանգություն › Թույլտվություններ › Ինքնագործարկում և միացրեք այս հավելվածը, իսկ Մարտկոցի խնայողությունը սահմանեք «Առանց սահմանափակումների»։';

  @override
  String get batteryOppo =>
      'Oppo / Realme / OnePlus՝ բացեք Մարտկոց › այս հավելվածը և թույլատրեք ֆոնային գործունեությունն ու ինքնագործարկումը. կողպեք հավելվածը վերջին հավելվածների ցանկում։';

  @override
  String get batterySamsung =>
      'Samsung՝ Մարտկոց › Ֆոնային օգտագործման սահմանափակումներ՝ հեռացրեք այս հավելվածը «Քնած հավելվածներ» և «Խոր քնած հավելվածներ» ցանկերից։';

  @override
  String get batteryHuawei =>
      'Huawei / Honor՝ Հավելվածի գործարկում › այս հավելվածը › կառավարել ձեռքով, և թույլատրեք ինքնագործարկում, երկրորդային գործարկում և աշխատանք ֆոնում։';

  @override
  String get batteryVivo =>
      'Vivo / iQOO՝ Մարտկոց › Ֆոնային էներգասպառում › թույլատրեք այս հավելվածը և միացրեք ինքնագործարկումը թույլտվություններում։';

  @override
  String get whatsNewTitle => 'Ինչ նոր կա';

  @override
  String get whatsNewSubtitle => 'Վերջին փոփոխությունները մի քանի տողով';

  @override
  String get whatsNewDone => 'Հասկանալի է';

  @override
  String get whatsNewOrderTitle => 'Քաշեք քարտերը ձեր սեփական հերթականությամբ';

  @override
  String get whatsNewOrderBody =>
      'Կապուկում ընտրեք Դասավորել › Իմ հերթականությունը, ապա բռնեք բռնակը և քաշեք։';

  @override
  String get whatsNewSpeechTitle => 'Բարձրախոս քարտի յուրաքանչյուր կողմում';

  @override
  String get whatsNewSpeechBody =>
      'Հպեք դրան՝ բառը կամ թարգմանությունը լսելու համար։ Արագությունը, կրկնություններն ու ձայնը կրկնության ընտրացանկում են։ Լեզուն որոշվում է տեքստից։';

  @override
  String get whatsNewReportTitle => 'Ամսական հաշվետվություն';

  @override
  String get whatsNewReportBody =>
      'Վերլուծությունում հպեք հաշվետվության պատկերակին՝ ամիսը տեսնելու և այն PDF կամ Word ձևաչափով պահելու համար։';

  @override
  String get whatsNewCareTitle => 'Հեռախոսի և տվյալների խնամք';

  @override
  String get whatsNewCareBody =>
      'Կարգավորումներում այժմ կա հիշողության էջ՝ նկարների մաքրումով, և մարտկոցի ուղեցույց ձեր հեռախոսի ապրանքանիշի համար։';

  @override
  String get whatsNewSoundTitle => 'Ավելի հանգիստ ձայներ';

  @override
  String get whatsNewSoundBody =>
      'Բնության ձայներն ավելի մեղմ ու հանգիստ են, իսկ նկարներով քարտերն ավելի գեղեցիկ։';

  @override
  String autoBackupCheckOk(String date) {
    return 'Ստուգվել է $date՝ վերջին պահուստային պատճենը ճիշտ է բացվում։';
  }

  @override
  String autoBackupCheckFixed(String date) {
    return 'Ստուգվել է $date՝ հայտնաբերվել է վնասված պահուստային պատճեն և փոխարինվել նորով։';
  }

  @override
  String autoBackupCheckFailed(String date) {
    return 'Ստուգվել է $date՝ վերջին պահուստային պատճենը չհաջողվեց բացել։ Պահեք պահուստային ֆայլ ինքներդ Կարգավորումներից։';
  }

  @override
  String smartReviewTimeTitle(String time) {
    return 'Սովորաբար սովորում եք մոտ $time-ին';
  }

  @override
  String get smartReviewTimeUse => 'Օգտագործել';

  @override
  String get widgetNewNote => 'Նոր նշում';

  @override
  String get noteConnections => 'Պիտակներ, հղումներ և առաջադրանքներ';

  @override
  String get navCards => 'Քարտեր';

  @override
  String get studyAnswerWay => 'Ինչպես պատասխանել';

  @override
  String get studyMorePractice => 'Լրացուցիչ վարժանք';

  @override
  String get studySessionSettings => 'Սեանսի կարգավորումներ';

  @override
  String get focusAdjustTitle => 'Ձեր սեանսը';

  @override
  String get focusPresetsTitle => 'Պատրաստի';

  @override
  String get focusPresetStudy => 'Ուսում';

  @override
  String get focusPresetDeep => 'Խորը աշխատանք';

  @override
  String get focusPresetQuick => 'Արագ սպրինտ';

  @override
  String get focusPresetReading => 'Ընթերցանություն';

  @override
  String get focusPresetWorkout => 'Մարզման փուլեր';

  @override
  String get focusAdjustMinutes => 'Կենտրոնացման տևողություն';

  @override
  String get focusAdjustBreak => 'Ընդմիջման տևողություն';

  @override
  String get focusAdjustRounds => 'Փուլեր';

  @override
  String get focusRoundsOpen => 'Առանց սահմանի';

  @override
  String focusMinutesShort(String n) {
    return '$n ր';
  }

  @override
  String get focusTapToAdjust => 'Հպեք՝ ժամանակը փոխելու համար';

  @override
  String get flashArrangeDecks => 'Դասավորել կապուկները';

  @override
  String speechVoiceNumber(String n) {
    return 'Ձայն $n';
  }

  @override
  String focusFlowBreakOffer(String m) {
    return 'Լավ հոսք էր։ Հանգստանա՞լ $m ր։';
  }

  @override
  String get focusFlowBreakStart => 'Սկսել ընդմիջումը';

  @override
  String get focusCalmPacing => 'Հանգիստ տեմպ';

  @override
  String get focusCalmPacingHint => 'Միայն ամբողջական րոպեներ և օղակը, առանց վայրկյանների տկտկոցի';

  @override
  String get focusImmersive => 'Ընկղման ռեժիմ';

  @override
  String notesMovedToNotebook(String name) {
    return 'Տեղափոխվեց $name';
  }

  @override
  String get notesDragHint => 'Բռնեք նշումը և քաշեք տետրի վրա';

  @override
  String get wordsTitle => 'Վերանվանել բառերը';

  @override
  String get wordsSubtitle => 'Օգտագործեք ձեր բառը հավելվածի ցանկացած տեքստի համար';

  @override
  String get wordsHint =>
      'Հպեք տեքստին՝ այն փոխելու համար։ Ձեր բառերը կիրառվում են միայն այս լեզվի համար և պահվում են պահուստային պատճեններում։';

  @override
  String get wordsSearch => 'Որոնել տեքստեր';

  @override
  String get wordsChangedOnly => 'Միայն փոփոխվածները';

  @override
  String wordsOriginal(String text) {
    return 'Բնօրինակ՝ $text';
  }

  @override
  String get wordsReset => 'Օգտագործել բնօրինակը';

  @override
  String get wordsResetAll => 'Վերականգնել բոլոր բառերը';

  @override
  String get wordsResetAllConfirm => 'Այս լեզվի բոլոր տեքստերը կվերադառնան բնօրինակին։';

  @override
  String get wordsNone => 'Տեքստ չգտնվեց';

  @override
  String get settingsLanguageSearch => 'Որոնել լեզուներ';

  @override
  String get settingsLanguageNoMatch => 'Համապատասխան լեզու չկա';

  @override
  String get soundsMyMusic => 'Ձեր աուդիոն';

  @override
  String get soundsMusicHint =>
      'Նվագեք աուդիո ֆայլ ձեր հեռախոսից։ Ոչինչ չի պատճենվում կամ վերբեռնվում։';

  @override
  String get soundsChooseMusic => 'Ընտրել աուդիո';

  @override
  String get soundsRemoveMusic => 'Հեռացնել աուդիոն';

  @override
  String get wordPacksTitle => 'Լեզուների ուսուցում';

  @override
  String get wordPacksHint =>
      'Բառացանկեր ըստ թեմաների։ Ներբեռնեք միայն ցանկալի լեզուն, ապա ազատ խմբագրեք կամ ջնջեք քարտերը։';

  @override
  String get wordPacksFailed => 'Չհաջողվեց ներբեռնել։ Ստուգեք կապը։';

  @override
  String get wordPacksEmpty => 'Այս լեզվի բառերը դեռ պատրաստվում են։';

  @override
  String get flashViewTable => 'Աղյուսակ';

  @override
  String get flashViewCards => 'Քարտեր';

  @override
  String get flashSort => 'Դասավորել';

  @override
  String get flashSortNewest => 'Նախ նորերը';

  @override
  String get flashSortAlpha => 'Ա-ից Ֆ';

  @override
  String get flashSortDue => 'Նախ ժամկետով';

  @override
  String get flashSortHard => 'Նախ ամենադժվարները';

  @override
  String get flashStudyNow => 'Սովորել';

  @override
  String get flashSortManual => 'Իմ հերթականությունը (քաշել)';

  @override
  String get flashReorderNeedsAll => 'Մաքրեք որոնումն ու զտիչները՝ քարտերը քաշելու համար։';

  @override
  String get flashDeckActions => 'Կապուկի ընտրանքներ';

  @override
  String get starterBrowse => 'Պատրաստի կապուկներ';

  @override
  String get starterBrowseHint => 'Ավելացրեք մեկ հպումով և սկսեք սովորել';

  @override
  String get dashOpenDecks => 'Բացել ձեր քարտերը';

  @override
  String get flashGamesTitle => 'Խաղեր';

  @override
  String get gameMatchTitle => 'Համապատասխանեցրու զույգերը';

  @override
  String get gameDrillTitle => 'Արագ վարժանք';

  @override
  String get gameMatchHint => 'Սեղմեք բառին, ապա նրա իմաստին։';

  @override
  String get gameNeedCards => 'Այս խաղը խաղալու համար ավելացրեք առնվազն 4 քարտ։';

  @override
  String get gamePlayAgain => 'Խաղալ նորից';

  @override
  String get gameTypeTitle => 'Մուտքագրել պատասխանը';

  @override
  String get gameTypeUnsupported =>
      'Այս քարտերը դժվար է մուտքագրել (կանջի կամ կանա)։ Փորձեք «Համապատասխանեցրու զույգերը» կամ «Արագ վարժանք»։';

  @override
  String gameBest(int percent) {
    return 'Լավագույնը՝ $percent%';
  }

  @override
  String get gameDailyTitle => 'Օրվա փուլ';

  @override
  String get gameDailyHint => 'Ձեր ամենադժվար 10 քարտերը յուրաքանչյուր հավաքածուից։';

  @override
  String get gameBlitzTitle => 'Ժամանակային մարտահրավեր';

  @override
  String get gameLevelBronze => 'Բրոնզ';

  @override
  String get gameLevelSilver => 'Արծաթ';

  @override
  String get gameLevelGold => 'Ոսկի';

  @override
  String get gameSentenceTitle => 'Լրացրու նախադասությունը';

  @override
  String get gameNeedSentences =>
      'Այս խաղը խաղալու համար ավելացրու առնվազն 4 քարտ, որոնց օրինակը պարունակում է բառը։';

  @override
  String get gameStatsTitle => 'Խաղեր';

  @override
  String gameRoundsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count փուլ',
      one: '$count փուլ',
    );
    return '$_temp0';
  }

  @override
  String get faqGamesQ => 'Ի՞նչ են խաղերը';

  @override
  String get faqGamesA =>
      'Վեց խաղ վարժեցնում է քարտաշարը՝ առանց դիպչելու կրկնության ժամանակացույցին։ Օրվա փուլը խառնում է բոլոր քարտաշարերի ամենադժվար քարտերը։ Մեդալները ցույց են տալիս լավագույն արդյունքդ՝ բրոնզ 60%, արծաթ 80%, ոսկի 95%։';

  @override
  String get inviteFriendTitle => 'Հրավիրիր ընկերոջդ';

  @override
  String gameShareChallenge(int right, int total, String game) {
    return '«$game» խաղում ստացա $right $total-ից։ Կարո՞ղ ես հաղթել ինձ';
  }

  @override
  String get notifDailyRoundTitle => 'Օրվա փուլը պատրաստ է';

  @override
  String get notifDailyRoundBody => 'Կարճ խաղը թարմ է պահում քո բառերը։';

  @override
  String get settingsDailyRoundReminder => 'Օրվա փուլի հիշեցում';

  @override
  String get settingsDailyRoundReminderHint =>
      'Օրը մեկ անգամ, միայն երբ 4 քարտ կարելի է խաղալ։ Լռելյայն անջատված է։';

  @override
  String get packTopicHome => 'Տուն';

  @override
  String get packTopicLife => 'Կյանք';

  @override
  String get packTopicStudy => 'Ուսում';

  @override
  String get packTopicWorld => 'Աշխարհ';

  @override
  String get packTopicStudyWork => 'Ուսում և աշխատանք';

  @override
  String get packTopicDailyLife => 'Առօրյա կյանք';

  @override
  String get packTopicBasics => 'Հիմունքներ';

  @override
  String get packTopicAdvanced => 'Առաջադեմ թեմաներ';

  @override
  String get packTopicTravel => 'Ճանապարհորդություն';

  @override
  String get packTopicWork => 'Աշխատանք';

  @override
  String get packTopicHealth => 'Առողջություն';

  @override
  String get packTopicCareerTravel => 'Կարիերա և ճանապարհորդություն';

  @override
  String get packTopicSocietyTech => 'Հասարակություն և տեխնոլոգիա';

  @override
  String get packTopicFoodDrink => 'Սնունդ և ըմպելիքներ';

  @override
  String get notifBriefTitle => 'Ձեր օրը';

  @override
  String notifBriefTasks(int count) {
    return 'Այսօրվա առաջադրանքներ՝ $count';
  }

  @override
  String notifBriefCards(int count) {
    return 'Կրկնելու քարտեր՝ $count';
  }

  @override
  String notifBriefPrayer(String name, String time) {
    return 'Հաջորդ աղոթքը՝ $name $time';
  }

  @override
  String get settingsMorningBrief => 'Առավոտյան ամփոփում';

  @override
  String get settingsMorningBriefHint =>
      'Այսօրվա առաջադրանքները, կրկնելու քարտերը և հաջորդ աղոթքը մեկ ծանուցման մեջ';

  @override
  String get settingsMorningBriefTime => 'Ամփոփման ժամը';

  @override
  String get reviewTrickyWord => 'Դժվար բառ';

  @override
  String get reviewCalmVisuals => 'Աչքի հարմարավետություն';

  @override
  String get reviewTravelMode => 'Ուղևորության ռեժիմ';

  @override
  String get engagePromptTitle => 'Deep Focus-ը օգնու՞մ է ձեզ';

  @override
  String get engagePromptBody =>
      'Եթե այն օգնում է ուսմանը, արագ գնահատականը կամ ընկերոջ հետ կիսվելը մեզ համար շատ կարևոր է։';

  @override
  String get engageRate => 'Գնահատել հավելվածը';

  @override
  String get engageDone => 'Այլևս չհարցնել';

  @override
  String engageShareAchievement(int minutes) {
    return 'Հենց նոր ավարտեցի $minutes րոպեանոց կենտրոնացման սեանս առանց շեղման Deep Focus-ում 🎯\nՕֆլայն ուսումնական ժամաչափ, խելացի քարտեր և օրվա պլանավորիչ․';
  }

  @override
  String get engageShareGeneral =>
      'Ավելի խելացի եմ սովորում Deep Focus-ով՝ օֆլայն Pomodoro ժամաչափ, խելացի քարտեր և առաջադրանքներ մեկ հանգիստ հավելվածում 📚✨\nՓորձեք անվճար Google Play-ում․';

  @override
  String engageShareStreak(int days) {
    return 'Deep Focus-ում հասա $days օր անընդմեջ սովորելու շարքի 📚✨\nԱնվճար ձևավորեք կենտրոնացման սովորույթ․';
  }

  @override
  String get engageShareNotes =>
      'Կիսվում եմ Deep Focus-ով պատրաստած ուսումնական նոթերովս 📖💡\nԲեռնեք անվճար Google Play-ից և սովորեք ավելի խելացի առանց ինտերնետի․';

  @override
  String get engageShareChallenge =>
      'Այսօրվա ուսումնական մարտահրավեր․ քանի րոպե կենտրոնացում կարող եք կատարել։ ⏱️🚀\nՄիացեք ինձ Deep Focus-ում (անվճար օֆլայն ժամաչափ և քարտեր)․';

  @override
  String engageShareBadge(String badge) {
    return 'Deep Focus-ում ստացա «$badge» կրծքանշանը 🏅\nԱնվճար ձևավորեք կենտրոնացման սովորույթ․';
  }

  @override
  String engageStreakTitle(int days) {
    return '$days օր անընդմեջ սովորելու շարք։';
  }

  @override
  String get engageBadgeFocus => '5 ժամ կենտրոնացում';

  @override
  String get engageBadgeCards => '100 քարտ կրկնված';

  @override
  String get engageInviteStudy => 'Հրավիրեք ընկերոջը միասին սովորելու';

  @override
  String engageShareWeekly(String time) {
    return 'Այս շաբաթ ես $time կենտրոնացած սովորեցի Deep Focus-ով 📚✨\nԱնվճար ձևավորիր կենտրոնացման սովորույթ՝';
  }

  @override
  String get flashSubtitle => 'Կազմակերպիր քո քարտերը և սովորիր խելացի';

  @override
  String get tasksAddNewButton => 'Ավելացնել նոր առաջադրանք';

  @override
  String get focusReset => 'Զրոյացնել';

  @override
  String backupLast(String when) {
    return 'Վերջին կրկնօրինակը՝ $when';
  }

  @override
  String get backupTitle => 'Պահուստավորել իմ տվյալները';

  @override
  String get backupDesc => 'Ամեն ինչի պատճենը։ Գաղտնաբառը պարտադիր չէ։';

  @override
  String backupPasswordOptionalHint(int count) {
    return 'Ըստ ցանկության։ Թողեք դատարկ՝ առանց գաղտնաբառի, կամ օգտագործեք առնվազն $count նիշ։ Կորած գաղտնաբառը հնարավոր չէ վերականգնել։';
  }

  @override
  String get engageShareTasks =>
      'Օրս պլանավորում եմ Deep Focus-ով՝ առաջադրանքներ և հանգիստ կենտրոնացման ժամաչափ մեկ պարզ հավելվածում ✅\nՓորձեք անվճար Google Play-ում․';

  @override
  String get engageShareGoals =>
      'Deep Focus-ով առաջ եմ գնում դեպի նպատակներս՝ փոքր քայլեր, հանգիստ հետևելով 🎯\nՓորձեք անվճար Google Play-ում․';

  @override
  String get engageShareSounds =>
      'Deep Focus-ում կենտրոնանում եմ բնության հանգիստ հնչյուններով՝ անձրև, օվկիանոսի ալիքներ և անտառի թռչուններ 🌿\nՓորձեք անվճար Google Play-ում․';

  @override
  String get pairTitle => 'Լեզուների զույգ';

  @override
  String get pairLearn => 'Սովորում եմ';

  @override
  String get pairMine => 'Իմ լեզուն';

  @override
  String get pairSwap => 'Փոխանակել լեզուները';

  @override
  String get sectionsMyWords => 'Իմ բառերը';

  @override
  String get sectionsBrowse => 'Բաժիններ';

  @override
  String get sectionsAll => 'Բոլոր բառերը';

  @override
  String get sectionsAsCards => 'Ցուցադրել որպես քարտեր';

  @override
  String get sectionsAsList => 'Ցուցադրել որպես ցանկ';

  @override
  String get sectionsNew => 'Նոր բաժին';

  @override
  String get sectionsName => 'Բաժնի անունը';

  @override
  String get sectionsHidden => 'Թաքնված բաժիններ';

  @override
  String get sectionsHide => 'Թաքցնել';

  @override
  String get sectionsRename => 'Վերանվանել';

  @override
  String get sectionsMerge => 'Միավորել…';

  @override
  String get sectionsMove => 'Տեղափոխել բաժին';

  @override
  String get sectionsStudyThis => 'Սովորել այս բաժինը';

  @override
  String get sectionsStudyAll => 'Սովորել ամենը';

  @override
  String get sectionsEmpty => 'Այստեղ դեռ ոչինչ չկա';

  @override
  String get sectionsShowStats => 'Ցույց տալ վիճակագրությունը վերևում';

  @override
  String get moduleReading => 'Ընթերցանության վարժանք';

  @override
  String get readingEmpty =>
      'Տեղադրեք տեքստ կամ ներմուծեք ֆայլ՝ ընթերցանություն և լսողություն մարզելու համար։';

  @override
  String get readingAddText => 'Ավելացնել տեքստ';

  @override
  String get readingPasteHint => 'Տեղադրեք կամ մուտքագրեք ձեր տեքստն այստեղ';

  @override
  String get readingCleanText => 'Մաքրել տեքստը';

  @override
  String get readingTitleHint => 'Վերնագիր (ըստ ցանկության)';

  @override
  String get readingImportFile => 'Ներմուծել ֆայլ';

  @override
  String readingFormats(String formats) {
    return 'Աջակցվող ֆայլեր՝ $formats';
  }

  @override
  String get readingSaveRead => 'Պահել և կարդալ';

  @override
  String get readingDeleteText => 'Ջնջե՞լ այս տեքստը։';

  @override
  String get readingProblemEncrypted => 'Այս PDF-ը պաշտպանված է և չի կարող կարդացվել։';

  @override
  String get readingProblemTooLarge => 'Այս ֆայլը չափազանց մեծ է բացելու համար (սահմանը՝ 40 ՄԲ)։';

  @override
  String get readingTruncated => 'Տեքստը շատ երկար էր, ուստի պահվել է միայն առաջին մասը։';

  @override
  String get readingModeWord => 'Բառ';

  @override
  String get readingModePhrase => 'Բառակապակցություն';

  @override
  String get readingModeSentence => 'Նախադասություն';

  @override
  String get readingModeParagraph => 'Պարբերություն';

  @override
  String readingTimeLeft(String time) {
    return 'Մնացել է $time';
  }

  @override
  String get readingPracticeTitle => 'Վարժանք';

  @override
  String get readingRamp => 'Աստիճանական արագացում';

  @override
  String get readingBookmarks => 'Էջանիշեր';

  @override
  String get readingChapters => 'Գլուխներ';

  @override
  String get readingAutoScroll => 'Հետևել ընթերցանությանը';

  @override
  String get readingFocusDim => 'Մթագնել մնացած տեքստը';

  @override
  String get readingStyleTitle => 'Տեքստի ոճ';

  @override
  String get readingFont => 'Տառատեսակ';

  @override
  String get readingAuto => 'Ինքնաշխատ';

  @override
  String get readingFontSerif => 'Սերիֆով';

  @override
  String get readingFontSans => 'Առանց սերիֆի';

  @override
  String get readingSize => 'Չափ';

  @override
  String get readingWeight => 'Հաստություն';

  @override
  String get readingLineSpacing => 'Տողերի միջակայք';

  @override
  String get readingLetterSpacing => 'Տառերի միջակայք';

  @override
  String get readingWordSpacing => 'Բառերի միջակայք';

  @override
  String get readingMargins => 'Կողային լուսանցքներ';

  @override
  String get readingAlign => 'Հավասարեցում';

  @override
  String get readingAlignCenter => 'Կենտրոնում';

  @override
  String get readingAlignJustify => 'Լայնությամբ';

  @override
  String get readingPageColor => 'Էջի գույն';

  @override
  String get readingTextColor => 'Տեքստի գույն';

  @override
  String get readingHighlight => 'Ընդգծում';

  @override
  String get readingCustomTint => 'Սեփական բաց երանգ';

  @override
  String get readingContrastWarn => 'Այս գույնը դժվար կլինի կարդալ այս էջում։';

  @override
  String get readingDuck => 'Խոսելիս նվազեցնել բնության ձայները';

  @override
  String get readingSlowListen => 'Լսել դանդաղ';

  @override
  String get readingSaveCard => 'Պահել որպես քարտ';

  @override
  String get sectionsPhrases => 'Արտահայտություններ';

  @override
  String get sectionsReorder => 'Դասավորել բաժինները';

  @override
  String get listenSpeakTarget => 'Սովորվող լեզուն';

  @override
  String get listenSpeakNative => 'Իմ լեզուն';

  @override
  String get listenSpeakBoth => 'Երկու լեզուները';

  @override
  String get focusBackground => 'Ֆոն';

  @override
  String get focusBgColors => 'Միագույն';

  @override
  String get focusBgDefault => 'Լռելյայն պատկեր';

  @override
  String get faqReadingQ => 'Ինչպե՞ս կարդալ իմ սեփական տեքստերը։';

  @override
  String get faqReadingA =>
      'Բացեք Ընթերցման ստուդիան, ավելացրեք տեքստ կամ ֆայլ և կարդացեք ձեր ձևով։ Հպեք նախադասությանը՝ լսելու և քարտ պահելու համար։ Կարդալիս կարող են հնչել հանգիստ բնության ձայներ։';
}
