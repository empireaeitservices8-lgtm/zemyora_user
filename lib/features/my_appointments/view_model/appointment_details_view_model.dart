import 'package:flutter/material.dart';
import 'package:zemyora/features/my_appointments/view/cancel_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/join_consultation_screen.dart';
import 'package:zemyora/features/my_appointments/view/reschedule_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class AppointmentDetailsViewModel extends ViewModel {
  final AppointmentItem appointment;

  AppointmentDetailsViewModel({required this.appointment});

  String get statusLabel {
    switch (appointment.status) {
      case AppointmentStatus.upcoming:
        return 'Confirmed';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get formattedLongDate {
    final parts = appointment.dateTimeLabel.split('·');
    return parts.isNotEmpty ? parts.first.trim() : appointment.dateTimeLabel;
  }

  String get formattedTime {
    final parts = appointment.dateTimeLabel.split('·');
    return parts.length > 1 ? parts[1].trim() : '10:30 AM · IST';
  }

  void onJoinConsultation(BuildContext context) {
    Navigator.pushNamed(
      context,
      JoinConsultationScreen.routeName,
      arguments: appointment,
    );
  }

  void onReschedule(BuildContext context) {
    Navigator.pushNamed(
      context,
      RescheduleAppointmentScreen.routeName,
      arguments: appointment,
    );
  }

  Future<void> onCancelBooking(BuildContext context) async {
    final cancelled = await Navigator.pushNamed(
      context,
      CancelAppointmentScreen.routeName,
      arguments: appointment,
    );
    if (cancelled == true && context.mounted) {
      notifyListeners();
      Navigator.pop(context, true);
    }
  }
}
