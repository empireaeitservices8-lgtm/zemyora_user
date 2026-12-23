import 'package:flutter/material.dart';
import 'package:zemyora/features/my_appointments/view_model/my_appointments_view_model.dart';
import 'package:zemyora/providers/view_model.dart';

class CancelAppointmentViewModel extends ViewModel {
  final AppointmentItem appointment;

  static const List<String> reasons = [
    'Change in plans',
    'Booked by mistake',
    'Need a different time',
    'Other',
  ];

  String _selectedReason = reasons.first;

  CancelAppointmentViewModel({required this.appointment});

  String get selectedReason => _selectedReason;

  void selectReason(String reason) {
    if (_selectedReason == reason) return;
    _selectedReason = reason;
    notifyListeners();
  }

  void onKeepAppointment(BuildContext context) {
    Navigator.pop(context, false);
  }

  void onConfirmCancellation(BuildContext context) {
    appointment.status = AppointmentStatus.cancelled;
    debugPrint(
      'Cancelled appointment ${appointment.id} | Reason: $_selectedReason',
    );
    notifyListeners();
    Navigator.pop(context, true);
  }
}
