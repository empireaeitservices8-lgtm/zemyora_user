/// A single meal parsed from a wellness programme's `diet_plan` guidance.
class DietPlanMealEntry {
  final String meal;
  final String items;
  final String time;

  const DietPlanMealEntry({
    required this.meal,
    required this.items,
    this.time = '',
  });
}

/// Nested programme object returned inside GET /api/v1/wellness/enrollments/.
class WellnessProgrammeModel {
  final int id;
  final String slug;
  final String title;
  final String description;
  final String targetDosha;
  final int durationDays;
  final String supervisingDoctorName;
  final String dietPlan;
  final String lifestyleRecommendations;
  final String formattedPrice;
  final bool includedInMembership;

  const WellnessProgrammeModel({
    this.id = 0,
    this.slug = '',
    this.title = '',
    this.description = '',
    this.targetDosha = '',
    this.durationDays = 0,
    this.supervisingDoctorName = '',
    this.dietPlan = '',
    this.lifestyleRecommendations = '',
    this.formattedPrice = '',
    this.includedInMembership = false,
  });

  /// Parses `"Breakfast (8:00 AM): ... Lunch (1:00 PM): ..."` into structured meal cards.
  List<DietPlanMealEntry> get parsedMeals {
    final text = dietPlan.trim();
    if (text.isEmpty) return const [];

    final matches = RegExp(
      r'([A-Za-z][A-Za-z\s]*?)\s*\(([^)]+)\)\s*:\s*([^.]+)',
    ).allMatches(text);
    if (matches.isNotEmpty) {
      return matches
          .map(
            (m) => DietPlanMealEntry(
              meal: (m.group(1) ?? '').trim(),
              time: (m.group(2) ?? '').trim(),
              items: (m.group(3) ?? '').trim(),
            ),
          )
          .where((e) => e.meal.isNotEmpty || e.items.isNotEmpty)
          .toList();
    }
    return [DietPlanMealEntry(meal: 'Daily menu', items: text)];
  }

  factory WellnessProgrammeModel.fromJson(Map<String, dynamic> json) {
    return WellnessProgrammeModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      slug: (json['slug'] ?? '').toString(),
      title: (json['title'] ?? '').toString().trim(),
      description: (json['description'] ?? '').toString().trim(),
      targetDosha: (json['target_dosha'] ?? '').toString(),
      durationDays: int.tryParse('${json['duration_days'] ?? 0}') ?? 0,
      supervisingDoctorName:
          (json['supervising_doctor_name'] ?? '').toString().trim(),
      dietPlan: (json['diet_plan'] ?? '').toString().trim(),
      lifestyleRecommendations:
          (json['lifestyle_recommendations'] ?? '').toString().trim(),
      formattedPrice: (json['formatted_price'] ?? '').toString(),
      includedInMembership: json['included_in_membership'] == true,
    );
  }
}

/// Enrollment record returned by GET /api/v1/wellness/enrollments/.
class WellnessEnrollmentModel {
  final int id;
  final int patientProfile;
  final WellnessProgrammeModel? programme;
  final String startDate;
  final String endDate;
  final String status;
  final String? createdAt;

  const WellnessEnrollmentModel({
    this.id = 0,
    this.patientProfile = 0,
    this.programme,
    this.startDate = '',
    this.endDate = '',
    this.status = 'ACTIVE',
    this.createdAt,
  });

  factory WellnessEnrollmentModel.fromJson(Map<String, dynamic> json) {
    final progRaw = json['programme'];
    return WellnessEnrollmentModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      patientProfile: int.tryParse('${json['patient_profile'] ?? 0}') ?? 0,
      programme: progRaw is Map
          ? WellnessProgrammeModel.fromJson(Map<String, dynamic>.from(progRaw))
          : null,
      startDate: (json['start_date'] ?? '').toString(),
      endDate: (json['end_date'] ?? '').toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
