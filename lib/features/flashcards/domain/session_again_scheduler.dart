/// يجدول بطاقة الخطأ داخل الجلسة بعد فجوة بطاقات محددة لتجنب التكرار الممل.
class SessionAgainScheduler {
  const SessionAgainScheduler({this.gap = 3}) : assert(gap >= 0);

  final int gap;

  /// يحدد الفهرس الجديد لإدراج البطاقة المتعثرة ضمن قائمة الجلسة المتبقية.
  int nextInsertIndex({
    required int currentIndex,
    required int remainingCount,
  }) {
    if (remainingCount <= 0) return currentIndex;
    final desired = currentIndex + 1 + gap;
    final maxAllowed = currentIndex + 1 + remainingCount;
    return desired.clamp(currentIndex + 1, maxAllowed).toInt();
  }
}
