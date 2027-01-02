import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora/features/my_appointments/model/appointment_item_model.dart';
import 'package:zemyora/features/my_appointments/repo/my_appointments_repo.dart';
import 'package:zemyora/providers/view_model.dart';
import 'package:zemyora/utils/api_helper.dart';

/// ViewModel for Cancel Appointment View Model in the My Appointments & Care Plans feature.
/// Uses APIs: POST /api/v1/appointments/{id}/cancel/.
class CancelAppointmentViewModel extends ViewModel {
  final MyAppointmentsRepo _repo = MyAppointmentsRepo();
  final AppointmentItem appointment;

  static const List<String> reasons = [
    'Change in plans',
    'Booked by mistake',
    'Need a different time',
    'Other',
  ];

  String _selectedReason = reasons.first;
  bool _isSubmitting = false;

  CancelAppointmentViewModel({required this.appointment});

  String get selectedReason => _selectedReason;
  bool get isSubmitting => _isSubmitting;

  /// Handles selectReason by calling POST /api/v1/appointments/{id}/cancel/.
  void selectReason(String reason) {
    if (_selectedReason == reason) return;
    _selectedReason = reason;
    notifyListeners();
  }

  /// Handles onKeepAppointment by calling POST /api/v1/appointments/{id}/cancel/.
  void onKeepAppointment(BuildContext context) {
    Navigator.pop(context, false);
  }

  /// Handles onConfirmCancellation by calling POST /api/v1/appointments/{id}/cancel/.
  Future<void> onConfirmCancellation(BuildContext context) async {
    if (_isSubmitting) return;
    _isSubmitting = true;
    notifyListeners();
    try {
      await _repo.cancelAppointment(
        appointmentId: appointment.id,
        reason: _selectedReason,
      );
      appointment.status = AppointmentStatus.cancelled;
      appointment.cancellationReason = _selectedReason;
      appointment.cancelledOn ??= DateFormat('d MMM yyyy').format(DateTime.now());
      if (context.mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(duration: const Duration(seconds: 1), 
            content: Text(
              ApiHelper.extractError(
                e,
                fallback: 'Unable to cancel appointment.',
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
