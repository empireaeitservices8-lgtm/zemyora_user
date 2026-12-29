import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/main_page/view/main_page_screen.dart';
import 'package:zemyora/features/my_appointments/view/my_appointments_screen.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class ConsultationEndedParams {
  final AppointmentItem appointment;
  final bool isVideo;
  final int durationSeconds;
  final DateTime? endedAt;

  const ConsultationEndedParams({
    required this.appointment,
    required this.isVideo,
    required this.durationSeconds,
    this.endedAt,
  });
}

/// ViewModel for Consultation Ended View Model in the My Appointments & Care Plans feature.
class ConsultationEndedViewModel extends ViewModel {
  final ConsultationEndedParams params;

  ConsultationEndedViewModel({required this.params});

  String get endedSubtitle => params.isVideo
      ? 'Your video call has ended.'
      : 'Your audio call has ended.';

  String get consultationTypeLabel =>
      params.isVideo ? 'Video consultation' : 'Audio consultation';

  String get formattedDuration {
    final mins = params.durationSeconds ~/ 60;
    final secs = params.durationSeconds % 60;
    return '$mins min $secs sec';
  }

  String get formattedDate {
    final date = params.endedAt ?? DateTime.now();
    return DateFormat('d MMM yyyy').format(date);
  }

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
