/// A single task item in today's daily wellness routine.
class DailyRoutineTaskItem {
  final int id;
  final int patientProfile;
  final int? enrollment;
  final String taskDate;
  final String category;
  final String title;
  final String description;
  final String scheduledTimeLabel;
  final int sortOrder;
  final bool isCompleted;
  final String? completedAt;

  const DailyRoutineTaskItem({
    required this.id,
    this.patientProfile = 0,
    this.enrollment,
    this.taskDate = '',
    this.category = '',
    required this.title,
    this.description = '',
    this.scheduledTimeLabel = '',
    this.sortOrder = 0,
    this.isCompleted = false,
    this.completedAt,
  });

  DailyRoutineTaskItem copyWith({bool? isCompleted}) {
    return DailyRoutineTaskItem(
      id: id,
      patientProfile: patientProfile,
      enrollment: enrollment,
      taskDate: taskDate,
      category: category,
      title: title,
      description: description,
      scheduledTimeLabel: scheduledTimeLabel,
      sortOrder: sortOrder,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt,
    );
  }

  factory DailyRoutineTaskItem.fromJson(Map<String, dynamic> json) {
    return DailyRoutineTaskItem(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      patientProfile: int.tryParse('${json['patient_profile'] ?? 0}') ?? 0,
      enrollment: int.tryParse('${json['enrollment'] ?? ''}'),
      taskDate: (json['task_date'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      title: (json['title'] ?? '').toString().trim(),
      description: (json['description'] ?? '').toString().trim(),
      scheduledTimeLabel: (json['scheduled_time_label'] ?? '').toString().trim(),
      sortOrder: int.tryParse('${json['sort_order'] ?? 0}') ?? 0,
      isCompleted: json['is_completed'] == true,
      completedAt: json['completed_at']?.toString(),
    );
  }
}

/// Response model for GET /api/v1/wellness/daily-routine/.
class DailyRoutineResponseModel {
  final String date;
  final int patientProfileId;
  final int completedCount;
  final int totalCount;
  final List<DailyRoutineTaskItem> tasks;

  const DailyRoutineResponseModel({
    this.date = '',
    this.patientProfileId = 0,
    this.completedCount = 0,
    this.totalCount = 0,
    this.tasks = const [],
  });

  factory DailyRoutineResponseModel.fromJson(Map<String, dynamic> json) {
    final tasksRaw = json['tasks'];
    final parsed = tasksRaw is List
        ? tasksRaw
            .whereType<Map>()
            .map(
              (e) =>
                  DailyRoutineTaskItem.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList()
        : const <DailyRoutineTaskItem>[];
    parsed.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return DailyRoutineResponseModel(
      date: (json['date'] ?? '').toString(),
      patientProfileId:
          int.tryParse('${json['patient_profile_id'] ?? 0}') ?? 0,
      completedCount: int.tryParse('${json['completed_count'] ?? 0}') ?? 0,
      totalCount: int.tryParse('${json['total_count'] ?? parsed.length}') ??
          parsed.length,
      tasks: parsed,
    );
  }
}
