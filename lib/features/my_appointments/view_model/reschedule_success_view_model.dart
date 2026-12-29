import 'package:flutter/material.dart';
import 'package:zemyora/features/main_page/view/main_page_screen.dart';
import 'package:zemyora/features/my_appointments/view/my_appointments_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class RescheduleSuccessParams {
  final AppointmentItem appointment;
  final String newDateLabel;
  final String newTimeLabel;
  final String previousDateTimeLabel;

  const RescheduleSuccessParams({
    required this.appointment,
    required this.newDateLabel,
    required this.newTimeLabel,
    required this.previousDateTimeLabel,
  });
}

/// ViewModel for Reschedule Success View Model in the My Appointments & Care Plans feature.
class RescheduleSuccessViewModel extends ViewModel {
  final RescheduleSuccessParams params;

  RescheduleSuccessViewModel({required this.params});

  /// Handles user action: on view my appointments.
  void onViewMyAppointments(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      MyAppointmentsScreen.routeName,
      (route) => false,
    );
  }

  /// Handles user action: on back to home.
  void onBackToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      MainPageScreen.routeName,
      (route) => false,
    );
  }
}
