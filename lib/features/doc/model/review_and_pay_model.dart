import 'package:zemyora/features/doc/model/doctor_model.dart';
import 'package:zemyora/features/doc/model/patient_profile_model.dart';

enum PaymentMethod { upi, card }

class ReviewAndPayParams {
  final DoctorModel doctor;
  final DateTime selectedDate;
  final String selectedSlot;
  final String selectedSlotUtc;
  final ConsultationType consultationType;
  final PatientProfile patient;
  final String reason;
  final List<String> reportDocumentIds;
  final List<String> reportNames;

  const ReviewAndPayParams({
    required this.doctor,
    required this.selectedDate,
    required this.selectedSlot,
    required this.selectedSlotUtc,
    required this.consultationType,
    required this.patient,
    this.reason = '',
    this.reportDocumentIds = const [],
    this.reportNames = const [],
  });
}

class AppointmentQuoteModel {
  final int consultationFee;
  final int otherFees;
  final int discountAmount;

  const AppointmentQuoteModel({
    required this.consultationFee,
    required this.otherFees,
    required this.discountAmount,
  });

  factory AppointmentQuoteModel.fromJson(
    Map<String, dynamic> json, {
    int fallbackFee = 0,
  }) {
    final fee = _parseInt(
      json['consultation_fee'] ?? json['base_amount'] ?? fallbackFee,
    );
    return AppointmentQuoteModel(
      consultationFee: fee > 0 ? fee : fallbackFee,
      otherFees: _parseInt(json['other_fees'] ?? json['tax_amount'] ?? 0),
      discountAmount: _parseInt(json['discount_amount'] ?? 0),
    );
  }

  static int _parseInt(dynamic val) {
    if (val is num) return val.round();
    return double.tryParse(val?.toString() ?? '')?.round() ?? 0;
  }
}

class CouponValidationModel {
  final int discountAmount;
  final String message;

  const CouponValidationModel({
    required this.discountAmount,
    required this.message,
  });

  factory CouponValidationModel.fromJson(
    Map<String, dynamic> json, {
    required String code,
  }) {
    final discount =
        AppointmentQuoteModel._parseInt(json['discount_amount'] ?? json['discount'] ?? 0);
    final msg = (json['detail'] ??
            json['message'] ??
            'Coupon $code applied! You saved ₹$discount.')
        .toString();
    return CouponValidationModel(discountAmount: discount, message: msg);
  }
}
