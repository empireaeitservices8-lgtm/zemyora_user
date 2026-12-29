import 'package:flutter/material.dart';
import 'package:zemyora/features/my_appointments/view/book_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/prescription_screen.dart';
import 'package:zemyora/features/my_appointments/view/treatment_plan_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/book_appointment_view_model.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

/// ViewModel for Completed Details View Model in the My Appointments & Care Plans feature.
class CompletedDetailsViewModel extends ViewModel {
  final AppointmentItem appointment;

  CompletedDetailsViewModel({required this.appointment});

  /// Handles user action: on view prescription.
  void onViewPrescription(BuildContext context) {
    Navigator.pushNamed(
      context,
      PrescriptionScreen.routeName,
      arguments: appointment,
    );
  }

  /// Handles user action: on view treatment plan.
  void onViewTreatmentPlan(BuildContext context) {
    Navigator.pushNamed(
      context,
      TreatmentPlanScreen.routeName,
      arguments: appointment,
    );
  }

  /// Handles user action: on book follow up.
  void onBookFollowUp(BuildContext context) {
    Navigator.pushNamed(
      context,
      BookAppointmentScreen.routeName,
      arguments: BookAppointmentParams(doctor: appointment.doctor),
    );
  }
}
