// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Deep Focus';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navTasks => 'المهام';

  @override
  String get navFocus => 'التركيز';

  @override
  String get navSpaces => 'المساحات';

  @override
  String get moduleProjects => 'المشاريع';

  @override
  String get moduleNotes => 'الملاحظات';

  @override
  String get moduleFlashcards => 'البطاقات التعليمية';

  @override
  String get moduleGoals => 'الأهداف';

  @override
  String get moduleHabits => 'العادات';

  @override
  String get moduleAnalytics => 'الرؤى';

  @override
  String get moduleSearch => 'البحث';

  @override
  String get moduleAssistant => 'المساعد';

  @override
  String get moduleSettings => 'الإعدادات';

  @override
  String get moduleTrash => 'المهملات';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionEdit => 'تعديل';

  @override
  String get actionDone => 'تم';

  @override
  String get actionAdd => 'إضافة';

  @override
  String get actionCreate => 'إنشاء';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get actionBack => 'رجوع';

  @override
  String get actionUndo => 'تراجع';

  @override
  String get actionRestore => 'استعادة';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionContinue => 'متابعة';

  @override
  String get actionSkip => 'تخطٍّ';

  @override
  String get actionArchive => 'أرشفة';

  @override
  String get actionUnarchive => 'إلغاء الأرشفة';

  @override
  String get actionPin => 'تثبيت';

  @override
  String get actionUnpin => 'إلغاء التثبيت';

  @override
  String get actionMore => 'خيارات إضافية';

  @override
  String get actionClear => 'مسح';

  @override
  String get actionSearch => 'بحث';

  @override
  String get actionSort => 'ترتيب';

  @override
  String get actionShare => 'مشاركة';

  @override
  String get actionImport => 'استيراد';

  @override
  String get actionExport => 'تصدير';

  @override
  String get actionPause => 'إيقاف مؤقت';

  @override
  String get actionResume => 'استئناف';

  @override
  String get actionStart => 'بدء';

  @override
  String get actionStop => 'إيقاف';

  @override
  String get actionComplete => 'إكمال';

  @override
  String get actionDeleteForever => 'حذف نهائي';

  @override
  String get actionEmptyTrash => 'إفراغ المهملات';

  @override
  String get actionUnlink => 'إلغاء الربط';

  @override
  String get actionCustomize => 'تخصيص';

  @override
  String get actionPreview => 'معاينة';

  @override
  String get actionLog => 'تسجيل التقدّم';

  @override
  String get stateLoading => 'جارٍ التحميل…';

  @override
  String get stateSaving => 'جارٍ الحفظ…';

  @override
  String get stateSaved => 'تم الحفظ';

  @override
  String get stateUnsaved => 'تغييرات غير محفوظة';

  @override
  String get errorGenericTitle => 'حدث خطأ ما';

  @override
  String get errorGenericMessage => 'بياناتك في أمان. يُرجى المحاولة مرة أخرى.';

  @override
  String get errorLoadFailed => 'تعذّر تحميل هذا المحتوى.';

  @override
  String get errorSaveFailed => 'تعذّر الحفظ. تغييراتك ما زالت هنا.';

  @override
  String get validationRequired => 'هذا الحقل مطلوب';

  @override
  String get validationTitleRequired => 'يُرجى إدخال عنوان';

  @override
  String get validationNameRequired => 'يُرجى إدخال اسم';

  @override
  String get validationTooLong => 'النص طويل جدًا';

  @override
  String get validationEndBeforeStart => 'يجب أن تكون النهاية بعد البداية';

  @override
  String get validationStartAfterDue => 'يجب أن يكون تاريخ البدء قبل تاريخ الاستحقاق';

  @override
  String get validationPositiveNumber => 'أدخل رقمًا أكبر من الصفر';

  @override
  String get validationDependencyCycle => 'سيؤدي هذا إلى اعتماد دائري';

  @override
  String get validationInvalidRepeat => 'قاعدة التكرار هذه غير صالحة';

  @override
  String get deletedItem => 'نُقل إلى المهملات';

  @override
  String get untitled => 'بلا عنوان';

  @override
  String get noProject => 'بلا مشروع';

  @override
  String get greetingMorning => 'صباح الخير';

  @override
  String get greetingAfternoon => 'نهارك سعيد';

  @override
  String get greetingEvening => 'مساء الخير';

  @override
  String get dashFocusToday => 'تركيز اليوم';

  @override
  String dashFocusOfTarget(String done, String target) {
    return '$done من $target';
  }

  @override
  String get dashStartFocus => 'ابدأ التركيز';

  @override
  String get dashFocusRunning => 'جلسة قيد التقدّم';

  @override
  String get dashTodayTasks => 'مستحقة اليوم';

  @override
  String get dashAgenda => 'جدول الأعمال';

  @override
  String get dashHabits => 'عادات اليوم';

  @override
  String get dashGoals => 'الأهداف';

  @override
  String get dashReview => 'المراجعة';

  @override
  String get dashRecentNotes => 'أحدث الملاحظات';

  @override
  String get dashInsight => 'اقتراح';

  @override
  String get dashSeeAll => 'عرض الكل';

  @override
  String dashCardsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بطاقة مستحقة',
      many: '$count بطاقة مستحقة',
      few: '$count بطاقات مستحقة',
      two: 'بطاقتان مستحقتان',
      one: 'بطاقة واحدة مستحقة',
      zero: 'لا توجد بطاقات مستحقة',
    );
    return '$_temp0';
  }

  @override
  String get dashReviewNow => 'راجع الآن';

  @override
  String get dashCustomizeTitle => 'أقسام لوحة المعلومات';

  @override
  String get dashCustomizeHint => 'اختر ما يظهر في شاشتك الرئيسية.';

  @override
  String get dashSectionFocus => 'التركيز';

  @override
  String get dashSectionToday => 'المهام المستحقة اليوم';

  @override
  String get dashSectionAgenda => 'جدول الأعمال';

  @override
  String get dashSectionHabits => 'العادات';

  @override
  String get dashSectionGoals => 'الأهداف';

  @override
  String get dashSectionReview => 'مراجعة البطاقات';

  @override
  String get dashSectionNotes => 'أحدث الملاحظات';

  @override
  String get dashSectionInsight => 'الاقتراحات';

  @override
  String get quickAddTask => 'مهمة جديدة';

  @override
  String get quickAddNote => 'ملاحظة جديدة';

  @override
  String get quickAddEvent => 'حدث جديد';

  @override
  String get quickStartFocus => 'تركيز';

  @override
  String insightOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لديك $count مهمة متأخرة. ابدأ بالأهم.',
      many: 'لديك $count مهمة متأخرة. ابدأ بالأهم.',
      few: 'لديك $count مهام متأخرة. ابدأ بالأهم.',
      two: 'لديك مهمتان متأخرتان. ابدأ بالأهم.',
      one: 'لديك مهمة متأخرة واحدة. أعد جدولتها أو أنجزها أولًا.',
    );
    return '$_temp0';
  }

  @override
  String insightFocusGap(int minutes) {
    return 'يفصلك $minutes دقيقة عن هدف التركيز اليومي.';
  }

  @override
  String get insightCardsDue => 'راجع بطاقاتك المستحقة الآن ما دامت حاضرة في ذهنك.';

  @override
  String get insightAllClear => 'كل شيء يسير كما يجب. خطّط للغد أو خذ استراحة هادئة.';

  @override
  String insightHabitStreak(String habit) {
    return 'حافظ على سلسلتك: لم تُنجز «$habit» بعد اليوم.';
  }

  @override
  String get focusTitle => 'التركيز';

  @override
  String get focusModePomodoro => 'بومودورو';

  @override
  String get focusModeCountdown => 'مؤقّت';

  @override
  String get focusModeCountUp => 'ساعة إيقاف';

  @override
  String get focusModeOpen => 'مفتوح';

  @override
  String get focusPhaseWork => 'تركيز';

  @override
  String get focusPhaseShortBreak => 'استراحة قصيرة';

  @override
  String get focusPhaseLongBreak => 'استراحة طويلة';

  @override
  String get focusReady => 'جاهز متى شئت';

  @override
  String get focusPaused => 'متوقف مؤقتًا';

  @override
  String get focusRunning => 'في التركيز';

  @override
  String get focusDuration => 'المدة';

  @override
  String get focusLinkTask => 'ربط مهمة';

  @override
  String get focusLinkedTask => 'تعمل على';

  @override
  String get focusNoTask => 'لا توجد مهمة مرتبطة';

  @override
  String focusCycle(int current, int total) {
    return 'الدورة $current من $total';
  }

  @override
  String get focusStartBreak => 'ابدأ الاستراحة';

  @override
  String get focusStartNext => 'ابدأ التركيز التالي';

  @override
  String get focusSessionComplete => 'اكتملت الجلسة';

  @override
  String get focusSessionStopped => 'حُفظت الجلسة';

  @override
  String focusSessionSummary(String duration) {
    return 'ركّزت لمدة $duration.';
  }

  @override
  String get focusAddNote => 'أضف ملاحظة عن هذه الجلسة';

  @override
  String get focusHistory => 'السجل';

  @override
  String get focusNoHistory => 'ستظهر الجلسات المكتملة هنا';

  @override
  String get focusOutcomeCompleted => 'مكتملة';

  @override
  String get focusOutcomeInterrupted => 'أُوقفت مبكرًا';

  @override
  String get focusRecovered => 'استمرت جلستك أثناء إغلاق التطبيق.';

  @override
  String get focusCompletedWhileAway => 'انتهت جلسة أثناء إغلاق التطبيق وتم حفظها.';

  @override
  String get focusNotificationsOff => 'الإشعارات متوقفة. لن يتم تنبيهك عند انتهاء الجلسة.';

  @override
  String get focusBatteryHint =>
      'توقف بعض الأجهزة التطبيقات في الخلفية. يظل المؤقّت دقيقًا، لكن التنبيهات قد تتأخر. اسمح بالاستخدام غير المقيّد للبطارية لتنبيهات موثوقة.';

  @override
  String get focusOpenSettings => 'فتح الإعدادات';

  @override
  String get focusStopConfirmTitle => 'إيقاف هذه الجلسة؟';

  @override
  String get focusStopConfirmMessage => 'سيُحفظ وقت التركيز حتى الآن.';

  @override
  String get focusDiscard => 'تجاهل';

  @override
  String focusMinutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes دقيقة',
      many: '$minutes دقيقة',
      few: '$minutes دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String focusTimerSemantics(String phase, String time) {
    return '$phase، متبقٍّ $time';
  }

  @override
  String focusTimerSemanticsElapsed(String phase, String time) {
    return '$phase، انقضى $time';
  }

  @override
  String get focusDeleteSession => 'حذف الجلسة';

  @override
  String get tasksTitle => 'المهام';

  @override
  String get tasksViewToday => 'اليوم';

  @override
  String get tasksViewUpcoming => 'القادمة';

  @override
  String get tasksViewAll => 'الكل';

  @override
  String get tasksViewOverdue => 'المتأخرة';

  @override
  String get tasksViewCompleted => 'المكتملة';

  @override
  String get tasksQuickAddHint => 'أضف مهمة…';

  @override
  String get tasksEmptyTitle => 'لا شيء معلّق';

  @override
  String get tasksEmptyMessage => 'أضف مهمة لتبدأ في تشكيل يومك.';

  @override
  String get tasksEmptyCompleted => 'ستظهر المهام المكتملة هنا.';

  @override
  String get taskNew => 'مهمة جديدة';

  @override
  String get taskEdit => 'تعديل المهمة';

  @override
  String get taskTitleLabel => 'العنوان';

  @override
  String get taskTitleHint => 'ما الذي يجب إنجازه؟';

  @override
  String get taskDescriptionLabel => 'الوصف';

  @override
  String get taskNotesLabel => 'ملاحظات';

  @override
  String get taskPriority => 'الأولوية';

  @override
  String get priorityNone => 'بلا';

  @override
  String get priorityLow => 'منخفضة';

  @override
  String get priorityMedium => 'متوسطة';

  @override
  String get priorityHigh => 'عالية';

  @override
  String get priorityUrgent => 'عاجلة';

  @override
  String get taskDueDate => 'تاريخ الاستحقاق';

  @override
  String get taskStartDate => 'تاريخ البدء';

  @override
  String get taskReminder => 'تذكير';

  @override
  String get taskRepeat => 'التكرار';

  @override
  String get taskProject => 'المشروع';

  @override
  String get taskCategory => 'الفئة';

  @override
  String get taskCategoryHint => 'مثل: العمل، المنزل، الدراسة';

  @override
  String get taskEstimateMinutes => 'التقدير (بالدقائق)';

  @override
  String get taskTracked => 'التركيز المسجّل';

  @override
  String get taskLabels => 'التسميات';

  @override
  String get taskAddLabel => 'تسمية جديدة';

  @override
  String get taskChecklist => 'قائمة التحقق';

  @override
  String get taskAddChecklistItem => 'أضف عنصرًا';

  @override
  String get taskSubtasks => 'المهام الفرعية';

  @override
  String get taskAddSubtask => 'أضف مهمة فرعية';

  @override
  String get taskDependencies => 'تعتمد على';

  @override
  String get taskAddDependency => 'أضف مهمة معيقة';

  @override
  String get taskLinkedNotes => 'الملاحظات المرتبطة';

  @override
  String get taskSetTime => 'تحديد الوقت';

  @override
  String get taskNoDate => 'بلا تاريخ';

  @override
  String get taskCompleted => 'اكتملت المهمة';

  @override
  String get taskNextOccurrence => 'أُنشئ التكرار التالي';

  @override
  String taskSubtaskProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String taskOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخرة $days يوم',
      many: 'متأخرة $days يومًا',
      few: 'متأخرة $days أيام',
      two: 'متأخرة يومين',
      one: 'متأخرة يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String taskCheckboxSemantics(String title) {
    return 'وضع علامة «تم» على «$title»';
  }

  @override
  String taskCheckboxSemanticsDone(String title) {
    return 'وضع علامة «لم يتم» على «$title»';
  }

  @override
  String get sortSmart => 'ذكي';

  @override
  String get sortDueDate => 'تاريخ الاستحقاق';

  @override
  String get sortPriority => 'الأولوية';

  @override
  String get sortCreated => 'الأحدث';

  @override
  String get sortTitle => 'العنوان';

  @override
  String get filterAllProjects => 'كل المشاريع';

  @override
  String get filterAnyPriority => 'أي أولوية';

  @override
  String get filterTitle => 'التصفية والترتيب';

  @override
  String get dateToday => 'اليوم';

  @override
  String get dateTomorrow => 'غدًا';

  @override
  String get dateYesterday => 'أمس';

  @override
  String get repeatNever => 'بلا تكرار';

  @override
  String get repeatDaily => 'كل يوم';

  @override
  String get repeatWeekdays => 'كل أيام العمل';

  @override
  String get repeatWeekly => 'كل أسبوع';

  @override
  String get repeatMonthly => 'كل شهر';

  @override
  String get repeatYearly => 'كل سنة';

  @override
  String get repeatCustom => 'مخصّص';

  @override
  String get repeatEvery => 'كرّر كل';

  @override
  String get repeatOnDays => 'في الأيام';

  @override
  String repeatUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوم',
      many: 'يومًا',
      few: 'أيام',
      two: 'يومين',
      one: 'يوم',
    );
    return '$_temp0';
  }

  @override
  String repeatUnitWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أسبوع',
      many: 'أسبوعًا',
      few: 'أسابيع',
      two: 'أسبوعين',
      one: 'أسبوع',
    );
    return '$_temp0';
  }

  @override
  String repeatUnitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'شهر',
      many: 'شهرًا',
      few: 'أشهر',
      two: 'شهرين',
      one: 'شهر',
    );
    return '$_temp0';
  }

  @override
  String repeatUnitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سنة',
      many: 'سنةً',
      few: 'سنوات',
      two: 'سنتين',
      one: 'سنة',
    );
    return '$_temp0';
  }

  @override
  String repeatEndsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة',
      many: '$count مرة',
      few: '$count مرات',
      two: 'مرتين',
      one: 'مرة واحدة',
    );
    return 'ينتهي بعد $_temp0';
  }

  @override
  String get repeatEndsNever => 'لا ينتهي أبدًا';

  @override
  String get reminderAtTime => 'في وقت الحدث';

  @override
  String reminderMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'قبل $minutes دقيقة',
      many: 'قبل $minutes دقيقة',
      few: 'قبل $minutes دقائق',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String reminderHoursBefore(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'قبل $hours ساعة',
      many: 'قبل $hours ساعة',
      few: 'قبل $hours ساعات',
      two: 'قبل ساعتين',
      one: 'قبل ساعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get reminderDayBefore => 'قبل يوم واحد';

  @override
  String get projectsTitle => 'المشاريع';

  @override
  String get projectsEmptyTitle => 'لا توجد مشاريع بعد';

  @override
  String get projectsEmptyMessage => 'اجمع المهام والملاحظات ووقت التركيز المترابطة معًا.';

  @override
  String get projectNew => 'مشروع جديد';

  @override
  String get projectEdit => 'تعديل المشروع';

  @override
  String get projectName => 'الاسم';

  @override
  String get projectDescription => 'الوصف';

  @override
  String get projectGoal => 'الهدف';

  @override
  String get projectDeadline => 'الموعد النهائي';

  @override
  String get projectColor => 'اللون';

  @override
  String get projectIcon => 'الأيقونة';

  @override
  String get projectProgress => 'التقدّم';

  @override
  String projectTasksDone(int done, int total) {
    return 'أُنجزت $done من أصل $total مهمة';
  }

  @override
  String get projectFocusTime => 'وقت التركيز';

  @override
  String get projectArchived => 'المشاريع المؤرشفة';

  @override
  String get projectShowArchived => 'إظهار المؤرشفة';

  @override
  String projectDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بقي $days يوم',
      many: 'بقي $days يومًا',
      few: 'بقيت $days أيام',
      two: 'بقي يومان',
      one: 'بقي يوم واحد',
      zero: 'مستحق اليوم',
    );
    return '$_temp0';
  }

  @override
  String get projectOverdue => 'تجاوز الموعد النهائي';

  @override
  String get calendarTitle => 'التقويم';

  @override
  String get calendarMonth => 'شهر';

  @override
  String get calendarWeek => 'أسبوع';

  @override
  String get calendarDay => 'يوم';

  @override
  String get calendarToday => 'اليوم';

  @override
  String get calendarPrevious => 'السابق';

  @override
  String get calendarNext => 'التالي';

  @override
  String get calendarNoEvents => 'لا شيء مجدول';

  @override
  String get calendarAllDay => 'طوال اليوم';

  @override
  String get eventNew => 'حدث جديد';

  @override
  String get eventEdit => 'تعديل الحدث';

  @override
  String get eventTitleHint => 'عنوان الحدث';

  @override
  String get eventStarts => 'يبدأ';

  @override
  String get eventEnds => 'ينتهي';

  @override
  String get eventKind => 'النوع';

  @override
  String get eventKindEvent => 'حدث';

  @override
  String get eventKindTimeBlock => 'فترة زمنية';

  @override
  String get eventKindFocus => 'جلسة تركيز';

  @override
  String get eventKindGoal => 'هدف شخصي';

  @override
  String get eventDescription => 'التفاصيل';

  @override
  String eventConflict(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يتداخل مع $count حدث',
      many: 'يتداخل مع $count حدثًا',
      few: 'يتداخل مع $count أحداث',
      two: 'يتداخل مع حدثين',
      one: 'يتداخل مع حدث واحد',
    );
    return '$_temp0';
  }

  @override
  String get eventConflictsToday => 'تعارضات في المواعيد في هذا اليوم';

  @override
  String get calendarTaskDue => 'مهمة مستحقة';

  @override
  String get calendarDragHint => 'اضغط مطولًا على الحدث واسحبه لإعادة جدولته';

  @override
  String get calendarRescheduled => 'نُقل الحدث';

  @override
  String get calendarScheduleTask => 'جدولة كفترة زمنية';

  @override
  String get notesTitle => 'الملاحظات';

  @override
  String get notesViewAll => 'الكل';

  @override
  String get notesViewPinned => 'المثبّتة';

  @override
  String get notesViewFavorites => 'المفضلة';

  @override
  String get notesViewArchived => 'المؤرشفة';

  @override
  String get notesTags => 'الوسوم';

  @override
  String get notesNewNotebook => 'دفتر جديد';

  @override
  String get notesNoNotebook => 'بلا دفتر';

  @override
  String get notesEmptyTitle => 'ابدأ الكتابة';

  @override
  String get notesEmptyMessage => 'دوّن أفكارك وملاحظات اجتماعاتك ومعارفك.';

  @override
  String get noteTitleHint => 'العنوان';

  @override
  String get noteBodyHint => 'ابدأ الكتابة…';

  @override
  String get noteFavorite => 'إضافة إلى المفضلة';

  @override
  String get noteUnfavorite => 'إزالة من المفضلة';

  @override
  String get noteMoveTo => 'نقل إلى دفتر';

  @override
  String get noteBacklinks => 'مرتبطة من';

  @override
  String get noteLinkedTasks => 'المهام المرتبطة';

  @override
  String get noteLinkTask => 'ربط مهمة';

  @override
  String get noteLinkProject => 'المشروع';

  @override
  String get noteFormatHeading => 'عنوان رئيسي';

  @override
  String get noteFormatBold => 'غامق';

  @override
  String get noteFormatItalic => 'مائل';

  @override
  String get noteFormatList => 'قائمة نقطية';

  @override
  String get noteFormatChecklist => 'قائمة تحقق';

  @override
  String get noteFormatLink => 'رابط';

  @override
  String noteEdited(String time) {
    return 'عُدّلت $time';
  }

  @override
  String noteWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة',
      many: '$count كلمة',
      few: '$count كلمات',
      two: 'كلمتان',
      one: 'كلمة واحدة',
      zero: 'لا كلمات',
    );
    return '$_temp0';
  }

  @override
  String get flashTitle => 'البطاقات التعليمية';

  @override
  String get flashEmptyTitle => 'أنشئ أول مجموعة بطاقات';

  @override
  String get flashEmptyMessage => 'يعرض التكرار المتباعد كل بطاقة قبيل أن تنساها مباشرة.';

  @override
  String get deckNew => 'مجموعة جديدة';

  @override
  String get deckEdit => 'تعديل المجموعة';

  @override
  String get deckName => 'اسم المجموعة';

  @override
  String get deckDescription => 'الوصف';

  @override
  String get deckDailyNew => 'بطاقات جديدة يوميًا';

  @override
  String get deckDailyReview => 'هدف المراجعة اليومي';

  @override
  String deckCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بطاقة',
      many: '$count بطاقة',
      few: '$count بطاقات',
      two: 'بطاقتان',
      one: 'بطاقة واحدة',
      zero: 'لا توجد بطاقات',
    );
    return '$_temp0';
  }

  @override
  String get deckDue => 'مستحقة';

  @override
  String get deckNewCards => 'جديدة';

  @override
  String get deckMature => 'متقنة';

  @override
  String get deckStudy => 'ادرس';

  @override
  String get deckNothingDue => 'لا شيء مستحق الآن. عُد لاحقًا.';

  @override
  String get deckEmptyCards => 'أضف بطاقات لتبدأ التعلّم.';

  @override
  String get cardNew => 'بطاقة جديدة';

  @override
  String get cardEdit => 'تعديل البطاقة';

  @override
  String get cardFront => 'الوجه';

  @override
  String get cardBack => 'الظهر';

  @override
  String get cardFrontHint => 'سؤال أو مصطلح';

  @override
  String get cardBackHint => 'إجابة أو تعريف';

  @override
  String get cardTags => 'الوسوم';

  @override
  String get cardAddAnother => 'حفظ وإضافة أخرى';

  @override
  String get reviewShowAnswer => 'أظهر الإجابة';

  @override
  String get reviewAgain => 'مجددًا';

  @override
  String get reviewHard => 'صعبة';

  @override
  String get reviewGood => 'جيدة';

  @override
  String get reviewEasy => 'سهلة';

  @override
  String reviewProgress(int done, int total) {
    return '$done من $total';
  }

  @override
  String get reviewFinishedTitle => 'اكتملت الجلسة';

  @override
  String reviewFinishedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'راجعت $count بطاقة.',
      many: 'راجعت $count بطاقة.',
      few: 'راجعت $count بطاقات.',
      two: 'راجعت بطاقتين.',
      one: 'راجعت بطاقة واحدة.',
      zero: 'لم تراجع أي بطاقة.',
    );
    return '$_temp0';
  }

  @override
  String get reviewTapToFlip => 'انقر لإظهار الإجابة';

  @override
  String get importCardsTitle => 'استيراد البطاقات';

  @override
  String get importCardsHint =>
      'الصق بطاقة في كل سطر (يفصل بين الوجه والظهر Tab أو فاصلة منقوطة)، أو اختر ملفاً: Excel ‏(.xlsx) أو CSV أو مجموعة Anki ‏(.apkg) أو مجموعة مُصدَّرة.';

  @override
  String importCardsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استُوردت $count بطاقة',
      many: 'استُوردت $count بطاقة',
      few: 'استُوردت $count بطاقات',
      two: 'استُوردت بطاقتان',
      one: 'استُوردت بطاقة واحدة',
      zero: 'لم تُستورد أي بطاقة',
    );
    return '$_temp0';
  }

  @override
  String get importFailed => 'تعذّر استيراد هذا المحتوى.';

  @override
  String get exportCopied => 'صُدّرت المجموعة';

  @override
  String intervalMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count د',
      many: '$count د',
      few: '$count د',
      two: 'دقيقتان',
      one: 'دقيقة',
    );
    return '$_temp0';
  }

  @override
  String intervalDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get goalsTitle => 'الأهداف';

  @override
  String get goalsEmptyTitle => 'اسعَ إلى شيء ما';

  @override
  String get goalsEmptyMessage =>
      'حدّد أهدافًا يومية أو أسبوعية أو شهرية أو طويلة المدى وتابع تقدّمك الفعلي.';

  @override
  String get goalNew => 'هدف جديد';

  @override
  String get goalEdit => 'تعديل الهدف';

  @override
  String get goalTitleHint => 'ما الذي تريد تحقيقه؟';

  @override
  String get goalPeriod => 'الفترة';

  @override
  String get goalPeriodDaily => 'يومي';

  @override
  String get goalPeriodWeekly => 'أسبوعي';

  @override
  String get goalPeriodMonthly => 'شهري';

  @override
  String get goalPeriodLongTerm => 'طويل المدى';

  @override
  String get goalTarget => 'المستهدف';

  @override
  String get goalUnit => 'الوحدة';

  @override
  String get goalUnitHint => 'مثل: صفحات، كم، ساعات';

  @override
  String get goalStatusActive => 'نشط';

  @override
  String get goalStatusPaused => 'متوقف مؤقتًا';

  @override
  String get goalStatusAchieved => 'محقَّق';

  @override
  String get goalPause => 'إيقاف الهدف مؤقتًا';

  @override
  String get goalResume => 'استئناف الهدف';

  @override
  String get goalMarkAchieved => 'وضع علامة «محقَّق»';

  @override
  String goalProgressOf(String current, String target) {
    return '$current من $target';
  }

  @override
  String get goalLogAmount => 'الكمية';

  @override
  String get goalLogNote => 'ملاحظة (اختيارية)';

  @override
  String get goalHistory => 'السجل';

  @override
  String get goalNoHistory => 'سيظهر التقدّم المسجّل هنا';

  @override
  String get goalLinkedTasks => 'المهام المرتبطة';

  @override
  String get goalLinkedTasksHint => 'كل مهمة مرتبطة مكتملة تُحتسب 1 نحو هذا الهدف.';

  @override
  String get goalThisPeriod => 'هذه الفترة';

  @override
  String get habitsTitle => 'العادات';

  @override
  String get habitsEmptyTitle => 'خطوات صغيرة كل يوم';

  @override
  String get habitsEmptyMessage => 'أنشئ عادة ثم ضع علامة عليها عندما تؤديها.';

  @override
  String get habitNew => 'عادة جديدة';

  @override
  String get habitEdit => 'تعديل العادة';

  @override
  String get habitNameHint => 'مثل: قراءة 20 صفحة';

  @override
  String get habitDays => 'الجدول';

  @override
  String get habitEveryDay => 'كل يوم';

  @override
  String get habitTargetPerDay => 'مرات في اليوم';

  @override
  String get habitReminder => 'تذكير يومي';

  @override
  String habitStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سلسلة $count يوم',
      many: 'سلسلة $count يومًا',
      few: 'سلسلة $count أيام',
      two: 'سلسلة يومين',
      one: 'سلسلة يوم واحد',
      zero: 'لا توجد سلسلة',
    );
    return '$_temp0';
  }

  @override
  String get habitBestStreak => 'أفضل سلسلة';

  @override
  String get habitCurrentStreak => 'السلسلة الحالية';

  @override
  String get habitConsistency => 'الانتظام';

  @override
  String get habitLast90 => 'آخر 90 يومًا';

  @override
  String get habitPaused => 'متوقفة مؤقتًا';

  @override
  String get habitPause => 'إيقاف العادة مؤقتًا';

  @override
  String get habitResume => 'استئناف العادة';

  @override
  String get habitDoneToday => 'أُنجزت اليوم';

  @override
  String habitCountToday(int count, int target) {
    return '$count من $target اليوم';
  }

  @override
  String habitToggleSemantics(String name) {
    return 'تسجيل إنجاز «$name»';
  }

  @override
  String get habitNotScheduledToday => 'غير مجدولة اليوم';

  @override
  String get analyticsTitle => 'الرؤى';

  @override
  String get rangeWeek => '7 أيام';

  @override
  String get rangeMonth => '30 يومًا';

  @override
  String get rangeQuarter => '90 يومًا';

  @override
  String get statFocusTime => 'وقت التركيز';

  @override
  String get statSessions => 'الجلسات';

  @override
  String statSessionsDetail(int completed, int interrupted) {
    return '$completed مكتملة · $interrupted أُوقفت مبكرًا';
  }

  @override
  String get statTasksDone => 'المهام المكتملة';

  @override
  String get statCompletionRate => 'الإنجاز في الموعد';

  @override
  String get statHabitConsistency => 'انتظام العادات';

  @override
  String get statRetention => 'تذكّر البطاقات';

  @override
  String get statReviews => 'المراجعات';

  @override
  String get statActiveGoals => 'الأهداف النشطة';

  @override
  String get statEstimated => 'العمل المقدَّر المُنجز';

  @override
  String get statEstimatedNote => 'بناءً على تقديراتك، وليس على الوقت المقيس';

  @override
  String get statMeasuredNote => 'مقيس من جلسات التركيز';

  @override
  String get chartFocusByDay => 'دقائق التركيز يوميًا';

  @override
  String get chartTasksByDay => 'المهام المكتملة يوميًا';

  @override
  String get chartTimeByProject => 'الوقت حسب المشروع';

  @override
  String get chartProjectProgress => 'تقدّم المشاريع';

  @override
  String chartSemanticsTotal(String title, String total, String best) {
    return '$title: الإجمالي $total، أفضل يوم $best';
  }

  @override
  String get analyticsNoData => 'لا توجد بيانات كافية بعد';

  @override
  String get analyticsUnassigned => 'غير مخصّص';

  @override
  String get searchHint => 'ابحث في كل شيء…';

  @override
  String get searchRecent => 'عمليات البحث الأخيرة';

  @override
  String get searchClearRecent => 'مسح عمليات البحث الأخيرة';

  @override
  String searchNoResults(String query) {
    return 'لا توجد نتائج لـ «$query»';
  }

  @override
  String get searchStartTyping =>
      'ابحث في المهام والملاحظات والبطاقات والأهداف والأحداث وغيرها. يبقى البحث على هذا الجهاز.';

  @override
  String get searchCatTask => 'المهام';

  @override
  String get searchCatProject => 'المشاريع';

  @override
  String get searchCatNote => 'الملاحظات';

  @override
  String get searchCatFlashcard => 'البطاقات';

  @override
  String get searchCatDeck => 'المجموعات';

  @override
  String get searchCatGoal => 'الأهداف';

  @override
  String get searchCatHabit => 'العادات';

  @override
  String get searchCatEvent => 'الأحداث';

  @override
  String get searchCatSession => 'الجلسات';

  @override
  String get searchAll => 'الكل';

  @override
  String get assistantTitle => 'المساعد';

  @override
  String get assistantIntro =>
      'مساعدة في التخطيط تعمل على جهازك. ويمكنك اختياريًا ربط مزوّد ذكاء اصطناعي تختاره للملخّصات والإنشاء.';

  @override
  String get assistantOnDevice => 'على الجهاز';

  @override
  String get assistantCloud => 'مزوّد الذكاء الاصطناعي';

  @override
  String get assistantPlanDay => 'خطّط يومي';

  @override
  String get assistantPlanDayDesc =>
      'يرتّب المهام المفتوحة حسب الإلحاح والأولوية والتقدير، ويوزّعها حول أحداثك.';

  @override
  String get assistantExtractTasks => 'استخراج المهام من ملاحظة';

  @override
  String get assistantExtractTasksDesc =>
      'يعثر على عناصر قوائم التحقق وأسطر الإجراءات في الملاحظة ويحوّلها إلى مهام.';

  @override
  String get assistantMakeCards => 'إنشاء بطاقات من ملاحظة';

  @override
  String get assistantMakeCardsDesc => 'يحوّل أسطر «مصطلح: تعريف» وأسطر السؤال والجواب إلى بطاقات.';

  @override
  String get assistantSummarize => 'تلخيص ملاحظة';

  @override
  String get assistantSummarizeDesc =>
      'يتطلب مزوّد ذكاء اصطناعي. لا تُرسل الملاحظة إلا بعد تأكيدك.';

  @override
  String get assistantWorkload => 'نظرة على عبء العمل';

  @override
  String get assistantWorkloadDesc => 'يقارن العمل المقدَّر بوقت فراغك هذا الأسبوع.';

  @override
  String get assistantPlanEmpty => 'لا توجد مهام مفتوحة للتخطيط. استمتع بالمساحة.';

  @override
  String assistantPlanCapacity(String time) {
    return 'وقت التركيز المتاح اليوم: $time';
  }

  @override
  String get assistantPlanOverflow => 'قد لا تتسع لهذه اليوم:';

  @override
  String get assistantChooseNote => 'اختر ملاحظة';

  @override
  String assistantFoundTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عُثر على $count مهمة',
      many: 'عُثر على $count مهمة',
      few: 'عُثر على $count مهام',
      two: 'عُثر على مهمتين',
      one: 'عُثر على مهمة واحدة',
      zero: 'لم يُعثر على مهام في هذه الملاحظة',
    );
    return '$_temp0';
  }

  @override
  String assistantFoundCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عُثر على $count بطاقة',
      many: 'عُثر على $count بطاقة',
      few: 'عُثر على $count بطاقات',
      two: 'عُثر على بطاقتين',
      one: 'عُثر على بطاقة واحدة',
      zero: 'لم يُعثر على بطاقات في هذه الملاحظة',
    );
    return '$_temp0';
  }

  @override
  String get assistantChooseDeck => 'اختر مجموعة';

  @override
  String assistantWorkloadResult(String estimated, String free) {
    return 'العمل المقدَّر: $estimated. وقت الفراغ: $free.';
  }

  @override
  String get assistantWorkloadOver =>
      'ما خطّطت له أكثر من الوقت المتاح. فكّر في نقل المهام الأقل أولوية.';

  @override
  String get assistantWorkloadOk => 'خطتك تتسع في وقتك المتاح.';

  @override
  String assistantWorkloadUnestimated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة مفتوحة بلا تقدير.',
      many: '$count مهمة مفتوحة بلا تقدير.',
      few: '$count مهام مفتوحة بلا تقدير.',
      two: 'مهمتان مفتوحتان بلا تقدير.',
      one: 'مهمة مفتوحة واحدة بلا تقدير.',
    );
    return '$_temp0';
  }

  @override
  String get assistantProviderTitle => 'مزوّد الذكاء الاصطناعي';

  @override
  String get assistantProviderOff => 'لا يوجد مزوّد متصل. أدوات الجهاز ما زالت تعمل.';

  @override
  String assistantProviderOn(String host) {
    return 'متصل بـ $host';
  }

  @override
  String get assistantEndpoint => 'عنوان واجهة API ‏(HTTPS)';

  @override
  String get assistantModel => 'النموذج';

  @override
  String get assistantApiKey => 'مفتاح API';

  @override
  String get assistantApiKeyStored => 'مخزَّن بأمان على هذا الجهاز';

  @override
  String get assistantHttpsOnly => 'استخدم عنوان HTTPS من دون مفاتيح أو كلمات مرور';

  @override
  String get assistantConsentTitle => 'إرسال هذا المحتوى إلى مزوّد الذكاء الاصطناعي؟';

  @override
  String assistantConsentBody(String host) {
    return 'سيغادر نص الملاحظة المحددة هذا الجهاز وستعالجه $host. لن يُرسل أي شيء آخر.';
  }

  @override
  String get assistantConsentAlways => 'لا تسألني مجددًا عن هذا المزوّد';

  @override
  String get assistantSend => 'إرسال';

  @override
  String get assistantUnavailable => 'تعذّر الوصول إلى مزوّد الذكاء الاصطناعي. حاول لاحقًا.';

  @override
  String get assistantDisabledTitle => 'المساعد متوقف';

  @override
  String get assistantDisabledMessage =>
      'فعّله لاستخدام أدوات التخطيط. لا تغادر أي بيانات جهازك إلا إذا ربطت مزوّدًا وأكّدت كل طلب.';

  @override
  String get assistantSummaryTitle => 'الملخّص';

  @override
  String get assistantRemoveProvider => 'إزالة المزوّد';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsGeneral => 'عام';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageSystem => 'لغة الجهاز';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsTheme => 'السمة';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'هادئ';

  @override
  String get themeSystem => 'النظام';

  @override
  String get settingsReduceMotion => 'تقليل الحركة';

  @override
  String get settingsReduceMotionDesc => 'تقليل الرسوم المتحركة والخلفيات المتحركة';

  @override
  String get settingsFocus => 'مؤقّت التركيز';

  @override
  String get settingsWorkLength => 'مدة التركيز';

  @override
  String get settingsShortBreak => 'استراحة قصيرة';

  @override
  String get settingsLongBreak => 'استراحة طويلة';

  @override
  String get settingsLongBreakEvery => 'استراحة طويلة بعد';

  @override
  String settingsCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جلسة',
      many: '$count جلسة',
      few: '$count جلسات',
      two: 'جلستين',
      one: 'جلسة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoBreaks => 'بدء الاستراحات تلقائيًا';

  @override
  String get settingsSound => 'صوت الاكتمال';

  @override
  String get settingsDailyFocusTarget => 'هدف التركيز اليومي';

  @override
  String get settingsWeeklyFocusTarget => 'هدف التركيز الأسبوعي';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsNotificationsEnable => 'السماح بالتذكيرات';

  @override
  String get settingsQuietHours => 'ساعات الهدوء';

  @override
  String settingsQuietHoursDesc(String start, String end) {
    return 'تُكتم تذكيرات العادات والأهداف والمراجعة من $start إلى $end';
  }

  @override
  String get settingsReviewReminder => 'تذكير مراجعة البطاقات';

  @override
  String get settingsPermissionDenied => 'الإشعارات محظورة في إعدادات النظام.';

  @override
  String get settingsPrivacy => 'الخصوصية والبيانات';

  @override
  String get settingsPrivacyStatement =>
      'تُخزَّن بياناتك على هذا الجهاز فقط وهي مشفّرة. لا حساب، ولا تحليلات، ولا تتبّع.';

  @override
  String get settingsRestore => 'الاستعادة من نسخة احتياطية';

  @override
  String get settingsRestoreDesc => 'تستبدل كل البيانات على هذا الجهاز';

  @override
  String get settingsErase => 'مسح كل البيانات';

  @override
  String get settingsEraseDesc => 'حذف كل شيء على هذا الجهاز نهائيًا';

  @override
  String get settingsEraseConfirmTitle => 'مسح كل البيانات؟';

  @override
  String settingsEraseConfirmBody(String word) {
    return 'ستُحذف كل المهام والملاحظات والبطاقات والأهداف والعادات والأحداث والجلسات نهائيًا. اكتب $word للتأكيد.';
  }

  @override
  String get settingsEraseWord => 'مسح';

  @override
  String get settingsErased => 'مُسحت كل البيانات';

  @override
  String get backupPassword => 'كلمة مرور النسخة الاحتياطية';

  @override
  String get backupPasswordConfirm => 'تأكيد كلمة المرور';

  @override
  String get backupPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get backupPasswordShort => 'كلمة المرور قصيرة جدًا';

  @override
  String get backupCreating => 'جارٍ تشفير النسخة الاحتياطية…';

  @override
  String get backupCreated => 'النسخة الاحتياطية جاهزة للحفظ';

  @override
  String get backupRestoring => 'جارٍ التحقق والاستعادة…';

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استُعيد $count عنصر',
      many: 'استُعيد $count عنصرًا',
      few: 'استُعيدت $count عناصر',
      two: 'استُعيد عنصران',
      one: 'استُعيد عنصر واحد',
      zero: 'لم يُستعد أي عنصر',
    );
    return '$_temp0';
  }

  @override
  String get backupWrongPassword => 'كلمة المرور خاطئة، أو تم تعديل الملف.';

  @override
  String get backupNotABackup => 'هذا الملف ليس نسخة احتياطية من Deep Focus.';

  @override
  String get backupCorrupted => 'ملف النسخة الاحتياطية تالف.';

  @override
  String get backupNewer =>
      'أُنشئت هذه النسخة الاحتياطية بإصدار أحدث من التطبيق. يُرجى التحديث أولًا.';

  @override
  String get backupRestoreConfirmTitle => 'استبدال كل البيانات؟';

  @override
  String get backupRestoreConfirmBody =>
      'سيُستبدل كل ما هو موجود حاليًا على هذا الجهاز بالنسخة الاحتياطية. إذا فشلت الاستعادة، فلن يتغير شيء.';

  @override
  String get settingsAbout => 'حول التطبيق';

  @override
  String settingsVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get settingsLicenses => 'تراخيص المصادر المفتوحة';

  @override
  String get settingsAssistant => 'المساعد';

  @override
  String get settingsAssistantEnable => 'تفعيل المساعد';

  @override
  String get settingsDashboard => 'أقسام الرئيسية';

  @override
  String get settingsTrash => 'المهملات';

  @override
  String settingsMinutesValue(int minutes) {
    return '$minutes د';
  }

  @override
  String get trashEmpty => 'المهملات فارغة';

  @override
  String get trashHint => 'تبقى العناصر المحذوفة هنا حتى تزيلها.';

  @override
  String get trashTasks => 'المهام';

  @override
  String get trashNotes => 'الملاحظات';

  @override
  String get onboardWelcomeTitle => 'مرحبًا بك في مساحة عملك المستقبلية';

  @override
  String get onboardWelcomeBody =>
      'المهام والتركيز والتقويم والملاحظات والبطاقات والأهداف والعادات — معًا، ببساطة أنيقة.';

  @override
  String get onboardPrivateTitle => 'خصوصية في صميم التصميم';

  @override
  String get onboardPrivateBody =>
      'يبقى كل شيء على هذا الجهاز مشفّرًا. لا حساب. لا تتبّع. أنت المتحكّم.';

  @override
  String get onboardLanguageTitle => 'اختر لغتك';

  @override
  String get onboardNotifTitle => 'تذكيرات لطيفة';

  @override
  String get onboardNotifBody =>
      'اسمح بالإشعارات لتذكيرات المهام وتنبيهات التركيز. يمكنك تغيير ذلك في أي وقت.';

  @override
  String get onboardGetStarted => 'لنبدأ';

  @override
  String onboardStep(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get notifChannelReminders => 'التذكيرات';

  @override
  String get notifChannelRemindersDesc => 'تذكيرات المهام والأحداث والعادات والأهداف';

  @override
  String get notifChannelFocus => 'مؤقّت التركيز';

  @override
  String get notifChannelFocusDesc => 'تنبيهات عند انتهاء جلسة تركيز أو استراحة';

  @override
  String get notifTaskTitle => 'تذكير بمهمة';

  @override
  String get notifEventTitle => 'حدث قادم';

  @override
  String notifEventBody(String title, String time) {
    return '$title في $time';
  }

  @override
  String get notifFocusDoneTitle => 'اكتملت جلسة التركيز';

  @override
  String get notifFocusDoneBody => 'عمل رائع. حان وقت الاستراحة.';

  @override
  String get notifBreakDoneTitle => 'انتهت الاستراحة';

  @override
  String get notifBreakDoneBody => 'هل أنت مستعد لجلسة التركيز التالية؟';

  @override
  String get notifHabitTitle => 'تذكير بعادة';

  @override
  String get notifReviewTitle => 'البطاقات جاهزة';

  @override
  String get notifReviewBody => 'مراجعة قصيرة تحافظ على قوة ذاكرتك.';

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String durationHours(int hours) {
    return '$hours س';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String percentValue(int value) {
    return '$value%';
  }

  @override
  String get weekdaysShort => 'ن,ث,ر,خ,ج,س,ح';

  @override
  String a11yProgress(int value) {
    return 'التقدّم $value بالمئة';
  }

  @override
  String a11yPriority(String level) {
    return 'الأولوية: $level';
  }

  @override
  String a11yColor(int index) {
    return 'اللون $index';
  }

  @override
  String get analyticsRangeLabel => 'النطاق الزمني';

  @override
  String get analyticsRefresh => 'تحديث';

  @override
  String analyticsOnTimeDetail(int done, int total) {
    return 'تم إنجاز $done من $total مهمة مستحقة في موعدها';
  }

  @override
  String analyticsProjectTasks(int done, int total) {
    return 'تم إنجاز $done من $total مهمة';
  }

  @override
  String get analyticsNoProjects => 'لا توجد مشاريع نشطة';

  @override
  String get analyticsNoFocus => 'لا توجد جلسات تركيز في هذا النطاق';

  @override
  String get analyticsHabitsNone => 'لا توجد عادات نشطة';

  @override
  String get analyticsRetentionNote => 'نسبة البطاقات الراسخة التي تذكّرتها';

  @override
  String analyticsBarValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String assistantWorkloadRule(String start, String end, String days) {
    return 'يُحتسب الوقت الحر من $start إلى $end في أيام العمل ($days)، بعد خصم الأحداث المحددة بوقت. العمل المقدَّر هو مجموع تقديرات المهام المفتوحة المستحقة خلال الأيام السبعة القادمة.';
  }

  @override
  String get assistantWorkdaysMonFri => 'الاثنين–الجمعة';

  @override
  String get assistantWorkdaysSunThu => 'الأحد–الخميس';

  @override
  String get assistantWorkloadDayOff => 'يوم عطلة';

  @override
  String assistantWorkloadDay(String estimated, String free) {
    return '$estimated مخطط · $free متاح';
  }

  @override
  String assistantPlanRule(String end) {
    return 'تم التخطيط من الآن حتى $end مع مراعاة أحداث اليوم. المهام المتأخرة أولًا، ثم الأولوية وتاريخ الاستحقاق والتقدير.';
  }

  @override
  String assistantTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get assistantScheduleBlocks => 'جدولة ككتل زمنية';

  @override
  String get assistantScheduleConfirmTitle => 'إضافة الكتل الزمنية إلى التقويم؟';

  @override
  String assistantScheduleConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ستتم إضافة $count كتلة زمنية إلى تقويم اليوم.',
      many: 'ستتم إضافة $count كتلة زمنية إلى تقويم اليوم.',
      few: 'ستتم إضافة $count كتل زمنية إلى تقويم اليوم.',
      two: 'ستتم إضافة كتلتين زمنيتين إلى تقويم اليوم.',
      one: 'ستتم إضافة كتلة زمنية واحدة إلى تقويم اليوم.',
      zero: 'ستتم إضافة $count كتلة زمنية إلى تقويم اليوم.',
    );
    return '$_temp0';
  }

  @override
  String assistantScheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count كتلة زمنية',
      many: 'تمت إضافة $count كتلة زمنية',
      few: 'تمت إضافة $count كتل زمنية',
      two: 'تمت إضافة كتلتين زمنيتين',
      one: 'تمت إضافة كتلة زمنية واحدة',
      zero: 'تمت إضافة $count كتلة زمنية',
    );
    return '$_temp0';
  }

  @override
  String get assistantAlreadyScheduled => 'موجودة في التقويم بالفعل';

  @override
  String get assistantPlanTimeline => 'ما يناسب اليوم';

  @override
  String get assistantNoEstimate => 'أضف تقديرًا للوقت للتخطيط لهذه المهام';

  @override
  String get assistantNoNotes => 'لا توجد ملاحظات بعد. اكتب ملاحظة أولًا.';

  @override
  String get assistantNoteEmpty => 'هذه الملاحظة فارغة.';

  @override
  String assistantTasksCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم إنشاء $count مهمة',
      many: 'تم إنشاء $count مهمة',
      few: 'تم إنشاء $count مهام',
      two: 'تم إنشاء مهمتين',
      one: 'تم إنشاء مهمة واحدة',
      zero: 'تم إنشاء $count مهمة',
    );
    return '$_temp0';
  }

  @override
  String assistantCardsCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم إنشاء $count بطاقة',
      many: 'تم إنشاء $count بطاقة',
      few: 'تم إنشاء $count بطاقات',
      two: 'تم إنشاء بطاقتين',
      one: 'تم إنشاء بطاقة واحدة',
      zero: 'تم إنشاء $count بطاقة',
    );
    return '$_temp0';
  }

  @override
  String assistantCreateSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إنشاء $count',
      many: 'إنشاء $count',
      few: 'إنشاء $count',
      two: 'إنشاء $count',
      one: 'إنشاء 1',
      zero: 'لم يتم تحديد شيء',
    );
    return '$_temp0';
  }

  @override
  String get assistantExtractHint =>
      'ما يتم التعرّف عليه: مربعات الاختيار غير المحددة \"- [ ]\" والأسطر التي تبدأ بـ TODO: أو To do:';

  @override
  String get assistantCardsHint =>
      'ما يتم التعرّف عليه: \"المصطلح: التعريف\" و\"المصطلح — التعريف\" وأزواج الأسطر Q:/A:';

  @override
  String get assistantProviderHint =>
      'استخدم أي خدمة متوافقة مع OpenAI. يبقى المفتاح في التخزين الآمن لهذا الجهاز ولا يُضمَّن أبدًا في النسخ الاحتياطية.';

  @override
  String get assistantEndpointHelp => 'مثال: https://api.example.com/v1';

  @override
  String get assistantApiKeyKeep => 'اتركه فارغًا للإبقاء على المفتاح المحفوظ';

  @override
  String get assistantApiKeyRequired => 'أدخل مفتاح API';

  @override
  String get assistantProviderSaved => 'تم حفظ المزوّد';

  @override
  String get assistantProviderRemoved => 'تمت إزالة المزوّد وحذف المفتاح';

  @override
  String get assistantRemoveProviderConfirm =>
      'إزالة المزوّد وحذف مفتاح API المحفوظ من هذا الجهاز؟';

  @override
  String get assistantAskEveryTime => 'السؤال قبل كل طلب';

  @override
  String get assistantSummarizing => 'جارٍ التلخيص…';

  @override
  String assistantSummaryNote(String host) {
    return 'تم إنشاؤه بواسطة $host. راجعه قبل الاعتماد عليه.';
  }

  @override
  String get assistantCopy => 'نسخ';

  @override
  String get assistantCopied => 'تم النسخ';

  @override
  String get assistantConfigure => 'إعداد المزوّد';

  @override
  String calendarTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String calendarWeekRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get calendarSeriesMoved => 'تم نقل جميع الأحداث في هذه السلسلة';

  @override
  String get calendarEventReminder => 'التذكير';

  @override
  String get calendarEventRepeat => 'التكرار';

  @override
  String get calendarEventColor => 'اللون';

  @override
  String get calendarDefaultColor => 'استخدام لون النوع';

  @override
  String get calendarEventLinkedTask => 'المهمة المرتبطة';

  @override
  String get calendarEventNoTask => 'لا توجد مهمة مرتبطة';

  @override
  String calendarEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حدث',
      many: '$count حدثًا',
      few: '$count أحداث',
      two: 'حدثان',
      one: 'حدث واحد',
      zero: 'لا توجد أحداث',
    );
    return '$_temp0';
  }

  @override
  String calendarTasksDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة مستحقة',
      many: '$count مهمة مستحقة',
      few: '$count مهام مستحقة',
      two: 'مهمتان مستحقتان',
      one: 'مهمة واحدة مستحقة',
      zero: 'لا توجد مهام مستحقة',
    );
    return '$_temp0';
  }

  @override
  String calendarDaySemantics(String date, String events, String tasks) {
    return '$date. $events، $tasks';
  }

  @override
  String get calendarNoEventsHint => 'أضف حدثًا أو كتلة زمنية لتخطيط هذا اليوم.';

  @override
  String get calendarNow => 'الوقت الحالي';

  @override
  String get calendarRecurring => 'متكرر';

  @override
  String get calendarEventNotFound => 'هذا الحدث لم يعد موجودًا';

  @override
  String get calendarEventLocalTime => 'تُعرض الأوقات بحسب المنطقة الزمنية لجهازك';

  @override
  String get calendarEventDeleted => 'تم نقل الحدث إلى المهملات';

  @override
  String get calendarConflictMarker => 'يتداخل مع حدث آخر';

  @override
  String calendarEventSemantics(String title, String time) {
    return '$title، $time';
  }

  @override
  String get calendarSeriesEditNote => 'تُطبَّق التغييرات على جميع الأحداث في هذه السلسلة';

  @override
  String get calendarDragHintSeries => 'سحب حدث متكرر ينقل السلسلة بأكملها';

  @override
  String calendarTaskDueSemantics(String title) {
    return '$title، مهمة مستحقة';
  }

  @override
  String get startupErrorTitle => 'تعذّر فتح بياناتك';

  @override
  String get startupErrorLocked =>
      'مفتاح التشفير الخاص ببيانات هذا الجهاز غير متاح. لم يتم حذف أي شيء. غالبًا ما تحل إعادة تشغيل الجهاز المشكلة. إذا استعدت الجهاز مؤخرًا، فاستعد بياناتك من نسخة احتياطية مشفّرة.';

  @override
  String get startupErrorCipher =>
      'هذا الجهاز لا يدعم التخزين المشفّر الذي يتطلبه التطبيق. لم يتم حفظ أي شيء بدون تشفير.';

  @override
  String get startupErrorRetry => 'حاول مرة أخرى';

  @override
  String flashcardsDueBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بطاقة مستحقة للمراجعة',
      many: '$count بطاقة مستحقة للمراجعة',
      few: '$count بطاقات مستحقة للمراجعة',
      two: 'بطاقتان مستحقتان للمراجعة',
      one: 'بطاقة واحدة مستحقة للمراجعة',
      zero: '$count بطاقة مستحقة للمراجعة',
    );
    return '$_temp0';
  }

  @override
  String flashcardsDueCount(int count) {
    return '$count مستحقة';
  }

  @override
  String flashcardsMatureRing(String percent) {
    return 'البطاقات الراسخة: $percent';
  }

  @override
  String get flashcardsValidationNonNegative => 'أدخل 0 أو أكثر';

  @override
  String get flashcardsSearchCards => 'البحث في البطاقات';

  @override
  String get flashcardsSearchEmpty => 'لا توجد بطاقات مطابقة لبحثك';

  @override
  String get flashcardsCardAdded => 'تمت إضافة البطاقة';

  @override
  String flashcardsCardDueOn(String date) {
    return 'تستحق في $date';
  }

  @override
  String get flashcardsCopyToClipboard => 'نسخ إلى الحافظة';

  @override
  String get flashcardsExportTitle => 'تصدير المجموعة';

  @override
  String get flashcardsDeleteDeck => 'حذف المجموعة';

  @override
  String flashcardsRatingA11y(String rating, String interval) {
    return '$rating، المراجعة التالية بعد $interval';
  }

  @override
  String flashcardsQuestionA11y(String text) {
    return 'السؤال: $text';
  }

  @override
  String flashcardsAnswerA11y(String text) {
    return 'الإجابة: $text';
  }

  @override
  String get flashcardsShowQuestion => 'إظهار السؤال';

  @override
  String get flashcardsImportField => 'البطاقات المراد استيرادها';

  @override
  String get flashcardsNothingToStudy => 'لا شيء للدراسة';

  @override
  String flashcardsReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بطاقة جاهزة للدراسة',
      many: '$count بطاقة جاهزة للدراسة',
      few: '$count بطاقات جاهزة للدراسة',
      two: 'بطاقتان جاهزتان للدراسة',
      one: 'بطاقة واحدة جاهزة للدراسة',
      zero: 'لا توجد بطاقات جاهزة',
    );
    return '$_temp0';
  }

  @override
  String get flashcardsByRating => 'حسب التقييم';

  @override
  String get flashcardsDeckNotFound => 'هذه المجموعة لم تعد متاحة.';

  @override
  String get focusSessionDeleted => 'تم حذف الجلسة';

  @override
  String get focusDeleteConfirm => 'حذف هذه الجلسة من السجل؟ لن يُحتسب وقتها ضمن أهدافك بعد الآن.';

  @override
  String get focusUnlinkTask => 'إزالة المهمة المرتبطة';

  @override
  String get focusNoteHint => 'على ماذا عملت؟';

  @override
  String get focusModeLabel => 'وضع المؤقت';

  @override
  String focusUpNext(String phase) {
    return 'التالي: $phase';
  }

  @override
  String get focusStopwatchHint => 'يعدّ تصاعديًا حتى توقفه.';

  @override
  String get focusOpenHint => 'بلا حد زمني. أوقفه متى انتهيت.';

  @override
  String get focusNotificationsDisabledInApp =>
      'التذكيرات متوقفة في الإعدادات. لن يتم تنبيهك عند انتهاء الجلسة.';

  @override
  String focusHistoryItem(String mode, String duration, String when) {
    return '$mode، $duration، $when';
  }

  @override
  String get goalsFilterAll => 'الكل';

  @override
  String get goalsFilterPeriod => 'تصفية حسب الفترة';

  @override
  String get goalsFilterStatus => 'تصفية حسب الحالة';

  @override
  String get goalsEmptyFiltered => 'لا توجد أهداف مطابقة لهذا الفلتر';

  @override
  String goalsDueOn(String date) {
    return 'الموعد $date';
  }

  @override
  String get goalsDeadline => 'الموعد النهائي (اختياري)';

  @override
  String get goalsNoDeadline => 'بلا موعد نهائي';

  @override
  String get goalsSetDeadline => 'تحديد موعد نهائي';

  @override
  String get goalsRemoveDeadline => 'إزالة الموعد النهائي';

  @override
  String get goalsDescription => 'الوصف (اختياري)';

  @override
  String get goalsTitleLabel => 'العنوان';

  @override
  String goalsAmountWithUnit(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String goalsCardSemantics(String title, String progress, String status) {
    return '$title، $progress، $status';
  }

  @override
  String get goalsReached => 'تم بلوغ الهدف';

  @override
  String get goalsLogged => 'تم تسجيل التقدم';

  @override
  String get goalsEntryDeleted => 'تمت إزالة الإدخال';

  @override
  String get goalsDeleteEntry => 'إزالة الإدخال';

  @override
  String get goalsDeleted => 'تم حذف الهدف';

  @override
  String get goalsMarkActive => 'تعيين كنشط';

  @override
  String get goalsNotFound => 'هذا الهدف لم يعد متاحًا';

  @override
  String get goalsLinkTask => 'ربط مهمة';

  @override
  String get goalsNoLinkedTasks => 'لا توجد مهام مرتبطة بعد';

  @override
  String get goalsUnlinkTask => 'إلغاء ربط المهمة';

  @override
  String get goalsTaskOpen => 'لم تكتمل بعد';

  @override
  String get goalsTaskLinked => 'تم ربط المهمة';

  @override
  String get goalsTaskUnlinked => 'تم إلغاء ربط المهمة';

  @override
  String goalsFromTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة مكتملة مرتبطة',
      many: '$count مهمة مكتملة مرتبطة',
      few: '$count مهام مكتملة مرتبطة',
      two: 'مهمتين مكتملتين مرتبطتين',
      one: 'مهمة مكتملة مرتبطة واحدة',
      zero: '$count مهمة مكتملة مرتبطة',
    );
    return 'يتضمن $_temp0 في هذه الفترة';
  }

  @override
  String get goalsHistoryAllTime =>
      'تُحفظ الإدخالات من الفترات السابقة هنا، لكنها تُحتسب فقط ضمن فترتها.';

  @override
  String habitsTodaySummary(int done, int total) {
    return 'تم إنجاز $done من $total اليوم';
  }

  @override
  String get habitsNothingToday => 'لا توجد عادات مجدولة لهذا اليوم';

  @override
  String get habitsDecrease => 'إزالة تسجيل واحد';

  @override
  String get habitsResetToday => 'إعادة تعيين اليوم';

  @override
  String get habitsCheckInHint => 'اضغط مطولًا للتعديل';

  @override
  String get habitsName => 'الاسم';

  @override
  String get habitsColor => 'اللون';

  @override
  String get habitsValidationDays => 'اختر يومًا واحدًا على الأقل';

  @override
  String habitsReminderAt(String time) {
    return 'كل يوم في $time';
  }

  @override
  String get habitsSetReminder => 'تحديد وقت التذكير';

  @override
  String get habitsRemoveReminder => 'إزالة التذكير';

  @override
  String get habitsReminderNote => 'تظهر التذكيرات في الأيام المجدولة عند السماح بالإشعارات.';

  @override
  String get habitsArchived => 'تمت أرشفة العادة';

  @override
  String get habitsNotFound => 'هذه العادة لم تعد متاحة';

  @override
  String get habitsLast30 => 'آخر 30 يومًا';

  @override
  String get habitsConsistencyNone => 'لا توجد بيانات كافية بعد';

  @override
  String get habitsCalendar => 'سجل التسجيلات';

  @override
  String get habitsCalendarHint => 'اضغط على يوم لتصحيحه.';

  @override
  String habitsDaySemantics(String date, int count, int target) {
    return '$date: $count من $target';
  }

  @override
  String habitsHeatmapSemantics(String percent) {
    return 'التسجيلات خلال آخر 90 يومًا. الانتظام $percent.';
  }

  @override
  String get habitsHeatmapSemanticsEmpty =>
      'التسجيلات خلال آخر 90 يومًا. لا توجد بيانات كافية بعد.';

  @override
  String habitsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '$count يوم',
    );
    return '$_temp0';
  }

  @override
  String get habitsPausedNote => 'الأيام الموقوفة مؤقتًا لا تؤثر على سلسلتك المتواصلة.';

  @override
  String get habitsListSeparator => '، ';

  @override
  String get habitsArchive => 'أرشفة العادة';

  @override
  String habitsTimesPerDayValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة يوميًا',
      many: '$count مرة يوميًا',
      few: '$count مرات يوميًا',
      two: 'مرتان يوميًا',
      one: 'مرة واحدة يوميًا',
      zero: '$count مرة يوميًا',
    );
    return '$_temp0';
  }

  @override
  String get notesSectionOthers => 'ملاحظات أخرى';

  @override
  String get notesAllNotebooks => 'كل الدفاتر';

  @override
  String get notesNotebookName => 'اسم الدفتر';

  @override
  String get notesNotebookColor => 'اللون';

  @override
  String get notesDeleteNotebook => 'حذف الدفتر';

  @override
  String get notesDeleteNotebookMessage => 'سيتم حذف الدفتر. تبقى ملاحظاته وتظهر ضمن كل الدفاتر.';

  @override
  String notesTagFilter(String tag) {
    return '#$tag';
  }

  @override
  String get notesEmptyPinned => 'ثبّت الملاحظات المهمة لإبقائها في الأعلى.';

  @override
  String get notesEmptyFavorites => 'تظهر هنا الملاحظات التي تضعها في المفضلة.';

  @override
  String get notesEmptyArchived => 'تظهر هنا الملاحظات المؤرشفة.';

  @override
  String get notesEmptyFiltered => 'لا توجد ملاحظات مطابقة لهذه الفلاتر.';

  @override
  String get notesArchivedSnack => 'تمت أرشفة الملاحظة';

  @override
  String get notesUnarchivedSnack => 'تمت إعادة الملاحظة إلى ملاحظاتك';

  @override
  String notesChecklistProgress(int done, int total) {
    return 'تم إنجاز $done من $total';
  }

  @override
  String notesUpdatedAt(String day, String time) {
    return '$day · $time';
  }

  @override
  String get notesFormatting => 'التنسيق';

  @override
  String get notesWrite => 'كتابة';

  @override
  String get notesPreviewEmpty => 'لا شيء للمعاينة بعد.';

  @override
  String notesBacklinksEmpty(String title) {
    return 'لا توجد ملاحظات أخرى تشير إلى هذه الملاحظة بعد. اربط بهذه الملاحظة باستخدام [[$title]].';
  }

  @override
  String get notesBacklinksNeedTitle =>
      'أعطِ هذه الملاحظة عنوانًا حتى تتمكن الملاحظات الأخرى من الربط بها.';

  @override
  String get notesLinkedTasksEmpty => 'لا توجد مهام مرتبطة بهذه الملاحظة.';

  @override
  String notesLinkMissing(String title) {
    return 'لا توجد ملاحظة بعنوان \"$title\" بعد.';
  }

  @override
  String get notesNotFound => 'هذه الملاحظة لم تعد موجودة.';

  @override
  String notesCheckboxSemantics(String label) {
    return 'عنصر قائمة تحقق: $label';
  }

  @override
  String notesOpenLinkedNote(String title) {
    return 'فتح الملاحظة $title';
  }

  @override
  String get notesTaskDone => 'مكتملة';

  @override
  String get notifTimerDoneBody => 'انقضى الوقت الذي حددته.';

  @override
  String get onboardingPrivatePointDevice => 'مخزّنة على هذا الجهاز فقط، ومشفّرة';

  @override
  String get onboardingPrivatePointAccount => 'لا حاجة إلى حساب';

  @override
  String get onboardingPrivatePointTracking => 'بلا تحليلات ولا تتبّع';

  @override
  String get onboardingLanguageBody => 'يمكنك تغيير ذلك في أي وقت من الإعدادات.';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get projectsActive => 'نشطة';

  @override
  String get projectNameHint => 'مثال: إطلاق منتج';

  @override
  String get projectGoalHint => 'كيف يبدو الإنجاز؟';

  @override
  String get projectNoDeadline => 'بلا موعد نهائي';

  @override
  String get projectTasksOpen => 'المهام المفتوحة';

  @override
  String get projectTasksCompleted => 'المهام المكتملة';

  @override
  String get projectAddTask => 'إضافة مهمة إلى المشروع';

  @override
  String get projectAddNote => 'ملاحظة مشروع جديدة';

  @override
  String get projectLinkedNotes => 'الملاحظات';

  @override
  String get projectNoTasks => 'لا توجد مهام في هذا المشروع بعد';

  @override
  String get projectArchivedBadge => 'مؤرشف';

  @override
  String get projectDeleted => 'تم نقل المشروع إلى المهملات';

  @override
  String get projectDeleteMessage => 'تبقى المهام في قائمتك بدون مشروع.';

  @override
  String projectSemantics(String name, int percent) {
    return '$name، مكتمل بنسبة $percent بالمئة';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: '$count نتيجة',
    );
    return '$_temp0';
  }

  @override
  String get searchCategoryFilter => 'تصفية حسب النوع';

  @override
  String searchRecentTap(String query) {
    return 'البحث مرة أخرى عن $query';
  }

  @override
  String get settingsLanguageHint => 'اختر لغة التطبيق بالكامل. تُعرض أسماء اللغات بلغتها.';

  @override
  String get settingsThemeHint => 'اختر مظهر التطبيق';

  @override
  String settingsDecrease(String setting) {
    return 'تقليل $setting';
  }

  @override
  String settingsIncrease(String setting) {
    return 'زيادة $setting';
  }

  @override
  String get settingsQuietStart => 'يبدأ';

  @override
  String get settingsQuietEnd => 'ينتهي';

  @override
  String get settingsNotificationsHint =>
      'يحفظ هذا تفضيلك داخل التطبيق. وقد يطلب النظام أيضًا إذنًا.';

  @override
  String get settingsDashboardHint => 'اسحب لإعادة الترتيب. أوقف الأقسام التي لا تحتاجها.';

  @override
  String settingsDashboardReorder(String section) {
    return 'إعادة ترتيب $section';
  }

  @override
  String get settingsDashboardReset => 'استعادة الترتيب الافتراضي';

  @override
  String get settingsAssistantDesc =>
      'مساعدة اختيارية في التخطيط. لا يغادر أي شيء هذا الجهاز ما لم تربط مزوّدًا.';

  @override
  String get settingsAssistantSetup => 'إعداد المساعد والمزوّد';

  @override
  String get settingsTrashDesc => 'استعادة العناصر المحذوفة أو حذفها نهائيًا';

  @override
  String get settingsEraseFirstBody =>
      'لا يمكن التراجع عن هذا. فكّر في إنشاء نسخة احتياطية مشفّرة أولًا.';

  @override
  String settingsEraseTypeLabel(String word) {
    return 'اكتب $word';
  }

  @override
  String get settingsEraseFailed => 'تعذّر مسح البيانات. لم يتغير شيء.';

  @override
  String get settingsAboutTagline => 'مساحة إنتاجية خاصة تعمل محليًا أولًا.';

  @override
  String get backupShowPassword => 'إظهار كلمة المرور';

  @override
  String get backupHidePassword => 'إخفاء كلمة المرور';

  @override
  String get backupSaved => 'تم حفظ النسخة الاحتياطية';

  @override
  String get backupFailed => 'تعذّر إنشاء النسخة الاحتياطية. بياناتك لم تتغير.';

  @override
  String get backupReadFailed => 'تعذّرت قراءة الملف المحدد.';

  @override
  String get backupRestoreFailed => 'فشلت الاستعادة. لم يتغير شيء.';

  @override
  String get backupShareSubject => 'نسخة Deep Focus الاحتياطية المشفّرة';

  @override
  String repeatSummaryEveryN(String unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count يوم',
      many: 'كل $count يومًا',
      few: 'كل $count أيام',
      two: 'كل يومين',
      one: 'كل يوم',
      zero: 'كل $count يوم',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count أسبوع',
      many: 'كل $count أسبوعًا',
      few: 'كل $count أسابيع',
      two: 'كل أسبوعين',
      one: 'كل أسبوع',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count شهر',
      many: 'كل $count شهرًا',
      few: 'كل $count أشهر',
      two: 'كل شهرين',
      one: 'كل شهر',
    );
    String _temp3 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count سنة',
      many: 'كل $count سنة',
      few: 'كل $count سنوات',
      two: 'كل سنتين',
      one: 'كل سنة',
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
    return 'في $days';
  }

  @override
  String get repeatEndsLabel => 'ينتهي';

  @override
  String get repeatEndsAfter => 'بعد عدد من المرات';

  @override
  String get repeatCountLabel => 'عدد التكرارات';

  @override
  String get reminderNone => 'بلا تذكير';

  @override
  String get reminderCustomTime => 'في وقت محدد';

  @override
  String get a11yDecrease => 'تقليل';

  @override
  String get a11yIncrease => 'زيادة';

  @override
  String get pickTaskTitle => 'اختر مهمة';

  @override
  String get pickTaskEmpty => 'لا توجد مهام مفتوحة';

  @override
  String get tasksSearchTooltip => 'البحث في المهام';

  @override
  String get tasksSectionOverdue => 'متأخرة';

  @override
  String get tasksSectionToday => 'اليوم';

  @override
  String get tasksRecurringSemantics => 'متكررة';

  @override
  String get tasksFilterPriorityAtLeast => 'الحد الأدنى للأولوية';

  @override
  String get tasksFilterCategory => 'الفئة';

  @override
  String get tasksFilterAnyCategory => 'أي فئة';

  @override
  String get tasksFilterLabel => 'الوسم';

  @override
  String get tasksFilterAnyLabel => 'أي وسم';

  @override
  String get tasksFilterReset => 'إعادة تعيين الفلاتر';

  @override
  String get tasksViewByProject => 'حسب المشروع';

  @override
  String get tasksViewByPriority => 'حسب الأولوية';

  @override
  String get tasksViewByCategory => 'حسب الفئة';

  @override
  String get tasksGroupNoCategory => 'بلا فئة';

  @override
  String taskBlockedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة',
      many: '$count مهمة',
      few: '$count مهام',
      two: 'مهمتين',
      one: 'مهمة واحدة',
      zero: '$count مهمة',
    );
    return 'بانتظار $_temp0';
  }

  @override
  String get taskBlockedWarning =>
      'هذه المهمة معلّقة بمهام غير مكتملة. هل تريد إكمالها على أي حال؟';

  @override
  String get taskStartFocus => 'التركيز على هذه المهمة';

  @override
  String get taskRemoveDate => 'إزالة التاريخ';

  @override
  String get taskAllDay => 'بلا وقت محدد';

  @override
  String get taskSaved => 'تم حفظ المهمة';

  @override
  String get taskCreated => 'تم إنشاء المهمة';

  @override
  String get taskReminderNeedsDue => 'حدّد تاريخ استحقاق لاستخدام التذكيرات النسبية';

  @override
  String get taskLabelName => 'اسم الوسم';

  @override
  String get taskPlanning => 'التخطيط';

  @override
  String get taskOrganize => 'التنظيم';

  @override
  String get taskBreakdown => 'التقسيم';

  @override
  String get trashDeleteTaskTitle => 'حذف هذه المهمة نهائيًا؟';

  @override
  String get trashDeleteNoteTitle => 'حذف هذه الملاحظة نهائيًا؟';

  @override
  String get trashDeleteBody => 'لا يمكن التراجع عن هذا.';

  @override
  String get trashEmptyTitle => 'إفراغ المهملات؟';

  @override
  String trashEmptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيتم حذف $count عنصر نهائيًا.',
      many: 'سيتم حذف $count عنصرًا نهائيًا.',
      few: 'سيتم حذف $count عناصر نهائيًا.',
      two: 'سيتم حذف عنصرين نهائيًا.',
      one: 'سيتم حذف عنصر واحد نهائيًا.',
      zero: 'سيتم حذف $count عنصر نهائيًا.',
    );
    return '$_temp0';
  }

  @override
  String get trashRestored => 'تمت الاستعادة';

  @override
  String get trashPurged => 'تم الحذف نهائيًا';

  @override
  String trashDeletedOn(String date) {
    return 'حُذف في $date';
  }

  @override
  String trashCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: '$count عنصر',
    );
    return '$_temp0';
  }

  @override
  String get flashcardsReadAloud => 'قراءة بصوت عالٍ';

  @override
  String get flashcardsTtsUnavailable => 'تحويل النص إلى كلام غير متاح على هذا الجهاز.';

  @override
  String get flashcardsTtsLanguageUnavailable =>
      'لا يوجد صوت مثبّت لهذه اللغة. أضف صوتًا من إعدادات تحويل النص إلى كلام في أندرويد.';

  @override
  String get calendarAgenda => 'جدول';

  @override
  String projectIconName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'spark': 'شرارة',
      'rocket': 'صاروخ',
      'book': 'كتاب',
      'work': 'عمل',
      'home': 'منزل',
      'heart': 'قلب',
      'code': 'برمجة',
      'palette': 'ألوان',
      'fitness': 'لياقة',
      'school': 'دراسة',
      'travel': 'سفر',
      'money': 'ادخار',
      'other': 'أيقونة',
    });
    return '$_temp0';
  }

  @override
  String get cardMoreFields => 'حقول إضافية';

  @override
  String get cardFieldExample => 'مثال';

  @override
  String get cardFieldExplanation => 'شرح';

  @override
  String get cardFieldNotes => 'ملاحظات إضافية';

  @override
  String get projectMilestones => 'المراحل';

  @override
  String get milestoneAdd => 'إضافة مرحلة';

  @override
  String get milestoneEdit => 'تعديل المرحلة';

  @override
  String get milestoneTitleLabel => 'المرحلة';

  @override
  String get milestoneNoDate => 'بدون تاريخ';

  @override
  String get milestonesEmpty => 'لا توجد مراحل بعد. أضف محطات بتواريخ لمتابعة المشروع في التقويم.';

  @override
  String get milestoneDeleted => 'تم حذف المرحلة';

  @override
  String milestoneDoneA11y(String title) {
    return 'تعليم المرحلة \"$title\" كمكتملة';
  }

  @override
  String calendarMilestone(String project) {
    return 'مرحلة · $project';
  }

  @override
  String get tasksViewInbox => 'الوارد';

  @override
  String get tasksViewArchived => 'المؤرشفة';

  @override
  String get tasksEmptyInbox =>
      'تصل هنا المهام التي ليس لها مشروع أو تاريخ. رتّبها عندما يتسنى لك ذلك.';

  @override
  String get tasksEmptyArchived => 'تُحفظ المهام المؤرشفة هنا، بعيدًا عن قوائمك وتذكيراتك.';

  @override
  String get taskArchivedBadge => 'مؤرشفة';

  @override
  String get taskStatusInProgress => 'قيد التنفيذ';

  @override
  String get taskArchived => 'تمت أرشفة المهمة';

  @override
  String get taskUnarchived => 'تمت استعادة المهمة من الأرشيف';

  @override
  String get focusPlanTitle => 'خطة الجلسات';

  @override
  String focusPlanTotal(String duration) {
    return 'المجموع $duration';
  }

  @override
  String get focusPlanRounds => 'عدد جلسات التركيز';

  @override
  String get focusPlanUnlimited => '∞';

  @override
  String get focusPlanLongEvery => 'راحة طويلة بعد';

  @override
  String get focusPlanSkipLastBreak => 'تخطّي آخر راحة';

  @override
  String get focusPlanAutoBreaks => 'بدء الراحة تلقائيًا';

  @override
  String get focusPlanAutoFocus => 'بدء جلسة تركيز تلقائيًا بعد الاستراحة';

  @override
  String get focusPlanSave => 'حفظ الخطة';

  @override
  String get focusPlanNameHint => 'مثال: مراجعة الامتحان';

  @override
  String get focusPlanSaved => 'تم حفظ الخطة';

  @override
  String focusPlanPresetA11y(String name, int work, int rest) {
    return '$name: تركيز $work د، راحة $rest د';
  }

  @override
  String focusPlanDecrease(String label) {
    return 'إنقاص $label';
  }

  @override
  String focusPlanIncrease(String label) {
    return 'زيادة $label';
  }

  @override
  String focusRoundOf(int current, int total) {
    return 'الجلسة $current من $total';
  }

  @override
  String get focusSeriesComplete => 'اكتملت خطة الجلسات. أحسنت!';

  @override
  String get filterAll => 'الكل';

  @override
  String importCardsResultDetail(int added, int duplicates, int invalid) {
    return 'تم استيراد $added · تخطّي $duplicates مكرّرة · $invalid صفوف ناقصة';
  }

  @override
  String get flashcardsSuspend => 'إيقاف البطاقة مؤقتًا';

  @override
  String get flashcardsResume => 'استئناف البطاقة';

  @override
  String get flashcardsSuspended => 'أُوقفت البطاقة: لن تُجدول للمراجعة';

  @override
  String get flashcardsResumed => 'استؤنفت البطاقة';

  @override
  String get flashcardsSuspendedFilter => 'موقوفة';

  @override
  String flashcardsShownOf(int shown, int total) {
    return '$shown من $total بطاقة';
  }

  @override
  String get flashcardsImportFile => 'من ملف';

  @override
  String get speechTitle => 'النطق الصوتي';

  @override
  String get speechAppLanguage => 'لغة التطبيق';

  @override
  String get speechRepeat => 'تكرار كل قراءة';

  @override
  String get speechRate => 'السرعة';

  @override
  String get speechAutoRead => 'قراءة السؤال تلقائيًا';

  @override
  String get speechHint =>
      'يستخدم الأصوات المثبتة على جهازك دون إنترنت. إذا لم يتوفر صوت للغة ستُبلَّغ بذلك ولن تُستخدم لغة أخرى بدلًا منها.';

  @override
  String get studyHowTitle => 'كيف تريد أن تدرس؟';

  @override
  String studyDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مراجعة $count بطاقة',
      few: 'مراجعة $count بطاقات',
      two: 'مراجعة بطاقتين',
      one: 'مراجعة بطاقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get studyPracticeAll => 'تدرّب على كل البطاقات (دون تغيير الجدولة)';

  @override
  String get studyPracticeMistakes => 'تدرّب على الأخطاء الأخيرة';

  @override
  String get studyPracticeHint =>
      'جولات التدريب لا تغيّر مواعيد البطاقات. المراجعة هي التي تحدّث الجدولة.';

  @override
  String get studyModeClassic => 'كلاسيكي';

  @override
  String get studyModeReverse => 'معكوس';

  @override
  String get studyModeMixed => 'بالاتجاهين';

  @override
  String get studyModeTyped => 'اكتب الجواب';

  @override
  String get studyModeChoice => 'اختيار من متعدد';

  @override
  String get studyModeListening => 'استماع';

  @override
  String get studyPractice => 'تدريب';

  @override
  String get studyNoMistakes => 'لا أخطاء حديثة في هذه المجموعة. رائع!';

  @override
  String get studyTypeAnswer => 'اكتب جوابك';

  @override
  String get studyCheck => 'تحقّق';

  @override
  String get studyKnewIt => 'عرفتها';

  @override
  String get studyDidntKnow => 'لم أعرفها';

  @override
  String studyMistakes(int count) {
    return 'الأخطاء ($count)';
  }

  @override
  String get studyRepeatMistakes => 'أعد البطاقات الخاطئة';

  @override
  String get studyCorrect => 'صحيح';

  @override
  String get studyAlmost => 'قريب — راجع الإملاء';

  @override
  String get studyWrong => 'ليست صحيحة';

  @override
  String get studyShowText => 'أظهر النص';

  @override
  String get flashcardsImportFileFailed => 'تعذّر فتح الملف. يمكنك لصق محتواه بدلًا من ذلك.';

  @override
  String get studyNoMatchingCards => 'لا توجد بطاقات مطابقة لهذا الاختيار بعد.';

  @override
  String get studyPracticeNew => 'الجديدة فقط';

  @override
  String get studyPracticeHard => 'البطاقات الصعبة';

  @override
  String get studyPracticeFavorites => 'المفضلة';

  @override
  String get studySessionSize => 'عدد البطاقات في الجلسة';

  @override
  String get studySessionAll => 'الكل';

  @override
  String get studyOrder => 'الترتيب';

  @override
  String get studyOrderDue => 'الأقدم استحقاقًا أولًا';

  @override
  String get studyOrderRandom => 'عشوائي';

  @override
  String get studyOrderHardest => 'الأصعب أولًا';

  @override
  String get flashcardsHard => 'صعبة';

  @override
  String get flashcardsFavorites => 'المفضلة';

  @override
  String get flashcardsFavorite => 'إضافة إلى المفضلة';

  @override
  String get flashcardsUnfavorite => 'إزالة من المفضلة';

  @override
  String get flashcardsDuplicate => 'إنشاء نسخة';

  @override
  String get flashcardsMoveTo => 'نقل إلى مجموعة';

  @override
  String get flashcardsNoOtherDeck => 'أنشئ مجموعة أخرى أولًا.';

  @override
  String flashcardsMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نُقلت $count بطاقة',
      few: 'نُقلت $count بطاقات',
      two: 'نُقلت بطاقتان',
      one: 'نُقلت البطاقة',
    );
    return '$_temp0';
  }

  @override
  String get flashcardsAddTag => 'إضافة وسم';

  @override
  String get flashcardsTagHint => 'مثال: أفعال';

  @override
  String flashcardsSelected(int count) {
    return 'المحدد: $count';
  }

  @override
  String get flashcardsSelectAll => 'تحديد كل المعروض';

  @override
  String flashcardsSelectCard(String front) {
    return 'تحديد $front';
  }

  @override
  String flashcardsRecall(String value) {
    return 'التذكّر $value';
  }

  @override
  String get flashcardsDuplicateTitle => 'بطاقة مكرّرة محتملة';

  @override
  String flashcardsDuplicateMessage(String front, String back) {
    return 'هذه المجموعة فيها بطاقة «$front» ← «$back». هل تريد الحفظ على أي حال؟';
  }

  @override
  String get flashcardsSaveAnyway => 'احفظ على أي حال';

  @override
  String get flashcardsStats => 'الإحصائيات';

  @override
  String get flashcardsStatTotal => 'البطاقات';

  @override
  String get flashcardsStatLearning => 'قيد التعلّم';

  @override
  String get flashcardsStatMatureCaption => 'محفوظة لأكثر من 21 يومًا';

  @override
  String get flashcardsStatReviewsToday => 'مراجعات اليوم';

  @override
  String get flashcardsStatCorrect => 'الإجابات الصحيحة';

  @override
  String flashcardsStatLastDays(int days) {
    return 'آخر $days يومًا';
  }

  @override
  String get flashcardsStatForget => 'معدّل النسيان';

  @override
  String get flashcardsStatForgetCaption => '«مرة أخرى» على بطاقات محفوظة';

  @override
  String get flashcardsStatRecall => 'التذكّر الآن';

  @override
  String get flashcardsStatRecallCaption => 'تقدير FSRS للبطاقات المراجَعة';

  @override
  String flashcardsStatActivity(int count) {
    return 'المراجعات يوميًا · المجموع $count';
  }

  @override
  String get flashcardsStatHistory => 'آخر الإجابات';

  @override
  String get flashcardsStatNoHistory => 'لا مراجعات بعد. ادرس المجموعة لترى تقدّمك هنا.';

  @override
  String flashcardsSpeakField(String field) {
    return 'قراءة $field بصوت';
  }

  @override
  String get speechVoice => 'الصوت';

  @override
  String get speechVoiceDefault => 'تلقائي';

  @override
  String get speechVoiceOnline => 'يحتاج إنترنت';

  @override
  String get speechTest => 'تجربة الصوت';

  @override
  String get importNext => 'معاينة';

  @override
  String get importPreviewTitle => 'اربط الأعمدة بالحقول';

  @override
  String get importIgnoreColumn => 'تجاهل';

  @override
  String importColumn(int n) {
    return 'العمود $n';
  }

  @override
  String importPreviewSummary(int ready, int invalid) {
    return '$ready بطاقة جاهزة · سيتم تخطّي $invalid صفوف ناقصة';
  }

  @override
  String get importNeedFrontBack => 'اختر أي عمود هو الوجه الأمامي وأيها الخلفي.';

  @override
  String get actionMoveUp => 'تحريك لأعلى';

  @override
  String get actionMoveDown => 'تحريك لأسفل';

  @override
  String get flashcardsLayoutTitle => 'تصميم البطاقة';

  @override
  String get flashcardsLayoutHint =>
      'أعد تسمية الحقول الإضافية لهذه المجموعة أو أخفِها أو غيّر ترتيبها. محتوى البطاقات لا يتغيّر أبدًا.';

  @override
  String flashcardsLayoutShow(String field) {
    return 'إظهار $field أثناء الدراسة';
  }

  @override
  String get flashcardsLayoutStepReveal => 'إظهار الإجابة تدريجيًا';

  @override
  String get flashcardsLayoutStepRevealHint =>
      'يظهر الوجه الخلفي أولًا، ثم يُفتح كل حقل إضافي بلمسة.';

  @override
  String flashcardsRevealNext(String field) {
    return 'إظهار $field';
  }

  @override
  String flashcardsMediaTooLarge(int mb) {
    return 'هذا الملف أكبر من $mb ميغابايت.';
  }

  @override
  String get flashcardsImage => 'صورة';

  @override
  String get flashcardsAudio => 'صوت';

  @override
  String get flashcardsAddImage => 'إضافة صورة';

  @override
  String get flashcardsAddAudio => 'إضافة صوت';

  @override
  String get flashcardsPlayAudio => 'تشغيل التسجيل';

  @override
  String get flashcardsAudioUnavailable => 'لا يمكن تشغيل هذا التسجيل على هذا الجهاز.';

  @override
  String get flashcardsCustomFields => 'حقولك';

  @override
  String get flashcardsTemplates => 'قوالب جاهزة';

  @override
  String flashcardsNewFieldName(int n) {
    return 'حقل $n';
  }

  @override
  String get flashcardsAddField => 'إضافة حقل';

  @override
  String get flashcardsFieldName => 'اسم الحقل';

  @override
  String get flashcardsFieldLangDefault => 'لغة الوجه';

  @override
  String get flashcardsTemplateConfirm =>
      'القالب يحدد طريقة عرض الحقول ويضيف حقوله. بطاقاتك وحقولك الحالية تبقى كما هي.';

  @override
  String get flashcardsApplyTemplate => 'تطبيق';

  @override
  String get templateVocabulary => 'مفردات';

  @override
  String get templateTwoTranslations => 'كلمة بترجمتين';

  @override
  String get templateQuestionAnswer => 'سؤال وجواب';

  @override
  String get templateDefinition => 'مصطلح وتعريف';

  @override
  String get templateGrammar => 'قاعدة نحوية';

  @override
  String get templateFieldPlural => 'الجمع';

  @override
  String get templateFieldTranslation2 => 'الترجمة الثانية';

  @override
  String get templateFieldSynonyms => 'المرادفات';

  @override
  String get templateFieldRule => 'القاعدة';

  @override
  String get deckCategory => 'المستوى أو الموضوع';

  @override
  String get deckCategoryHint => 'مثال: A1، طب';

  @override
  String get flashcardsSearchAll => 'البحث في كل البطاقات';

  @override
  String get flashcardsSearchAllHint => 'كلمة، ترجمة، مثال، ملاحظة، وسم…';

  @override
  String get flashcardsAllDecks => 'كل المجموعات';

  @override
  String get flashcardsAllLanguages => 'كل اللغات';

  @override
  String get flashcardsLangUnset => 'لغة غير محددة';

  @override
  String get flashcardsLevelUnset => 'بلا مستوى أو موضوع';

  @override
  String get flashcardsByLanguage => 'التقدّم حسب اللغة';

  @override
  String get flashcardsByLevel => 'التقدّم حسب المستوى أو الموضوع';

  @override
  String flashcardsGroupLine(int decks, int cards, int mature, int due, String correct) {
    return '$decks مجموعات · $cards بطاقة · $mature محفوظة · $due مستحقة · $correct صحيحة (30 يومًا)';
  }

  @override
  String get flashcardsRecord => 'تسجيل';

  @override
  String get flashcardsRecording => 'جارٍ التسجيل…';

  @override
  String get flashcardsRecordStop => 'إيقاف وحفظ';

  @override
  String get flashcardsMicDenied =>
      'الوصول إلى الميكروفون متوقف. اسمح به من إعدادات النظام لتتمكن من التسجيل.';

  @override
  String get flashcardsRecordFailed => 'التسجيل غير متاح على هذا الجهاز.';

  @override
  String get soundsTitle => 'الأصوات';

  @override
  String get soundsNature => 'الطبيعة';

  @override
  String get soundsNoise => 'ضوضاء التركيز';

  @override
  String get soundRain => 'مطر';

  @override
  String get soundStorm => 'عاصفة رعدية';

  @override
  String get soundRiver => 'نهر';

  @override
  String get soundOcean => 'أمواج البحر';

  @override
  String get soundFire => 'نار المخيم';

  @override
  String get soundForest => 'طيور الغابة';

  @override
  String get soundNight => 'ليلة صيفية';

  @override
  String get soundWhite => 'ضوضاء بيضاء';

  @override
  String get soundPink => 'ضوضاء وردية';

  @override
  String get soundBrown => 'ضوضاء بنية';

  @override
  String get soundsPlay => 'تشغيل';

  @override
  String get soundsSleep => 'مؤقت النوم';

  @override
  String get soundsSleepOff => 'إيقاف';

  @override
  String soundsSleepAt(String time) {
    return 'يتوقف عند $time';
  }

  @override
  String soundsMixFull(int count) {
    return 'يمكن تشغيل $count أصوات كحد أقصى معاً.';
  }

  @override
  String get soundsHint => 'اضغط على صوت لتبدأ. امزج أكثر من صوت واضبط مستوى كل منها.';

  @override
  String get soundsMixer => 'المزج';

  @override
  String soundsVolumeOf(String name) {
    return 'مستوى صوت $name';
  }

  @override
  String get soundsChannel => 'أصوات الطبيعة';

  @override
  String get settingsEndTone => 'صوت انتهاء المؤقت';

  @override
  String get toneGentle => 'تنبيه هادئ';

  @override
  String get toneBeeps => 'تنبيهات قصيرة';

  @override
  String get toneWood => 'طرقات خشب';

  @override
  String get toneBird => 'تغريد طائر';

  @override
  String get toneStream => 'جدول ماء';

  @override
  String get toneSystem => 'صوت الهاتف';

  @override
  String get speechOnPhone => 'على هذا الهاتف';

  @override
  String get speechAllLanguages => 'كل اللغات';

  @override
  String get speechSearchLanguage => 'ابحث عن لغة';

  @override
  String get speechGetVoices => 'تنزيل أصوات أخرى';

  @override
  String get speechGetVoicesHint =>
      'اللغات التي لا صوت لها يمكن تنزيلها من إعدادات النطق في الهاتف.';

  @override
  String get speechSettingsFailed => 'تعذّر فتح إعدادات النطق في هذا الهاتف.';

  @override
  String get speechVoiceMissing => 'لا يوجد صوت مثبت';

  @override
  String get speechPause => 'الوقفة بين التكرارات';

  @override
  String speechSeconds(String seconds) {
    return '$seconds ث';
  }

  @override
  String get speechExample => 'نطق المثال مع الإجابة';

  @override
  String get flashListen => 'استماع';

  @override
  String get flashListenNext => 'البطاقة التالية';

  @override
  String get flashListenEmpty => 'لا توجد بطاقات للاستماع إليها.';

  @override
  String get flashSwapSides => 'تبديل الأعمدة';

  @override
  String get flashPasteCards => 'لصق بطاقات';

  @override
  String get flashClipboardEmpty => 'لا يوجد نص في الحافظة.';

  @override
  String get flashMenuAdd => 'إضافة بطاقات';

  @override
  String get flashMenuDeck => 'المجموعة';

  @override
  String get flashToday => 'اليوم';

  @override
  String flashTodayAnswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بطاقة مُجابة',
      many: '$count بطاقة مُجابة',
      few: '$count بطاقات مُجابة',
      two: 'بطاقتان مُجابتان',
      one: 'بطاقة واحدة مُجابة',
      zero: 'لم تُجب عن أي بطاقة',
    );
    return '$_temp0';
  }

  @override
  String get soundForestRain => 'مطر في الغابة';

  @override
  String get autoBackupTitle => 'النسخ الاحتياطي التلقائي';

  @override
  String get autoBackupDesc => 'يومياً على هذا الهاتف، ويُحتفظ بآخر 7 نسخ';

  @override
  String get autoBackupHint =>
      'تبقى هذه النسخ على هذا الهاتف وتُحذف إذا أُزيل التطبيق. للانتقال إلى هاتف جديد استخدم «نسخ احتياطي» لحفظ ملف.';

  @override
  String get autoBackupNone => 'لا توجد نسخة تلقائية بعد. تُنشأ أول نسخة اليوم.';

  @override
  String get autoBackupRestore => 'استعادة';

  @override
  String autoBackupConfirm(String date) {
    return 'استبدال كل البيانات الحالية بالنسخة المحفوظة في $date؟';
  }

  @override
  String get autoBackupRestored => 'تمت الاستعادة.';

  @override
  String get errorLogTitle => 'سجل الأخطاء';

  @override
  String get errorLogHint =>
      'إذا حدث خطأ يُسجَّل هنا: نوع الخطأ ومكانه في الكود فقط، ولا يُسجَّل أي شيء من محتواك. شاركه للمساعدة في إصلاح المشكلة.';

  @override
  String get errorLogEmpty => 'لا توجد أخطاء مسجّلة.';

  @override
  String get errorLogClear => 'مسح';

  @override
  String get soundsWithFocus => 'تشغيل الأصوات أثناء جلسات التركيز';

  @override
  String get soundsWithFocusHint =>
      'يبدأ تشغيل الأصوات مع جلسة التركيز ويتوقف مؤقتًا أثناء الاستراحة.';

  @override
  String get soundsSavedMixes => 'المزيجات المحفوظة';

  @override
  String get soundsSaveMix => 'حفظ هذا المزيج';

  @override
  String get soundsMixNameHint => 'الاسم، مثل: مكتبة ممطرة';

  @override
  String soundsDeleteMix(String name) {
    return 'حذف المزيج «$name»؟';
  }

  @override
  String get settingsReviewReminderHint => 'مرة يومياً، فقط عند وجود بطاقات مستحقة';

  @override
  String get settingsReviewTime => 'وقت التذكير';

  @override
  String get shortcutFocus => 'التركيز';

  @override
  String get shortcutNewTask => 'مهمة جديدة';

  @override
  String get shortcutReview => 'مراجعة البطاقات';

  @override
  String get shortcutSounds => 'أصوات الطبيعة';

  @override
  String get myDayTitle => 'ابدأ يومي';

  @override
  String get myDayHint => 'يومك في لمحة، ثم لمسة واحدة للتركيز';

  @override
  String myDayTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة لليوم',
      many: '$count مهمة لليوم',
      few: '$count مهام لليوم',
      two: 'مهمتان لليوم',
      one: 'مهمة واحدة لليوم',
      zero: 'لا مهام لليوم',
    );
    return '$_temp0';
  }

  @override
  String get myDayNoEvents => 'لا مواعيد أخرى اليوم';

  @override
  String myDayNextEvent(String title, String time) {
    return 'التالي: $title الساعة $time';
  }

  @override
  String myDayHabits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقيت $count عادة',
      many: 'بقيت $count عادة',
      few: 'بقيت $count عادات',
      two: 'بقيت عادتان',
      one: 'بقيت عادة واحدة',
      zero: 'أنجزت كل العادات',
    );
    return '$_temp0';
  }

  @override
  String get myDayBeginFocus => 'ابدأ بجلسة تركيز';

  @override
  String get hijriMonth1 => 'محرّم';

  @override
  String get hijriMonth2 => 'صفر';

  @override
  String get hijriMonth3 => 'ربيع الأول';

  @override
  String get hijriMonth4 => 'ربيع الآخر';

  @override
  String get hijriMonth5 => 'جمادى الأولى';

  @override
  String get hijriMonth6 => 'جمادى الآخرة';

  @override
  String get hijriMonth7 => 'رجب';

  @override
  String get hijriMonth8 => 'شعبان';

  @override
  String get hijriMonth9 => 'رمضان';

  @override
  String get hijriMonth10 => 'شوّال';

  @override
  String get hijriMonth11 => 'ذو القعدة';

  @override
  String get hijriMonth12 => 'ذو الحجة';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year هـ';
  }

  @override
  String get settingsHijri => 'التاريخ الهجري';

  @override
  String get settingsHijriHint => 'تظهر في التقويم والصفحة الرئيسية (تقويم أم القرى)';

  @override
  String studyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يوماً',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String studyGoalProgress(int done, int goal) {
    return '$done من $goal بطاقة اليوم';
  }

  @override
  String get studyGoalReached => 'حققت هدف اليوم. أحسنت!';

  @override
  String get studyWeekTitle => 'أسبوعك';

  @override
  String studyWeekCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بطاقة خلال 7 أيام',
      many: '$count بطاقة خلال 7 أيام',
      few: '$count بطاقات خلال 7 أيام',
      two: 'بطاقتان خلال 7 أيام',
      one: 'بطاقة واحدة خلال 7 أيام',
      zero: 'لا بطاقات خلال 7 أيام',
    );
    return '$_temp0';
  }

  @override
  String studyWeekFocus(String duration) {
    return '$duration تركيز خلال 7 أيام';
  }

  @override
  String studyStreakLine(int current, int best) {
    return 'الأيام المتتالية: $current · الأفضل: $best';
  }

  @override
  String get studyGoalTitle => 'الهدف اليومي (بطاقات)';

  @override
  String get studyGoalOff => 'بدون';

  @override
  String get focusDndTitle => 'عدم الإزعاج أثناء التركيز';

  @override
  String get focusDndHint => 'يعمل مع كل جلسة تركيز ويعود كما كان عند الاستراحة';

  @override
  String get focusDndNeedsAccess => 'اسمح بالوصول من إعدادات الهاتف لاستخدام هذه الميزة';

  @override
  String get voiceInput => 'الكتابة بالصوت';

  @override
  String get voiceInputPrompt => 'تحدّث الآن';

  @override
  String get voiceInputUnavailable =>
      'الكتابة بالصوت غير متاحة على هذا الهاتف. ثبّت خدمة تعرّف على الكلام أو فعّلها (مثل خدمة Google للتعرّف على الكلام).';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get prayerMethodMwl => 'رابطة العالم الإسلامي';

  @override
  String get prayerMethodUmmAlQura => 'أم القرى، مكة المكرمة';

  @override
  String get prayerMethodEgypt => 'الهيئة المصرية العامة للمساحة';

  @override
  String get prayerMethodJordan => 'الأردن، وزارة الأوقاف';

  @override
  String get prayerMethodKarachi => 'جامعة العلوم الإسلامية، كراتشي';

  @override
  String get prayerMethodIsna => 'الجمعية الإسلامية لأمريكا الشمالية';

  @override
  String get prayerMethodGulf => 'منطقة الخليج';

  @override
  String get prayerMethodKuwait => 'الكويت';

  @override
  String get prayerMethodQatar => 'قطر';

  @override
  String get prayerMethodTurkey => 'تركيا، رئاسة الشؤون الدينية';

  @override
  String get prayerMethodSingapore => 'سنغافورة وماليزيا وإندونيسيا';

  @override
  String get prayerMethodFrance => 'فرنسا (12°)';

  @override
  String get prayerMethodRussia => 'روسيا، الإدارة الدينية';

  @override
  String prayerNotifTitle(String name) {
    return 'حان وقت صلاة $name';
  }

  @override
  String prayerNotifBody(String time) {
    return 'وقت الصلاة · $time';
  }

  @override
  String get prayerTitle => 'مواقيت الصلاة';

  @override
  String get prayerOffHint =>
      'اختر مدينتك لعرض مواقيت الصلاة. تُحسب على الهاتف دون الحاجة إلى إذن الموقع.';

  @override
  String get prayerChooseCity => 'اختر المدينة';

  @override
  String get prayerCity => 'المدينة';

  @override
  String get prayerCitySearch => 'ابحث عن مدينة';

  @override
  String get prayerMethod => 'طريقة الحساب';

  @override
  String get prayerHanafiAsr => 'عصر حنفي (وقت متأخر)';

  @override
  String get prayerReminders => 'تنبيه عند كل صلاة';

  @override
  String get prayerPauseFocus => 'إيقاف التركيز مؤقتاً عند الصلاة';

  @override
  String get prayerPauseFocusHint => 'تتوقف الجلسة الجارية، وتكملها بعد الصلاة';

  @override
  String get prayerTurnOff => 'إيقاف مواقيت الصلاة';

  @override
  String get prayerAccuracyNote => 'قد تختلف الأوقات المحسوبة بضع دقائق عن مسجدك المحلي.';

  @override
  String prayerNext(String name, String time) {
    return '$name الساعة $time';
  }

  @override
  String get importAnkiNewFormat =>
      'ملف Anki هذا بأحدث صيغة. صدّره من Anki مرة أخرى مع تفعيل خيار «دعم إصدارات Anki الأقدم» ثم استورد الملف الجديد.';

  @override
  String get importTemplate => 'قالب جدول بيانات';

  @override
  String get importTemplateFront => 'تفاحة';

  @override
  String get importTemplateBack => 'فاكهة مستديرة';

  @override
  String get importTemplateExample => 'آكل تفاحة كل يوم.';

  @override
  String get importTemplateTag => 'طعام';

  @override
  String get starterTitle => 'مجموعات جاهزة';

  @override
  String get starterHint => 'أضف واحدة لتجرّب المراجعة فوراً، ويمكنك تعديلها أو حذفها لاحقاً.';

  @override
  String get starterAdd => 'إضافة';

  @override
  String get starterWords => 'كلمات إنجليزية يومية';

  @override
  String get starterCapitals => 'عواصم العالم';

  @override
  String get starterElements => 'العناصر الكيميائية';

  @override
  String get settingsAccent => 'لون التمييز';

  @override
  String get accentViolet => 'بنفسجي';

  @override
  String get accentBlue => 'أزرق';

  @override
  String get accentTeal => 'فيروزي';

  @override
  String get accentGreen => 'أخضر';

  @override
  String get accentRose => 'وردي';

  @override
  String get accentAmber => 'كهرماني';

  @override
  String get settingsFlashTextSize => 'حجم نص البطاقات';

  @override
  String get settingsFlashTextSample => 'مثال';

  @override
  String get widgetStartFocus => 'اضغط للتركيز';

  @override
  String widgetFocusUntil(String time) {
    return 'تركيز حتى $time';
  }

  @override
  String get widgetNoCardsDue => 'البطاقات: لا شيء مستحق';

  @override
  String get faqMyDayQ => 'ما فائدة «ابدأ يومي»؟';

  @override
  String get faqMyDayA =>
      'تظهر مرة يومياً في الرئيسية: ترى مهام اليوم والموعد التالي والعادات المتبقية والبطاقات المستحقة، ثم تبدأ جلسة تركيز بلمسة. اضغط مطولاً على أيقونة التطبيق للاختصارات، أو أضف أداة الشاشة الرئيسية لترى وقت التركيز والبطاقات المستحقة.';

  @override
  String get faqTasksQ => 'كيف أضيف مهمة مع تذكير؟';

  @override
  String get faqTasksA =>
      'اضغط «مهمة جديدة» في الرئيسية أو + في المهام. اكتب العنوان أو قله بالميكروفون، ثم حدّد تاريخ الاستحقاق والوقت والتذكير. تظهر المهام المتأخرة أولاً.';

  @override
  String get faqFocusQ => 'كيف يعمل مؤقت التركيز؟';

  @override
  String get faqFocusA =>
      'اختر بومودورو أو العد التنازلي أو وقتاً مفتوحاً واضغط «ابدأ»، ويمكن أن تبدأ الاستراحات تلقائياً. في شاشة التركيز أسفل خطة الجلسات تختار صوت الانتهاء وأصوات الطبيعة لكل جلسة، ومن الإعدادات تفعّل عدم الإزعاج أثناء التركيز.';

  @override
  String get faqSoundsQ => 'هل يمكنني مزج أصوات الطبيعة؟';

  @override
  String get faqSoundsA =>
      'شغّل حتى ستة تسجيلات حقيقية، واضبط مستوى كل منها، واحفظ المزيج باسم. تستمر في الخلفية، ويمكن لمؤقت النوم إيقافها. لا تُستخدم أي موسيقى.';

  @override
  String get faqCalendarQ => 'هل يعرض التقويم التاريخ الهجري؟';

  @override
  String get faqCalendarA =>
      'نعم. يظهر التاريخ الهجري (أم القرى) تلقائياً بالعربية، ويمكن تفعيله من الإعدادات لأي لغة. تظهر المواعيد والمهام ذات التواريخ ومراحل المشاريع معاً.';

  @override
  String get faqFlashcardsQ => 'كيف تُحدَّد البطاقات التي أراجعها؟';

  @override
  String get faqFlashcardsA =>
      'البطاقات التي تتقنها تعود بعد فترات أطول، والتي تخطئ فيها تعود قريباً (التكرار المتباعد). قيّم كل إجابة: مجدداً أو صعب أو جيد أو سهل. حدّد هدفاً يومياً وحافظ على أيامك المتتالية من بطاقة «اليوم». حدّد موعد الامتحان داخل المجموعة لترى الأيام المتبقية وعدد البطاقات الجديدة المطلوب تعلّمها يومياً. رتّب بـ«ترتيبي» لسحب البطاقات إلى مكانها، واضغط السماعة على أي وجه لسماعه، واضبط السرعة والتكرار من قائمة النطق.';

  @override
  String get faqImportQ => 'هل يمكنني جلب بطاقات من Anki أو Excel؟';

  @override
  String get faqImportA =>
      'نعم. داخل المجموعة اختر «استيراد» ثم اختر ملفاً: Anki ‏(.apkg) أو Excel ‏(.xlsx) أو CSV، وطابق الأعمدة. استخدم «قالب جدول بيانات» لكتابة البطاقات على الحاسوب. لا تُستورد الصور والأصوات الموجودة داخل ملفات Anki.';

  @override
  String get faqNotesQ => 'ماذا تقدّم الملاحظات؟';

  @override
  String get faqNotesA =>
      'اكتب بحرية مع قوائم التحقق والتنسيق، وثبّت الملاحظات المهمة أو أضفها للمفضلة، وأضف وسوماً واربطها بالمهام. زر الميكروفون يتيح لك الإملاء. ويمكن أن تبدأ الملاحظة الجديدة من قالب (محاضرة، ملخص كتاب، يوميات، خطة الأسبوع)، وزر الصورة يضيف صوراً.';

  @override
  String get faqHabitsQ => 'كيف تُحسب أيام العادة المتتالية؟';

  @override
  String get faqHabitsA =>
      'يُحسب اليوم عندما تبلغ هدف العادة في يوم مجدول. إيقاف العادة مؤقتاً يحفظ أيامك المتتالية. ولكل عادة وقت تذكير خاص بها.';

  @override
  String get faqGoalsQ => 'كيف تتابع الأهداف التقدّم؟';

  @override
  String get faqGoalsA =>
      'حدّد للهدف كمية ووحدة، ثم سجّل تقدّمك. تُظهر بطاقته أين وصلت وكم تبقّى قبل الموعد.';

  @override
  String get faqProjectsQ => 'ما فائدة المشاريع؟';

  @override
  String get faqProjectsA =>
      'اجمع المهام تحت مشروع، وأضف مراحل بتواريخ، وتابع التقدّم العام. تظهر المراحل في التقويم أيضاً.';

  @override
  String get faqInsightsQ => 'ماذا تعرض الإحصاءات؟';

  @override
  String get faqInsightsA =>
      'وقت تركيزك ومهامك المنجزة ودراستك عبر الأيام والأسابيع، مع اقتراحات لطيفة. كل شيء يُحسب على هاتفك.';

  @override
  String get faqSpacesQ => 'أين أجد كل الأقسام؟';

  @override
  String get faqSpacesA =>
      '«المساحات» تعرض كل أقسام التطبيق (الملاحظات والبطاقات والعادات والأهداف والمشاريع والأصوات وغيرها) ليبقى الشريط الرئيسي بسيطاً.';

  @override
  String get faqBackupQ => 'كيف تُحفظ نسخة احتياطية من بياناتي؟';

  @override
  String get faqBackupA =>
      'يحفظ التطبيق يومياً وبهدوء نسخة مشفّرة على هذا الهاتف ويُبقي آخر 7 نسخ. ومن الإعدادات يمكنك أيضاً تصدير ملف نسخة احتياطية محمي بكلمة مرور واستعادته على هاتف آخر.';

  @override
  String get faqPrayerQ => 'كيف تعمل مواقيت الصلاة؟';

  @override
  String get faqPrayerA =>
      'اختر مدينتك من الإعدادات ← مواقيت الصلاة. تُحسب الأوقات على الهاتف بالطريقة المعتمدة هناك، ويمكنك تغيير الطريقة ومذهب العصر. ويمكن أن يصلك تنبيه عند كل صلاة، وتتوقف جلسة التركيز الجارية مؤقتاً.';

  @override
  String get faqPrivacyQ => 'أين تُحفظ بياناتي؟';

  @override
  String get faqPrivacyA =>
      'على هاتفك فقط، في قاعدة بيانات مشفّرة. لا يوجد حساب ولا تتبّع. يُستخدم الإنترنت فقط للميزات التي تفعّلها بنفسك مثل المساعد الاختياري.';

  @override
  String get faqAssistantQ => 'ما هو المساعد؟';

  @override
  String get faqAssistantA =>
      'مساعد اختياري تربطه بخدمة ذكاء اصطناعي خاصة بك من الإعدادات. يكون مغلقاً افتراضياً، ويستأذنك قبل إرسال أي نص من ملاحظاتك.';

  @override
  String get tourPlanTitle => 'خطّط ليومك';

  @override
  String get tourPlanBody =>
      'المهام والتقويم والعادات في مكان هادئ واحد. ابدأ كل صباح بـ«ابدأ يومي».';

  @override
  String get tourFocusTitle => 'ركّز بعمق';

  @override
  String get tourFocusBody => 'جلسات مؤقتة مع أصوات طبيعة حقيقية وعدم إزعاج ونغمات انتهاء هادئة.';

  @override
  String get tourLearnTitle => 'تعلّم ليبقى';

  @override
  String get tourLearnBody =>
      'بطاقات بالتكرار المتباعد، ونطق بلغات كثيرة، واستيراد من Anki أو Excel.';

  @override
  String get helpTitle => 'المساعدة والأسئلة';

  @override
  String get helpOpen => 'فتح';

  @override
  String get helpTour => 'جولة تعريفية';

  @override
  String get tourNext => 'التالي';

  @override
  String get tourDone => 'لنبدأ';

  @override
  String get transferColTitle => 'العنوان';

  @override
  String get transferColNotes => 'ملاحظات';

  @override
  String get transferColBody => 'النص';

  @override
  String get transferColDue => 'تاريخ الاستحقاق';

  @override
  String get transferColPriority => 'الأولوية (0-3)';

  @override
  String get transferColDone => 'منجزة';

  @override
  String get transferColProject => 'المشروع';

  @override
  String get transferColCategory => 'التصنيف';

  @override
  String get transferTitle => 'استيراد وتصدير';

  @override
  String get transferSaveAs => 'حفظ بصيغة';

  @override
  String get transferImport => 'استيراد من ملف';

  @override
  String get transferImportTasksHint =>
      'Excel أو CSV أو جدول في Word. الأعمدة: العنوان، تاريخ الاستحقاق (2026-12-31)، الأولوية 0-3، منجزة، المشروع، ملاحظات. المهام الموجودة مسبقاً تُتجاوز.';

  @override
  String get transferImportNotesHint =>
      'ملفات Word وMarkdown والنص تصبح ملاحظة. Excel أو CSV: ملاحظة لكل صف (العنوان، النص).';

  @override
  String get transferSaved => 'تم حفظ الملف';

  @override
  String get transferFailed => 'تعذّر إنشاء الملف. لم يتغيّر شيء.';

  @override
  String get transferUnsupported =>
      'لا يمكن قراءة هذا الملف هنا. استخدم Excel أو CSV أو Word أو Markdown أو نصاً.';

  @override
  String transferImported(int added) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'أُضيف $added عنصر',
      many: 'أُضيف $added عنصراً',
      few: 'أُضيفت $added عناصر',
      two: 'أُضيف عنصران',
      one: 'أُضيف عنصر واحد',
      zero: 'لا جديد للإضافة',
    );
    return '$_temp0';
  }

  @override
  String get transferFormatText => 'نص';

  @override
  String get transferAllNotes => 'كل الملاحظات';

  @override
  String get transferThisNote => 'هذه الملاحظة';

  @override
  String get transferDeckFormats => 'حفظ كملف Excel أو Word أو PDF';

  @override
  String get faqFilesQ => 'هل يمكنني استخدام ملفات Excel وWord وPDF؟';

  @override
  String get faqFilesA =>
      'نعم. في أعلى المهام والملاحظات زر استيراد وتصدير (سهمان)، وفي قائمة كل مجموعة بطاقات. احفظ كملف Excel أو CSV أو Word أو PDF، أو استورد ملفات Excel أو CSV أو Word أو Markdown أو نصية. يمكن أن تكون أسماء الأعمدة بأي لغة من لغات التطبيق، والملفات التي تحفظها يمكن استيرادها دائماً من جديد.';

  @override
  String get tplLecture => 'محاضرة';

  @override
  String get tplBook => 'ملخص كتاب';

  @override
  String get tplJournal => 'يوميات';

  @override
  String get tplWeek => 'خطة الأسبوع';

  @override
  String get tplLectureBody => '## النقاط الرئيسية\n- \n\n## أسئلة\n- [ ] \n\n## الخلاصة\n';

  @override
  String get tplBookBody =>
      '## الفكرة الرئيسية\n\n## ماذا تعلمت\n- \n\n## اقتباسات\n> \n\n## للتطبيق\n- [ ] \n';

  @override
  String get tplJournalBody => '## أشكر الله على\n- \n\n## تركيز اليوم\n- [ ] \n\n## ملاحظات\n';

  @override
  String get tplWeekBody =>
      '## أهداف هذا الأسبوع\n- [ ] \n\n### السبت\n- [ ] \n\n### الأحد\n- [ ] \n\n### الاثنين\n- [ ] \n\n### الثلاثاء\n- [ ] \n\n### الأربعاء\n- [ ] \n\n### الخميس\n- [ ] \n\n### الجمعة\n- [ ] \n';

  @override
  String get tplHint => 'ابدأ من قالب';

  @override
  String get noteImage => 'صورة';

  @override
  String get noteAddImage => 'إضافة صورة';

  @override
  String get noteImageUnreadable => 'هذا الملف ليس صورة يمكن للتطبيق قراءتها.';

  @override
  String get noteImageTooLarge => 'هذه الصورة كبيرة جداً.';

  @override
  String get examSet => 'تحديد موعد الامتحان';

  @override
  String get examDate => 'موعد الامتحان';

  @override
  String get examToday => 'الامتحان اليوم. بالتوفيق!';

  @override
  String examInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الامتحان بعد $count يوم',
      many: 'الامتحان بعد $count يوماً',
      few: 'الامتحان بعد $count أيام',
      two: 'الامتحان بعد يومين',
      one: 'الامتحان غداً',
    );
    return '$_temp0';
  }

  @override
  String examNewPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعلّم $count بطاقة جديدة يومياً',
      many: 'تعلّم $count بطاقة جديدة يومياً',
      few: 'تعلّم $count بطاقات جديدة يومياً',
      two: 'تعلّم بطاقتين جديدتين يومياً',
      one: 'تعلّم بطاقة جديدة يومياً',
    );
    return '$_temp0';
  }

  @override
  String get examAllLearnt => 'تعلّمت كل البطاقات، استمر بالمراجعة';

  @override
  String examRaiseLimit(int count) {
    return 'اعرض $count بطاقة جديدة يومياً';
  }

  @override
  String get backupDriveHint =>
      'لحفظ نسخة على الإنترنت، اختر Google Drive (أو أي تطبيق تخزين سحابي) في شاشة الحفظ التي ستفتح بعدها.';

  @override
  String get flashShareDeck => 'مشاركة المجموعة مع صديق';

  @override
  String get flashReorderHint => 'اضغط على المقبض واسحب البطاقة لتغيير مكانها.';

  @override
  String get flashDragHandle => 'اسحب للتحريك';

  @override
  String get reportTitle => 'التقرير الشهري';

  @override
  String get reportFocus => 'وقت التركيز';

  @override
  String reportSessions(int count) {
    return '$count جلسة';
  }

  @override
  String reportBestDay(String day, String time) {
    return 'أفضل يوم: $day ($time)';
  }

  @override
  String reportActiveDays(int count) {
    return '$count يوم نشط';
  }

  @override
  String get reportCards => 'البطاقات المراجعة';

  @override
  String reportCardsKnown(String percent) {
    return '$percent تذكّرتها';
  }

  @override
  String get reportTasks => 'المهام المنجزة';

  @override
  String get reportHabits => 'تسجيلات العادات';

  @override
  String get reportEmpty => 'لا شيء مسجّل بهذا الشهر بعد.';

  @override
  String get reportSave => 'حفظ كـ PDF أو Word';

  @override
  String get reportPrevMonth => 'الشهر السابق';

  @override
  String get reportNextMonth => 'الشهر التالي';

  @override
  String get careTitle => 'العناية بهاتفك وبياناتك';

  @override
  String get storageTitle => 'التخزين';

  @override
  String get storageSubtitle => 'ما الذي يشغل المساحة وتنظيف الصور غير المستخدمة';

  @override
  String get storagePictures => 'الصور في الملاحظات';

  @override
  String get storageCardMedia => 'الصور والصوت في البطاقات';

  @override
  String get storageText => 'نصوص الملاحظات';

  @override
  String get storageFree => 'المتاح في هاتفك';

  @override
  String get storageLow =>
      'هاتفك شبه ممتلئ. حرّر بعض المساحة حتى تستمر النسخ الاحتياطية والتذكيرات.';

  @override
  String storageUnused(int count, String size) {
    return '$count صورة غير مستخدمة ($size)';
  }

  @override
  String get storageNoUnused => 'لا توجد صور غير مستخدمة. كل شيء مرتّب.';

  @override
  String get storageClean => 'حذف الصور غير المستخدمة';

  @override
  String storageCleaned(int count) {
    return 'تم حذف $count صورة';
  }

  @override
  String get storageHint =>
      'تُعتبر الصورة غير مستخدمة فقط إذا لم تعرضها أي ملاحظة، بما فيها ملاحظات سلة المحذوفات.';

  @override
  String get batteryTitle => 'اجعل التذكيرات تعمل دائماً';

  @override
  String get batterySubtitle => 'بعض الهواتف توقف التطبيقات بالخلفية. افحص هاتفك.';

  @override
  String get batteryStatusOk =>
      'توفير البطارية لا يقيّد التطبيق. يُفترض أن تصل التذكيرات والأصوات في وقتها.';

  @override
  String get batteryStatusLimited =>
      'قد يوقف توفير البطارية التطبيق بالخلفية، فتتأخر التذكيرات والأصوات أو لا تصل.';

  @override
  String get batteryOpen => 'فتح إعدادات البطارية';

  @override
  String get batteryOpenApp => 'فتح إعدادات التطبيق';

  @override
  String get batteryGeneric =>
      'في إعدادات البطارية اختر هذا التطبيق وفعّل «غير مقيّد» (أو «عدم التحسين»).';

  @override
  String get batteryXiaomi =>
      'Xiaomi / Redmi / POCO: افتح أيضاً الأمان › الأذونات › التشغيل التلقائي وفعّل التطبيق، واجعل موفّر البطارية «بدون قيود».';

  @override
  String get batteryOppo =>
      'Oppo / Realme / OnePlus: افتح البطارية › هذا التطبيق واسمح بالنشاط بالخلفية والتشغيل التلقائي، وثبّت التطبيق في قائمة التطبيقات الأخيرة.';

  @override
  String get batterySamsung =>
      'Samsung: البطارية › حدود الاستخدام بالخلفية: أزل التطبيق من «التطبيقات النائمة» و«النائمة بعمق».';

  @override
  String get batteryHuawei =>
      'Huawei / Honor: تشغيل التطبيقات › هذا التطبيق › إدارة يدوية، واسمح بالتشغيل التلقائي والثانوي والعمل بالخلفية.';

  @override
  String get batteryVivo =>
      'Vivo / iQOO: البطارية › استهلاك الطاقة بالخلفية › اسمح لهذا التطبيق، وفعّل التشغيل التلقائي من الأذونات.';

  @override
  String get whatsNewTitle => 'ما الجديد';

  @override
  String get whatsNewSubtitle => 'آخر التغييرات في أسطر قليلة';

  @override
  String get whatsNewDone => 'فهمت';

  @override
  String get whatsNewOrderTitle => 'رتّب البطاقات بالسحب';

  @override
  String get whatsNewOrderBody => 'في المجموعة اختر الترتيب › ترتيبي، ثم اضغط على المقبض واسحب.';

  @override
  String get whatsNewSpeechTitle => 'سماعة بجانب كل وجه للبطاقة';

  @override
  String get whatsNewSpeechBody =>
      'اضغط عليها لسماع الكلمة أو الترجمة. السرعة والتكرار والصوت في قائمة المراجعة، واللغة تُعرف من النص.';

  @override
  String get whatsNewReportTitle => 'التقرير الشهري';

  @override
  String get whatsNewReportBody =>
      'في الإحصاءات اضغط أيقونة التقرير لترى الشهر وتحفظه PDF أو Word.';

  @override
  String get whatsNewCareTitle => 'العناية بهاتفك وبياناتك';

  @override
  String get whatsNewCareBody =>
      'في الإعدادات صفحة للتخزين مع تنظيف الصور ودليل للبطارية حسب نوع هاتفك.';

  @override
  String get whatsNewSoundTitle => 'أصوات أهدأ';

  @override
  String get whatsNewSoundBody => 'أصوات الطبيعة أنعم وأخفض، وبطاقات الصور أجمل.';

  @override
  String autoBackupCheckOk(String date) {
    return 'فُحصت $date: آخر نسخة احتياطية تُفتح بشكل سليم.';
  }

  @override
  String autoBackupCheckFixed(String date) {
    return 'فُحصت $date: وُجدت نسخة تالفة واستُبدلت بنسخة جديدة.';
  }

  @override
  String autoBackupCheckFailed(String date) {
    return 'فُحصت $date: تعذّر فتح آخر نسخة. احفظ ملف نسخة احتياطية بنفسك من الإعدادات.';
  }

  @override
  String smartReviewTimeTitle(String time) {
    return 'عادةً تدرس قرابة $time';
  }

  @override
  String get smartReviewTimeUse => 'استخدمه';

  @override
  String get widgetNewNote => 'ملاحظة جديدة';

  @override
  String get noteConnections => 'الوسوم والروابط والمهام';

  @override
  String get navCards => 'البطاقات';

  @override
  String get studyAnswerWay => 'طريقة الإجابة';

  @override
  String get studyMorePractice => 'تدريب إضافي';

  @override
  String get studySessionSettings => 'إعدادات الجلسة';

  @override
  String get focusAdjustTitle => 'جلستك';

  @override
  String get focusPresetsTitle => 'جاهزة';

  @override
  String get focusPresetStudy => 'مذاكرة';

  @override
  String get focusPresetDeep => 'عمل عميق';

  @override
  String get focusPresetQuick => 'جولة سريعة';

  @override
  String get focusPresetReading => 'قراءة';

  @override
  String get focusPresetWorkout => 'جولات رياضة';

  @override
  String get focusAdjustMinutes => 'مدة التركيز';

  @override
  String get focusAdjustBreak => 'مدة الاستراحة';

  @override
  String get focusAdjustRounds => 'عدد الجولات';

  @override
  String get focusRoundsOpen => 'بلا حد';

  @override
  String focusMinutesShort(String n) {
    return '$n د';
  }

  @override
  String get focusTapToAdjust => 'اضغط لتغيير الوقت';

  @override
  String get flashArrangeDecks => 'ترتيب المجموعات';

  @override
  String speechVoiceNumber(String n) {
    return 'الصوت $n';
  }

  @override
  String focusFlowBreakOffer(String m) {
    return 'تركيز رائع. استراحة $m د؟';
  }

  @override
  String get focusFlowBreakStart => 'ابدأ الاستراحة';

  @override
  String get focusCalmPacing => 'وتيرة هادئة';

  @override
  String get focusCalmPacingHint => 'دقائق كاملة والحلقة فقط، دون ثوانٍ متسارعة';

  @override
  String get focusImmersive => 'الوضع الغامر';

  @override
  String notesMovedToNotebook(String name) {
    return 'نُقلت إلى $name';
  }

  @override
  String get notesDragHint => 'اضغط مطولًا على ملاحظة واسحبها إلى دفتر';

  @override
  String get wordsTitle => 'تسمية الكلمات';

  @override
  String get wordsSubtitle => 'استخدم كلمتك الخاصة لأي نص في التطبيق';

  @override
  String get wordsHint =>
      'اضغط على أي نص لتغييره. كلماتك تخص هذه اللغة فقط وتُحفظ في النسخ الاحتياطية.';

  @override
  String get wordsSearch => 'ابحث في النصوص';

  @override
  String get wordsChangedOnly => 'المعدّلة فقط';

  @override
  String wordsOriginal(String text) {
    return 'الأصل: $text';
  }

  @override
  String get wordsReset => 'استخدم الأصل';

  @override
  String get wordsResetAll => 'إعادة كل الكلمات';

  @override
  String get wordsResetAllConfirm => 'سترجع كل نصوص هذه اللغة إلى الأصل.';

  @override
  String get wordsNone => 'لا يوجد نص';

  @override
  String get settingsLanguageSearch => 'ابحث عن لغة';

  @override
  String get settingsLanguageNoMatch => 'لا توجد لغة مطابقة';

  @override
  String get soundsMyMusic => 'ملفك الصوتي';

  @override
  String get soundsMusicHint => 'شغّل ملفًا صوتيًا من هاتفك. لا يُنسخ أو يُرفع أي شيء.';

  @override
  String get soundsChooseMusic => 'اختر ملفًا صوتيًا';

  @override
  String get soundsRemoveMusic => 'إزالة الملف الصوتي';

  @override
  String get wordPacksTitle => 'تعلّم اللغات';

  @override
  String get wordPacksHint =>
      'قوائم كلمات حسب الموضوع. نزّل اللغة التي تريدها فقط، ثم عدّل البطاقات أو احذفها بحرية.';

  @override
  String get wordPacksFailed => 'تعذّر التنزيل. تحقّق من الاتصال.';

  @override
  String get wordPacksEmpty => 'ما زالت كلمات هذه اللغة قيد التحضير.';

  @override
  String get flashViewTable => 'جدول';

  @override
  String get flashViewCards => 'بطاقات';

  @override
  String get flashSort => 'ترتيب';

  @override
  String get flashSortNewest => 'الأحدث أولاً';

  @override
  String get flashSortAlpha => 'أبجدياً';

  @override
  String get flashSortDue => 'المستحقة أولاً';

  @override
  String get flashSortHard => 'الأصعب أولاً';

  @override
  String get flashStudyNow => 'ادرس';

  @override
  String get flashSortManual => 'ترتيبي (بالسحب)';

  @override
  String get flashReorderNeedsAll => 'امسح البحث والفلاتر لتتمكن من سحب البطاقات.';

  @override
  String get flashDeckActions => 'خيارات المجموعة';

  @override
  String get starterBrowse => 'مجموعات جاهزة';

  @override
  String get starterBrowseHint => 'أضف واحدة بلمسة وابدأ التعلّم';

  @override
  String get dashOpenDecks => 'افتح بطاقاتك';

  @override
  String get flashGamesTitle => 'ألعاب';

  @override
  String get gameMatchTitle => 'وصّل الأزواج';

  @override
  String get gameDrillTitle => 'تدريب سريع';

  @override
  String get gameMatchHint => 'اضغط على كلمة ثم على معناها.';

  @override
  String get gameNeedCards => 'أضف 4 بطاقات على الأقل للعب هذه اللعبة.';

  @override
  String get gamePlayAgain => 'العب مجددًا';

  @override
  String get gameTypeTitle => 'اكتب الجواب';

  @override
  String get gameTypeUnsupported =>
      'يصعب كتابة هذه البطاقات (كانجي أو كانا). جرّب «وصّل الأزواج» أو «تدريب سريع».';

  @override
  String gameBest(int percent) {
    return 'الأفضل: $percent%';
  }

  @override
  String get gameDailyTitle => 'الجولة اليومية';

  @override
  String get gameDailyHint => '10 من أصعب بطاقاتك من كل رزمة.';

  @override
  String get gameBlitzTitle => 'تحدي الوقت';

  @override
  String get gameLevelBronze => 'برونزي';

  @override
  String get gameLevelSilver => 'فضي';

  @override
  String get gameLevelGold => 'ذهبي';

  @override
  String get gameSentenceTitle => 'أكمل الجملة';

  @override
  String get gameNeedSentences =>
      'أضف 4 بطاقات على الأقل يحتوي مثالها على الكلمة لتلعب هذه اللعبة.';

  @override
  String get gameStatsTitle => 'ألعاب';

  @override
  String gameRoundsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جولات',
      one: 'جولة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get faqGamesQ => 'ما الألعاب؟';

  @override
  String get faqGamesA =>
      'ست ألعاب تدرّبك على الرزمة دون أن تمس جدول مراجعتك. الجولة اليومية تجمع أصعب البطاقات من كل الرزم. الميداليات تعرض أفضل نتيجة: برونزية 60%، فضية 80%، ذهبية 95%.';

  @override
  String get inviteFriendTitle => 'ادعُ صديقاً';

  @override
  String gameShareChallenge(int right, int total, String game) {
    return 'حصلت على $right من $total في \"$game\". هل تستطيع التغلب عليّ؟';
  }

  @override
  String get notifDailyRoundTitle => 'الجولة اليومية جاهزة';

  @override
  String get notifDailyRoundBody => 'لعبة قصيرة تُبقي كلماتك طازجة.';

  @override
  String get settingsDailyRoundReminder => 'تذكير الجولة اليومية';

  @override
  String get settingsDailyRoundReminderHint =>
      'مرة في اليوم، فقط عند توفر 4 بطاقات صالحة للعب. مُطفأ افتراضياً.';

  @override
  String get packTopicHome => 'المنزل';

  @override
  String get packTopicLife => 'الحياة';

  @override
  String get packTopicStudy => 'الدراسة';

  @override
  String get packTopicWorld => 'العالم';

  @override
  String get packTopicStudyWork => 'الدراسة والعمل';

  @override
  String get packTopicDailyLife => 'الحياة اليومية';

  @override
  String get packTopicBasics => 'الأساسيات';

  @override
  String get packTopicAdvanced => 'مواضيع متقدمة';

  @override
  String get packTopicTravel => 'السفر';

  @override
  String get packTopicWork => 'العمل';

  @override
  String get packTopicHealth => 'الصحة';

  @override
  String get packTopicCareerTravel => 'المهنة والسفر';

  @override
  String get packTopicSocietyTech => 'المجتمع والتقنية';

  @override
  String get packTopicFoodDrink => 'الطعام والشراب';

  @override
  String get notifBriefTitle => 'يومك';

  @override
  String notifBriefTasks(int count) {
    return 'مهام اليوم: $count';
  }

  @override
  String notifBriefCards(int count) {
    return 'بطاقات للمراجعة: $count';
  }

  @override
  String notifBriefPrayer(String name, String time) {
    return 'الصلاة القادمة: $name $time';
  }

  @override
  String get settingsMorningBrief => 'ملخص الصباح';

  @override
  String get settingsMorningBriefHint =>
      'مهام اليوم والبطاقات المستحقة والصلاة القادمة في تنبيه واحد';

  @override
  String get settingsMorningBriefTime => 'وقت الملخص';

  @override
  String get reviewTrickyWord => 'كلمة متعثرة';

  @override
  String get reviewCalmVisuals => 'الراحة البصرية';

  @override
  String get reviewTravelMode => 'وضع السفر';

  @override
  String get engagePromptTitle => 'هل يفيدك Deep Focus؟';

  @override
  String get engagePromptBody =>
      'إن كان يساعدك في دراستك، فتقييم سريع أو مشاركته مع صديق يعني لنا الكثير.';

  @override
  String get engageRate => 'قيّم التطبيق';

  @override
  String get engageDone => 'لا تسألني مرة أخرى';

  @override
  String engageShareAchievement(int minutes) {
    return 'أنهيت للتو جلسة تركيز لمدة $minutes دقيقة بدون تشتيت على تطبيق Deep Focus 🎯\nمؤقت دراسة وبطاقات ذكية تعمل بدون إنترنت:';
  }

  @override
  String get engageShareGeneral =>
      'أذاكر وأنظّم وقتي على تطبيق Deep Focus — مؤقت بومودورو، بطاقات ذكية، ومهام في مكان واحد وبدون إنترنت 📚✨\nجرّبه مجاناً من هنا:';

  @override
  String engageShareStreak(int days) {
    return 'حافظت على سلسلة مذاكرة متواصلة لمدة $days أيام على Deep Focus 📚✨\nابدأ رحلة تركيزك مجاناً:';
  }

  @override
  String get engageShareNotes =>
      'أشاركك هذا الملخص من دراستي عبر تطبيق Deep Focus 📖💡\nحمّل التطبيق مجاناً وذاكر بذكاء بدون إنترنت:';

  @override
  String get engageShareChallenge =>
      'تحدّي مذاكرة اليوم: كم دقيقة تركيز تقدر تنجز؟ ⏱️🚀\nأنا أستخدم تطبيق Deep Focus المجاني للمؤقت والبطاقات الذكية، جرّبه الآن:';

  @override
  String engageShareBadge(String badge) {
    return 'حصلت على شارة «$badge» في Deep Focus 🏅\nابدأ رحلة تركيزك مجاناً:';
  }

  @override
  String engageStreakTitle(int days) {
    return 'سلسلة مذاكرة $days أيام!';
  }

  @override
  String get engageBadgeFocus => '5 ساعات تركيز';

  @override
  String get engageBadgeCards => 'مراجعة 100 بطاقة';

  @override
  String get engageInviteStudy => 'ادعُ صديقاً للمذاكرة معك';

  @override
  String engageShareWeekly(String time) {
    return 'ذاكرت هذا الأسبوع $time بتركيز على Deep Focus 📚✨\nابنِ عادة التركيز مجاناً:';
  }

  @override
  String get flashSubtitle => 'نظّم بطاقاتك وتعلّم بذكاء';

  @override
  String get tasksAddNewButton => 'إضافة مهمة جديدة';

  @override
  String get focusReset => 'إعادة تعيين';

  @override
  String backupLast(String when) {
    return 'آخر نسخة احتياطية: $when';
  }

  @override
  String get backupTitle => 'احفظ نسخة من بياناتي';

  @override
  String get backupDesc => 'نسخة من كل شيء. كلمة المرور اختيارية.';

  @override
  String backupPasswordOptionalHint(int count) {
    return 'اختياري. اتركها فارغة بدون كلمة مرور، أو استخدم $count أحرف على الأقل. لا يمكن استرجاع كلمة مرور مفقودة.';
  }

  @override
  String get engageShareTasks =>
      'أنظّم يومي مع Deep Focus — مهام ومؤقت تركيز هادئ في تطبيق واحد بسيط ✅\nجرّبه مجاناً من هنا:';

  @override
  String get engageShareGoals =>
      'أعمل نحو أهدافي مع Deep Focus — خطوات صغيرة أتابعها بهدوء 🎯\nجرّبه مجاناً من هنا:';

  @override
  String get engageShareSounds =>
      'أركّز مع أصوات الطبيعة الهادئة على Deep Focus — مطر وأمواج وطيور الغابة 🌿\nجرّبه مجاناً من هنا:';

  @override
  String get pairTitle => 'زوج اللغات';

  @override
  String get pairLearn => 'أتعلّم';

  @override
  String get pairMine => 'لغتي';

  @override
  String get pairSwap => 'تبديل اللغتين';

  @override
  String get sectionsMyWords => 'كلماتي';

  @override
  String get sectionsBrowse => 'الأقسام';

  @override
  String get sectionsAll => 'كل الكلمات';

  @override
  String get sectionsAsCards => 'عرض كبطاقات';

  @override
  String get sectionsAsList => 'عرض كقائمة';

  @override
  String get sectionsNew => 'قسم جديد';

  @override
  String get sectionsName => 'اسم القسم';

  @override
  String get sectionsHidden => 'الأقسام المخفية';

  @override
  String get sectionsHide => 'إخفاء';

  @override
  String get sectionsRename => 'إعادة تسمية';

  @override
  String get sectionsMerge => 'دمج في…';

  @override
  String get sectionsMove => 'نقل إلى قسم';

  @override
  String get sectionsStudyThis => 'ادرس هذا القسم';

  @override
  String get sectionsStudyAll => 'ادرس الكل';

  @override
  String get sectionsEmpty => 'لا شيء هنا بعد';

  @override
  String get sectionsShowStats => 'إظهار الإحصاءات في الأعلى';

  @override
  String get moduleReading => 'التدريب على القراءة';

  @override
  String get readingEmpty => 'الصق نصًا أو استورد ملفًا لتتدرّب على القراءة والاستماع.';

  @override
  String get readingAddText => 'إضافة نص';

  @override
  String get readingPasteHint => 'الصق نصك أو اكتبه هنا';

  @override
  String get readingCleanText => 'تنظيف النص';

  @override
  String get readingTitleHint => 'العنوان (اختياري)';

  @override
  String get readingImportFile => 'استيراد ملف';

  @override
  String readingFormats(String formats) {
    return 'الملفات المدعومة: $formats';
  }

  @override
  String get readingSaveRead => 'حفظ وقراءة';

  @override
  String get readingDeleteText => 'حذف هذا النص؟';

  @override
  String get readingProblemEncrypted => 'هذا الملف محمي، لذا لا يمكن قراءته.';

  @override
  String get readingProblemTooLarge => 'حجم هذا الملف كبير جدًا (الحد 40 ميغابايت).';

  @override
  String get readingTruncated => 'كان النص طويلًا جدًا فتم الاحتفاظ بالجزء الأول فقط.';

  @override
  String get readingModeWord => 'كلمة';

  @override
  String get readingModePhrase => 'عبارة';

  @override
  String get readingModeSentence => 'جملة';

  @override
  String get readingModeParagraph => 'فقرة';

  @override
  String readingTimeLeft(String time) {
    return 'متبقي $time';
  }

  @override
  String get readingPracticeTitle => 'تدريب';

  @override
  String get readingRamp => 'تسريع تدريجي';

  @override
  String get readingBookmarks => 'الإشارات المرجعية';

  @override
  String get readingChapters => 'الفصول';

  @override
  String get readingAutoScroll => 'تتبّع القراءة';

  @override
  String get readingFocusDim => 'تخفيف بقية النص';

  @override
  String get readingStyleTitle => 'نمط النص';

  @override
  String get readingFont => 'الخط';

  @override
  String get readingAuto => 'تلقائي';

  @override
  String get readingFontSerif => 'بسيط بحواف';

  @override
  String get readingFontSans => 'بدون حواف';

  @override
  String get readingSize => 'الحجم';

  @override
  String get readingWeight => 'السُّمك';

  @override
  String get readingLineSpacing => 'تباعد الأسطر';

  @override
  String get readingLetterSpacing => 'تباعد الحروف';

  @override
  String get readingWordSpacing => 'تباعد الكلمات';

  @override
  String get readingMargins => 'الهوامش الجانبية';

  @override
  String get readingAlign => 'المحاذاة';

  @override
  String get readingAlignCenter => 'وسط';

  @override
  String get readingAlignJustify => 'ضبط';

  @override
  String get readingPageColor => 'لون الصفحة';

  @override
  String get readingTextColor => 'لون النص';

  @override
  String get readingHighlight => 'التظليل';

  @override
  String get readingCustomTint => 'درجة فاتحة مخصصة';

  @override
  String get readingContrastWarn => 'سيصعب قراءة هذا اللون على هذه الصفحة.';

  @override
  String get readingDuck => 'خفض أصوات الطبيعة أثناء النطق';

  @override
  String get readingSlowListen => 'استماع ببطء';

  @override
  String get readingSaveCard => 'حفظ كبطاقة';

  @override
  String get sectionsPhrases => 'العبارات';

  @override
  String get sectionsReorder => 'ترتيب الأقسام';

  @override
  String get listenSpeakTarget => 'اللغة التي أتعلمها';

  @override
  String get listenSpeakNative => 'لغتي';

  @override
  String get listenSpeakBoth => 'اللغتان معاً';

  @override
  String get focusBackground => 'الخلفية';

  @override
  String get focusBgColors => 'ألوان سادة';

  @override
  String get focusBgDefault => 'الصورة الافتراضية';

  @override
  String get faqReadingQ => 'كيف أقرأ نصوصي الخاصة؟';

  @override
  String get faqReadingA =>
      'افتح التدريب على القراءة وأضف نصاً أو ملفاً واقرأه بطريقتك. المس جملة لتسمعها وتحفظها كبطاقة. ويمكن تشغيل أصوات طبيعة هادئة أثناء القراءة.';
}
