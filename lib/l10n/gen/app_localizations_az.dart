// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Azerbaijani (`az`).
class AppLocalizationsAz extends AppLocalizations {
  AppLocalizationsAz([String locale = 'az']) : super(locale);

  @override
  String get appName => 'Deep Focus';

  @override
  String get navHome => 'Əsas';

  @override
  String get navTasks => 'Tapşırıqlar';

  @override
  String get navFocus => 'Fokus';

  @override
  String get navSpaces => 'Məkanlar';

  @override
  String get moduleProjects => 'Layihələr';

  @override
  String get moduleNotes => 'Qeydlər';

  @override
  String get moduleFlashcards => 'Kartlar';

  @override
  String get moduleGoals => 'Məqsədlər';

  @override
  String get moduleHabits => 'Vərdişlər';

  @override
  String get moduleAnalytics => 'Analitika';

  @override
  String get moduleSearch => 'Axtarış';

  @override
  String get moduleAssistant => 'Köməkçi';

  @override
  String get moduleSettings => 'Ayarlar';

  @override
  String get moduleTrash => 'Səbət';

  @override
  String get actionSave => 'Yadda saxla';

  @override
  String get actionCancel => 'Ləğv et';

  @override
  String get actionDelete => 'Sil';

  @override
  String get actionEdit => 'Redaktə et';

  @override
  String get actionDone => 'Hazır';

  @override
  String get actionAdd => 'Əlavə et';

  @override
  String get actionCreate => 'Yarat';

  @override
  String get actionClose => 'Bağla';

  @override
  String get actionBack => 'Geri';

  @override
  String get actionUndo => 'Geri qaytar';

  @override
  String get actionRestore => 'Bərpa et';

  @override
  String get actionRetry => 'Yenidən cəhd et';

  @override
  String get actionContinue => 'Davam et';

  @override
  String get actionSkip => 'Ötür';

  @override
  String get actionArchive => 'Arxivləşdir';

  @override
  String get actionUnarchive => 'Arxivdən çıxar';

  @override
  String get actionPin => 'Sabitlə';

  @override
  String get actionUnpin => 'Sabitləməni ləğv et';

  @override
  String get actionMore => 'Daha çox seçim';

  @override
  String get actionClear => 'Təmizlə';

  @override
  String get actionSearch => 'Axtar';

  @override
  String get actionSort => 'Sırala';

  @override
  String get actionShare => 'Paylaş';

  @override
  String get actionImport => 'İdxal et';

  @override
  String get actionExport => 'İxrac et';

  @override
  String get actionPause => 'Fasilə';

  @override
  String get actionResume => 'Davam et';

  @override
  String get actionStart => 'Başla';

  @override
  String get actionStop => 'Dayandır';

  @override
  String get actionComplete => 'Tamamla';

  @override
  String get actionDeleteForever => 'Həmişəlik sil';

  @override
  String get actionEmptyTrash => 'Səbəti boşalt';

  @override
  String get actionUnlink => 'Əlaqəni kəs';

  @override
  String get actionCustomize => 'Fərdiləşdir';

  @override
  String get actionPreview => 'Önizləmə';

  @override
  String get actionLog => 'İrəliləyişi qeyd et';

  @override
  String get stateLoading => 'Yüklənir…';

  @override
  String get stateSaving => 'Yadda saxlanılır…';

  @override
  String get stateSaved => 'Yadda saxlanıldı';

  @override
  String get stateUnsaved => 'Yadda saxlanmamış dəyişikliklər';

  @override
  String get errorGenericTitle => 'Xəta baş verdi';

  @override
  String get errorGenericMessage => 'Məlumatlarınız təhlükəsizdir. Yenidən cəhd edin.';

  @override
  String get errorLoadFailed => 'Bu məzmunu yükləmək mümkün olmadı.';

  @override
  String get errorSaveFailed => 'Yadda saxlamaq mümkün olmadı. Dəyişiklikləriniz hələ buradadır.';

  @override
  String get validationRequired => 'Bu sahə məcburidir';

  @override
  String get validationTitleRequired => 'Başlıq daxil edin';

  @override
  String get validationNameRequired => 'Ad daxil edin';

  @override
  String get validationTooLong => 'Bu çox uzundur';

  @override
  String get validationEndBeforeStart => 'Son başlanğıcdan sonra olmalıdır';

  @override
  String get validationStartAfterDue => 'Başlama tarixi son tarixdən əvvəl olmalıdır';

  @override
  String get validationPositiveNumber => 'Sıfırdan böyük ədəd daxil edin';

  @override
  String get validationDependencyCycle => 'Bu dairəvi asılılıq yaradardı';

  @override
  String get validationInvalidRepeat => 'Bu təkrar qaydası etibarlı deyil';

  @override
  String get deletedItem => 'Səbətə köçürüldü';

  @override
  String get untitled => 'Başlıqsız';

  @override
  String get noProject => 'Layihə yoxdur';

  @override
  String get greetingMorning => 'Sabahınız xeyir';

  @override
  String get greetingAfternoon => 'Günortanız xeyir';

  @override
  String get greetingEvening => 'Axşamınız xeyir';

  @override
  String get dashFocusToday => 'Bugünkü fokus';

  @override
  String dashFocusOfTarget(String done, String target) {
    return '$done / $target';
  }

  @override
  String get dashStartFocus => 'Fokusa başla';

  @override
  String get dashFocusRunning => 'Sessiya davam edir';

  @override
  String get dashTodayTasks => 'Bu gün bitir';

  @override
  String get dashAgenda => 'Gündəlik';

  @override
  String get dashHabits => 'Bugünkü vərdişlər';

  @override
  String get dashGoals => 'Məqsədlər';

  @override
  String get dashReview => 'Təkrar';

  @override
  String get dashRecentNotes => 'Son qeydlər';

  @override
  String get dashInsight => 'Təklif';

  @override
  String get dashSeeAll => 'Hamısına bax';

