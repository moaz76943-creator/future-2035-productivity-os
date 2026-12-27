import '../../../core/database/app_database.dart' show ProjectRow;

class DayValue {
  const DayValue(this.day, this.value);
  final DateTime day;
  final double value;
}

class ProjectSlice {
  const ProjectSlice({
    required this.projectId,
    required this.name,
    required this.color,
    required this.seconds,
  });
  final String? projectId;
  final String name;
  final int? color;
  final int seconds;
}

class ProjectCompletion {
  const ProjectCompletion(this.project, this.total, this.done);
  final ProjectRow project;
  final int total;
  final int done;

  /// Null with no tasks: a project nobody put work in is not 0% done,
  /// it is unmeasured, and the screen already says so in words.
  double? get ratio => total == 0 ? null : done / total;
}

/// Where the learner keeps stumbling, in one language and section,
/// counted from graded answers already stored on the phone. Nothing
/// here is sent anywhere, carries an identifier, or needs a tracking
/// library: it is arithmetic over rows the scheduler already wrote.
class StuckSection {
  const StuckSection({
    required this.language,
    required this.section,
    required this.attempts,
    required this.again,
  });
  final String language;
  final String section;

  /// Graded answers in the range. Always at least 1: a section with
  /// no answers is absent, not a 0% row.
  final int attempts;

  /// Of [attempts], answers rated "again" (the learner did not know).
  final int again;

  double get againRate => again / attempts;
}

