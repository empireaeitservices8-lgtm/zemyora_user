import 'package:flutter/material.dart';
import 'package:zemyora/features/my_appointments/view/cancel_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/view/join_consultation_screen.dart';
import 'package:zemyora/features/my_appointments/view/reschedule_appointment_screen.dart';
import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/my_appointments/repo/my_appointments_repo.dart';
import 'package:zemyora/providers/view_model.dart';

/// ViewModel for Appointment Details View Model in the My Appointments & Care Plans feature.
/// Uses APIs: GET /api/v1/appointments/{id}/.
class AppointmentDetailsViewModel extends ViewModel {
  final MyAppointmentsRepo _repo = MyAppointmentsRepo();
  AppointmentItem _appointment;
  bool _isLoading = false;

  AppointmentDetailsViewModel({required AppointmentItem appointment})
      : _appointment = appointment {
    refreshDetail();
  }

  AppointmentItem get appointment => _appointment;
  bool get isLoading => _isLoading;

  Future<void> refreshDetail() async {
    if (_appointment.id.isEmpty) return;
    _isLoading = true;
    notifyListeners();
    try {
      final updated = await _repo.getAppointmentDetail(
        _appointment.id,
        fallbackStatus: _appointment.status,
      );
      if (updated != null) {
        _appointment = updated;
      }
    } catch (_) {
      // Keep existing appointment data on transient error.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String get statusLabel {
    switch (_appointment.status) {
      case AppointmentStatus.upcoming:
        return 'Confirmed';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get formattedLongDate {
    if (_appointment.longDateLabel.isNotEmpty) {
      return _appointment.longDateLabel;
    }
    final parts = _appointment.dateTimeLabel.split('·');
    return parts.isNotEmpty ? parts.first.trim() : _appointment.dateTimeLabel;
  }

  String get formattedTime {
    if (_appointment.timeOnlyLabel.isNotEmpty) {
      return _appointment.timeOnlyLabel;
    }
    final parts = _appointment.dateTimeLabel.split('·');
    return parts.length > 1 ? parts[1].trim() : '';
  }

  /// Handles user action: on join consultation.
  void onJoinConsultation(BuildContext context) {
    Navigator.pushNamed(
      context,
      JoinConsultationScreen.routeName,
      arguments: _appointment,
    );
  }

  /// Handles user action: on reschedule.
  void onReschedule(BuildContext context) {
    Navigator.pushNamed(
      context,
      RescheduleAppointmentScreen.routeName,
      arguments: _appointment,
    );
  }

  /// Handles user action: on cancel booking.
  Future<void> onCancelBooking(BuildContext context) async {
    final cancelled = await Navigator.pushNamed(
      context,
      CancelAppointmentScreen.routeName,
      arguments: _appointment,
    );
    if (cancelled == true && context.mounted) {
      notifyListeners();
      Navigator.pop(context, true);
    }
  }
}
