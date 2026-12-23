import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/doc/view/booking_success_screen.dart';
import 'package:zemyora/features/doc/view_model/booking_success_view_model.dart';
import 'package:zemyora/features/doc/view_model/doc_view_model.dart';
import 'package:zemyora/features/doc/view_model/doctor_profile_view_model.dart';
import 'package:zemyora/features/doc/view_model/select_patient_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

enum PaymentMethod { upi, card }

class ReviewAndPayParams {
  final DoctorModel doctor;
  final DateTime selectedDate;
  final String selectedSlot;
  final ConsultationType consultationType;
  final PatientProfile patient;
  final String reason;
  final List<String> reportNames;

  const ReviewAndPayParams({
    required this.doctor,
    required this.selectedDate,
    required this.selectedSlot,
    required this.consultationType,
    required this.patient,
    this.reason = '',
    this.reportNames = const [],
  });
}

class ReviewAndPayViewModel extends ViewModel {
  final ReviewAndPayParams params;
  final TextEditingController couponController = TextEditingController();

  PaymentMethod _paymentMethod = PaymentMethod.upi;
  int _discountAmount = 0;
  String? _couponMessage;
  bool _couponSuccess = false;

  ReviewAndPayViewModel({required this.params});

  PaymentMethod get paymentMethod => _paymentMethod;
  int get consultationFee => params.doctor.consultationFee;
  int get otherFees => 0;
  int get discountAmount => _discountAmount;
  int get totalPayable =>
      (consultationFee + otherFees - _discountAmount).clamp(0, 999999);

  String? get couponMessage => _couponMessage;
  bool get couponSuccess => _couponSuccess;

  String get consultationTypeLabel =>
      params.consultationType == ConsultationType.video
          ? 'Video consultation'
          : 'Audio consultation';

  String get dateTimeLabel =>
      '${DateFormat('EEE, d MMM').format(params.selectedDate)} · ${params.selectedSlot} IST';

  void selectPaymentMethod(PaymentMethod method) {
    if (_paymentMethod == method) return;
    _paymentMethod = method;
    notifyListeners();
  }

  void applyCoupon() {
    final code = couponController.text.trim().toUpperCase();
    if (code.isEmpty) {
      _couponMessage = 'Please enter a coupon code.';
      _couponSuccess = false;
      notifyListeners();
      return;
    }
    if (code == 'ZEMYORA10' || code == 'WELCOME') {
      _discountAmount = 100;
      _couponMessage = 'Coupon $code applied! You saved ₹100.';
      _couponSuccess = true;
    } else {
      _discountAmount = 0;
      _couponMessage = 'Invalid coupon code. Try ZEMYORA10.';
      _couponSuccess = false;
    }
    notifyListeners();
  }

  void onPay(BuildContext context) {
    FocusScope.of(context).unfocus();
    final dateCode = DateFormat('yyMMdd').format(params.selectedDate);
    final appointmentId = 'ZM-$dateCode';
    Navigator.pushNamedAndRemoveUntil(
      context,
      BookingSuccessScreen.routeName,
      (route) => false,
      arguments: BookingSuccessParams(
        doctor: params.doctor,
        selectedDate: params.selectedDate,
        selectedSlot: params.selectedSlot,
        consultationType: params.consultationType,
        patient: params.patient,
        amountPaid: totalPayable,
        appointmentId: appointmentId,
      ),
    );
  }

  @override
  void dispose() {
    couponController.dispose();
    super.dispose();
  }
}
