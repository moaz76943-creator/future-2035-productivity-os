part of '../settings_repository.dart';

/// Tolerant decoding of stored settings: unknown or mistyped keys fall back to defaults.
AppSettings _settingsFromJson(Map<String, Object?> j) {
  const d = AppSettings();
  T read<T>(String k, T fallback) {
    final v = j[k];
    return v is T ? v : fallback;
  }

  return AppSettings(
    localeTag: j['localeTag'] as String?,
    theme: ThemePreference.values.asNameMap()[j['theme']] ?? d.theme,
    reduceMotion: read('reduceMotion', d.reduceMotion),
    workMinutes: read('workMinutes', d.workMinutes).clamp(1, 240),
    shortBreakMinutes: read('shortBreakMinutes', d.shortBreakMinutes).clamp(1, 60),
    longBreakMinutes: read('longBreakMinutes', d.longBreakMinutes).clamp(1, 120),
    longBreakEvery: read('longBreakEvery', d.longBreakEvery).clamp(2, 12),
    autoStartBreaks: read('autoStartBreaks', d.autoStartBreaks),
    autoStartFocus: read('autoStartFocus', d.autoStartFocus),
    sessionRounds: read('sessionRounds', d.sessionRounds).clamp(0, 99),
    skipLastBreak: read('skipLastBreak', d.skipLastBreak),
    focusPresets: [
      for (final p in (j['focusPresets'] as List?) ?? const [])
        if (p is Map) ?FocusPreset.tryParse(p.cast<String, Object?>()),
    ].take(FocusPreset.maxCount).toList(),
    flashSpeechRepeat: read('flashSpeechRepeat', d.flashSpeechRepeat).clamp(1, 9),
    flashSpeechRatePercent: read('flashSpeechRatePercent', d.flashSpeechRatePercent).clamp(50, 200),
    flashAutoSpeak: read('flashAutoSpeak', d.flashAutoSpeak),
    flashStudyMode: read('flashStudyMode', d.flashStudyMode),
    flashSessionSize: read('flashSessionSize', d.flashSessionSize).clamp(0, 500),
    flashOrder: read('flashOrder', d.flashOrder),
    flashVoices: {
      for (final e in ((j['flashVoices'] as Map?) ?? const {}).entries)
        if (e.key is String && e.value is String) e.key as String: e.value as String,
    },
    flashSpeechPauseTenths: read('flashSpeechPauseTenths', d.flashSpeechPauseTenths).clamp(0, 50),
    flashSpeakExample: read('flashSpeakExample', d.flashSpeakExample),
    focusSound: read('focusSound', d.focusSound),
    focusEndTone: read('focusEndTone', d.focusEndTone),
    focusSounds: read('focusSounds', d.focusSounds),
    dailyFocusTargetMinutes: read('dailyFocusTargetMinutes', d.dailyFocusTargetMinutes),
    weeklyFocusTargetMinutes: read('weeklyFocusTargetMinutes', d.weeklyFocusTargetMinutes),
    notificationsEnabled: read('notificationsEnabled', d.notificationsEnabled),
    quietHoursEnabled: read('quietHoursEnabled', d.quietHoursEnabled),
    quietStartMinute: read('quietStartMinute', d.quietStartMinute),
    quietEndMinute: read('quietEndMinute', d.quietEndMinute),
    reviewReminderMinute: read('reviewReminderMinute', d.reviewReminderMinute),
    reviewReminderOn: read('reviewReminderOn', d.reviewReminderOn),
    dailyRoundReminderOn: read('dailyRoundReminderOn', d.dailyRoundReminderOn),
    morningBriefOn: read('morningBriefOn', d.morningBriefOn),
    morningBriefMinute: read('morningBriefMinute', d.morningBriefMinute).clamp(0, 24 * 60 - 1),
    hijri: read('hijri', d.hijri),
    dailyCardGoal: read('dailyCardGoal', d.dailyCardGoal).clamp(0, 1000),
    focusDnd: read('focusDnd', d.focusDnd),
    prayer: PrayerSettings.fromJson(j['prayer']),
    // Before the 2026 lagoon design the default was violet: move untouched installs over.
    accent: AppAccents.migrate(
      j['design'] == null && j['accent'] == 'violet' ? d.accent : read('accent', d.accent),
    ),
    flashTextPercent: read('flashTextPercent', d.flashTextPercent).clamp(80, 160),
    onboardingDone: read('onboardingDone', d.onboardingDone),
    assistantEnabled: read('assistantEnabled', d.assistantEnabled),
    assistantRemoteConsent: read('assistantRemoteConsent', d.assistantRemoteConsent),
    assistantEndpoint: read('assistantEndpoint', d.assistantEndpoint),
    assistantModel: read('assistantModel', d.assistantModel),
    dashboardSections:
        (j['dashboardSections'] as List?)?.whereType<String>().toList() ?? d.dashboardSections,
  );
}
