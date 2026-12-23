import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/my_appointments/view/my_appointments_screen.dart';
import 'package:zemyora/features/doc/view_model/doc_view_model.dart';
import 'package:zemyora/features/doc/view_model/doctor_profile_view_model.dart';
import 'package:zemyora/features/doc/view_model/select_patient_view_model.dart';
import 'package:zemyora/features/main_page/view/main_page_screen.dart';
import 'package:zemyora/providers/view_model.dart';

class BookingSuccessParams {
  final DoctorModel doctor;
  final DateTime selectedDate;
  final String selectedSlot;
  final ConsultationType consultationType;
  final PatientProfile patient;
  final int amountPaid;
  final String appointmentId;

  const BookingSuccessParams({
    required this.doctor,
    required this.selectedDate,
    required this.selectedSlot,
    required this.consultationType,
    required this.patient,
    required this.amountPaid,
    required this.appointmentId,
  });
}

class BookingSuccessViewModel extends ViewModel {
  final BookingSuccessParams params;

  BookingSuccessViewModel({required this.params});

  String get consultationTypeLabel =>
      params.consultationType == ConsultationType.video
          ? 'Video consultation'
          : 'Audio consultation';

  String get dateTimeLabel =>
      '${DateFormat('EEE, d MMM').format(params.selectedDate)} · ${params.selectedSlot} IST';

  String get amountPaidLabel => '₹${params.amountPaid}';

  void onGoToAppointments(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      MyAppointmentsScreen.routeName,
      (route) => false,
    );
  }

  void onBackToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      MainPageScreen.routeName,
      (route) => false,
    );
  }
}
