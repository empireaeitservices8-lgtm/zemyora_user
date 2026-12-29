import 'package:intl/intl.dart';

class PrescribedMedicine {
  final String name;
  final String details;

  const PrescribedMedicine({
    required this.name,
    required this.details,
  });

  factory PrescribedMedicine.fromJson(Map<String, dynamic> json) {
    final name =
        (json['medicine_name'] ?? json['name'] ?? 'Medicine').toString();
    final parts = <String>[];
    for (final k in ['dosage', 'frequency']) {
      final v = json[k]?.toString().trim() ?? '';
      if (v.isNotEmpty) parts.add(v);
    }
    final durationDays = json['duration_days']?.toString().trim() ?? '';
    final duration = json['duration']?.toString().trim() ?? '';
    if (durationDays.isNotEmpty && durationDays != '0') {
      parts.add('$durationDays days');
    } else if (duration.isNotEmpty) {
      parts.add(duration);
    }
    final instructions = json['instructions']?.toString().trim() ?? '';
    if (instructions.isNotEmpty) parts.add(instructions);

    return PrescribedMedicine(
      name: name,
      details: parts.isNotEmpty
          ? parts.join(' · ')
          : (json['details'] ?? '').toString(),
    );
  }
}

class PrescriptionSummaryModel {
  final String id;
  final String prescriptionNumber;
  final String appointmentId;
  final String appointmentBookingCode;
  final String consultationType;
  final String? linkedTreatmentPlanId;
  final String patientProfileId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final String diagnosis;
  final String clinicalNotes;
  final String dietaryAdvice;
  final String issuedAt;
  final String validUntil;
  final List<PrescribedMedicine> items;

  const PrescriptionSummaryModel({
    required this.id,
    this.prescriptionNumber = '',
    this.appointmentId = '',
    this.appointmentBookingCode = '',
    this.consultationType = '',
    this.linkedTreatmentPlanId,
    this.patientProfileId = '',
    this.patientName = '',
    this.doctorId = '',
    this.doctorName = '',
    this.diagnosis = '',
    this.clinicalNotes = '',
    this.dietaryAdvice = '',
    this.issuedAt = '',
    this.validUntil = '',
    this.items = const [],
  });

  String get formattedConsultationType {
    final v = consultationType.trim().toUpperCase();
    if (v == 'VIDEO') return 'Video consultation';
    if (v == 'AUDIO') return 'Audio consultation';
    if (v == 'IN_PERSON' || v == 'CLINIC') return 'In-person consultation';
    return consultationType.trim().isEmpty
        ? 'Consultation'
        : consultationType.trim();
  }

  String get formattedDate {
    final dt = DateTime.tryParse(issuedAt)?.toLocal();
    if (dt == null) return issuedAt.isEmpty ? '-' : issuedAt;
    return DateFormat('d MMMM yyyy').format(dt);
  }

  factory PrescriptionSummaryModel.fromJson(Map<String, dynamic> json) {
    final medsRaw = json['items'] ?? json['medicines'];
    final parsedItems = medsRaw is List
        ? medsRaw
            .whereType<Map>()
            .map(
              (m) => PrescribedMedicine.fromJson(Map<String, dynamic>.from(m)),
            )
            .toList()
        : const <PrescribedMedicine>[];

    return PrescriptionSummaryModel(
      id: (json['id'] ?? '').toString(),
      prescriptionNumber: (json['prescription_number'] ?? '').toString(),
      appointmentId: (json['appointment'] ?? '').toString(),
      appointmentBookingCode:
          (json['appointment_booking_code'] ?? '').toString(),
      consultationType: (json['consultation_type'] ?? '').toString(),
      linkedTreatmentPlanId: json['linked_treatment_plan_id']?.toString(),
      patientProfileId: (json['patient_profile'] ?? '').toString(),
      patientName: (json['patient_name'] ?? '').toString(),
      doctorId: (json['doctor'] ?? '').toString(),
      doctorName: (json['doctor_name'] ?? 'Doctor').toString(),
      diagnosis: (json['diagnosis'] ?? '').toString(),
      clinicalNotes: (json['clinical_notes'] ?? '').toString(),
      dietaryAdvice: (json['dietary_advice'] ?? '').toString(),
      issuedAt: (json['issued_at'] ?? json['created_at'] ?? '').toString(),
      validUntil: (json['valid_until'] ?? '').toString(),
      items: parsedItems,
    );
  }
}
