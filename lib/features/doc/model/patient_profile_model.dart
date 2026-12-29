import 'package:zemyora/features/doc/model/doctor_model.dart';

class PatientProfile {
  final String id;
  final String patientProfileId;
  final String name;
  final String relationship;
  final String? dob;
  final String? gender;
  final String? mobile;

  const PatientProfile({
    required this.id,
    required this.patientProfileId,
    required this.name,
    required this.relationship,
    this.dob,
    this.gender,
    this.mobile,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'P';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory PatientProfile.fromFamilyJson(Map<String, dynamic> json) {
    final relRaw = (json['relationship'] ?? 'Family').toString();
    final relFormatted = relRaw.isEmpty
        ? 'Family'
        : relRaw[0].toUpperCase() + relRaw.substring(1).toLowerCase();
    return PatientProfile(
      id: (json['id'] ?? '').toString(),
      patientProfileId:
          (json['patient_profile_id'] ?? json['id'] ?? '').toString(),
      name: (json['full_name'] ?? json['name'] ?? 'Family member').toString(),
      relationship: relFormatted,
      dob: json['date_of_birth']?.toString(),
      gender: json['gender']?.toString(),
      mobile: (json['phone_number'] ?? json['phone_e164'])?.toString(),
    );
  }
}

class UploadedReportItem {
  final String id;
  final String name;

  const UploadedReportItem({
    required this.id,
    required this.name,
  });
}

class SelectPatientParams {
  final DoctorModel doctor;
  final DateTime selectedDate;
  final String selectedSlot;
  final String selectedSlotUtc;
  final ConsultationType consultationType;

  const SelectPatientParams({
    required this.doctor,
    required this.selectedDate,
    required this.selectedSlot,
    required this.selectedSlotUtc,
    required this.consultationType,
  });
}
