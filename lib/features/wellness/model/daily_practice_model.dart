/// Day summary pill inside GET /api/v1/wellness/daily-practice/.
class DailyPracticeDaySummary {
  final int day;
  final String label;
  final String title;
  final String status;
  final int completedCount;
  final int totalCount;
  final int totalMinutes;

  const DailyPracticeDaySummary({
    required this.day,
    this.label = '',
    this.title = '',
    this.status = 'UPCOMING',
    this.completedCount = 0,
    this.totalCount = 0,
    this.totalMinutes = 0,
  });

  bool get isCompleted => status.toUpperCase() == 'COMPLETED';
  bool get isInProgress => status.toUpperCase() == 'IN_PROGRESS';

  factory DailyPracticeDaySummary.fromJson(Map<String, dynamic> json) {
    final d = int.tryParse('${json['day'] ?? 1}') ?? 1;
    return DailyPracticeDaySummary(
      day: d,
      label: (json['label'] ?? 'Day $d').toString(),
      title: (json['title'] ?? '').toString(),
      status: (json['status'] ?? 'UPCOMING').toString(),
      completedCount: int.tryParse('${json['completed_count'] ?? 0}') ?? 0,
      totalCount: int.tryParse('${json['total_count'] ?? 0}') ?? 0,
      totalMinutes: int.tryParse('${json['total_minutes'] ?? 0}') ?? 0,
    );
  }
}

/// Single practice activity inside `current_day.activities`.
class DailyPracticeActivity {
  final int order;
  final String type;
  final int? videoId;
  final String title;
  final String subtitle;
  final String instructorName;
  final int durationSeconds;
  final int durationMinutes;
  final String thumbnailUrl;
  final String videoUrl;
  final int watchedSeconds;
  final bool isCompleted;

  const DailyPracticeActivity({
    this.order = 0,
    this.type = '',
    this.videoId,
    required this.title,
    this.subtitle = '',
    this.instructorName = '',
    this.durationSeconds = 0,
    this.durationMinutes = 0,
    this.thumbnailUrl = '',
    this.videoUrl = '',
    this.watchedSeconds = 0,
    this.isCompleted = false,
  });

  double get progressRatio {
    if (isCompleted) return 1.0;
    if (durationSeconds <= 0) return 0.0;
    return (watchedSeconds / durationSeconds).clamp(0.0, 1.0);
  }

  factory DailyPracticeActivity.fromJson(Map<String, dynamic> json) {
    final durSec = int.tryParse('${json['duration_seconds'] ?? 0}') ?? 0;
    final durMin = int.tryParse('${json['duration_minutes'] ?? ''}') ??
        (durSec > 0 ? (durSec / 60).round() : 0);
    return DailyPracticeActivity(
      order: int.tryParse('${json['order'] ?? 0}') ?? 0,
      type: (json['type'] ?? '').toString().toUpperCase(),
      videoId: int.tryParse('${json['video_id'] ?? ''}'),
      title: (json['title'] ?? '').toString().trim(),
      subtitle: (json['subtitle'] ?? '').toString().trim(),
      instructorName: (json['instructor_name'] ?? '').toString().trim(),
      durationSeconds: durSec,
      durationMinutes: durMin,
      thumbnailUrl: (json['thumbnail_url'] ?? '').toString().trim(),
      videoUrl: (json['video_url'] ?? '').toString().trim(),
      watchedSeconds: int.tryParse('${json['watched_seconds'] ?? 0}') ?? 0,
      isCompleted: json['is_completed'] == true,
    );
  }
}

/// Details of the currently selected day in Daily Practice.
class DailyPracticeCurrentDay {
  final int day;
  final String label;
  final String title;
  final int completedCount;
  final int totalCount;
  final int totalMinutes;
  final List<DailyPracticeActivity> activities;

  const DailyPracticeCurrentDay({
    this.day = 1,
    this.label = 'Day 1',
    this.title = '',
    this.completedCount = 0,
    this.totalCount = 0,
    this.totalMinutes = 0,
    this.activities = const [],
  });

