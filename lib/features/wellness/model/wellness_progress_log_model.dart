import 'package:intl/intl.dart';

/// Model for an entry returned by GET /api/v1/wellness/progress-logs/.
class WellnessProgressLogModel {
  final int id;
  final int patientProfile;
  final String loggedDate;
  final double? weightKg;
  final double? sleepHours;
  final int? energyScore;
  final int? stressScore;
  final String mood;
  final double? waterLiters;
  final String notes;
  final String? createdAt;

  const WellnessProgressLogModel({
    this.id = 0,
    this.patientProfile = 0,
    this.loggedDate = '',
    this.weightKg,
    this.sleepHours,
    this.energyScore,
    this.stressScore,
    this.mood = '',
    this.waterLiters,
    this.notes = '',
    this.createdAt,
  });

  DateTime? get parsedDate =>
      DateTime.tryParse(loggedDate) ?? DateTime.tryParse(createdAt ?? '');

  String get shortDateLabel {
    final dt = parsedDate;
    if (dt == null) return loggedDate.isEmpty ? '-' : loggedDate;
    return DateFormat('d MMM').format(dt);
  }

  factory WellnessProgressLogModel.fromJson(Map<String, dynamic> json) {
    return WellnessProgressLogModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      patientProfile: int.tryParse('${json['patient_profile'] ?? 0}') ?? 0,
      loggedDate: (json['logged_date'] ?? '').toString(),
      weightKg: double.tryParse('${json['weight_kg'] ?? ''}'),
      sleepHours: double.tryParse('${json['sleep_hours'] ?? ''}'),
      energyScore: int.tryParse('${json['energy_score'] ?? ''}'),
      stressScore: int.tryParse('${json['stress_score'] ?? ''}'),
      mood: (json['mood'] ?? '').toString(),
      waterLiters: double.tryParse('${json['water_liters'] ?? ''}'),
      notes: (json['notes'] ?? '').toString().trim(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
