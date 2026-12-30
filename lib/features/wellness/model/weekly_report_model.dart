import 'package:intl/intl.dart';

/// Model for an item returned by GET /api/v1/wellness/weekly-reports/.
class WeeklyWellnessReportModel {
  final int id;
  final int patientProfile;
  final String weekStartDate;
  final String weekEndDate;
  final double? avgWeightKg;
  final double? avgSleepHours;
  final double? avgEnergyScore;
  final int routineCompletionPercent;
  final String summary;
  final String recommendations;
  final String? createdAt;

  const WeeklyWellnessReportModel({
    this.id = 0,
    this.patientProfile = 0,
    this.weekStartDate = '',
    this.weekEndDate = '',
    this.avgWeightKg,
    this.avgSleepHours,
    this.avgEnergyScore,
    this.routineCompletionPercent = 0,
    this.summary = '',
    this.recommendations = '',
    this.createdAt,
  });

  String get formattedDateRange {
    final start = DateTime.tryParse(weekStartDate);
    final end = DateTime.tryParse(weekEndDate);
    if (start != null && end != null) {
      if (start.month == end.month && start.year == end.year) {
        return '${start.day} – ${DateFormat('d MMMM yyyy').format(end)}';
      }
      return '${DateFormat('d MMM').format(start)} – ${DateFormat('d MMM yyyy').format(end)}';
    }
    if (weekStartDate.isNotEmpty && weekEndDate.isNotEmpty) {
      return '$weekStartDate – $weekEndDate';
    }
    return 'This week';
  }

  factory WeeklyWellnessReportModel.fromJson(Map<String, dynamic> json) {
    return WeeklyWellnessReportModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      patientProfile: int.tryParse('${json['patient_profile'] ?? 0}') ?? 0,
      weekStartDate: (json['week_start_date'] ?? '').toString(),
      weekEndDate: (json['week_end_date'] ?? '').toString(),
      avgWeightKg: double.tryParse('${json['avg_weight_kg'] ?? ''}'),
      avgSleepHours: double.tryParse('${json['avg_sleep_hours'] ?? ''}'),
      avgEnergyScore: double.tryParse('${json['avg_energy_score'] ?? ''}'),
      routineCompletionPercent:
          int.tryParse('${json['routine_completion_percent'] ?? 0}') ?? 0,
      summary: (json['summary'] ?? '').toString().trim(),
      recommendations: (json['recommendations'] ?? '').toString().trim(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