  factory DailyPracticeCurrentDay.fromJson(Map<String, dynamic> json) {
    final actsRaw = json['activities'];
    final acts = actsRaw is List
        ? actsRaw
            .whereType<Map>()
            .map(
              (e) =>
                  DailyPracticeActivity.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList()
        : const <DailyPracticeActivity>[];
    acts.sort((a, b) => a.order.compareTo(b.order));

    final d = int.tryParse('${json['day'] ?? 1}') ?? 1;
    return DailyPracticeCurrentDay(
      day: d,
      label: (json['label'] ?? 'Day $d').toString(),
      title: (json['title'] ?? '').toString(),
      completedCount: int.tryParse('${json['completed_count'] ?? 0}') ?? 0,
      totalCount:
          int.tryParse('${json['total_count'] ?? acts.length}') ?? acts.length,
      totalMinutes: int.tryParse('${json['total_minutes'] ?? 0}') ?? 0,
      activities: acts,
    );
  }
}

/// Overall programme progress metrics returned by GET /api/v1/wellness/daily-practice/.
class ProgrammeProgressSummary {
  final int progressPercent;
  final int completedDays;
  final int totalDays;
  final int remainingDays;
  final int completedActivities;
  final int totalActivities;
  final int totalPracticeMinutes;

  const ProgrammeProgressSummary({
    this.progressPercent = 0,
    this.completedDays = 0,
    this.totalDays = 7,
    this.remainingDays = 0,
    this.completedActivities = 0,
    this.totalActivities = 0,
    this.totalPracticeMinutes = 0,
  });

  factory ProgrammeProgressSummary.fromJson(Map<String, dynamic> json) {
    return ProgrammeProgressSummary(
      progressPercent: int.tryParse('${json['progress_percent'] ?? 0}') ?? 0,
      completedDays: int.tryParse('${json['completed_days'] ?? 0}') ?? 0,
      totalDays: int.tryParse('${json['total_days'] ?? 7}') ?? 7,
      remainingDays: int.tryParse('${json['remaining_days'] ?? 0}') ?? 0,
      completedActivities:
          int.tryParse('${json['completed_activities'] ?? 0}') ?? 0,
      totalActivities: int.tryParse('${json['total_activities'] ?? 0}') ?? 0,
      totalPracticeMinutes:
          int.tryParse('${json['total_practice_minutes'] ?? 0}') ?? 0,
    );
  }
}

/// Full response model for GET /api/v1/wellness/daily-practice/?day={day}.
class DailyPracticeResponseModel {
  final int programmeId;
  final String programmeTitle;
  final int enrollmentId;
  final int selectedDay;
  final int totalDays;
  final List<DailyPracticeDaySummary> days;
  final DailyPracticeCurrentDay? currentDay;
  final ProgrammeProgressSummary progress;

  const DailyPracticeResponseModel({
    this.programmeId = 0,
    this.programmeTitle = '',
    this.enrollmentId = 0,
    this.selectedDay = 1,
    this.totalDays = 7,
    this.days = const [],
    this.currentDay,
    this.progress = const ProgrammeProgressSummary(),
  });

  factory DailyPracticeResponseModel.fromJson(Map<String, dynamic> json) {
    final daysRaw = json['days'];
    final days = daysRaw is List
        ? daysRaw
            .whereType<Map>()
            .map(
              (e) => DailyPracticeDaySummary.fromJson(
                Map<String, dynamic>.from(e),
              ),
            )
            .toList()
        : const <DailyPracticeDaySummary>[];
    days.sort((a, b) => a.day.compareTo(b.day));

    final curRaw = json['current_day'];
    final progRaw = json['progress'];

    return DailyPracticeResponseModel(
      programmeId: int.tryParse('${json['programme_id'] ?? 0}') ?? 0,
      programmeTitle: (json['programme_title'] ?? '').toString(),
      enrollmentId: int.tryParse('${json['enrollment_id'] ?? 0}') ?? 0,
      selectedDay: int.tryParse('${json['selected_day'] ?? 1}') ?? 1,
      totalDays:
          int.tryParse('${json['total_days'] ?? days.length}') ?? days.length,
      days: days,
      currentDay: curRaw is Map
          ? DailyPracticeCurrentDay.fromJson(Map<String, dynamic>.from(curRaw))
          : null,
      progress: progRaw is Map
          ? ProgrammeProgressSummary.fromJson(
              Map<String, dynamic>.from(progRaw),
            )
          : const ProgrammeProgressSummary(),
    );
  }
}