  @override
  String dashCardsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Təkrar üçün $count kart',
      one: 'Təkrar üçün 1 kart',
      zero: 'Təkrar üçün kart yoxdur',
    );
    return '$_temp0';
  }

  @override
  String get dashReviewNow => 'İndi təkrarla';

  @override
  String get dashCustomizeTitle => 'Əsas ekran bölmələri';

  @override
  String get dashCustomizeHint => 'Əsas ekranda nəyin göstəriləcəyini seçin.';

  @override
  String get dashSectionFocus => 'Fokus';

  @override
  String get dashSectionToday => 'Bu gün bitən tapşırıqlar';

  @override
  String get dashSectionAgenda => 'Gündəlik';

  @override
  String get dashSectionHabits => 'Vərdişlər';

  @override
  String get dashSectionGoals => 'Məqsədlər';

  @override
  String get dashSectionReview => 'Kartların təkrarı';

  @override
  String get dashSectionNotes => 'Son qeydlər';

  @override
  String get dashSectionInsight => 'Təkliflər';

  @override
  String get quickAddTask => 'Yeni tapşırıq';

  @override
  String get quickAddNote => 'Yeni qeyd';

  @override
  String get quickAddEvent => 'Yeni tədbir';

  @override
  String get quickStartFocus => 'Fokus';

  @override
  String insightOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gecikmiş tapşırığınız var. Ən vacibindən başlayın.',
      one: '1 gecikmiş tapşırığınız var. Onu yenidən planlaşdırın və ya əvvəlcə bitirin.',
    );
    return '$_temp0';
  }

  @override
  String insightFocusGap(int minutes) {
    return 'Gündəlik fokus məqsədinizə $minutes dəqiqə qalıb.';
  }

  @override
  String get insightCardsDue => 'Kartları indi, hələ təzə ikən təkrarlayın.';

  @override
  String get insightAllClear =>
      'Hər şey qaydasındadır. Sabahı planlaşdırın və ya şüurlu fasilə verin.';

  @override
  String insightHabitStreak(String habit) {
    return 'Seriyanı qoruyun: $habit bu gün hələ edilməyib.';
  }

  @override
  String get focusTitle => 'Fokus';

  @override
  String get focusModePomodoro => 'Pomodoro';

  @override
  String get focusModeCountdown => 'Taymer';

  @override
  String get focusModeCountUp => 'Saniyəölçən';

  @override
  String get focusModeOpen => 'Sərbəst';

  @override
  String get focusPhaseWork => 'Fokus';

  @override
  String get focusPhaseShortBreak => 'Qısa fasilə';

  @override
  String get focusPhaseLongBreak => 'Uzun fasilə';

  @override
  String get focusReady => 'Hazır olduğunuzda';

  @override
  String get focusPaused => 'Fasilədə';

  @override
  String get focusRunning => 'Fokusda';

  @override
  String get focusDuration => 'Müddət';

  @override
  String get focusLinkTask => 'Tapşırıq əlaqələndir';

  @override
  String get focusLinkedTask => 'Üzərində işlənir';

  @override
  String get focusNoTask => 'Əlaqəli tapşırıq yoxdur';

  @override
  String focusCycle(int current, int total) {
    return 'Dövr $current / $total';
  }

  @override
  String get focusStartBreak => 'Fasiləyə başla';

  @override
  String get focusStartNext => 'Növbəti fokusa başla';

  @override
  String get focusSessionComplete => 'Sessiya tamamlandı';

  @override
  String get focusSessionStopped => 'Sessiya yadda saxlanıldı';

  @override
  String focusSessionSummary(String duration) {
    return '$duration fokuslandınız.';
  }

  @override
  String get focusAddNote => 'Bu sessiya haqqında qeyd əlavə edin';

  @override
  String get focusHistory => 'Tarixçə';

  @override
  String get focusNoHistory => 'Tamamlanmış sessiyalar burada görünəcək';

  @override
  String get focusOutcomeCompleted => 'Tamamlandı';

  @override
  String get focusOutcomeInterrupted => 'Erkən dayandırıldı';

  @override
  String get focusRecovered => 'Tətbiq bağlı olarkən sessiyanız davam etdi.';

  @override
  String get focusCompletedWhileAway => 'Tətbiq bağlı olarkən sessiya bitdi və yadda saxlanıldı.';

  @override
  String get focusNotificationsOff =>
      'Bildirişlər deaktivdir. Sessiya bitəndə xəbərdarlıq almayacaqsınız.';

  @override
  String get focusBatteryHint =>
      'Bəzi cihazlar tətbiqləri arxa planda dayandırır. Taymer dəqiq qalır, lakin xəbərdarlıqlar gecikə bilər. Etibarlı xəbərdarlıqlar üçün batareyanın məhdudiyyətsiz istifadəsinə icazə verin.';

  @override
  String get focusOpenSettings => 'Ayarları aç';

  @override
  String get focusStopConfirmTitle => 'Bu sessiya dayandırılsın?';

  @override
  String get focusStopConfirmMessage => 'İndiyədək olan fokus vaxtı yadda saxlanılacaq.';

  @override
  String get focusDiscard => 'İmtina et';

  @override
  String focusMinutesLabel(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes dəqiqə',
      one: '1 dəqiqə',
    );
    return '$_temp0';
  }

  @override
  String focusTimerSemantics(String phase, String time) {
    return '$phase, $time qalıb';
  }

  @override
  String focusTimerSemanticsElapsed(String phase, String time) {
    return '$phase, $time keçib';
  }

  @override
  String get focusDeleteSession => 'Sessiyanı sil';

  @override
  String get tasksTitle => 'Tapşırıqlar';

  @override
  String get tasksViewToday => 'Bu gün';

  @override
  String get tasksViewUpcoming => 'Qarşıdakılar';

  @override
  String get tasksViewAll => 'Hamısı';

  @override
  String get tasksViewOverdue => 'Gecikmiş';

  @override
  String get tasksViewCompleted => 'Tamamlanmış';

  @override
  String get tasksQuickAddHint => 'Tapşırıq əlavə edin…';

  @override
  String get tasksEmptyTitle => 'Hər şey hazırdır';

  @override
  String get tasksEmptyMessage => 'Gününüzü qurmağa başlamaq üçün tapşırıq əlavə edin.';

  @override
  String get tasksEmptyCompleted => 'Tamamlanmış tapşırıqlar burada görünəcək.';

  @override
  String get taskNew => 'Yeni tapşırıq';

  @override
  String get taskEdit => 'Tapşırığı redaktə et';

  @override
  String get taskTitleLabel => 'Başlıq';

  @override
  String get taskTitleHint => 'Nə edilməlidir?';

  @override
  String get taskDescriptionLabel => 'Təsvir';

  @override
  String get taskNotesLabel => 'Qeydlər';

  @override
  String get taskPriority => 'Prioritet';

  @override
  String get priorityNone => 'Yoxdur';

  @override
  String get priorityLow => 'Aşağı';

  @override
  String get priorityMedium => 'Orta';

  @override
  String get priorityHigh => 'Yüksək';

  @override
  String get priorityUrgent => 'Təcili';

  @override
  String get taskDueDate => 'Son tarix';

  @override
  String get taskStartDate => 'Başlama tarixi';

  @override
  String get taskReminder => 'Xatırlatma';

  @override
  String get taskRepeat => 'Təkrar';

  @override
  String get taskProject => 'Layihə';

  @override
  String get taskCategory => 'Kateqoriya';

  @override
  String get taskCategoryHint => 'məs. İş, Ev, Təhsil';

  @override
  String get taskEstimateMinutes => 'Təxmini vaxt (dəqiqə)';

  @override
  String get taskTracked => 'Ölçülmüş fokus';

  @override
  String get taskLabels => 'Etiketlər';

  @override
  String get taskAddLabel => 'Yeni etiket';

  @override
  String get taskChecklist => 'Yoxlama siyahısı';

  @override
  String get taskAddChecklistItem => 'Bənd əlavə et';

  @override
  String get taskSubtasks => 'Alt tapşırıqlar';

  @override
  String get taskAddSubtask => 'Alt tapşırıq əlavə et';

  @override
  String get taskDependencies => 'Bloklayan';

  @override
  String get taskAddDependency => 'Bloklayan tapşırıq əlavə et';

  @override
  String get taskLinkedNotes => 'Əlaqəli qeydlər';

  @override
  String get taskSetTime => 'Vaxtı təyin et';

  @override
  String get taskNoDate => 'Tarix yoxdur';

  @override
  String get taskCompleted => 'Tapşırıq tamamlandı';

  @override
  String get taskNextOccurrence => 'Növbəti təkrar yaradıldı';

  @override
  String taskSubtaskProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String taskOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün gecikib',
      one: '1 gün gecikib',
    );
    return '$_temp0';
  }

  @override
  String taskCheckboxSemantics(String title) {
    return '“$title” tamamlanmış kimi qeyd et';
  }

  @override
  String taskCheckboxSemanticsDone(String title) {
    return '“$title” tamamlanmamış kimi qeyd et';
  }

  @override
  String get sortSmart => 'Ağıllı';

  @override
  String get sortDueDate => 'Son tarix';

  @override
  String get sortPriority => 'Prioritet';

  @override
  String get sortCreated => 'Ən yenilər';

  @override
  String get sortTitle => 'Başlıq';

  @override
  String get filterAllProjects => 'Bütün layihələr';

  @override
  String get filterAnyPriority => 'İstənilən prioritet';

  @override
  String get filterTitle => 'Filtr və sıralama';

  @override
  String get dateToday => 'Bu gün';

  @override
  String get dateTomorrow => 'Sabah';

  @override
  String get dateYesterday => 'Dünən';

  @override
  String get repeatNever => 'Təkrarlanmır';

  @override
  String get repeatDaily => 'Hər gün';

  @override
  String get repeatWeekdays => 'Hər iş günü';

  @override
  String get repeatWeekly => 'Hər həftə';

  @override
  String get repeatMonthly => 'Hər ay';

  @override
  String get repeatYearly => 'Hər il';

  @override
  String get repeatCustom => 'Fərdi';

  @override
  String get repeatEvery => 'Təkrarla: hər';

  @override
  String get repeatOnDays => 'Günlərdə';

  @override
  String repeatUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'gün', one: 'gün');
    return '$_temp0';
  }

  @override
  String repeatUnitWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'həftə', one: 'həftə');
    return '$_temp0';
  }

  @override
  String repeatUnitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'ay', one: 'ay');
    return '$_temp0';
  }

  @override
  String repeatUnitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'il', one: 'il');
    return '$_temp0';
  }

  @override
  String repeatEndsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dəfədən',
      one: '1 dəfədən',
    );
    return '$_temp0 sonra bitir';
  }

  @override
  String get repeatEndsNever => 'Heç vaxt bitmir';

  @override
  String get reminderAtTime => 'Tədbir vaxtında';

  @override
  String reminderMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes dəqiqə əvvəl',
      one: '1 dəqiqə əvvəl',
    );
    return '$_temp0';
  }

  @override
  String reminderHoursBefore(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours saat əvvəl',
      one: '1 saat əvvəl',
    );
    return '$_temp0';
  }

  @override
  String get reminderDayBefore => '1 gün əvvəl';

  @override
  String get projectsTitle => 'Layihələr';

  @override
  String get projectsEmptyTitle => 'Hələ layihə yoxdur';

  @override
  String get projectsEmptyMessage =>
      'Əlaqəli tapşırıqları, qeydləri və fokus vaxtını qruplaşdırın.';

  @override
  String get projectNew => 'Yeni layihə';

  @override
  String get projectEdit => 'Layihəni redaktə et';

  @override
  String get projectName => 'Ad';

  @override
  String get projectDescription => 'Təsvir';

  @override
  String get projectGoal => 'Məqsəd';

  @override
  String get projectDeadline => 'Son müddət';

  @override
  String get projectColor => 'Rəng';

  @override
  String get projectIcon => 'İkona';

  @override
  String get projectProgress => 'İrəliləyiş';

  @override
  String projectTasksDone(int done, int total) {
    return '$done / $total tapşırıq hazırdır';
  }

  @override
  String get projectFocusTime => 'Fokus vaxtı';

  @override
  String get projectArchived => 'Arxivləşdirilmiş layihələr';

  @override
  String get projectShowArchived => 'Arxivləşdirilənləri göstər';

  @override
  String projectDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün qalıb',
      one: '1 gün qalıb',
      zero: 'Bu gün bitir',
    );
    return '$_temp0';
  }

  @override
  String get projectOverdue => 'Son müddət keçib';

  @override
  String get calendarTitle => 'Təqvim';

  @override
  String get calendarMonth => 'Ay';

  @override
  String get calendarWeek => 'Həftə';

  @override
  String get calendarDay => 'Gün';

  @override
  String get calendarToday => 'Bu gün';

  @override
  String get calendarPrevious => 'Əvvəlki';

  @override
  String get calendarNext => 'Növbəti';

  @override
  String get calendarNoEvents => 'Heç nə planlaşdırılmayıb';

  @override
  String get calendarAllDay => 'Bütün gün';

  @override
  String get eventNew => 'Yeni tədbir';

  @override
  String get eventEdit => 'Tədbiri redaktə et';

  @override
  String get eventTitleHint => 'Tədbirin başlığı';

  @override
  String get eventStarts => 'Başlayır';

  @override
  String get eventEnds => 'Bitir';

  @override
  String get eventKind => 'Növ';

  @override
  String get eventKindEvent => 'Tədbir';

  @override
  String get eventKindTimeBlock => 'Vaxt bloku';

  @override
  String get eventKindFocus => 'Fokus sessiyası';

  @override
  String get eventKindGoal => 'Şəxsi məqsəd';

  @override
  String get eventDescription => 'Təfərrüatlar';

  @override
  String eventConflict(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tədbirlə üst-üstə düşür',
      one: '1 tədbirlə üst-üstə düşür',
    );
    return '$_temp0';
  }

  @override
  String get eventConflictsToday => 'Bu gün cədvəl ziddiyyətləri var';

  @override
  String get calendarTaskDue => 'Tapşırığın son tarixi';

  @override
  String get calendarDragHint => 'Tədbiri yenidən planlaşdırmaq üçün uzun basıb sürüşdürün';

  @override
  String get calendarRescheduled => 'Tədbir köçürüldü';

  @override
  String get calendarScheduleTask => 'Vaxt bloku kimi planlaşdır';

  @override
  String get notesTitle => 'Qeydlər';

  @override
  String get notesViewAll => 'Hamısı';

  @override
  String get notesViewPinned => 'Sabitlənmiş';

  @override
  String get notesViewFavorites => 'Seçilmişlər';

  @override
  String get notesViewArchived => 'Arxivləşdirilmiş';

  @override
  String get notesTags => 'Etiketlər';

  @override
  String get notesNewNotebook => 'Yeni dəftər';

  @override
  String get notesNoNotebook => 'Dəftər yoxdur';

  @override
  String get notesEmptyTitle => 'Boş vərəq';

  @override
  String get notesEmptyMessage => 'Fikirləri, görüş qeydlərini və bilikləri yazın.';

  @override
  String get noteTitleHint => 'Başlıq';

  @override
  String get noteBodyHint => 'Yazmağa başlayın…';

  @override
  String get noteFavorite => 'Seçilmiş';

  @override
  String get noteUnfavorite => 'Seçilmişlərdən çıxar';

  @override
  String get noteMoveTo => 'Dəftərə köçür';

  @override
  String get noteBacklinks => 'Buradan keçid var';

  @override
  String get noteLinkedTasks => 'Əlaqəli tapşırıqlar';

  @override
  String get noteLinkTask => 'Tapşırıq əlaqələndir';

  @override
  String get noteLinkProject => 'Layihə';

  @override
  String get noteFormatHeading => 'Başlıq';

  @override
  String get noteFormatBold => 'Qalın';

  @override
  String get noteFormatItalic => 'Kursiv';

  @override
  String get noteFormatList => 'Nişanlı siyahı';

  @override
  String get noteFormatChecklist => 'Yoxlama siyahısı';

  @override
  String get noteFormatLink => 'Keçid';

  @override
  String noteEdited(String time) {
    return 'Redaktə edilib: $time';
  }

  @override
  String noteWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count söz',
      one: '1 söz',
    );
    return '$_temp0';
  }

  @override
  String get flashTitle => 'Kartlar';

  @override
  String get flashEmptyTitle => 'İlk dəstənizi yaradın';

  @override
  String get flashEmptyMessage => 'Aralıqlı təkrar hər kartı tam unudacağınız ərəfədə göstərir.';

  @override
  String get deckNew => 'Yeni dəstə';

  @override
  String get deckEdit => 'Dəstəni redaktə et';

  @override
  String get deckName => 'Dəstənin adı';

  @override
  String get deckDescription => 'Təsvir';

  @override
  String get deckDailyNew => 'Gündə yeni kart';

  @override
  String get deckDailyReview => 'Gündəlik təkrar hədəfi';

  @override
  String deckCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kart',
      one: '1 kart',
      zero: 'Kart yoxdur',
    );
    return '$_temp0';
  }

  @override
  String get deckDue => 'Təkrar edilməli';

  @override
  String get deckNewCards => 'Yeni';

  @override
  String get deckMature => 'Mənimsənilmiş';

  @override
  String get deckStudy => 'Öyrən';

  @override
  String get deckNothingDue => 'Hazırda təkrarlanacaq heç nə yoxdur. Sonra qayıdın.';

  @override
  String get deckEmptyCards => 'Öyrənməyə başlamaq üçün kart əlavə edin.';

  @override
  String get cardNew => 'Yeni kart';

  @override
  String get cardEdit => 'Kartı redaktə et';

  @override
  String get cardFront => 'Ön tərəf';

  @override
  String get cardBack => 'Arxa tərəf';

  @override
  String get cardFrontHint => 'Sual və ya termin';

  @override
  String get cardBackHint => 'Cavab və ya tərif';

  @override
  String get cardTags => 'Etiketlər';

  @override
  String get cardAddAnother => 'Yadda saxla və daha birini əlavə et';

  @override
  String get reviewShowAnswer => 'Cavabı göstər';

  @override
  String get reviewAgain => 'Yenidən';

  @override
  String get reviewHard => 'Çətin';

  @override
  String get reviewGood => 'Yaxşı';

  @override
  String get reviewEasy => 'Asan';

  @override
  String reviewProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get reviewFinishedTitle => 'Sessiya tamamlandı';

  @override
  String reviewFinishedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kartı təkrarladınız.',
      one: '1 kartı təkrarladınız.',
    );
    return '$_temp0';
  }

  @override
  String get reviewTapToFlip => 'Cavabı görmək üçün toxunun';

  @override
  String get importCardsTitle => 'Kartları idxal et';

  @override
  String get importCardsHint =>
      'Hər sətirdə bir kart yapışdırın (ön və arxa tərəf tab və ya nöqtəli vergüllə ayrılır) və ya fayl seçin: Excel (.xlsx), CSV, Anki dəstəsi (.apkg) və ya ixrac edilmiş dəstə.';

  @override
  String importCardsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kart idxal edildi',
      one: '1 kart idxal edildi',
      zero: 'Heç bir kart idxal edilmədi',
    );
    return '$_temp0';
  }

  @override
  String get importFailed => 'Bu məzmunu idxal etmək mümkün olmadı.';

  @override
  String get exportCopied => 'Dəstə ixrac edildi';

  @override
  String intervalMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dəq',
      one: '1 dəq',
    );
    return '$_temp0';
  }

  @override
  String intervalDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String get goalsTitle => 'Məqsədlər';

  @override
  String get goalsEmptyTitle => 'Bir şeyə can atın';

  @override
  String get goalsEmptyMessage =>
      'Gündəlik, həftəlik, aylıq və ya uzunmüddətli məqsədlər qoyun və real irəliləyişi izləyin.';

  @override
  String get goalNew => 'Yeni məqsəd';

  @override
  String get goalEdit => 'Məqsədi redaktə et';

  @override
  String get goalTitleHint => 'Nəyə nail olmaq istəyirsiniz?';

  @override
  String get goalPeriod => 'Dövr';

  @override
  String get goalPeriodDaily => 'Gündəlik';

  @override
  String get goalPeriodWeekly => 'Həftəlik';

  @override
  String get goalPeriodMonthly => 'Aylıq';

  @override
  String get goalPeriodLongTerm => 'Uzunmüddətli';

  @override
  String get goalTarget => 'Hədəf';

  @override
  String get goalUnit => 'Vahid';

  @override
  String get goalUnitHint => 'məs. səhifə, km, saat';

  @override
  String get goalStatusActive => 'Aktiv';

  @override
  String get goalStatusPaused => 'Fasilədə';

  @override
  String get goalStatusAchieved => 'Nail olunub';

  @override
  String get goalPause => 'Məqsədi dayandır';

  @override
  String get goalResume => 'Məqsədi davam etdir';

  @override
  String get goalMarkAchieved => 'Nail olunmuş kimi qeyd et';

  @override
  String goalProgressOf(String current, String target) {
    return '$current / $target';
  }

  @override
  String get goalLogAmount => 'Miqdar';

  @override
  String get goalLogNote => 'Qeyd (istəyə görə)';

  @override
  String get goalHistory => 'Tarixçə';

  @override
  String get goalNoHistory => 'Qeydə alınmış irəliləyiş burada görünəcək';

  @override
  String get goalLinkedTasks => 'Əlaqəli tapşırıqlar';

  @override
  String get goalLinkedTasksHint =>
      'Tamamlanmış hər əlaqəli tapşırıq bu məqsəd üçün 1 kimi sayılır.';

  @override
  String get goalThisPeriod => 'Bu dövr';

  @override
  String get habitsTitle => 'Vərdişlər';

  @override
  String get habitsEmptyTitle => 'Hər gün kiçik addımlar';

  @override
  String get habitsEmptyMessage => 'Vərdiş yaradın və onu etdikdə qeyd edin.';

  @override
  String get habitNew => 'Yeni vərdiş';

  @override
  String get habitEdit => 'Vərdişi redaktə et';

  @override
  String get habitNameHint => 'məs. 20 səhifə oxu';

  @override
  String get habitDays => 'Cədvəl';

  @override
  String get habitEveryDay => 'Hər gün';

  @override
  String get habitTargetPerDay => 'Gündə neçə dəfə';

  @override
  String get habitReminder => 'Gündəlik xatırlatma';

  @override
  String habitStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günlük seriya',
      one: '1 günlük seriya',
      zero: 'Seriya yoxdur',
    );
    return '$_temp0';
  }

  @override
  String get habitBestStreak => 'Ən yaxşı seriya';

  @override
  String get habitCurrentStreak => 'Cari seriya';

  @override
  String get habitConsistency => 'Ardıcıllıq';

  @override
  String get habitLast90 => 'Son 90 gün';

  @override
  String get habitPaused => 'Fasilədə';

  @override
  String get habitPause => 'Vərdişi dayandır';

  @override
  String get habitResume => 'Vərdişi davam etdir';

  @override
  String get habitDoneToday => 'Bu gün edildi';

  @override
  String habitCountToday(int count, int target) {
    return 'Bu gün $count / $target';
  }

  @override
  String habitToggleSemantics(String name) {
    return '“$name” qeyd et';
  }

  @override
  String get habitNotScheduledToday => 'Bu gün planlaşdırılmayıb';

  @override
  String get analyticsTitle => 'Analitika';

  @override
  String get rangeWeek => '7 gün';

  @override
  String get rangeMonth => '30 gün';

  @override
  String get rangeQuarter => '90 gün';

  @override
  String get statFocusTime => 'Fokus vaxtı';

  @override
  String get statSessions => 'Sessiyalar';

  @override
  String statSessionsDetail(int completed, int interrupted) {
    return '$completed tamamlanıb · $interrupted erkən dayandırılıb';
  }

  @override
  String get statTasksDone => 'Tamamlanmış tapşırıqlar';

  @override
  String get statCompletionRate => 'Vaxtında tamamlama';

  @override
  String get statHabitConsistency => 'Vərdiş ardıcıllığı';

  @override
  String get statRetention => 'Kartların yadda qalması';

  @override
  String get statReviews => 'Təkrarlar';

  @override
  String get statActiveGoals => 'Aktiv məqsədlər';

  @override
  String get statEstimated => 'Təxmini görülmüş iş';

  @override
  String get statEstimatedNote => 'Ölçülmüş vaxta deyil, təxminlərinizə əsaslanır';

  @override
  String get statMeasuredNote => 'Fokus sessiyalarından ölçülüb';

  @override
  String get chartFocusByDay => 'Gündə fokus dəqiqələri';

  @override
  String get chartTasksByDay => 'Gündə tamamlanmış tapşırıqlar';

  @override
  String get chartTimeByProject => 'Layihəyə görə vaxt';

  @override
  String get chartProjectProgress => 'Layihələrin irəliləyişi';

  @override
  String chartSemanticsTotal(String title, String total, String best) {
    return '$title: cəmi $total, ən yaxşı gün $best';
  }

  @override
  String get analyticsNoData => 'Hələ kifayət qədər məlumat yoxdur';

  @override
  String get analyticsUnassigned => 'Təyin edilməyib';

  @override
  String get searchHint => 'Hər yerdə axtar…';

  @override
  String get searchRecent => 'Son axtarışlar';

  @override
  String get searchClearRecent => 'Son axtarışları təmizlə';

  @override
  String searchNoResults(String query) {
    return '“$query” üçün nəticə yoxdur';
  }

  @override
  String get searchStartTyping =>
      'Tapşırıqlar, qeydlər, kartlar, məqsədlər, tədbirlər və s. arasında axtarın. Axtarış bu cihazda qalır.';

  @override
  String get searchCatTask => 'Tapşırıqlar';

  @override
  String get searchCatProject => 'Layihələr';

  @override
  String get searchCatNote => 'Qeydlər';

  @override
  String get searchCatFlashcard => 'Kartlar';

  @override
  String get searchCatDeck => 'Dəstələr';

  @override
  String get searchCatGoal => 'Məqsədlər';

  @override
  String get searchCatHabit => 'Vərdişlər';

  @override
  String get searchCatEvent => 'Tədbirlər';

  @override
  String get searchCatSession => 'Sessiyalar';

  @override
  String get searchAll => 'Hamısı';

  @override
  String get assistantTitle => 'Köməkçi';

  @override
  String get assistantIntro =>
      'Cihazınızda işləyən planlaşdırma köməyi. İstəsəniz, xülasələr və mətn yaratmaq üçün seçdiyiniz Sİ provayderini qoşun.';

  @override
  String get assistantOnDevice => 'Cihazda';

  @override
  String get assistantCloud => 'Sİ provayderi';

  @override
  String get assistantPlanDay => 'Günümü planlaşdır';

  @override
  String get assistantPlanDayDesc =>
      'Açıq tapşırıqları təcililiyə, prioritetə və təxminə görə sıralayır və tədbirlərinizin arasına yerləşdirir.';

  @override
  String get assistantExtractTasks => 'Qeyddən tapşırıqları çıxar';

  @override
  String get assistantExtractTasksDesc =>
      'Qeyddə yoxlama siyahısı bəndlərini və fəaliyyət sətirlərini tapıb tapşırıqlara çevirir.';

  @override
  String get assistantMakeCards => 'Qeyddən kartlar yarat';

  @override
  String get assistantMakeCardsDesc =>
      '“termin: tərif” və sual/cavab sətirlərini kartlara çevirir.';

  @override
  String get assistantSummarize => 'Qeydi xülasə et';

  @override
  String get assistantSummarizeDesc =>
      'Sİ provayderi tələb olunur. Qeyd yalnız təsdiq etdikdən sonra göndərilir.';

  @override
  String get assistantWorkload => 'İş yükünə baxış';

  @override
  String get assistantWorkloadDesc => 'Təxmini işi bu həftəki boş vaxtınızla müqayisə edir.';

  @override
  String get assistantPlanEmpty =>
      'Planlaşdırılacaq açıq tapşırıq yoxdur. Boş vaxtın dadını çıxarın.';

  @override
  String assistantPlanCapacity(String time) {
    return 'Bu gün boş fokus vaxtı: $time';
  }

  @override
  String get assistantPlanOverflow => 'Bunlar bu günə sığmaya bilər:';

  @override
  String get assistantChooseNote => 'Qeyd seçin';

  @override
  String assistantFoundTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tapşırıq tapıldı',
      one: '1 tapşırıq tapıldı',
      zero: 'Bu qeyddə tapşırıq tapılmadı',
    );
    return '$_temp0';
  }

  @override
  String assistantFoundCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kart tapıldı',
      one: '1 kart tapıldı',
      zero: 'Bu qeyddə kart tapılmadı',
    );
    return '$_temp0';
  }

  @override
  String get assistantChooseDeck => 'Dəstə seçin';

  @override
  String assistantWorkloadResult(String estimated, String free) {
    return 'Təxmini iş: $estimated. Boş vaxt: $free.';
  }

  @override
  String get assistantWorkloadOver =>
      'Mövcud vaxtdan çox planlaşdırmısınız. Aşağı prioritetli tapşırıqları köçürməyi düşünün.';

  @override
  String get assistantWorkloadOk => 'Planınız mövcud vaxta sığır.';

  @override
  String assistantWorkloadUnestimated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count açıq tapşırığın təxmini yoxdur.',
      one: '1 açıq tapşırığın təxmini yoxdur.',
    );
    return '$_temp0';
  }

  @override
  String get assistantProviderTitle => 'Sİ provayderi';

  @override
  String get assistantProviderOff => 'Provayder qoşulmayıb. Cihazdakı alətlər işləməyə davam edir.';

  @override
  String assistantProviderOn(String host) {
    return '$host ilə qoşulub';
  }

  @override
  String get assistantEndpoint => 'API son nöqtəsi (HTTPS)';

  @override
  String get assistantModel => 'Model';

  @override
  String get assistantApiKey => 'API açarı';

  @override
  String get assistantApiKeyStored => 'Bu cihazda təhlükəsiz saxlanılır';

  @override
  String get assistantHttpsOnly => 'Yalnız HTTPS son nöqtələrinə icazə verilir';

  @override
  String get assistantConsentTitle => 'Bu məzmun Sİ provayderinizə göndərilsin?';

  @override
  String assistantConsentBody(String host) {
    return 'Seçilmiş qeyd mətni bu cihazı tərk edəcək və $host tərəfindən emal ediləcək. Başqa heç nə göndərilmir.';
  }

  @override
  String get assistantConsentAlways => 'Bu provayder üçün bir daha soruşma';

  @override
  String get assistantSend => 'Göndər';

  @override
  String get assistantUnavailable =>
      'Sİ provayderinə qoşulmaq mümkün olmadı. Sonra yenidən cəhd edin.';

  @override
  String get assistantDisabledTitle => 'Köməkçi deaktivdir';

  @override
  String get assistantDisabledMessage =>
      'Planlaşdırma alətlərindən istifadə etmək üçün onu aktiv edin. Provayder qoşmasanız və hər sorğunu təsdiq etməsəniz, heç bir məlumat cihazı tərk etmir.';

  @override
  String get assistantSummaryTitle => 'Xülasə';

  @override
  String get assistantRemoveProvider => 'Provayderi sil';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsGeneral => 'Ümumi';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageSystem => 'Cihaz dili';

  @override
  String get settingsAppearance => 'Görünüş';

  @override
  String get settingsTheme => 'Mövzu';

  @override
  String get themeLight => 'Açıq';

  @override
  String get themeDark => 'Tünd';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get settingsReduceMotion => 'Hərəkəti azalt';

  @override
  String get settingsReduceMotionDesc => 'Animasiyaları və hərəkətli fonları minimuma endir';

  @override
  String get settingsFocus => 'Fokus taymeri';

  @override
  String get settingsWorkLength => 'Fokus müddəti';

  @override
  String get settingsShortBreak => 'Qısa fasilə';

  @override
  String get settingsLongBreak => 'Uzun fasilə';

  @override
  String get settingsLongBreakEvery => 'Uzun fasilə bundan sonra';

  @override
  String settingsCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessiya',
      one: '1 sessiya',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoBreaks => 'Fasilələri avtomatik başlat';

  @override
  String get settingsSound => 'Bitmə səsi';

  @override
  String get settingsDailyFocusTarget => 'Gündəlik fokus hədəfi';

  @override
  String get settingsWeeklyFocusTarget => 'Həftəlik fokus hədəfi';

  @override
  String get settingsNotifications => 'Bildirişlər';

  @override
  String get settingsNotificationsEnable => 'Xatırlatmalara icazə ver';

  @override
  String get settingsQuietHours => 'Sakit saatlar';

  @override
  String settingsQuietHoursDesc(String start, String end) {
    return 'Vərdiş, məqsəd və təkrar xatırlatmaları $start–$end arası səssizdir';
  }

  @override
  String get settingsReviewReminder => 'Kart təkrarı xatırlatması';

  @override
  String get settingsPermissionDenied => 'Bildirişlər sistem ayarlarında bloklanıb.';

  @override
  String get settingsPrivacy => 'Məxfilik və məlumatlar';

  @override
  String get settingsPrivacyStatement =>
      'Məlumatlarınız yalnız bu cihazda saxlanılır və şifrələnir. Hesab, analitika və izləmə yoxdur.';

  @override
  String get settingsRestore => 'Ehtiyat nüsxədən bərpa et';

  @override
  String get settingsRestoreDesc => 'Bu cihazdakı bütün məlumatları əvəz edir';

  @override
  String get settingsErase => 'Bütün məlumatları sil';

  @override
  String get settingsEraseDesc => 'Bu cihazdakı hər şeyi həmişəlik sil';

  @override
  String get settingsEraseConfirmTitle => 'Bütün məlumatlar silinsin?';

  @override
  String settingsEraseConfirmBody(String word) {
    return 'Bütün tapşırıqlar, qeydlər, kartlar, məqsədlər, vərdişlər, tədbirlər və sessiyalar həmişəlik silinəcək. Təsdiq üçün $word yazın.';
  }

  @override
  String get settingsEraseWord => 'SİL';

  @override
  String get settingsErased => 'Bütün məlumatlar silindi';

  @override
  String get backupPassword => 'Ehtiyat nüsxə parolu';

  @override
  String get backupPasswordConfirm => 'Parolu təsdiqləyin';

  @override
  String get backupPasswordMismatch => 'Parollar uyğun gəlmir';

  @override
  String get backupPasswordShort => 'Parol çox qısadır';

  @override
  String get backupCreating => 'Ehtiyat nüsxə şifrələnir…';

  @override
  String get backupCreated => 'Ehtiyat nüsxə saxlanmağa hazırdır';

  @override
  String get backupRestoring => 'Yoxlanılır və bərpa edilir…';

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count element bərpa edildi',
      one: '1 element bərpa edildi',
    );
    return '$_temp0';
  }

  @override
  String get backupWrongPassword => 'Parol səhvdir və ya fayl dəyişdirilib.';

  @override
  String get backupNotABackup => 'Bu fayl Deep Focus ehtiyat nüsxəsi deyil.';

  @override
  String get backupCorrupted => 'Ehtiyat nüsxə faylı zədələnib.';

  @override
  String get backupNewer =>
      'Bu ehtiyat nüsxə tətbiqin daha yeni versiyası ilə yaradılıb. Əvvəlcə yeniləyin.';

  @override
  String get backupRestoreConfirmTitle => 'Bütün məlumatlar əvəz edilsin?';

  @override
  String get backupRestoreConfirmBody =>
      'Hazırda bu cihazda olan hər şey ehtiyat nüsxə ilə əvəz ediləcək. Bərpa uğursuz olarsa, heç nə dəyişmir.';

  @override
  String get settingsAbout => 'Haqqında';

  @override
  String settingsVersion(String version) {
    return 'Versiya $version';
  }

  @override
  String get settingsLicenses => 'Açıq mənbə lisenziyaları';

  @override
  String get settingsAssistant => 'Köməkçi';

  @override
  String get settingsAssistantEnable => 'Köməkçini aktiv et';

  @override
  String get settingsDashboard => 'Əsas ekran bölmələri';

  @override
  String get settingsTrash => 'Səbət';

  @override
  String settingsMinutesValue(int minutes) {
    return '$minutes dəq';
  }

  @override
  String get trashEmpty => 'Səbət boşdur';

  @override
  String get trashHint => 'Silinmiş elementlər siz onları silənə qədər burada qalır.';

  @override
  String get trashTasks => 'Tapşırıqlar';

  @override
  String get trashNotes => 'Qeydlər';

  @override
  String get onboardWelcomeTitle => 'Gələcəyin iş məkanına xoş gəlmisiniz';

  @override
  String get onboardWelcomeBody =>
      'Tapşırıqlar, fokus, təqvim, qeydlər, kartlar, məqsədlər və vərdişlər — bir yerdə, gözəl və sadə.';

  @override
  String get onboardPrivateTitle => 'Təbiətcə məxfi';

  @override
  String get onboardPrivateBody =>
      'Hər şey bu cihazda, şifrələnmiş şəkildə qalır. Hesab yoxdur. İzləmə yoxdur. Nəzarət sizdədir.';

  @override
  String get onboardLanguageTitle => 'Dilinizi seçin';

  @override
  String get onboardNotifTitle => 'Yumşaq xatırlatmalar';

  @override
  String get onboardNotifBody =>
      'Tapşırıq xatırlatmaları və fokus xəbərdarlıqları üçün bildirişlərə icazə verin. Bunu istənilən vaxt dəyişə bilərsiniz.';

  @override
  String get onboardGetStarted => 'Başlayaq';

  @override
  String onboardStep(int current, int total) {
    return 'Addım $current / $total';
  }

  @override
  String get notifChannelReminders => 'Xatırlatmalar';

  @override
  String get notifChannelRemindersDesc => 'Tapşırıq, tədbir, vərdiş və məqsəd xatırlatmaları';

  @override
  String get notifChannelFocus => 'Fokus taymeri';

  @override
  String get notifChannelFocusDesc => 'Fokus sessiyası və ya fasilə bitəndə xəbərdarlıqlar';

  @override
  String get notifTaskTitle => 'Tapşırıq xatırlatması';

  @override
  String get notifEventTitle => 'Yaxınlaşan tədbir';

  @override
  String notifEventBody(String title, String time) {
    return '$title, saat $time';
  }

  @override
  String get notifFocusDoneTitle => 'Fokus sessiyası tamamlandı';

  @override
  String get notifFocusDoneBody => 'Əla iş. Fasilə vaxtıdır.';

  @override
  String get notifBreakDoneTitle => 'Fasilə bitdi';

  @override
  String get notifBreakDoneBody => 'Növbəti fokus sessiyasına hazırsınız?';

  @override
  String get notifHabitTitle => 'Vərdiş xatırlatması';

  @override
  String get notifReviewTitle => 'Kartlar hazırdır';

  @override
  String get notifReviewBody => 'Qısa təkrar yaddaşınızı güclü saxlayır.';

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours saat $minutes dəq';
  }

  @override
  String durationHours(int hours) {
    return '$hours saat';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes dəq';
  }

  @override
  String percentValue(int value) {
    return '$value%';
  }

  @override
  String get weekdaysShort => 'B.e.,Ç.a.,Ç.,C.a.,C.,Ş.,B.';

  @override
  String a11yProgress(int value) {
    return 'İrəliləyiş: $value faiz';
  }

  @override
  String a11yPriority(String level) {
    return 'Prioritet: $level';
  }

  @override
  String a11yColor(int index) {
    return 'Rəng $index';
  }

  @override
  String get analyticsRangeLabel => 'Vaxt aralığı';

  @override
  String get analyticsRefresh => 'Yenilə';

  @override
  String analyticsOnTimeDetail(int done, int total) {
    return 'Son tarixi olan $total tapşırıqdan $done vaxtında tamamlanıb';
  }

  @override
  String analyticsProjectTasks(int done, int total) {
    return '$done / $total tapşırıq hazırdır';
  }

  @override
  String get analyticsNoProjects => 'Aktiv layihə yoxdur';

  @override
  String get analyticsNoFocus => 'Bu aralıqda fokus sessiyası yoxdur';

  @override
  String get analyticsHabitsNone => 'Aktiv vərdiş yoxdur';

  @override
  String get analyticsRetentionNote => 'Yadda saxladığınız mənimsənilmiş kartların payı';

  @override
  String analyticsBarValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String assistantWorkloadRule(String start, String end, String days) {
    return 'Boş vaxt iş günlərində ($days) $start–$end arası hesablanır, vaxtı olan tədbirlər çıxılır. Təxmini iş növbəti 7 gündə son tarixi olan açıq tapşırıqların təxminlərinin cəmidir.';
  }

  @override
  String get assistantWorkdaysMonFri => 'Bazar ertəsi–cümə';

  @override
  String get assistantWorkdaysSunThu => 'Bazar–cümə axşamı';

  @override
  String get assistantWorkloadDayOff => 'İstirahət günü';

  @override
  String assistantWorkloadDay(String estimated, String free) {
    return '$estimated planlaşdırılıb · $free boş';
  }

  @override
  String assistantPlanRule(String end) {
    return 'İndidən $end qədər, bugünkü tədbirlərin ətrafında planlaşdırılıb. Əvvəlcə gecikmiş tapşırıqlar, sonra prioritet, son tarix və təxmin.';
  }

  @override
  String assistantTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get assistantScheduleBlocks => 'Vaxt blokları kimi planlaşdır';

  @override
  String get assistantScheduleConfirmTitle => 'Təqvimə vaxt blokları əlavə edilsin?';

  @override
  String assistantScheduleConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bugünkü təqvimə $count vaxt bloku əlavə ediləcək.',
      one: 'Bugünkü təqvimə 1 vaxt bloku əlavə ediləcək.',
    );
    return '$_temp0';
  }

  @override
  String assistantScheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vaxt bloku əlavə edildi',
      one: '1 vaxt bloku əlavə edildi',
    );
    return '$_temp0';
  }

  @override
  String get assistantAlreadyScheduled => 'Artıq təqviminizdədir';

  @override
  String get assistantPlanTimeline => 'Bu günə sığır';

  @override
  String get assistantNoEstimate => 'Bunları planlaşdırmaq üçün təxmin əlavə edin';

  @override
  String get assistantNoNotes => 'Hələ qeyd yoxdur. Əvvəlcə qeyd yazın.';

  @override
  String get assistantNoteEmpty => 'Bu qeyd boşdur.';

  @override
  String assistantTasksCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tapşırıq yaradıldı',
      one: '1 tapşırıq yaradıldı',
    );
    return '$_temp0';
  }

  @override
  String assistantCardsCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kart yaradıldı',
      one: '1 kart yaradıldı',
    );
    return '$_temp0';
  }

  @override
  String assistantCreateSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yarat',
      one: '1 yarat',
      zero: 'Heç nə seçilməyib',
    );
    return '$_temp0';
  }

  @override
  String get assistantExtractHint =>
      'Tanınır: işarələnməmiş qutular “- [ ]” və TODO: və ya To do: ilə başlayan sətirlər';

  @override
  String get assistantCardsHint =>
      'Tanınır: “termin: tərif”, “termin — tərif” və Q:/A: sətir cütləri';

  @override
  String get assistantProviderHint =>
      'İstənilən OpenAI ilə uyğun xidmətdən istifadə edin. Açar bu cihazın təhlükəsiz yaddaşında qalır və heç vaxt ehtiyat nüsxələrə daxil edilmir.';

  @override
  String get assistantEndpointHelp => 'Məsələn, https://api.example.com/v1';

  @override
  String get assistantApiKeyKeep => 'Saxlanmış açarı saxlamaq üçün boş buraxın';

  @override
  String get assistantApiKeyRequired => 'API açarı daxil edin';

  @override
  String get assistantProviderSaved => 'Provayder yadda saxlanıldı';

  @override
  String get assistantProviderRemoved => 'Provayder silindi və açar silindi';

  @override
  String get assistantRemoveProviderConfirm =>
      'Provayder silinsin və saxlanmış API açarı bu cihazdan silinsin?';

  @override
  String get assistantAskEveryTime => 'Hər sorğudan əvvəl soruş';

  @override
  String get assistantSummarizing => 'Xülasə hazırlanır…';

  @override
  String assistantSummaryNote(String host) {
    return '$host tərəfindən yaradılıb. Etibar etməzdən əvvəl yoxlayın.';
  }

  @override
  String get assistantCopy => 'Kopyala';

  @override
  String get assistantCopied => 'Kopyalandı';

  @override
  String get assistantConfigure => 'Provayderi qur';

  @override
  String calendarTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String calendarWeekRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get calendarSeriesMoved => 'Bu seriyadakı bütün tədbirlər köçürüldü';

  @override
  String get calendarEventReminder => 'Xatırlatma';

  @override
  String get calendarEventRepeat => 'Təkrar';

  @override
  String get calendarEventColor => 'Rəng';

  @override
  String get calendarDefaultColor => 'Növün rəngindən istifadə et';

  @override
  String get calendarEventLinkedTask => 'Əlaqəli tapşırıq';

  @override
  String get calendarEventNoTask => 'Əlaqəli tapşırıq yoxdur';

  @override
  String calendarEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tədbir',
      one: '1 tədbir',
      zero: 'Tədbir yoxdur',
    );
    return '$_temp0';
  }

  @override
  String calendarTasksDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'son tarixi olan $count tapşırıq',
      one: 'son tarixi olan 1 tapşırıq',
      zero: 'son tarixi olan tapşırıq yoxdur',
    );
    return '$_temp0';
  }

  @override
  String calendarDaySemantics(String date, String events, String tasks) {
    return '$date. $events, $tasks';
  }

  @override
  String get calendarNoEventsHint =>
      'Bu günü planlaşdırmaq üçün tədbir və ya vaxt bloku əlavə edin.';

  @override
  String get calendarNow => 'Cari vaxt';

  @override
  String get calendarRecurring => 'Təkrarlanır';

  @override
  String get calendarEventNotFound => 'Bu tədbir artıq mövcud deyil';

  @override
  String get calendarEventLocalTime => 'Vaxtlar cihazınızın saat qurşağında göstərilir';

  @override
  String get calendarEventDeleted => 'Tədbir səbətə köçürüldü';

  @override
  String get calendarConflictMarker => 'Başqa tədbirlə üst-üstə düşür';

  @override
  String calendarEventSemantics(String title, String time) {
    return '$title, $time';
  }

  @override
  String get calendarSeriesEditNote => 'Dəyişikliklər bu seriyadakı hər tədbirə tətbiq olunur';

  @override
  String get calendarDragHintSeries => 'Təkrarlanan tədbiri sürüşdürmək bütün seriyanı köçürür';

  @override
  String calendarTaskDueSemantics(String title) {
    return '$title, tapşırığın son tarixi';
  }

  @override
  String get startupErrorTitle => 'Məlumatlarınızı açmaq mümkün olmadı';

  @override
  String get startupErrorLocked =>
      'Bu cihazın məlumatları üçün şifrələmə açarı əlçatan deyil. Heç nə silinməyib. Cihazı yenidən başlatmaq çox vaxt kömək edir. Bu yaxınlarda cihazı bərpa etmisinizsə, məlumatları şifrələnmiş ehtiyat nüsxədən bərpa edin.';

  @override
  String get startupErrorCipher =>
      'Bu cihaz tətbiqin tələb etdiyi şifrələnmiş yaddaşı dəstəkləmir. Heç nə şifrəsiz saxlanılmayıb.';

  @override
  String get startupErrorRetry => 'Yenidən cəhd et';

  @override
  String flashcardsDueBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kart təkrar gözləyir',
      one: '1 kart təkrar gözləyir',
    );
    return '$_temp0';
  }

  @override
  String flashcardsDueCount(int count) {
    return '$count təkrar';
  }

  @override
  String flashcardsMatureRing(String percent) {
    return 'Mənimsənilmiş kartlar: $percent';
  }

  @override
  String get flashcardsValidationNonNegative => '0 və ya daha çox daxil edin';

  @override
  String get flashcardsSearchCards => 'Kart axtar';

  @override
  String get flashcardsSearchEmpty => 'Axtarışa uyğun kart yoxdur';

  @override
  String get flashcardsCardAdded => 'Kart əlavə edildi';

  @override
  String flashcardsCardDueOn(String date) {
    return 'Təkrar: $date';
  }

  @override
  String get flashcardsCopyToClipboard => 'Mübadilə buferinə kopyala';

  @override
  String get flashcardsExportTitle => 'Dəstəni ixrac et';

  @override
  String get flashcardsDeleteDeck => 'Dəstəni sil';

  @override
  String flashcardsRatingA11y(String rating, String interval) {
    return '$rating, növbəti təkrar $interval sonra';
  }

  @override
  String flashcardsQuestionA11y(String text) {
    return 'Sual: $text';
  }

  @override
  String flashcardsAnswerA11y(String text) {
    return 'Cavab: $text';
  }

  @override
  String get flashcardsShowQuestion => 'Sualı göstər';

  @override
  String get flashcardsImportField => 'İdxal ediləcək kartlar';

  @override
  String get flashcardsNothingToStudy => 'Öyrəniləcək heç nə yoxdur';

  @override
  String flashcardsReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Öyrənməyə hazır $count kart',
      one: 'Öyrənməyə hazır 1 kart',
      zero: 'Hazır kart yoxdur',
    );
    return '$_temp0';
  }

  @override
  String get flashcardsByRating => 'Qiymətə görə';

  @override
  String get flashcardsDeckNotFound => 'Bu dəstə artıq əlçatan deyil.';

  @override
  String get focusSessionDeleted => 'Sessiya silindi';

  @override
  String get focusDeleteConfirm =>
      'Bu sessiya tarixçədən silinsin? Onun vaxtı artıq hədəflərinizə sayılmayacaq.';

  @override
  String get focusUnlinkTask => 'Əlaqəli tapşırığı sil';

  @override
  String get focusNoteHint => 'Nə üzərində işlədiniz?';

  @override
  String get focusModeLabel => 'Taymer rejimi';

  @override
  String focusUpNext(String phase) {
    return 'Növbəti: $phase';
  }

  @override
  String get focusStopwatchHint => 'Siz dayandırana qədər irəli sayır.';

  @override
  String get focusOpenHint => 'Vaxt limiti yoxdur. Bitirdikdə dayandırın.';

  @override
  String get focusNotificationsDisabledInApp =>
      'Xatırlatmalar ayarlarda deaktivdir. Sessiya bitəndə xəbərdarlıq almayacaqsınız.';

  @override
  String focusHistoryItem(String mode, String duration, String when) {
    return '$mode, $duration, $when';
  }

  @override
  String get goalsFilterAll => 'Hamısı';

  @override
  String get goalsFilterPeriod => 'Dövr filtri';

  @override
  String get goalsFilterStatus => 'Status filtri';

  @override
  String get goalsEmptyFiltered => 'Bu filtrə uyğun məqsəd yoxdur';

  @override
  String goalsDueOn(String date) {
    return 'Son tarix: $date';
  }

  @override
  String get goalsDeadline => 'Son tarix (istəyə görə)';

  @override
  String get goalsNoDeadline => 'Son tarix yoxdur';

  @override
  String get goalsSetDeadline => 'Son tarixi təyin et';

  @override
  String get goalsRemoveDeadline => 'Son tarixi sil';

  @override
  String get goalsDescription => 'Təsvir (istəyə görə)';

  @override
  String get goalsTitleLabel => 'Başlıq';

  @override
  String goalsAmountWithUnit(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String goalsCardSemantics(String title, String progress, String status) {
    return '$title, $progress, $status';
  }

  @override
  String get goalsReached => 'Hədəfə çatıldı';

  @override
  String get goalsLogged => 'İrəliləyiş qeyd edildi';

  @override
  String get goalsEntryDeleted => 'Qeyd silindi';

  @override
  String get goalsDeleteEntry => 'Qeydi sil';

  @override
  String get goalsDeleted => 'Məqsəd silindi';

  @override
  String get goalsMarkActive => 'Aktiv kimi qeyd et';

  @override
  String get goalsNotFound => 'Bu məqsəd artıq əlçatan deyil';

  @override
  String get goalsLinkTask => 'Tapşırıq əlaqələndir';

  @override
  String get goalsNoLinkedTasks => 'Hələ əlaqəli tapşırıq yoxdur';

  @override
  String get goalsUnlinkTask => 'Tapşırığın əlaqəsini kəs';

  @override
  String get goalsTaskOpen => 'Hələ tamamlanmayıb';

  @override
  String get goalsTaskLinked => 'Tapşırıq əlaqələndirildi';

  @override
  String get goalsTaskUnlinked => 'Tapşırığın əlaqəsi kəsildi';

  @override
  String goalsFromTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tamamlanmış əlaqəli tapşırıq',
      one: '1 tamamlanmış əlaqəli tapşırıq',
    );
    return 'Bu dövrdə $_temp0 daxildir';
  }

  @override
  String get goalsHistoryAllTime =>
      'Əvvəlki dövrlərin qeydləri burada saxlanılır, lakin yalnız öz dövrlərinə sayılır.';

  @override
  String habitsTodaySummary(int done, int total) {
    return 'Bu gün $done / $total edildi';
  }

  @override
  String get habitsNothingToday => 'Bu gün üçün vərdiş planlaşdırılmayıb';

  @override
  String get habitsDecrease => 'Bir qeydi sil';

  @override
  String get habitsResetToday => 'Bugünkünü sıfırla';

  @override
  String get habitsCheckInHint => 'Tənzimləmək üçün uzun basın';

  @override
  String get habitsName => 'Ad';

  @override
  String get habitsColor => 'Rəng';

  @override
  String get habitsValidationDays => 'Ən azı bir gün seçin';

  @override
  String habitsReminderAt(String time) {
    return 'Hər gün saat $time';
  }

  @override
  String get habitsSetReminder => 'Xatırlatma vaxtını təyin et';

  @override
  String get habitsRemoveReminder => 'Xatırlatmanı sil';

  @override
  String get habitsReminderNote =>
      'Bildirişlərə icazə verildikdə xatırlatmalar planlaşdırılmış günlərdə görünür.';

  @override
  String get habitsArchived => 'Vərdiş arxivləşdirildi';

  @override
  String get habitsNotFound => 'Bu vərdiş artıq əlçatan deyil';

  @override
  String get habitsLast30 => 'Son 30 gün';

  @override
  String get habitsConsistencyNone => 'Hələ kifayət qədər məlumat yoxdur';

  @override
  String get habitsCalendar => 'Qeyd tarixçəsi';

  @override
  String get habitsCalendarHint => 'Düzəltmək üçün günə toxunun.';

  @override
  String habitsDaySemantics(String date, int count, int target) {
    return '$date: $count / $target';
  }

  @override
  String habitsHeatmapSemantics(String percent) {
    return 'Son 90 gündə qeydlər. Ardıcıllıq $percent.';
  }

  @override
  String get habitsHeatmapSemanticsEmpty =>
      'Son 90 gündə qeydlər. Hələ kifayət qədər məlumat yoxdur.';

  @override
  String habitsDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String get habitsPausedNote => 'Fasilədəki günlər seriyanıza təsir etmir.';

  @override
  String get habitsListSeparator => ', ';

  @override
  String get habitsArchive => 'Vərdişi arxivləşdir';

  @override
  String habitsTimesPerDayValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gündə $count dəfə',
      one: 'Gündə bir dəfə',
    );
    return '$_temp0';
  }

  @override
  String get notesSectionOthers => 'Digər qeydlər';

  @override
  String get notesAllNotebooks => 'Bütün dəftərlər';

  @override
  String get notesNotebookName => 'Dəftərin adı';

  @override
  String get notesNotebookColor => 'Rəng';

  @override
  String get notesDeleteNotebook => 'Dəftəri sil';

  @override
  String get notesDeleteNotebookMessage =>
      'Dəftər silinir. Onun qeydləri saxlanılır və Bütün dəftərlər bölməsində görünür.';

  @override
  String notesTagFilter(String tag) {
    return '#$tag';
  }

  @override
  String get notesEmptyPinned => 'Vacib qeydləri yuxarıda saxlamaq üçün sabitləyin.';

  @override
  String get notesEmptyFavorites => 'Seçilmiş kimi qeyd etdiyiniz qeydlər burada görünür.';

  @override
  String get notesEmptyArchived => 'Arxivləşdirilmiş qeydlər burada görünür.';

  @override
  String get notesEmptyFiltered => 'Bu filtrlərə uyğun qeyd yoxdur.';

  @override
  String get notesArchivedSnack => 'Qeyd arxivləşdirildi';

  @override
  String get notesUnarchivedSnack => 'Qeyd qeydlərinizə qaytarıldı';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done / $total hazırdır';
  }

  @override
  String notesUpdatedAt(String day, String time) {
    return '$day · $time';
  }

  @override
  String get notesFormatting => 'Formatlama';

  @override
  String get notesWrite => 'Yaz';

  @override
  String get notesPreviewEmpty => 'Hələ önizləmə üçün heç nə yoxdur.';

  @override
  String notesBacklinksEmpty(String title) {
    return 'Hələ heç bir başqa qeyd buraya keçid vermir. Bu qeydə [[$title]] ilə keçid verin.';
  }

  @override
  String get notesBacklinksNeedTitle =>
      'Digər qeydlərin bu qeydə keçid verə bilməsi üçün ona başlıq verin.';

  @override
  String get notesLinkedTasksEmpty => 'Bu qeydlə əlaqəli tapşırıq yoxdur.';

  @override
  String notesLinkMissing(String title) {
    return '“$title” adlı qeyd hələ yoxdur.';
  }

  @override
  String get notesNotFound => 'Bu qeyd artıq mövcud deyil.';

  @override
  String notesCheckboxSemantics(String label) {
    return 'Siyahı bəndi: $label';
  }

  @override
  String notesOpenLinkedNote(String title) {
    return '$title qeydini aç';
  }

  @override
  String get notesTaskDone => 'Tamamlandı';

  @override
  String get notifTimerDoneBody => 'Təyin etdiyiniz vaxt keçdi.';

  @override
  String get onboardingPrivatePointDevice => 'Yalnız bu cihazda, şifrələnmiş şəkildə saxlanılır';

  @override
  String get onboardingPrivatePointAccount => 'Hesab tələb olunmur';

  @override
  String get onboardingPrivatePointTracking => 'Analitika və izləmə yoxdur';

  @override
  String get onboardingLanguageBody => 'Bunu istənilən vaxt Ayarlarda dəyişə bilərsiniz.';

  @override
  String get onboardingNext => 'Növbəti';

  @override
  String get projectsActive => 'Aktiv';

  @override
  String get projectNameHint => 'məs. Məhsulun təqdimatı';

  @override
  String get projectGoalHint => 'Hazır nəticə necə görünür?';

  @override
  String get projectNoDeadline => 'Son müddət yoxdur';

  @override
  String get projectTasksOpen => 'Açıq tapşırıqlar';

  @override
  String get projectTasksCompleted => 'Tamamlanmış tapşırıqlar';

  @override
  String get projectAddTask => 'Layihəyə tapşırıq əlavə et';

  @override
  String get projectAddNote => 'Yeni layihə qeydi';

  @override
  String get projectLinkedNotes => 'Qeydlər';

  @override
  String get projectNoTasks => 'Bu layihədə hələ tapşırıq yoxdur';

  @override
  String get projectArchivedBadge => 'Arxivləşdirilib';

  @override
  String get projectDeleted => 'Layihə səbətə köçürüldü';

  @override
  String get projectDeleteMessage => 'Tapşırıqlar layihəsiz siyahınızda qalır.';

  @override
  String projectSemantics(String name, int percent) {
    return '$name, $percent faiz tamamlanıb';
  }

  @override
  String searchResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nəticə',
      one: '1 nəticə',
    );
    return '$_temp0';
  }

  @override
  String get searchCategoryFilter => 'Növə görə filtr';

  @override
  String searchRecentTap(String query) {
    return '$query üçün yenidən axtar';
  }

  @override
  String get settingsLanguageHint => 'Bütün tətbiqin dilini seçin. Adlar öz dillərində göstərilir.';

  @override
  String get settingsThemeHint => 'Açıq, tünd və ya sistemə uyğun';

  @override
  String settingsDecrease(String setting) {
    return 'Azalt: $setting';
  }

  @override
  String settingsIncrease(String setting) {
    return 'Artır: $setting';
  }

  @override
  String get settingsQuietStart => 'Başlayır';

  @override
  String get settingsQuietEnd => 'Bitir';

  @override
  String get settingsNotificationsHint =>
      'Bu, seçiminizi tətbiqdə yadda saxlayır. Sistem də icazə istəyə bilər.';

  @override
  String get settingsDashboardHint =>
      'Sıranı dəyişmək üçün sürüşdürün. Lazım olmayan bölmələri söndürün.';

  @override
  String settingsDashboardReorder(String section) {
    return '$section bölməsinin yerini dəyiş';
  }

  @override
  String get settingsDashboardReset => 'Standart sıranı bərpa et';

  @override
  String get settingsAssistantDesc =>
      'İstəyə görə planlaşdırma köməyi. Provayder qoşmasanız, heç nə bu cihazı tərk etmir.';

  @override
  String get settingsAssistantSetup => 'Köməkçi və provayder ayarları';

  @override
  String get settingsTrashDesc => 'Silinmiş elementləri bərpa edin və ya həmişəlik silin';

  @override
  String get settingsEraseFirstBody =>
      'Bu geri qaytarıla bilməz. Əvvəlcə şifrələnmiş ehtiyat nüsxə yaratmağı düşünün.';

  @override
  String settingsEraseTypeLabel(String word) {
    return '$word yazın';
  }

  @override
  String get settingsEraseFailed => 'Məlumatları silmək mümkün olmadı. Heç nə dəyişmədi.';

  @override
  String get settingsAboutTagline => 'Lokal işləyən məxfi məhsuldarlıq məkanı.';

  @override
  String get backupShowPassword => 'Parolu göstər';

  @override
  String get backupHidePassword => 'Parolu gizlət';

  @override
  String get backupSaved => 'Ehtiyat nüsxə yadda saxlanıldı';

  @override
  String get backupFailed => 'Ehtiyat nüsxə yaratmaq mümkün olmadı. Məlumatlarınız dəyişməyib.';

  @override
  String get backupReadFailed => 'Seçilmiş faylı oxumaq mümkün olmadı.';

  @override
  String get backupRestoreFailed => 'Bərpa uğursuz oldu. Heç nə dəyişmədi.';

  @override
  String get backupShareSubject => 'Deep Focus şifrələnmiş ehtiyat nüsxəsi';

  @override
  String repeatSummaryEveryN(String unit, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hər $count gündən bir',
      one: 'Hər gün',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hər $count həftədən bir',
      one: 'Hər həftə',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hər $count aydan bir',
      one: 'Hər ay',
    );
    String _temp3 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hər $count ildən bir',
      one: 'Hər il',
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
    return 'günlər: $days';
  }

  @override
  String get repeatEndsLabel => 'Bitir';

  @override
  String get repeatEndsAfter => 'Müəyyən sayda təkrardan sonra';

  @override
  String get repeatCountLabel => 'Təkrar sayı';

  @override
  String get reminderNone => 'Xatırlatma yoxdur';

  @override
  String get reminderCustomTime => 'Müəyyən vaxtda';

  @override
  String get a11yDecrease => 'Azalt';

  @override
  String get a11yIncrease => 'Artır';

  @override
  String get pickTaskTitle => 'Tapşırıq seçin';

  @override
  String get pickTaskEmpty => 'Açıq tapşırıq yoxdur';

  @override
  String get tasksSearchTooltip => 'Tapşırıq axtar';

  @override
  String get tasksSectionOverdue => 'Gecikmiş';

  @override
  String get tasksSectionToday => 'Bu gün';

  @override
  String get tasksRecurringSemantics => 'Təkrarlanır';

  @override
  String get tasksFilterPriorityAtLeast => 'Minimum prioritet';

  @override
  String get tasksFilterCategory => 'Kateqoriya';

  @override
  String get tasksFilterAnyCategory => 'İstənilən kateqoriya';

  @override
  String get tasksFilterLabel => 'Etiket';

  @override
  String get tasksFilterAnyLabel => 'İstənilən etiket';

  @override
  String get tasksFilterReset => 'Filtrləri sıfırla';

  @override
  String get tasksViewByProject => 'Layihəyə görə';

  @override
  String get tasksViewByPriority => 'Prioritetə görə';

  @override
  String get tasksViewByCategory => 'Kateqoriyaya görə';

  @override
  String get tasksGroupNoCategory => 'Kateqoriya yoxdur';

  @override
  String taskBlockedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tapşırıq',
      one: '1 tapşırıq',
    );
    return '$_temp0 tərəfindən bloklanıb';
  }

  @override
  String get taskBlockedWarning =>
      'Bu tapşırıq tamamlanmamış tapşırıqlar tərəfindən bloklanıb. Yenə də tamamlansın?';

  @override
  String get taskStartFocus => 'Bu tapşırığa fokuslan';

  @override
  String get taskRemoveDate => 'Tarixi sil';

  @override
  String get taskAllDay => 'Konkret vaxt yoxdur';

  @override
  String get taskSaved => 'Tapşırıq yadda saxlanıldı';

  @override
  String get taskCreated => 'Tapşırıq yaradıldı';

  @override
  String get taskReminderNeedsDue => 'Nisbi xatırlatmalardan istifadə üçün son tarix təyin edin';

  @override
  String get taskLabelName => 'Etiketin adı';

  @override
  String get taskPlanning => 'Planlaşdırma';

  @override
  String get taskOrganize => 'Təşkil';

  @override
  String get taskBreakdown => 'Bölgü';

  @override
  String get trashDeleteTaskTitle => 'Bu tapşırıq həmişəlik silinsin?';

  @override
  String get trashDeleteNoteTitle => 'Bu qeyd həmişəlik silinsin?';

  @override
  String get trashDeleteBody => 'Bu geri qaytarıla bilməz.';

  @override
  String get trashEmptyTitle => 'Səbət boşaldılsın?';

  @override
  String trashEmptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count element həmişəlik silinəcək.',
      one: '1 element həmişəlik silinəcək.',
    );
    return '$_temp0';
  }

  @override
  String get trashRestored => 'Bərpa edildi';

  @override
  String get trashPurged => 'Həmişəlik silindi';

  @override
  String trashDeletedOn(String date) {
    return 'Silinib: $date';
  }

  @override
  String trashCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count element',
      one: '1 element',
    );
    return '$_temp0';
  }

  @override
  String get flashcardsReadAloud => 'Səsli oxu';

  @override
  String get flashcardsTtsUnavailable => 'Mətnin səsə çevrilməsi bu cihazda əlçatan deyil.';

  @override
  String get flashcardsTtsLanguageUnavailable =>
      'Bu dil üçün səs quraşdırılmayıb. Onu Android-in mətndən nitqə ayarlarında əlavə edin.';

  @override
  String get calendarAgenda => 'Gündəlik';

  @override
  String projectIconName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'spark': 'Qığılcım',
      'rocket': 'Raket',
      'book': 'Kitab',
      'work': 'İş',
      'home': 'Ev',
      'heart': 'Ürək',
      'code': 'Kod',
      'palette': 'Palitra',
      'fitness': 'Fitnes',
      'school': 'Məktəb',
      'travel': 'Səyahət',
      'money': 'Qənaət',
      'other': 'İkona',
    });
    return '$_temp0';
  }

  @override
  String get cardMoreFields => 'Daha çox sahə';

  @override
  String get cardFieldExample => 'Nümunə';

  @override
  String get cardFieldExplanation => 'İzah';

  @override
  String get cardFieldNotes => 'Əlavə qeydlər';

  @override
  String get projectMilestones => 'Mərhələlər';

  @override
  String get milestoneAdd => 'Mərhələ əlavə et';

  @override
  String get milestoneEdit => 'Mərhələni redaktə et';

  @override
  String get milestoneTitleLabel => 'Mərhələ';

  @override
  String get milestoneNoDate => 'Tarix yoxdur';

  @override
  String get milestonesEmpty =>
      'Hələ mərhələ yoxdur. Layihəni təqvimdə izləmək üçün tarixli nəzarət nöqtələri əlavə edin.';

  @override
  String get milestoneDeleted => 'Mərhələ silindi';

  @override
  String milestoneDoneA11y(String title) {
    return '“$title” mərhələsini tamamlanmış kimi qeyd et';
  }

  @override
  String calendarMilestone(String project) {
    return 'Mərhələ · $project';
  }

  @override
  String get tasksViewInbox => 'Gələnlər';

  @override
  String get tasksViewArchived => 'Arxivləşdirilmiş';

  @override
  String get tasksEmptyInbox =>
      'Layihəsi və ya tarixi olmayan tapşırıqlar buraya düşür. Bir dəqiqəniz olanda onları çeşidləyin.';

  @override
  String get tasksEmptyArchived =>
      'Arxivləşdirilmiş tapşırıqlar burada, siyahı və xatırlatmalarınızdan kənarda saxlanılır.';

  @override
  String get taskArchivedBadge => 'Arxivləşdirilib';

  @override
  String get taskStatusInProgress => 'İcradadır';

  @override
  String get taskArchived => 'Tapşırıq arxivləşdirildi';

  @override
  String get taskUnarchived => 'Tapşırıq arxivdən bərpa edildi';

  @override
  String get focusPlanTitle => 'Sessiya planı';

  @override
  String focusPlanTotal(String duration) {
    return 'Cəmi $duration';
  }

  @override
  String get focusPlanRounds => 'Fokus sessiyaları';

  @override
  String get focusPlanUnlimited => '∞';

  @override
  String get focusPlanLongEvery => 'Uzun fasilə bundan sonra';

  @override
  String get focusPlanSkipLastBreak => 'Sonuncu fasiləni ötür';

  @override
  String get focusPlanAutoBreaks => 'Fasilələri avtomatik başlat';

  @override
  String get focusPlanAutoFocus => 'Fasilədən sonra fokusu avtomatik başlat';

  @override
  String get focusPlanSave => 'Planı yadda saxla';

  @override
  String get focusPlanNameHint => 'məs. İmtahana hazırlıq';

  @override
  String get focusPlanSaved => 'Plan yadda saxlanıldı';

  @override
  String focusPlanPresetA11y(String name, int work, int rest) {
    return '$name: $work dəq fokus, $rest dəq fasilə';
  }

  @override
  String focusPlanDecrease(String label) {
    return 'Azalt: $label';
  }

  @override
  String focusPlanIncrease(String label) {
    return 'Artır: $label';
  }

  @override
  String focusRoundOf(int current, int total) {
    return 'Sessiya $current / $total';
  }

  @override
  String get focusSeriesComplete => 'Seriya tamamlandı. Əhsən!';

  @override
  String get filterAll => 'Hamısı';

  @override
  String importCardsResultDetail(int added, int duplicates, int invalid) {
    return '$added idxal edildi · $duplicates dublikat ötürüldü · $invalid natamam sətir';
  }

  @override
  String get flashcardsSuspend => 'Kartı dayandır';

  @override
  String get flashcardsResume => 'Kartı davam etdir';

  @override
  String get flashcardsSuspended => 'Kart dayandırıldı: planlaşdırılmayacaq';

  @override
  String get flashcardsResumed => 'Kart davam etdirildi';

  @override
  String get flashcardsSuspendedFilter => 'Dayandırılıb';

  @override
  String flashcardsShownOf(int shown, int total) {
    return '$shown / $total kart';
  }

  @override
  String get flashcardsImportFile => 'Fayldan';

  @override
  String get speechTitle => 'Nitq';

  @override
  String get speechAppLanguage => 'Tətbiq dili';

  @override
  String get speechRepeat => 'Hər oxunu təkrarla';

  @override
  String get speechRate => 'Sürət';

  @override
  String get speechAutoRead => 'Sualı avtomatik oxu';

  @override
  String get speechHint =>
      'Bu cihazda quraşdırılmış səslərdən oflayn istifadə edir. Dilin səsi yoxdursa, sizə bildiriləcək və əvəzinə başqa heç nə istifadə olunmayacaq.';

  @override
  String get studyHowTitle => 'Necə öyrənmək istəyirsiniz?';

  @override
  String studyDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kartı təkrarla',
      one: '1 kartı təkrarla',
    );
    return '$_temp0';
  }

  @override
  String get studyPracticeAll => 'Bütün kartlarla məşq et (cədvəl dəyişmir)';

  @override
  String get studyPracticeMistakes => 'Son səhvlərlə məşq et';

  @override
  String get studyPracticeHint =>
      'Məşq turları kartların təkrar vaxtını heç vaxt dəyişmir. Təkrar cədvəli yeniləyir.';

  @override
  String get studyModeClassic => 'Klassik';

  @override
  String get studyModeReverse => 'Tərsinə';

  @override
  String get studyModeMixed => 'Hər iki istiqamət';

  @override
  String get studyModeTyped => 'Cavabı yaz';

  @override
  String get studyModeChoice => 'Çoxseçimli';

  @override
  String get studyModeListening => 'Dinləmə';

  @override
  String get studyPractice => 'məşq';

  @override
  String get studyNoMistakes => 'Bu dəstədə son səhv yoxdur. Əla!';

  @override
  String get studyTypeAnswer => 'Cavabınızı yazın';

  @override
  String get studyCheck => 'Yoxla';

  @override
  String get studyKnewIt => 'Bilirdim';

  @override
  String get studyDidntKnow => 'Bilmirdim';

  @override
  String studyMistakes(int count) {
    return 'Səhvlər ($count)';
  }

  @override
  String get studyRepeatMistakes => 'Səhv kartları təkrarla';

  @override
  String get studyCorrect => 'Düzgün';

  @override
  String get studyAlmost => 'Az qala — yazılışı yoxlayın';

  @override
  String get studyWrong => 'Tam deyil';

  @override
  String get studyShowText => 'Mətni göstər';

  @override
  String get flashcardsImportFileFailed =>
      'Faylı açmaq mümkün olmadı. Əvəzində onun məzmununu yapışdıra bilərsiniz.';

  @override
  String get studyNoMatchingCards => 'Bu seçimə uyğun kart hələ yoxdur.';

  @override
  String get studyPracticeNew => 'Yalnız yenilər';

  @override
  String get studyPracticeHard => 'Çətin kartlar';

  @override
  String get studyPracticeFavorites => 'Seçilmişlər';

  @override
  String get studySessionSize => 'Sessiyada kart sayı';

  @override
  String get studySessionAll => 'Hamısı';

  @override
  String get studyOrder => 'Sıra';

  @override
  String get studyOrderDue => 'Ən çox gecikənlər əvvəlcə';

  @override
  String get studyOrderRandom => 'Təsadüfi';

  @override
  String get studyOrderHardest => 'Ən çətinlər əvvəlcə';

  @override
  String get flashcardsHard => 'Çətin';

  @override
  String get flashcardsFavorites => 'Seçilmişlər';

  @override
  String get flashcardsFavorite => 'Seçilmişlərə əlavə et';

  @override
  String get flashcardsUnfavorite => 'Seçilmişlərdən çıxar';

  @override
  String get flashcardsDuplicate => 'Dublikat yarat';

  @override
  String get flashcardsMoveTo => 'Dəstəyə köçür';

  @override
  String get flashcardsNoOtherDeck => 'Əvvəlcə başqa dəstə yaradın.';

  @override
  String flashcardsMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kart köçürüldü',
      one: 'Kart köçürüldü',
    );
    return '$_temp0';
  }

  @override
  String get flashcardsAddTag => 'Etiket əlavə et';

  @override
  String get flashcardsTagHint => 'məs. fellər';

  @override
  String flashcardsSelected(int count) {
    return '$count seçilib';
  }

  @override
  String get flashcardsSelectAll => 'Göstərilənlərin hamısını seç';

  @override
  String flashcardsSelectCard(String front) {
    return '$front seç';
  }

  @override
  String flashcardsRecall(String value) {
    return 'Xatırlama $value';
  }

  @override
  String get flashcardsDuplicateTitle => 'Mümkün dublikat';

  @override
  String flashcardsDuplicateMessage(String front, String back) {
    return 'Bu dəstədə artıq “$front” → “$back” var. Yenə də yadda saxlanılsın?';
  }

  @override
  String get flashcardsSaveAnyway => 'Yenə də yadda saxla';

  @override
  String get flashcardsStats => 'Statistika';

  @override
  String get flashcardsStatTotal => 'Kartlar';

  @override
  String get flashcardsStatLearning => 'Öyrənilir';

  @override
  String get flashcardsStatMatureCaption => '21+ gün yadda qalıb';

  @override
  String get flashcardsStatReviewsToday => 'Bugünkü təkrarlar';

  @override
  String get flashcardsStatCorrect => 'Düzgün cavablar';

  @override
  String flashcardsStatLastDays(int days) {
    return 'Son $days gün';
  }

  @override
  String get flashcardsStatForget => 'Unutma dərəcəsi';

  @override
  String get flashcardsStatForgetCaption => 'Öyrənilmiş kartlarda “Yenidən”';

  @override
  String get flashcardsStatRecall => 'İndi xatırlama';

  @override
  String get flashcardsStatRecallCaption => 'FSRS təxmini, təkrarlanmış kartlar';

  @override
  String flashcardsStatActivity(int count) {
    return 'Gündə təkrarlar · cəmi $count';
  }

  @override
  String get flashcardsStatHistory => 'Son cavablar';

  @override
  String get flashcardsStatNoHistory =>
      'Hələ təkrar yoxdur. Burada irəliləyişinizi görmək üçün dəstəni öyrənin.';

  @override
  String flashcardsSpeakField(String field) {
    return '$field səsli oxu';
  }

  @override
  String get speechVoice => 'Səs';

  @override
  String get speechVoiceDefault => 'Avtomatik';

  @override
  String get speechVoiceOnline => 'internet lazımdır';

  @override
  String get speechTest => 'Səsi sına';

  @override
  String get importNext => 'Önizləmə';

  @override
  String get importPreviewTitle => 'Sütunları sahələrlə uyğunlaşdır';

  @override
  String get importIgnoreColumn => 'Nəzərə alma';

  @override
  String importColumn(int n) {
    return 'Sütun $n';
  }

  @override
  String importPreviewSummary(int ready, int invalid) {
    return '$ready kart hazırdır · $invalid natamam sətir ötürüləcək';
  }

  @override
  String get importNeedFrontBack => 'Hansı sütunların ön və arxa tərəf olduğunu seçin.';

  @override
  String get actionMoveUp => 'Yuxarı köçür';

  @override
  String get actionMoveDown => 'Aşağı köçür';

  @override
  String get flashcardsLayoutTitle => 'Kartın tərtibatı';

  @override
  String get flashcardsLayoutHint =>
      'Bu dəstənin əlavə sahələrinin adını dəyişin, gizlədin və ya sırasını dəyişin. Kartların məzmunu heç vaxt dəyişmir.';

  @override
  String flashcardsLayoutShow(String field) {
    return 'Öyrənərkən $field göstər';
  }

  @override
  String get flashcardsLayoutStepReveal => 'Cavabı addım-addım aç';

  @override
  String get flashcardsLayoutStepRevealHint =>
      'Əvvəlcə arxa tərəf görünür; hər əlavə sahə toxunuşla açılır.';

  @override
  String flashcardsRevealNext(String field) {
    return '$field göstər';
  }

  @override
  String flashcardsMediaTooLarge(int mb) {
    return 'Bu fayl $mb MB-dan böyükdür.';
  }

  @override
  String get flashcardsImage => 'Şəkil';

  @override
  String get flashcardsAudio => 'Audio';

  @override
  String get flashcardsAddImage => 'Şəkil əlavə et';

  @override
  String get flashcardsAddAudio => 'Audio əlavə et';

  @override
  String get flashcardsPlayAudio => 'Yazını oxut';

  @override
  String get flashcardsAudioUnavailable => 'Bu yazı bu cihazda oxudula bilməz.';

  @override
  String get flashcardsCustomFields => 'Sahələriniz';

  @override
  String get flashcardsTemplates => 'Şablonlar';

  @override
  String flashcardsNewFieldName(int n) {
    return 'Sahə $n';
  }

  @override
  String get flashcardsAddField => 'Sahə əlavə et';

  @override
  String get flashcardsFieldName => 'Sahənin adı';

  @override
  String get flashcardsFieldLangDefault => 'Tərəfin dili';

  @override
  String get flashcardsTemplateConfirm =>
      'Şablon sahələrin necə göstəriləcəyini təyin edir və öz sahələrini əlavə edir. Kartlarınız və mövcud sahələr olduğu kimi qalır.';

  @override
  String get flashcardsApplyTemplate => 'Tətbiq et';

  @override
  String get templateVocabulary => 'Lüğət';

  @override
  String get templateTwoTranslations => 'İki tərcüməli söz';

  @override
  String get templateQuestionAnswer => 'Sual və cavab';

  @override
  String get templateDefinition => 'Termin və tərif';

  @override
  String get templateGrammar => 'Qrammatika qaydası';

  @override
  String get templateFieldPlural => 'Cəm';

  @override
  String get templateFieldTranslation2 => 'İkinci tərcümə';

  @override
  String get templateFieldSynonyms => 'Sinonimlər';

  @override
  String get templateFieldRule => 'Qayda';

  @override
  String get deckCategory => 'Səviyyə və ya mövzu';

  @override
  String get deckCategoryHint => 'məs. A1, Tibb';

  @override
  String get flashcardsSearchAll => 'Bütün kartlarda axtar';

  @override
  String get flashcardsSearchAllHint => 'Söz, tərcümə, nümunə, qeyd, etiket…';

  @override
  String get flashcardsAllDecks => 'Bütün dəstələr';

  @override
  String get flashcardsAllLanguages => 'Bütün dillər';

  @override
  String get flashcardsLangUnset => 'Dil təyin edilməyib';

  @override
  String get flashcardsLevelUnset => 'Səviyyə və ya mövzu yoxdur';

  @override
  String get flashcardsByLanguage => 'Dilə görə irəliləyiş';

  @override
  String get flashcardsByLevel => 'Səviyyəyə və ya mövzuya görə irəliləyiş';

  @override
  String flashcardsGroupLine(int decks, int cards, int mature, int due, String correct) {
    return '$decks dəstə · $cards kart · $mature mənimsənilib · $due təkrar · $correct düzgün (30 gün)';
  }

  @override
  String get flashcardsRecord => 'Yaz';

  @override
  String get flashcardsRecording => 'Yazılır…';

  @override
  String get flashcardsRecordStop => 'Dayandır və saxla';

  @override
  String get flashcardsMicDenied =>
      'Mikrofona giriş deaktivdir. Yazmaq üçün sistem ayarlarında icazə verin.';

  @override
  String get flashcardsRecordFailed => 'Bu cihazda səs yazmaq mümkün deyil.';

  @override
  String get soundsTitle => 'Səslər';

  @override
  String get soundsNature => 'Təbiət';

  @override
  String get soundsNoise => 'Fokus küyü';

  @override
  String get soundRain => 'Yağış';

  @override
  String get soundStorm => 'İldırımlı yağış';

  @override
  String get soundRiver => 'Çay';

  @override
  String get soundOcean => 'Dəniz dalğaları';

  @override
  String get soundFire => 'Tonqal';

  @override
  String get soundForest => 'Meşə quşları';

  @override
  String get soundNight => 'Yay gecəsi';

  @override
  String get soundWhite => 'Ağ küy';

  @override
  String get soundPink => 'Çəhrayı küy';

  @override
  String get soundBrown => 'Qəhvəyi küy';

  @override
  String get soundsPlay => 'Oxut';

  @override
  String get soundsSleep => 'Yuxu taymeri';

  @override
  String get soundsSleepOff => 'Deaktiv';

  @override
  String soundsSleepAt(String time) {
    return 'Saat $time dayanır';
  }

  @override
  String soundsMixFull(int count) {
    return 'Eyni anda $count səsə qədər oxuna bilər.';
  }

  @override
  String get soundsHint =>
      'Başlamaq üçün səsə toxunun. Bir neçəsini qarışdırın və hər birinin səs səviyyəsini təyin edin.';

  @override
  String get soundsMixer => 'Qarışıq';

  @override
  String soundsVolumeOf(String name) {
    return '$name səs səviyyəsi';
  }

  @override
  String get soundsChannel => 'Təbiət səsləri';

  @override
  String get settingsEndTone => 'Taymerin bitmə səsi';

  @override
  String get toneGentle => 'Yumşaq siqnallar';

  @override
  String get toneBeeps => 'Siqnallar';

  @override
  String get toneWood => 'Taxtaya döymə';

  @override
  String get toneBird => 'Quş səsi';

  @override
  String get toneStream => 'Bulaq';

  @override
  String get toneSystem => 'Telefonun səsi';

  @override
  String get speechOnPhone => 'Bu telefonda';

  @override
  String get speechAllLanguages => 'Bütün dillər';

  @override
  String get speechSearchLanguage => 'Dil axtar';

  @override
  String get speechGetVoices => 'Daha çox səs yüklə';

  @override
  String get speechGetVoicesHint =>
      'Səsi olmayan dillər üçün səsləri telefonun nitq ayarlarından yükləmək olar.';

  @override
  String get speechSettingsFailed => 'Bu telefonda nitq ayarlarını açmaq mümkün olmadı.';

  @override
  String get speechVoiceMissing => 'Səs quraşdırılmayıb';

  @override
  String get speechPause => 'Təkrarlar arası fasilə';

  @override
  String speechSeconds(String seconds) {
    return '$seconds san';
  }

  @override
  String get speechExample => 'Nümunəni cavabla birlikdə oxu';

  @override
  String get flashListen => 'Dinlə';

  @override
  String get flashListenNext => 'Növbəti kart';

  @override
  String get flashListenEmpty => 'Dinləmək üçün kart yoxdur.';

  @override
  String get flashSwapSides => 'Sütunların yerini dəyiş';

  @override
  String get flashPasteCards => 'Kartları yapışdır';

  @override
  String get flashClipboardEmpty => 'Mübadilə buferində mətn yoxdur.';

  @override
  String get flashMenuAdd => 'Kart əlavə et';

  @override
  String get flashMenuDeck => 'Dəstə';

  @override
  String get flashToday => 'Bu gün';

  @override
  String flashTodayAnswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kart cavablandı',
      one: '1 kart cavablandı',
      zero: 'Cavablanmış kart yoxdur',
    );
    return '$_temp0';
  }

  @override
  String get soundForestRain => 'Meşədə yağış';

  @override
  String get autoBackupTitle => 'Avtomatik ehtiyat nüsxələr';

  @override
  String get autoBackupDesc => 'Hər gün bu telefonda; son 7-si saxlanılır';

  @override
  String get autoBackupHint =>
      'Bu nüsxələr bu telefonda qalır və tətbiq silinərsə silinir. Yeni telefona keçmək üçün faylı saxlamaq məqsədilə “Ehtiyat nüsxə”dən istifadə edin.';

  @override
  String get autoBackupNone => 'Hələ avtomatik ehtiyat nüsxə yoxdur. İlki bu gün yaradılır.';

  @override
  String get autoBackupRestore => 'Bərpa et';

  @override
  String autoBackupConfirm(String date) {
    return 'Bütün cari məlumatlar $date tarixli ehtiyat nüsxə ilə əvəz edilsin?';
  }

  @override
  String get autoBackupRestored => 'Bərpa edildi.';

  @override
  String get errorLogTitle => 'Xəta jurnalı';

  @override
  String get errorLogHint =>
      'Nəsə səhv getsə, burada qeyd olunur: yalnız xətanın növü və kodda yeri, heç vaxt sizin məzmununuz. Problemi həll etməyə kömək üçün onu paylaşın.';

  @override
  String get errorLogEmpty => 'Heç bir xəta qeydə alınmayıb.';

  @override
  String get errorLogClear => 'Təmizlə';

  @override
  String get soundsWithFocus => 'Fokus sessiyalarında oxut';

  @override
  String get soundsWithFocusHint =>
      'Qarışığınız fokus sessiyası ilə başlayır və fasilələrdə dayanır.';

  @override
  String get soundsSavedMixes => 'Saxlanmış qarışıqlar';

  @override
  String get soundsSaveMix => 'Bu qarışığı yadda saxla';

  @override
  String get soundsMixNameHint => 'Ad, məs. Yağışlı kitabxana';

  @override
  String soundsDeleteMix(String name) {
    return '“$name” qarışığı silinsin?';
  }

  @override
  String get settingsReviewReminderHint => 'Gündə bir dəfə, yalnız təkrar ediləcək kart olduqda';

  @override
  String get settingsReviewTime => 'Xatırlatma vaxtı';

  @override
  String get shortcutFocus => 'Fokus';

  @override
  String get shortcutNewTask => 'Yeni tapşırıq';

  @override
  String get shortcutReview => 'Kartları təkrarla';

  @override
  String get shortcutSounds => 'Təbiət səsləri';

  @override
  String get myDayTitle => 'Günümə başla';

  @override
  String get myDayHint => 'Gününüz bir baxışda, sonra bir toxunuşla fokus';

  @override
  String myDayTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu gün üçün $count tapşırıq',
      one: 'Bu gün üçün 1 tapşırıq',
      zero: 'Bu gün üçün tapşırıq yoxdur',
    );
    return '$_temp0';
  }

  @override
  String get myDayNoEvents => 'Bu gün başqa tədbir yoxdur';

  @override
  String myDayNextEvent(String title, String time) {
    return 'Növbəti: $title, saat $time';
  }

  @override
  String myDayHabits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vərdiş qalıb',
      one: '1 vərdiş qalıb',
      zero: 'Bütün vərdişlər edildi',
    );
    return '$_temp0';
  }

  @override
  String get myDayBeginFocus => 'Fokus sessiyası ilə başla';

  @override
  String get hijriMonth1 => 'Məhərrəm';

  @override
  String get hijriMonth2 => 'Səfər';

  @override
  String get hijriMonth3 => 'Rəbiüləvvəl';

  @override
  String get hijriMonth4 => 'Rəbiülaxır';

  @override
  String get hijriMonth5 => 'Cəmadiyələvvəl';

  @override
  String get hijriMonth6 => 'Cəmadiyəlaxır';

  @override
  String get hijriMonth7 => 'Rəcəb';

  @override
  String get hijriMonth8 => 'Şaban';

  @override
  String get hijriMonth9 => 'Ramazan';

  @override
  String get hijriMonth10 => 'Şəvval';

  @override
  String get hijriMonth11 => 'Zilqədə';

  @override
  String get hijriMonth12 => 'Zilhiccə';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year h.';
  }

  @override
  String get settingsHijri => 'Hicri tarixlər';

  @override
  String get settingsHijriHint => 'Təqvimdə və əsas ekranda göstərilir (Ümmül-Qura)';

  @override
  String studyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String studyGoalProgress(int done, int goal) {
    return 'Bu gün $done / $goal kart';
  }

  @override
  String get studyGoalReached => 'Gündəlik məqsədə çatıldı. Əhsən!';

  @override
  String get studyWeekTitle => 'Həftəniz';

  @override
  String studyWeekCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '7 gündə $count kart cavablandı',
      one: '7 gündə 1 kart cavablandı',
      zero: '7 gündə cavablanmış kart yoxdur',
    );
    return '$_temp0';
  }

  @override
  String studyWeekFocus(String duration) {
    return '7 gündə $duration fokus';
  }

  @override
  String studyStreakLine(int current, int best) {
    return 'Seriya: $current · Ən yaxşı: $best';
  }

  @override
  String get studyGoalTitle => 'Gündəlik məqsəd (kartlar)';

  @override
  String get studyGoalOff => 'Deaktiv';

  @override
  String get focusDndTitle => 'Fokus zamanı “Narahat etməyin”';

  @override
  String get focusDndHint => 'Hər fokus sessiyası üçün aktivləşir və fasilədə deaktiv olur';

  @override
  String get focusDndNeedsAccess => 'Bundan istifadə üçün telefonun ayarlarında girişə icazə verin';

  @override
  String get voiceInput => 'Yazmaq üçün danışın';

  @override
  String get voiceInputPrompt => 'İndi danışın';

  @override
  String get voiceInputUnavailable =>
      'Səslə yazma bu telefonda əlçatan deyil. Nitq xidməti quraşdırın və ya aktiv edin (məsələn, Google-un Nitq tanıma və sintezi).';

  @override
  String get prayerFajr => 'Sübh';

  @override
  String get prayerSunrise => 'Günəşin doğuşu';

  @override
  String get prayerDhuhr => 'Zöhr';

  @override
  String get prayerAsr => 'Əsr';

  @override
  String get prayerMaghrib => 'Məğrib';

  @override
  String get prayerIsha => 'İşa';

  @override
  String get prayerMethodMwl => 'Dünya Müsəlman Liqası';

  @override
  String get prayerMethodUmmAlQura => 'Ümmül-Qura, Məkkə';

  @override
  String get prayerMethodEgypt => 'Misir Baş İdarəsi';

  @override
  String get prayerMethodJordan => 'İordaniya, Övqaf Nazirliyi';

  @override
  String get prayerMethodKarachi => 'İslam Elmləri Universiteti, Karaçi';

  @override
  String get prayerMethodIsna => 'Islamic Society of North America';

  @override
  String get prayerMethodGulf => 'Körfəz regionu';

  @override
  String get prayerMethodKuwait => 'Küveyt';

  @override
  String get prayerMethodQatar => 'Qətər';

  @override
  String get prayerMethodTurkey => 'Türkiyə, Diyanet';

  @override
  String get prayerMethodSingapore => 'Sinqapur, Malayziya, İndoneziya';

  @override
  String get prayerMethodFrance => 'Fransa (12°)';

  @override
  String get prayerMethodRussia => 'Rusiya, Ruhani İdarə';

  @override
  String prayerNotifTitle(String name) {
    return '$name vaxtıdır';
  }

  @override
  String prayerNotifBody(String time) {
    return 'Namaz vaxtı · $time';
  }

  @override
  String get prayerTitle => 'Namaz vaxtları';

  @override
  String get prayerOffHint =>
      'Namaz vaxtlarını görmək üçün şəhərinizi seçin. Onlar telefonda hesablanır; məkana giriş lazım deyil.';

  @override
  String get prayerChooseCity => 'Şəhər seç';

  @override
  String get prayerCity => 'Şəhər';

  @override
  String get prayerCitySearch => 'Şəhər axtar';

  @override
  String get prayerMethod => 'Hesablama üsulu';

  @override
  String get prayerHanafiAsr => 'Hənəfi əsri (daha gec vaxt)';

  @override
  String get prayerReminders => 'Hər namaz vaxtında bildir';

  @override
  String get prayerPauseFocus => 'Namaz vaxtında fokusu dayandır';

  @override
  String get prayerPauseFocusHint => 'Davam edən sessiya dayanır; namazdan sonra davam edin';

  @override
  String get prayerTurnOff => 'Namaz vaxtlarını deaktiv et';

  @override
  String get prayerAccuracyNote =>
      'Hesablanmış vaxtlar yerli məscidinizdən bir neçə dəqiqə fərqlənə bilər.';

  @override
  String prayerNext(String name, String time) {
    return '$name, saat $time';
  }

  @override
  String get importAnkiNewFormat =>
      'Bu Anki faylı ən yeni formatdan istifadə edir. Anki-də “Support older Anki versions” aktiv olmaqla yenidən ixrac edin, sonra həmin faylı idxal edin.';

  @override
  String get importTemplate => 'Cədvəl şablonu';

  @override
  String get importTemplateFront => 'alma';

  @override
  String get importTemplateBack => 'yumru meyvə';

  @override
  String get importTemplateExample => 'Hər gün bir alma yeyirəm.';

  @override
  String get importTemplateTag => 'yemək';

  @override
  String get starterTitle => 'Başlanğıc dəstələr';

  @override
  String get starterHint =>
      'Dərhal öyrənməyə başlamaq üçün birini əlavə edin. Sonra onu redaktə edə və ya silə bilərsiniz.';

  @override
  String get starterAdd => 'Əlavə et';

  @override
  String get starterWords => 'Gündəlik ingilis sözləri (ərəbcə)';

  @override
  String get starterCapitals => 'Dünya paytaxtları';

  @override
  String get starterElements => 'Kimyəvi elementlər';

  @override
  String get settingsAccent => 'Vurğu rəngi';

  @override
  String get accentViolet => 'Bənövşəyi';

  @override
  String get accentBlue => 'Mavi';

  @override
  String get accentTeal => 'Firuzəyi';

  @override
  String get accentGreen => 'Yaşıl';

  @override
  String get accentRose => 'Çəhrayı';

  @override
  String get accentAmber => 'Kəhrəba';

  @override
  String get settingsFlashTextSize => 'Kart mətninin ölçüsü';

  @override
  String get settingsFlashTextSample => 'Nümunə';

  @override
  String get widgetStartFocus => 'Fokus üçün toxunun';

  @override
  String widgetFocusUntil(String time) {
    return 'Saat $time qədər fokus';
  }

  @override
  String get widgetNoCardsDue => 'Kartlar: hamısı hazırdır';

  @override
  String get faqMyDayQ => '“Günümə başla” nə edir?';

  @override
  String get faqMyDayA =>
      'Gündə bir dəfə əsas ekran bunu təklif edir: bugünkü tapşırıqları, növbəti tədbiri, qalan vərdişləri və təkrar ediləcək kartları görürsünüz, sonra bir toxunuşla fokus sessiyasına başlayırsınız. Sürətli əməliyyatlar üçün tətbiq ikonasını uzun basın və ya fokus vaxtını və təkrar ediləcək kartları görmək üçün əsas ekrana vidcet əlavə edin.';

  @override
  String get faqTasksQ => 'Xatırlatmalı tapşırığı necə əlavə edim?';

  @override
  String get faqTasksA =>
      'Əsas ekranda Yeni tapşırıq və ya Tapşırıqlarda + düyməsinə toxunun. Başlığı yazın və ya mikrofonla deyin, sonra son tarix, vaxt və xatırlatma təyin edin. Gecikmiş tapşırıqlar birinci göstərilir.';

  @override
  String get faqFocusQ => 'Fokus taymeri necə işləyir?';

  @override
  String get faqFocusA =>
      'Pomodoro, geri sayım və ya sərbəst vaxt seçin və Başla düyməsini basın; fasilələr avtomatik gələ bilər. Fokus ekranında sessiya planının altında bitmə səsini və hər sessiya üçün təbiət səslərini seçin. Fokus zamanı “Narahat etməyin”i Ayarlarda aktiv edin.';

  @override
  String get faqSoundsQ => 'Təbiət səslərini qarışdıra bilərəmmi?';

  @override
  String get faqSoundsA =>
      'Altıya qədər real yazını aktiv edin, hər birinin səs səviyyəsini təyin edin və qarışığı adla saxlayın. Onlar arxa planda oxunmağa davam edir və yuxu taymeri onları dayandıra bilər. Musiqi istifadə olunmur.';

  @override
  String get faqCalendarQ => 'Təqvim hicri tarixləri göstərə bilərmi?';

  @override
  String get faqCalendarA =>
      'Bəli. Hicri tarixlər (Ümmül-Qura) ərəb dilində avtomatik göstərilir və Ayarlarda istənilən dil üçün aktiv edilə bilər. Tədbirlər, son tarixli tapşırıqlar və layihə mərhələləri birlikdə görünür.';

  @override
  String get faqFlashcardsQ => 'Təkrar hansı kartları görəcəyimi necə müəyyən edir?';

  @override
  String get faqFlashcardsA =>
      'Yaxşı bildiyiniz kartlar daha uzun fasilələrdən sonra, səhv etdikləriniz isə tezliklə qayıdır (aralıqlı təkrar). Hər cavabı qiymətləndirin: Yenidən, Çətin, Yaxşı və ya Asan. Gündəlik məqsəd qoyun və seriyanı Bu gün kartında qoruyun. Qalan günləri və gündə neçə yeni kart öyrənməli olduğunuzu görmək üçün dəstədə imtahan tarixi təyin edin. Kartları yerinə sürüşdürmək üçün “Mənim sıram” üzrə sıralayın, eşitmək üçün istənilən tərəfdə dinamikə toxunun, sürət və təkrarları Nitq menyusunda təyin edin.';

  @override
  String get faqImportQ => 'Kartları Anki və ya Excel-dən gətirə bilərəmmi?';

  @override
  String get faqImportA =>
      'Bəli. Dəstədə İdxal et seçin, sonra fayl seçin: Anki (.apkg), Excel (.xlsx) və ya CSV, və sütunları uyğunlaşdırın. Kompüterdə kart yazmaq üçün “Cədvəl şablonu”ndan istifadə edin. Anki fayllarındakı şəkillər və səslər idxal edilmir.';

  @override
  String get faqNotesQ => 'Qeydlər nə edə bilər?';

  @override
  String get faqNotesA =>
      'Yoxlama siyahıları və formatlama ilə sərbəst yazın, vacib qeydləri sabitləyin və ya seçilmişlərə əlavə edin, etiketlər əlavə edin və qeydləri tapşırıqlarla əlaqələndirin. Mikrofon düyməsi ilə diktə edə bilərsiniz. Yeni qeyd şablondan başlaya bilər (mühazirə, kitab xülasəsi, gündəlik, həftəlik plan), şəkil düyməsi isə foto əlavə edir.';

  @override
  String get faqHabitsQ => 'Vərdiş seriyaları necə hesablanır?';

  @override
  String get faqHabitsA =>
      'Planlaşdırılmış gündə vərdişin hədəfinə çatdıqda gün sayılır. Vərdişi dayandırmaq seriyanı qoruyur. Hər vərdişin öz xatırlatma vaxtı ola bilər.';

  @override
  String get faqGoalsQ => 'Məqsədlər irəliləyişi necə izləyir?';

  @override
  String get faqGoalsA =>
      'Məqsədə hədəf miqdar və vahid verin, sonra irəliləyişi qeyd edin. Onun kartı nə qədər irəlilədiyinizi və son tarixə qədər nə qədər qaldığını göstərir.';

  @override
  String get faqProjectsQ => 'Layihələr nə üçündür?';

  @override
  String get faqProjectsA =>
      'Tapşırıqları layihədə qruplaşdırın, tarixli mərhələlər əlavə edin və ümumi irəliləyişi izləyin. Mərhələlər təqvimdə də görünür.';

  @override
  String get faqInsightsQ => 'Analitika nəyi göstərir?';

  @override
  String get faqInsightsA =>
      'Fokus vaxtınızı, bitirilmiş tapşırıqları və günlər və həftələr üzrə öyrənməni, yumşaq təkliflərlə. Hər şey telefonunuzda hesablanır.';

  @override
  String get faqSpacesQ => 'Bütün bölmələr haradadır?';

  @override
  String get faqSpacesA =>
      'Məkanlar tətbiqin bütün hissələrini (qeydlər, dəstələr, vərdişlər, məqsədlər, layihələr, səslər və s.) sadalayır ki, əsas panel sadə qalsın.';

  @override
  String get faqBackupQ => 'Məlumatlarımın ehtiyat nüsxəsi necə çıxarılır?';

  @override
  String get faqBackupA =>
      'Tətbiq hər gün səssizcə bu telefonda şifrələnmiş nüsxə saxlayır və son 7-sini qoruyur. Ayarlarda həmçinin parolla qorunan ehtiyat nüsxə faylını ixrac edib başqa telefonda bərpa edə bilərsiniz.';

  @override
  String get faqPrayerQ => 'Namaz vaxtları necə işləyir?';

  @override
  String get faqPrayerA =>
      'Şəhərinizi Ayarlar → Namaz vaxtları bölməsində seçin. Vaxtlar telefonda orada istifadə olunan üsulla hesablanır və siz üsulu və əsr məzhəbini dəyişə bilərsiniz. Hər namazda bildiriş ala bilərsiniz və davam edən fokus sessiyası dayanır.';

  @override
  String get faqPrivacyQ => 'Məlumatlarım harada saxlanılır?';

  @override
  String get faqPrivacyA =>
      'Yalnız telefonunuzda, şifrələnmiş verilənlər bazasında. Hesab və izləmə yoxdur. İnternetdən yalnız özünüzün aktiv etdiyiniz funksiyalar, məsələn, istəyə görə köməkçi istifadə edir.';

  @override
  String get faqAssistantQ => 'Köməkçi nədir?';

  @override
  String get faqAssistantA =>
      'Ayarlarda öz Sİ xidmətinizə qoşduğunuz istəyə görə köməkçi. Standart olaraq deaktivdir və hər hansı qeyd mətnini göndərməzdən əvvəl soruşur.';

  @override
  String get tourPlanTitle => 'Gününüzü planlaşdırın';

  @override
  String get tourPlanBody =>
      'Tapşırıqlar, təqvim və vərdişlər bir sakit yerdə. Hər səhərə “Günümə başla” ilə başlayın.';

  @override
  String get tourFocusTitle => 'Dərin fokus';

  @override
  String get tourFocusBody =>
      'Taymerli sessiyalar, real təbiət səsləri, “Narahat etməyin” və yumşaq bitmə tonları.';

  @override
  String get tourLearnTitle => 'Həmişəlik öyrənin';

  @override
  String get tourLearnBody =>
      'Aralıqlı təkrarlı kartlar, bir çox dildə nitq və Anki və ya Excel-dən idxal.';

  @override
  String get helpTitle => 'Kömək və suallar';

  @override
  String get helpOpen => 'Aç';

  @override
  String get helpTour => 'Tanışlığa bax';

  @override
  String get tourNext => 'Növbəti';

  @override
  String get tourDone => 'Başlayaq';

  @override
  String get transferColTitle => 'Başlıq';

  @override
  String get transferColNotes => 'Qeydlər';

  @override
  String get transferColBody => 'Mətn';

  @override
  String get transferColDue => 'Son tarix';

  @override
  String get transferColPriority => 'Prioritet (0-3)';

  @override
  String get transferColDone => 'Hazır';

  @override
  String get transferColProject => 'Layihə';

  @override
  String get transferColCategory => 'Kateqoriya';

  @override
  String get transferTitle => 'İdxal və ixrac';

  @override
  String get transferSaveAs => 'Belə saxla';

  @override
  String get transferImport => 'Fayldan idxal et';

  @override
  String get transferImportTasksHint =>
      'Excel, CSV və ya Word-də cədvəl. Sütunlar: başlıq, son tarix (2026-12-31), prioritet 0-3, hazır, layihə, qeydlər. Tətbiqdə artıq olan tapşırıqlar ötürülür.';

  @override
  String get transferImportNotesHint =>
      'Word, Markdown və ya mətn faylları qeydə çevrilir. Excel və ya CSV: hər sətirdə bir qeyd (başlıq, mətn).';

  @override
  String get transferSaved => 'Fayl yadda saxlanıldı';

  @override
  String get transferFailed => 'Faylı yaratmaq mümkün olmadı. Heç nə dəyişmədi.';

  @override
  String get transferUnsupported =>
      'Bu faylı burada oxumaq mümkün deyil. Excel, CSV, Word, Markdown və ya mətndən istifadə edin.';

  @override
  String transferImported(int added) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added əlavə edildi',
      one: '1 əlavə edildi',
      zero: 'Əlavə ediləcək yeni heç nə yoxdur',
    );
    return '$_temp0';
  }

  @override
  String get transferFormatText => 'Mətn';

  @override
  String get transferAllNotes => 'Bütün qeydlər';

  @override
  String get transferThisNote => 'Bu qeyd';

  @override
  String get transferDeckFormats => 'Excel, Word və ya PDF kimi saxla';

  @override
  String get faqFilesQ => 'Excel, Word və ya PDF fayllarından istifadə edə bilərəmmi?';

  @override
  String get faqFilesA =>
      'Bəli. Tapşırıqlar və Qeydlərin yuxarısında idxal və ixrac düyməsi (iki ox) var, hər dəstənin isə menyusunda var. Excel, CSV, Word və ya PDF kimi saxlayın və ya Excel, CSV, Word, Markdown və ya mətn fayllarını gətirin. Sütun adları tətbiqin istənilən dilində ola bilər və saxladığınız fayllar həmişə yenidən idxal edilə bilər.';

  @override
  String get tplLecture => 'Mühazirə';

  @override
  String get tplBook => 'Kitab xülasəsi';

  @override
  String get tplJournal => 'Gündəlik';

  @override
  String get tplWeek => 'Həftəlik plan';

  @override
  String get tplLectureBody => '## Əsas məqamlar\n- \n\n## Suallar\n- [ ] \n\n## Xülasə\n';

  @override
  String get tplBookBody =>
      '## Əsas fikir\n\n## Nə öyrəndim\n- \n\n## Sitatlar\n> \n\n## Tətbiq etmək üçün\n- [ ] \n';

  @override
  String get tplJournalBody => '## Minnətdaram\n- \n\n## Bugünkü fokus\n- [ ] \n\n## Qeydlər\n';

  @override
  String get tplWeekBody =>
      '## Bu həftənin məqsədləri\n- [ ] \n\n### Şənbə\n- [ ] \n\n### Bazar\n- [ ] \n\n### Bazar ertəsi\n- [ ] \n\n### Çərşənbə axşamı\n- [ ] \n\n### Çərşənbə\n- [ ] \n\n### Cümə axşamı\n- [ ] \n\n### Cümə\n- [ ] \n';

  @override
  String get tplHint => 'Şablondan başla';

  @override
  String get noteImage => 'Şəkil';

  @override
  String get noteAddImage => 'Şəkil əlavə et';

  @override
  String get noteImageUnreadable => 'Bu fayl tətbiqin oxuya biləcəyi şəkil deyil.';

  @override
  String get noteImageTooLarge => 'Bu şəkil çox böyükdür.';

  @override
  String get examSet => 'İmtahan tarixini təyin et';

  @override
  String get examDate => 'İmtahan tarixi';

  @override
  String get examToday => 'İmtahan bu gündür. Uğurlar!';

  @override
  String examInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'İmtahana $count gün qalıb',
      one: 'İmtahan sabahdır',
    );
    return '$_temp0';
  }

  @override
  String examNewPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gündə $count yeni kart öyrənin',
      one: 'gündə 1 yeni kart öyrənin',
    );
    return '$_temp0';
  }

  @override
  String get examAllLearnt => 'bütün kartlar öyrənilib, təkrara davam edin';

  @override
  String examRaiseLimit(int count) {
    return 'Gündə $count yeni kart göstər';
  }

  @override
  String get backupDriveHint =>
      'Nüsxəni onlayn saxlamaq üçün növbəti açılan saxlama ekranında Google Drive-ı (və ya başqa bulud tətbiqini) seçin.';

  @override
  String get flashShareDeck => 'Dəstəni dostla paylaş';

  @override
  String get flashReorderHint => 'Kartı köçürmək üçün tutacağı tutub sürüşdürün.';

  @override
  String get flashDragHandle => 'Köçürmək üçün sürüşdürün';

  @override
  String get reportTitle => 'Aylıq hesabat';

  @override
  String get reportFocus => 'Fokus vaxtı';

  @override
  String reportSessions(int count) {
    return '$count sessiya';
  }

  @override
  String reportBestDay(String day, String time) {
    return 'Ən yaxşı gün: $day ($time)';
  }

  @override
  String reportActiveDays(int count) {
    return '$count aktiv gün';
  }

  @override
  String get reportCards => 'Təkrarlanmış kartlar';

  @override
  String reportCardsKnown(String percent) {
    return '$percent yadda qalıb';
  }

  @override
  String get reportTasks => 'Tamamlanmış tapşırıqlar';

  @override
  String get reportHabits => 'Vərdiş qeydləri';

  @override
  String get reportEmpty => 'Bu ay hələ heç nə qeydə alınmayıb.';

  @override
  String get reportSave => 'PDF və ya Word kimi saxla';

  @override
  String get reportPrevMonth => 'Əvvəlki ay';

  @override
  String get reportNextMonth => 'Növbəti ay';

  @override
  String get careTitle => 'Telefon və məlumatlara qulluq';

  @override
  String get storageTitle => 'Yaddaş';

  @override
  String get storageSubtitle => 'Nə yer tutur və istifadə olunmayan şəkillərin təmizlənməsi';

  @override
  String get storagePictures => 'Qeydlərdəki şəkillər';

  @override
  String get storageCardMedia => 'Kartlardakı şəkillər və audio';

  @override
  String get storageText => 'Qeydlərin mətni';

  @override
  String get storageFree => 'Telefonda boş yer';

  @override
  String get storageLow =>
      'Telefonunuz demək olar ki, doludur. Ehtiyat nüsxələrin və xatırlatmaların işləməyə davam etməsi üçün yer boşaldın.';

  @override
  String storageUnused(int count, String size) {
    return '$count istifadə olunmayan şəkil ($size)';
  }

  @override
  String get storageNoUnused => 'İstifadə olunmayan şəkil yoxdur. Hər şey qaydasındadır.';

  @override
  String get storageClean => 'İstifadə olunmayan şəkilləri sil';

  @override
  String storageCleaned(int count) {
    return '$count şəkil silindi';
  }

  @override
  String get storageHint =>
      'Şəkil yalnız heç bir qeyd onu göstərmədikdə, səbətdəki qeydlər də daxil olmaqla, istifadə olunmayan sayılır.';

  @override
  String get batteryTitle => 'Xatırlatmalar işləsin';

  @override
  String get batterySubtitle =>
      'Bəzi telefonlar tətbiqləri arxa planda dayandırır. Öz telefonunuzu yoxlayın.';

  @override
  String get batteryStatusOk =>
      'Batareyaya qənaət bu tətbiqi məhdudlaşdırmır. Xatırlatmalar və səslər vaxtında gəlməlidir.';

  @override
  String get batteryStatusLimited =>
      'Batareyaya qənaət bu tətbiqi arxa planda dayandıra bilər, buna görə xatırlatmalar və səslər gecikə və ya gəlməyə bilər.';

  @override
  String get batteryOpen => 'Batareya ayarlarını aç';

  @override
  String get batteryOpenApp => 'Tətbiq ayarlarını aç';

  @override
  String get batteryGeneric =>
      'Batareya ayarlarında bu tətbiqi seçin və “Məhdudiyyətsiz” (və ya “Optimallaşdırma”) seçin.';

  @override
  String get batteryXiaomi =>
      'Xiaomi / Redmi / POCO: həmçinin Təhlükəsizlik › İcazələr › Avtomatik başlatma bölməsini açın və bu tətbiqi aktiv edin, batareya qənaətini isə “Məhdudiyyət yoxdur” edin.';

  @override
  String get batteryOppo =>
      'Oppo / Realme / OnePlus: Batareya › bu tətbiq bölməsini açın və arxa plan fəaliyyətinə və avtomatik başlatmaya icazə verin; tətbiqi son tətbiqlər siyahısında kilidləyin.';

  @override
  String get batterySamsung =>
      'Samsung: Batareya › Arxa plan istifadəsi limitləri: bu tətbiqi yatan və dərin yatan tətbiqlərdən çıxarın.';

  @override
  String get batteryHuawei =>
      'Huawei / Honor: Tətbiqlərin başladılması › bu tətbiq › əl ilə idarə et və avtomatik başlatmaya, ikinci dərəcəli başlatmaya və arxa planda işləməyə icazə verin.';

  @override
  String get batteryVivo =>
      'Vivo / iQOO: Batareya › Arxa planda enerji sərfi › bu tətbiqə icazə verin və icazələrdə avtomatik başlatmanı aktiv edin.';

  @override
  String get whatsNewTitle => 'Yeniliklər';

  @override
  String get whatsNewSubtitle => 'Son dəyişikliklər bir neçə sətirdə';

  @override
  String get whatsNewDone => 'Aydındır';

  @override
  String get whatsNewOrderTitle => 'Kartları öz sıranızla sürüşdürün';

  @override
  String get whatsNewOrderBody =>
      'Dəstədə Sırala › Mənim sıram seçin, sonra tutacağı tutub sürüşdürün.';

  @override
  String get whatsNewSpeechTitle => 'Kartın hər tərəfində dinamik';

  @override
  String get whatsNewSpeechBody =>
      'Sözü və ya tərcüməni eşitmək üçün ona toxunun. Sürət, təkrarlar və səs təkrar menyusundadır. Dil mətnə görə müəyyən edilir.';

  @override
  String get whatsNewReportTitle => 'Aylıq hesabat';

  @override
  String get whatsNewReportBody =>
      'Analitikada ayı görmək və onu PDF və ya Word kimi saxlamaq üçün hesabat ikonasına toxunun.';

  @override
  String get whatsNewCareTitle => 'Telefon və məlumatlara qulluq';

  @override
  String get whatsNewCareBody =>
      'Ayarlarda indi şəkil təmizləmə ilə yaddaş səhifəsi və telefonunuzun markası üçün batareya bələdçisi var.';

  @override
  String get whatsNewSoundTitle => 'Daha sakit səslər';

  @override
  String get whatsNewSoundBody =>
      'Təbiət səsləri daha yumşaq və sakitdir, şəkilli kartlar isə daha gözəldir.';

  @override
  String autoBackupCheckOk(String date) {
    return '$date yoxlanıldı: son ehtiyat nüsxə düzgün açılır.';
  }

  @override
  String autoBackupCheckFixed(String date) {
    return '$date yoxlanıldı: zədələnmiş ehtiyat nüsxə tapıldı və yenisi ilə əvəz edildi.';
  }

  @override
  String autoBackupCheckFailed(String date) {
    return '$date yoxlanıldı: son ehtiyat nüsxəni açmaq mümkün olmadı. Ayarlardan ehtiyat nüsxə faylını özünüz saxlayın.';
  }

  @override
  String smartReviewTimeTitle(String time) {
    return 'Adətən saat $time radələrində öyrənirsiniz';
  }

  @override
  String get smartReviewTimeUse => 'İstifadə et';

  @override
  String get widgetNewNote => 'Yeni qeyd';

  @override
  String get noteConnections => 'Etiketlər, keçidlər və tapşırıqlar';

  @override
  String get navCards => 'Kartlar';

  @override
  String get studyAnswerWay => 'Necə cavab vermək';

  @override
  String get studyMorePractice => 'Əlavə məşq';

  @override
  String get studySessionSettings => 'Sessiya ayarları';

  @override
  String get focusAdjustTitle => 'Sessiyanız';

  @override
  String get focusPresetsTitle => 'Hazır';

  @override
  String get focusPresetStudy => 'Öyrənmə';

  @override
  String get focusPresetDeep => 'Dərin iş';

  @override
  String get focusPresetQuick => 'Sürətli sprint';

  @override
  String get focusPresetReading => 'Oxu';

  @override
  String get focusPresetWorkout => 'Məşq raundları';

  @override
  String get focusAdjustMinutes => 'Fokus müddəti';

  @override
  String get focusAdjustBreak => 'Fasilə müddəti';

  @override
  String get focusAdjustRounds => 'Raundlar';

  @override
  String get focusRoundsOpen => 'Limit yoxdur';

  @override
  String focusMinutesShort(String n) {
    return '$n dəq';
  }

  @override
  String get focusTapToAdjust => 'Vaxtı dəyişmək üçün toxunun';

  @override
  String get flashArrangeDecks => 'Dəstələri düz';

  @override
  String speechVoiceNumber(String n) {
    return 'Səs $n';
  }

  @override
  String focusFlowBreakOffer(String m) {
    return 'Yaxşı axın. $m dəq istirahət?';
  }

  @override
  String get focusFlowBreakStart => 'Fasiləyə başla';

  @override
  String get focusCalmPacing => 'Sakit temp';

  @override
  String get focusCalmPacingHint => 'Yalnız tam dəqiqələr və halqa, saniyələr yoxdur';

  @override
  String get focusImmersive => 'Dalma rejimi';

  @override
  String notesMovedToNotebook(String name) {
    return '$name dəftərinə köçürüldü';
  }

  @override
  String get notesDragHint => 'Qeydi tutub dəftərin üzərinə sürüşdürün';

  @override
  String get wordsTitle => 'Sözlərin adını dəyiş';

  @override
  String get wordsSubtitle => 'Tətbiqdəki istənilən mətn üçün öz sözünüz';

  @override
  String get wordsHint =>
      'Dəyişmək üçün mətnə toxunun. Sözləriniz yalnız bu dilə aiddir və ehtiyat nüsxələrdə saxlanılır.';

  @override
  String get wordsSearch => 'Mətn axtar';

  @override
  String get wordsChangedOnly => 'Yalnız dəyişdirilənlər';

  @override
  String wordsOriginal(String text) {
    return 'Orijinal: $text';
  }

  @override
  String get wordsReset => 'Orijinaldan istifadə et';

  @override
  String get wordsResetAll => 'Bütün sözləri sıfırla';

  @override
  String get wordsResetAllConfirm => 'Bu dildəki bütün mətnlər orijinala qayıdır.';

  @override
  String get wordsNone => 'Mətn tapılmadı';

  @override
  String get settingsLanguageSearch => 'Dil axtar';

  @override
  String get settingsLanguageNoMatch => 'Uyğun dil yoxdur';

  @override
  String get soundsMyMusic => 'Audio faylınız';

  @override
  String get soundsMusicHint =>
      'Telefonunuzdan audio faylı oxudun. Heç nə kopyalanmır və yüklənmir.';

  @override
  String get soundsChooseMusic => 'Audio seçin';

  @override
  String get soundsRemoveMusic => 'Audionu sil';

  @override
  String get wordPacksTitle => 'Dil öyrən';

  @override
  String get wordPacksHint =>
      'Mövzulara görə söz siyahıları. Yalnız istədiyiniz dili yükləyin, sonra kartları sərbəst redaktə edin və ya silin.';

  @override
  String get wordPacksFailed => 'Yükləmək alınmadı. Bağlantını yoxlayın.';

  @override
  String get wordPacksEmpty => 'Bu dil üçün sözlər hələ hazırlanır.';

  @override
  String get flashViewTable => 'Cədvəl';

  @override
  String get flashViewCards => 'Kartlar';

  @override
  String get flashSort => 'Sırala';

  @override
  String get flashSortNewest => 'Ən yenilər əvvəlcə';

  @override
  String get flashSortAlpha => 'A-dan Z-yə';

  @override
  String get flashSortDue => 'Təkrar ediləcəklər əvvəlcə';

  @override
  String get flashSortHard => 'Ən çətinlər əvvəlcə';

  @override
  String get flashStudyNow => 'Öyrən';

  @override
  String get flashSortManual => 'Mənim sıram (sürüşdür)';

  @override
  String get flashReorderNeedsAll => 'Kartları sürüşdürmək üçün axtarışı və filtrləri təmizləyin.';

  @override
  String get flashDeckActions => 'Dəstə seçimləri';

  @override
  String get starterBrowse => 'Hazır dəstələr';

  @override
  String get starterBrowseHint => 'Bir toxunuşla əlavə edin və öyrənməyə başlayın';

  @override
  String get dashOpenDecks => 'Kartlarınızı açın';

  @override
  String get flashGamesTitle => 'Oyunlar';

  @override
  String get gameMatchTitle => 'Cütləri uyğunlaşdır';

  @override
  String get gameDrillTitle => 'Sürətli məşq';

  @override
  String get gameMatchHint => 'Sözə, sonra onun mənasına toxunun.';

  @override
  String get gameNeedCards => 'Bu oyunu oynamaq üçün ən azı 4 kart əlavə edin.';

  @override
  String get gamePlayAgain => 'Yenidən oyna';

  @override
  String get gameTypeTitle => 'Cavabı yaz';

  @override
  String get gameTypeUnsupported =>
      'Bu kartları yazmaq çətindir (kanci və ya kana). «Cütləri uyğunlaşdır» və ya «Sürətli məşq» sınayın.';

  @override
  String gameBest(int percent) {
    return 'Ən yaxşı: $percent%';
  }

  @override
  String get gameDailyTitle => 'Gündəlik raund';

  @override
  String get gameDailyHint => 'Hər dəstdən ən çətin 10 kartınız.';

  @override
  String get gameBlitzTitle => 'Vaxtlı çağırış';

  @override
  String get gameLevelBronze => 'Bürünc';

  @override
  String get gameLevelSilver => 'Gümüş';

  @override
  String get gameLevelGold => 'Qızıl';

  @override
  String get gameSentenceTitle => 'Cümləni tamamla';

  @override
  String get gameNeedSentences =>
      'Bu oyunu oynamaq üçün nümunə cümləsində sözü olan ən azı 4 kart əlavə edin.';

  @override
  String get gameStatsTitle => 'Oyunlar';

  @override
  String gameRoundsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count raund',
      one: '1 raund',
    );
    return '$_temp0';
  }

  @override
  String get faqGamesQ => 'Oyunlar nədir?';

  @override
  String get faqGamesA =>
      'Altı oyun dəstə baxış cədvəlinizə toxunmadan məşq etdirir. Gündəlik raund bütün dəstlərin ən çətin kartlarını qarışdırır. Medallar ən yaxşı nəticəni göstərir: bürünc 60%, gümüş 80%, qızıl 95%.';

  @override
  String get inviteFriendTitle => 'Dostunu dəvət et';

  @override
  String gameShareChallenge(int right, int total, String game) {
    return '\"$game\" oyununda $total sualdan $right düz cavab verdim. Məni keçə bilərsən?';
  }

  @override
  String get notifDailyRoundTitle => 'Gündəlik raund hazırdır';

  @override
  String get notifDailyRoundBody => 'Qısa oyun sözlərinizi təzə saxlayır.';

  @override
  String get settingsDailyRoundReminder => 'Gündəlik raund xatırlatması';

  @override
  String get settingsDailyRoundReminderHint =>
      'Gündə bir dəfə, yalnız 4 kart oynanıla biləndə. Susmaya görə söndürülüb.';

  @override
  String get packTopicHome => 'Ev';

  @override
  String get packTopicLife => 'Həyat';

  @override
  String get packTopicStudy => 'Təhsil';

  @override
  String get packTopicWorld => 'Dünya';

  @override
  String get packTopicStudyWork => 'Təhsil və iş';

  @override
  String get packTopicDailyLife => 'Gündəlik həyat';

  @override
  String get packTopicBasics => 'Əsaslar';

  @override
  String get packTopicAdvanced => 'Qabaqcıl mövzular';

  @override
  String get packTopicTravel => 'Səyahət';

  @override
  String get packTopicWork => 'İş';

  @override
  String get packTopicHealth => 'Sağlamlıq';

  @override
  String get packTopicCareerTravel => 'Karyera və səyahət';

  @override
  String get packTopicSocietyTech => 'Cəmiyyət və texnologiya';

  @override
  String get packTopicFoodDrink => 'Yemək və içki';

  @override
  String get notifBriefTitle => 'Gününüz';

  @override
  String notifBriefTasks(int count) {
    return 'Bugünkü tapşırıqlar: $count';
  }

  @override
  String notifBriefCards(int count) {
    return 'Təkrar kartları: $count';
  }

  @override
  String notifBriefPrayer(String name, String time) {
    return 'Növbəti namaz: $name $time';
  }

  @override
  String get settingsMorningBrief => 'Səhər xülasəsi';

  @override
  String get settingsMorningBriefHint =>
      'Bugünkü tapşırıqlar, təkrar kartları və növbəti namaz bir bildirişdə';

  @override
  String get settingsMorningBriefTime => 'Xülasə vaxtı';

  @override
  String get reviewTrickyWord => 'Çətin söz';

  @override
  String get reviewCalmVisuals => 'Vizual rahatlıq';

  @override
  String get reviewTravelMode => 'Səyahət rejimi';

  @override
  String get engagePromptTitle => 'Deep Focus sizə kömək edir?';

  @override
  String get engagePromptBody =>
      'Təhsilinizə kömək edirsə, sürətli qiymətləndirmə və ya dostla paylaşmaq bizim üçün çox dəyərlidir.';

  @override
  String get engageRate => 'Tətbiqi qiymətləndir';

  @override
  String get engageDone => 'Bir daha soruşma';

  @override
  String engageShareAchievement(int minutes) {
    return 'Deep Focus-da indicə $minutes dəqiqəlik diqqəti yayındırmayan fokus sessiyasını tamamladım 🎯\nOflayn dərs taymeri, ağıllı kartlar və gündəlik planlaşdırıcı:';
  }

  @override
  String get engageShareGeneral =>
      'Deep Focus ilə daha ağıllı oxuyuram — oflayn Pomodoro taymeri, ağıllı kartlar və tapşırıqlar bir sakit tətbiqdə 📚✨\nGoogle Play-də pulsuz sınayın:';

  @override
  String engageShareStreak(int days) {
    return 'Deep Focus-da $days günlük dərs seriyasına çatdım 📚✨\nFokus vərdişini pulsuz qur:';
  }

  @override
  String get engageShareNotes =>
      'Deep Focus ilə hazırladığım dərs qeydlərini paylaşıram 📖💡\nGoogle Play-dən pulsuz yüklə və oflayn ağıllı oxu:';

  @override
  String get engageShareChallenge =>
      'Bugünkü dərs çağırışı: neçə dəqiqə fokuslana bilərsən? ⏱️🚀\nDeep Focus-da mənə qoşul (pulsuz oflayn taymer və kartlar):';

  @override
  String engageShareBadge(String badge) {
    return 'Deep Focus-da “$badge” nişanını qazandım 🏅\nFokus vərdişini pulsuz qur:';
  }

  @override
  String engageStreakTitle(int days) {
    return '$days günlük dərs seriyası!';
  }

  @override
  String get engageBadgeFocus => '5 saat fokus';

  @override
  String get engageBadgeCards => '100 kart təkrarlandı';

  @override
  String get engageInviteStudy => 'Dostunu birgə oxumağa dəvət et';

  @override
  String engageShareWeekly(String time) {
    return 'Bu həftə Deep Focus ilə $time diqqətlə çalışdım 📚✨\nFokus vərdişini pulsuz qur:';
  }

  @override
  String get flashSubtitle => 'Kartlarını təşkil et və ağıllı öyrən';

  @override
  String get tasksAddNewButton => 'Yeni tapşırıq əlavə et';

  @override
  String get focusReset => 'Sıfırla';

  @override
  String backupLast(String when) {
    return 'Son ehtiyat nüsxə: $when';
  }

  @override
  String get backupTitle => 'Məlumatlarımı ehtiyat nüsxələ';

  @override
  String get backupDesc => 'Hər şeyin nüsxəsi. Parol məcburi deyil.';

  @override
  String backupPasswordOptionalHint(int count) {
    return 'İstəyə bağlı. Parolsuz üçün boş buraxın və ya ən azı $count simvol istifadə edin. İtirilmiş parol bərpa olunmur.';
  }

  @override
  String get engageShareTasks =>
      'Günümü Deep Focus ilə planlaşdırıram — tapşırıqlar və sakit fokus taymeri bir sadə tətbiqdə ✅\nGoogle Play-də pulsuz sınayın:';

  @override
  String get engageShareGoals =>
      'Deep Focus ilə məqsədlərimə doğru irəliləyirəm — kiçik addımlar, sakit izləmə 🎯\nGoogle Play-də pulsuz sınayın:';

  @override
  String get engageShareSounds =>
      'Deep Focus-da sakit təbiət səsləri ilə fokuslanıram — yağış, okean dalğaları və meşə quşları 🌿\nGoogle Play-də pulsuz sınayın:';

  @override
  String get pairTitle => 'Dil cütü';

  @override
  String get pairLearn => 'Öyrənirəm';

  @override
  String get pairMine => 'Dilim';

  @override
  String get pairSwap => 'Dilləri dəyiş';

  @override
  String get sectionsMyWords => 'Mənim sözlərim';

  @override
  String get sectionsBrowse => 'Bölmələr';

  @override
  String get sectionsAll => 'Bütün sözlər';

  @override
  String get sectionsAsCards => 'Kart kimi göstər';

  @override
  String get sectionsAsList => 'Siyahı kimi göstər';

  @override
  String get sectionsNew => 'Yeni bölmə';

  @override
  String get sectionsName => 'Bölmənin adı';

  @override
  String get sectionsHidden => 'Gizli bölmələr';

  @override
  String get sectionsHide => 'Gizlət';

  @override
  String get sectionsRename => 'Adını dəyiş';

  @override
  String get sectionsMerge => 'Birləşdir…';

  @override
  String get sectionsMove => 'Bölməyə köçür';

  @override
  String get sectionsStudyThis => 'Bu bölməni öyrən';

  @override
  String get sectionsStudyAll => 'Hamısını öyrən';

  @override
  String get sectionsEmpty => 'Burada hələ heç nə yoxdur';

  @override
  String get sectionsShowStats => 'Statistikanı yuxarıda göstər';

  @override
  String get moduleReading => 'Oxu studiyası';

  @override
  String get readingEmpty => 'Oxuma və dinləmə məşqi üçün mətn yapışdırın və ya fayl idxal edin.';

  @override
  String get readingAddText => 'Mətn əlavə et';

  @override
  String get readingPasteHint => 'Mətninizi bura yapışdırın və ya yazın';

  @override
  String get readingCleanText => 'Mətni təmizlə';

  @override
  String get readingTitleHint => 'Başlıq (könüllü)';

  @override
  String get readingImportFile => 'Fayl idxal et';

  @override
  String readingFormats(String formats) {
    return 'Dəstəklənən fayllar: $formats';
  }

  @override
  String get readingSaveRead => 'Saxla və oxu';

  @override
  String get readingDeleteText => 'Bu mətn silinsin?';

  @override
  String get readingProblemEncrypted => 'Bu PDF qorunur, ona görə oxunmur.';

  @override
  String get readingProblemTooLarge => 'Bu fayl açmaq üçün çox böyükdür (limit 40 MB).';

  @override
  String get readingTruncated => 'Mətn çox uzun idi, ona görə yalnız ilk hissəsi saxlandı.';

  @override
  String get readingModeWord => 'Söz';

  @override
  String get readingModePhrase => 'İfadə';

  @override
  String get readingModeSentence => 'Cümlə';

  @override
  String get readingModeParagraph => 'Abzas';

  @override
  String readingTimeLeft(String time) {
    return '$time qalıb';
  }

  @override
  String get readingPracticeTitle => 'Məşq';

  @override
  String get readingRamp => 'Tədricən sürətlənmə';

  @override
  String get readingBookmarks => 'Əlfəcinlər';

  @override
  String get readingChapters => 'Fəsillər';

  @override
  String get readingAutoScroll => 'Oxunuşu izlə';

  @override
  String get readingFocusDim => 'Mətnin qalan hissəsini solğunlaşdır';

  @override
  String get readingStyleTitle => 'Mətn üslubu';

  @override
  String get readingFont => 'Şrift';

  @override
  String get readingAuto => 'Avtomatik';

  @override
  String get readingFontSerif => 'Serifli';

  @override
  String get readingFontSans => 'Serifsiz';

  @override
  String get readingSize => 'Ölçü';

  @override
  String get readingWeight => 'Qalınlıq';

  @override
  String get readingLineSpacing => 'Sətir aralığı';

  @override
  String get readingLetterSpacing => 'Hərf aralığı';

  @override
  String get readingWordSpacing => 'Söz aralığı';

  @override
  String get readingMargins => 'Yan boşluqlar';

  @override
  String get readingAlign => 'Düzləndirmə';

  @override
  String get readingAlignCenter => 'Mərkəz';

  @override
  String get readingAlignJustify => 'Enə görə';

  @override
  String get readingPageColor => 'Səhifə rəngi';

  @override
  String get readingTextColor => 'Mətn rəngi';

  @override
  String get readingHighlight => 'Vurğu';

  @override
  String get readingCustomTint => 'Fərdi açıq çalar';

  @override
  String get readingContrastWarn => 'Bu rəngi bu səhifədə oxumaq çətin olar.';

  @override
  String get readingDuck => 'Danışarkən təbiət səslərini azalt';

  @override
  String get readingSlowListen => 'Yavaş dinlə';

  @override
  String get readingSaveCard => 'Kart kimi saxla';

  @override
  String get sectionsPhrases => 'İfadələr';

  @override
  String get sectionsReorder => 'Bölmələri sırala';

  @override
  String get listenSpeakTarget => 'Öyrəndiyim dil';

  @override
  String get listenSpeakNative => 'Doğma dilim';

  @override
  String get listenSpeakBoth => 'Hər iki dil';

  @override
  String get focusBackground => 'Fon';

  @override
  String get focusBgColors => 'Düz rənglər';

  @override
  String get focusBgDefault => 'Defolt şəkil';

  @override
  String get faqReadingQ => 'Öz mətnlərimi necə oxuyum?';

  @override
  String get faqReadingA =>
      'Oxu studiyasını açın, mətn və ya fayl əlavə edin və öz üsulunuzla oxuyun. Cümləyə toxunub dinləyin və kart kimi saxlayın. Oxuyarkən sakit təbiət səsləri çala bilər.';
}
