import 'package:flutter/material.dart';
import 'package:zemyora/features/my_appointments/view/book_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/book_appointment_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

/// ViewModel for Cancellation Details View Model in the My Appointments & Care Plans feature.
class CancellationDetailsViewModel extends ViewModel {
  final AppointmentItem appointment;

  CancellationDetailsViewModel({required this.appointment});

  /// Handles user action: on book again.
  void onBookAgain(BuildContext context) {
    Navigator.pushNamed(
      context,
      BookAppointmentScreen.routeName,
      arguments: BookAppointmentParams(doctor: appointment.doctor),
    );
  }
}
