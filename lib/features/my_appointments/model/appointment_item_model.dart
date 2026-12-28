import 'package:intl/intl.dart';
import 'package:zemyora/features/doc/model/doctor_model.dart';

enum AppointmentStatus { upcoming, completed, cancelled }

class AppointmentItem {
  final String id;
  final String displayCode;
  final DoctorModel doctor;
  final String consultationType;
  final String patientName;
  final String dateTimeLabel;
  final String longDateLabel;
  final String timeOnlyLabel;
  final int feePaid;
  final String paymentStatus;
  final String? prescriptionId;
  final String? treatmentPlanId;
  String? cancelledOn;
  String cancellationTime;
  String cancelledBy;
  String cancellationReason;
  final String refundStatus;
  AppointmentStatus status;

  AppointmentItem({
    required this.id,
    String? displayCode,
    required this.doctor,
    required this.consultationType,
    required this.patientName,
    required this.dateTimeLabel,
    required this.longDateLabel,
    required this.timeOnlyLabel,
    required this.status,
    int? feePaid,
    this.paymentStatus = 'Paid',
    this.prescriptionId,
    this.treatmentPlanId,
    this.cancelledOn,
    this.cancellationTime = '',
    this.cancelledBy = 'Patient',
    this.cancellationReason = '',
    this.refundStatus = 'Refunded',
  })  : displayCode = displayCode ?? id,
        feePaid = feePaid ?? doctor.consultationFee;

  factory AppointmentItem.fromJson(
    Map<String, dynamic> json, {
    AppointmentStatus fallbackStatus = AppointmentStatus.upcoming,
  }) {
    final id = (json['id'] ?? '').toString();
    final bookingCode =
        (json['booking_code'] ?? json['reference_code'] ?? json['code'] ?? id)
            .toString();

    DoctorModel doctor;
    if (json['doctor'] is Map) {
      doctor = DoctorModel.fromJson(
        Map<String, dynamic>.from(json['doctor'] as Map),
      );
    } else {
      doctor = DoctorModel(
        id: (json['doctor_id'] ?? '').toString(),
        name: (json['doctor_name'] ?? 'Doctor').toString(),
        specialisation:
            (json['doctor_specialisation'] ?? 'Ayurveda physician').toString(),
        availability: '',
        experienceYears: 0,
        consultationFee: _parseInt(
          json['consultation_fee'] ?? json['amount_paid'] ?? json['total_fee'],
        ),
        languages: const ['English'],
        imageUrl: (json['doctor_avatar'] ?? json['doctor_image'] ?? '')
            .toString(),
        qualification: (json['doctor_qualification'] ?? 'BAMS').toString(),
      );
    }

    final rawType =
        (json['consultation_type'] ?? 'VIDEO').toString().toUpperCase();
    final consultationType = rawType.contains('AUDIO')
        ? 'Audio consultation'
        : 'Video consultation';

    String patientName = (json['patient_name'] ?? '').toString();
    if (patientName.isEmpty && json['patient'] is Map) {
      final p = json['patient'] as Map;
      patientName = (p['full_name'] ?? p['name'] ?? '').toString();
    }
    if (patientName.isEmpty && json['patient_profile'] is Map) {
      final p = json['patient_profile'] as Map;
      patientName = (p['full_name'] ?? p['name'] ?? '').toString();
    }
    if (patientName.isEmpty) patientName = 'Patient';

    final startRaw = (json['scheduled_start_at'] ??
            json['start_at'] ??
            json['scheduled_at'] ??
            '')
        .toString();
    final startDt = DateTime.tryParse(startRaw)?.toLocal();

    String dateTimeLabel = (json['date_time_label'] ?? '').toString();
    String longDateLabel = (json['long_date_label'] ?? '').toString();
    String timeOnlyLabel = (json['time_label'] ?? '').toString();

    if (startDt != null) {
      if (dateTimeLabel.isEmpty) {
        dateTimeLabel =
            '${DateFormat('EEE, d MMM').format(startDt)} · ${DateFormat('hh:mm a').format(startDt)} IST';
      }
      if (longDateLabel.isEmpty) {
        longDateLabel = DateFormat('EEEE, d MMMM yyyy').format(startDt);
      }
      if (timeOnlyLabel.isEmpty) {
        timeOnlyLabel = '${DateFormat('hh:mm a').format(startDt)} IST';
      }
    }

    final statusStr = (json['status'] ?? '').toString().toUpperCase();
    AppointmentStatus status = fallbackStatus;
    if (statusStr.contains('CANCEL')) {
      status = AppointmentStatus.cancelled;
    } else if (statusStr.contains('COMPLETE')) {
      status = AppointmentStatus.completed;
    } else if (statusStr.isNotEmpty) {
      status = AppointmentStatus.upcoming;
    }

    final cancelledAtRaw =
        (json['cancelled_at'] ?? json['updated_at'] ?? '').toString();
    final cancelledDt = DateTime.tryParse(cancelledAtRaw)?.toLocal();
    final cancelledOn = cancelledDt != null
        ? DateFormat('d MMM yyyy').format(cancelledDt)
        : (json['cancelled_on']?.toString());
    final cancellationTime = cancelledDt != null
        ? '${DateFormat('hh:mm a').format(cancelledDt)} IST'
        : (json['cancellation_time'] ?? '').toString();

    final feePaid = _parseInt(
      json['amount_paid'] ??
          json['total_payable'] ??
          json['consultation_fee'] ??
          doctor.consultationFee,
    );

    final paymentRaw = (json['payment_status'] ?? 'Paid').toString();
    final paymentStatus = paymentRaw.isEmpty
        ? 'Paid'
        : '${paymentRaw[0].toUpperCase()}${paymentRaw.substring(1).toLowerCase()}';

    return AppointmentItem(
      id: id,
      displayCode: bookingCode.isEmpty ? id : bookingCode,
      doctor: doctor,
      consultationType: consultationType,
      patientName: patientName,
      dateTimeLabel: dateTimeLabel.isEmpty ? startRaw : dateTimeLabel,
      longDateLabel: longDateLabel.isEmpty ? dateTimeLabel : longDateLabel,
      timeOnlyLabel: timeOnlyLabel,
      status: status,
      feePaid: feePaid > 0 ? feePaid : doctor.consultationFee,
      paymentStatus: paymentStatus,
      prescriptionId: json['prescription_id']?.toString(),
      treatmentPlanId: json['treatment_plan_id']?.toString(),
      cancelledOn: cancelledOn,
      cancellationTime: cancellationTime,
      cancelledBy: (json['cancelled_by'] ?? 'Patient').toString(),
      cancellationReason: (json['cancellation_reason'] ??
              json['cancel_reason'] ??
              '')
          .toString(),
      refundStatus: (json['refund_status'] ?? 'Refunded').toString(),
    );
  }

  static int _parseInt(dynamic val) {
    if (val == null) return 0;
    if (val is int) return val;
    if (val is num) return val.round();
    final cleaned = val.toString().replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned)?.round() ?? 0;
  }
}
