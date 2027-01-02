import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/doc/model/doctor_model.dart';
import 'package:zemyora/features/doc/model/review_and_pay_model.dart';
import 'package:zemyora/features/doc/repo/doc_repo.dart';
import 'package:zemyora/features/doc/view/booking_success_screen.dart';
import 'package:zemyora/features/doc/view_model/booking_success_view_model.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';

export 'package:zemyora/features/doc/model/review_and_pay_model.dart';

/// ViewModel for Review And Pay View Model in the Doctor Consultation & Booking feature.
/// Uses APIs: POST /api/v1/health-records/doctor-access/, POST /api/v1/appointments/quote/, POST /api/v1/coupons/validate/, POST /api/v1/appointments/.
class ReviewAndPayViewModel extends ViewModel {
  final DocRepo _repo = DocRepo();
  final ReviewAndPayParams params;
  final TextEditingController couponController = TextEditingController();

  PaymentMethod _paymentMethod = PaymentMethod.upi;
  late int _consultationFee;
  int _otherFees = 0;
  int _discountAmount = 0;
  String _appliedCouponCode = '';
  String? _couponMessage;
  bool _couponSuccess = false;
  bool _isBooking = false;

  ReviewAndPayViewModel({required this.params}) {
    _consultationFee = params.doctor.consultationFee;
    _fetchQuote();
  }

  PaymentMethod get paymentMethod => _paymentMethod;
  int get consultationFee => _consultationFee;
  int get otherFees => _otherFees;
  int get discountAmount => _discountAmount;
  int get totalPayable =>
      (_consultationFee + _otherFees - _discountAmount).clamp(0, 999999);
  bool get isBooking => _isBooking;

  String? get couponMessage => _couponMessage;
  bool get couponSuccess => _couponSuccess;

  String get consultationTypeLabel =>
      params.consultationType == ConsultationType.video
          ? 'Video consultation'
          : 'Audio consultation';

  String get dateTimeLabel =>
      '${DateFormat('EEE, d MMM').format(params.selectedDate)} · ${params.selectedSlot} IST';

  /// Handles fetchQuote by calling POST /api/v1/appointments/quote/, POST /api/v1/coupons/validate/.
  Future<void> _fetchQuote() async {
    try {
      final quote = await _repo.getAppointmentQuote(
        doctorId: params.doctor.id,
        couponCode: _appliedCouponCode,
        fallbackFee: _consultationFee,
      );
      _consultationFee = quote.consultationFee;
      _otherFees = quote.otherFees;
      _discountAmount = quote.discountAmount;
      notifyListeners();
    } catch (e) {
      debugPrint('ReviewAndPayViewModel._fetchQuote error: $e');
    }
  }

  /// Handles selectPaymentMethod by calling POST /api/v1/coupons/validate/.
  void selectPaymentMethod(PaymentMethod method) {
    if (_paymentMethod == method) return;
    _paymentMethod = method;
    notifyListeners();
  }

  Future<void> applyCoupon() async {
    final code = couponController.text.trim().toUpperCase();
    if (code.isEmpty) {
      _couponMessage = 'Please enter a coupon code.';
      _couponSuccess = false;
      notifyListeners();
      return;
    }

    try {
      final res = await _repo.validateCoupon(
        code: code,
        amountInr: _consultationFee,
      );
      _appliedCouponCode = code;
      _discountAmount = res.discountAmount;
      _couponMessage = res.message;
      _couponSuccess = true;
      await _fetchQuote();
    } catch (e) {
      _appliedCouponCode = '';
      _discountAmount = 0;
      _couponMessage = ApiHelper.extractError(
        e,
        fallback: 'Invalid coupon code.',
      );
      _couponSuccess = false;
    }
    notifyListeners();
  }

  /// Handles onPay by calling POST /api/v1/health-records/doctor-access/, POST /api/v1/appointments/.
  Future<void> onPay(BuildContext context) async {
    if (_isBooking) return;
    FocusScope.of(context).unfocus();
    _isBooking = true;
    notifyListeners();

    try {
      final docUserId = params.doctor.doctorUserId;
      if (docUserId != null && docUserId.isNotEmpty) {
        try {
          await _repo.grantDoctorHealthAccess(doctorUserId: docUserId);
        } catch (e) {
          debugPrint('grantDoctorHealthAccess skipped: $e');
        }
      }

      final res = await _repo.bookAppointment(
        doctorId: params.doctor.id,
        patientProfileId: params.patient.patientProfileId,
        scheduledStartAtUtc: params.selectedSlotUtc.isNotEmpty
            ? params.selectedSlotUtc
            : params.selectedDate.toUtc().toIso8601String(),
        consultationType: params.consultationType == ConsultationType.video
            ? 'VIDEO'
            : 'AUDIO',
        reason: params.reason,
        attachedDocumentIds: params.reportDocumentIds,
        couponCode: _appliedCouponCode,
        paymentMethod: _paymentMethod == PaymentMethod.upi ? 'UPI' : 'CARD',
      );

      if (!context.mounted) return;

      final apptMap = res['appointment'] is Map
          ? Map<String, dynamic>.from(res['appointment'] as Map)
          : res;
      final appointmentId = (apptMap['booking_code'] ??
              apptMap['reference_id'] ??
              apptMap['id'] ??
              'ZM-${DateFormat('yyMMdd').format(params.selectedDate)}')
          .toString();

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
    } catch (e) {
      if (!context.mounted) return;
      final msg = ApiHelper.extractError(
        e,
        fallback: 'Failed to book appointment. Please try again.',
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(duration: const Duration(seconds: 1), 
            content: Text(msg),
            backgroundColor: const Color(0xFFC62828),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      _isBooking = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    couponController.dispose();
    super.dispose();
  }
}
