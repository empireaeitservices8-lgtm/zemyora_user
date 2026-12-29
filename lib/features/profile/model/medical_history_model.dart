class MedicalHistoryModel {
  final String id;
  final String patientProfile;
  final String allergies;
  final String chronicConditions;
  final String currentMedications;
  final String surgicalHistory;
  final String familyHistory;
  final String lifestyleNotes;
  final String? updatedAt;

  const MedicalHistoryModel({
    this.id = '',
    this.patientProfile = '',
    this.allergies = '',
    this.chronicConditions = '',
    this.currentMedications = '',
    this.surgicalHistory = '',
    this.familyHistory = '',
    this.lifestyleNotes = '',
    this.updatedAt,
  });

  factory MedicalHistoryModel.fromJson(Map<String, dynamic> json) {
    return MedicalHistoryModel(
      id: (json['id'] ?? '').toString(),
      patientProfile: (json['patient_profile'] ?? '').toString(),
      allergies: (json['allergies'] ?? '').toString().trim(),
      chronicConditions: (json['chronic_conditions'] ?? '').toString().trim(),
      currentMedications: (json['current_medications'] ?? '').toString().trim(),
      surgicalHistory: (json['surgical_history'] ?? '').toString().trim(),
      familyHistory: (json['family_history'] ?? '').toString().trim(),
      lifestyleNotes: (json['lifestyle_notes'] ?? '').toString().trim(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

class EditMedicalHistoryArgs {
  final String patientName;
  final String? patientProfileId;
  final MedicalHistoryModel? history;

  const EditMedicalHistoryArgs({
    required this.patientName,
    this.patientProfileId,
    this.history,
  });
}
